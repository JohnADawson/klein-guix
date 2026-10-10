"""Read-only, bounded-cost monitoring for the four-vCPU Bitcoin/electrs VM."""
import json
import os
from pathlib import Path
import pwd
import time
import urllib.request
from start import core_info

GIB = 1024 ** 3


def fetch(url):
    with urllib.request.urlopen(url, timeout=5) as response:
        return response.read().decode()


def values(path):
    return {row[0].rstrip(':'): int(row[1]) for row in
            (line.split() for line in Path(path).read_text().splitlines())
            if len(row) >= 2 and row[1].isdigit()}


def process(uid, name, proc_root=Path('/proc')):
    found = []
    for directory in proc_root.iterdir():
        if not directory.name.isdigit():
            continue
        try:
            # Core renames its main thread; /proc/PID/comm is not the executable.
            executable = Path(os.readlink(directory / 'exe').removesuffix(' (deleted)')).name
            if directory.stat().st_uid != uid or executable != name:
                continue
            fields = (directory / 'stat').read_text().rsplit(')', 1)[1].split()
            # Indices relative to field 3 (state); include process start time.
            found.append((int(directory.name), int(fields[19]),
                          int(fields[11]) + int(fields[12]), int(fields[21]) * os.sysconf('SC_PAGE_SIZE')))
        except (OSError, ValueError, IndexError):
            continue
    return found


def metric_sums(text):
    sums = {}
    for line in text.splitlines():
        if not line or line.startswith('#'):
            continue
        key, value = line.split()[:2]
        name = key.split('{', 1)[0]
        if name in ('rocksdb_is_write_stopped', 'rocksdb_estimate_pending_compaction_bytes'):
            sums[name] = sums.get(name, 0) + float(value)
    return sums


class Warnings:
    def __init__(self):
        self.counts = {}
        self.active = set()

    def update(self, conditions, immediate=()):
        for key, condition in conditions.items():
            self.counts[key] = self.counts.get(key, 0) + 1 if condition else 0
        current = {key for key, count in self.counts.items()
                   if count >= (1 if key in immediate else 5)}
        changed = current != self.active
        self.active = current
        return changed


def run():
    uids = {name: pwd.getpwnam(name).pw_uid for name in ('bitcoind', 'electrs')}
    warnings = Warnings()
    previous = None
    previous_cpu = None
    previous_processes = {}
    previous_oom = values('/proc/vmstat').get('oom_kill', 0)
    next_summary = 0
    hz = os.sysconf('SC_CLK_TCK')
    while True:
        now = time.monotonic()
        cpu = list(map(int, Path('/proc/stat').read_text().splitlines()[0].split()[1:9]))
        elapsed = now - previous if previous is not None else 0
        cpu_percent = steal = 0.0
        if previous_cpu:
            delta = [a - b for a, b in zip(cpu, previous_cpu)]
            total = sum(delta)
            if total:
                cpu_percent = 100 * (total - delta[3] - delta[4] - delta[7]) / total
                steal = 100 * delta[7] / total
        summary = {'cpu_pct': round(cpu_percent, 1), 'steal_pct': round(steal, 1)}
        missing = False
        restarted = False
        for name, uid in uids.items():
            processes = process(uid, name)
            before = previous_processes.get(name, {})
            current = {(pid, start): ticks for pid, start, ticks, rss in processes}
            used = sum(max(0, ticks - before.get(key, ticks)) for key, ticks in current.items())
            summary[name + '_cores'] = round(used / hz / elapsed, 2) if elapsed else 0
            summary[name + '_rss_gib'] = round(sum(row[3] for row in processes) / GIB, 2)
            missing |= not processes
            restarted |= bool(before and current and before.keys() != current.keys())
            previous_processes[name] = current
        memory = values('/proc/meminfo')['MemAvailable'] * 1024
        summary['available_gib'] = round(memory / GIB, 2)
        pressure = 0.0
        try:
            line = next(line for line in Path('/proc/pressure/memory').read_text().splitlines()
                        if line.startswith('full '))
            pressure = float(dict(item.split('=') for item in line.split()[1:])['avg60'])
        except (OSError, StopIteration):
            pass
        summary['memory_full_pct'] = pressure
        oom = values('/proc/vmstat').get('oom_kill', 0)
        summary['oom_events'] = max(0, oom - previous_oom)
        previous_oom = oom
        free = os.statvfs('/data/blockchains/electrs')
        free_pct = 100 * free.f_bavail / free.f_blocks if free.f_blocks else 0
        summary['db_free_pct'] = round(free_pct, 1)
        failed = False
        lag = 0
        start = time.monotonic()
        try:
            core = core_info()
            summary['core_height'] = core['blocks']
            summary['electrs_height'] = int(fetch('http://127.0.0.1:3000/blocks/tip/height'))
            lag = max(0, core['blocks'] - summary['electrs_height'])
            summary['lag_blocks'] = lag
        except (OSError, ValueError, RuntimeError, KeyError):
            failed = True
        summary['rpc_http_seconds'] = round(time.monotonic() - start, 3)
        stalls = 0
        try:
            metrics = metric_sums(fetch('http://127.0.0.1:4224/metrics'))
            stalls = metrics.get('rocksdb_is_write_stopped', 0)
            summary['write_stopped'] = int(stalls)
            summary['compaction_pending_gib'] = round(metrics.get('rocksdb_estimate_pending_compaction_bytes', 0) / GIB, 2)
        except (OSError, ValueError):
            failed = True
        conditions = {'low_memory': memory < 3 * GIB, 'memory_pressure': pressure > 1,
                      'cpu_saturated': cpu_percent > 90, 'cpu_steal': steal > 5,
                      'endpoint_failure': failed, 'index_lag': lag > 2,
                      'write_stall': stalls > 0, 'low_disk': free_pct < 20,
                      'process_missing': missing, 'process_restarted': restarted,
                      'oom': summary['oom_events'] > 0}
        changed = warnings.update(conditions, ('process_missing', 'process_restarted', 'oom'))
        summary['status'] = sorted(warnings.active) or ['ok']
        summary['time'] = time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime())
        text = json.dumps(summary, sort_keys=True)
        # Root-owned /run directory is created by activation. Replace atomically.
        temporary = Path('/run/bitcoin-electrs/status.new')
        temporary.write_text(text + '\n')
        temporary.replace('/run/bitcoin-electrs/status')
        if changed or now >= next_summary:
            print(text, flush=True)
            next_summary = now + 300
        previous, previous_cpu = now, cpu
        time.sleep(max(1, 60 - (time.monotonic() - now)))


if __name__ == '__main__':
    run()
