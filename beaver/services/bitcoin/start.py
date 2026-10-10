"""Fail closed before starting a production daemon; no data migration here."""
import argparse
import base64
import json
import os
from pathlib import Path
import stat
import time
import urllib.request


def unescape(value):
    for old, new in ((r"\040", " "), (r"\011", "\t"), (r"\012", "\n"), (r"\134", "\\")):
        value = value.replace(old, new)
    return value


def check_database(path, tag, uid, *, electrs=False, mounts=Path('/proc/mounts')):
    mounted = any(len(row) >= 3 and unescape(row[0]) == tag
                  and unescape(row[1]) == str(path) and row[2] == '9p'
                  for row in (line.split() for line in mounts.read_text().splitlines()))
    if not mounted:
        raise RuntimeError(f'{path}: expected 9p mount {tag!r} is absent')
    info = path.stat()
    if info.st_uid != uid or stat.S_IMODE(info.st_mode) != 0o700:
        raise RuntimeError(f'{path}: complete the documented guest ownership migration first')
    if electrs:
        marker = json.loads((path / '.electrs-handoff.json').read_text())
        if marker.get('state') != 'verified':
            raise RuntimeError('database handoff is not verified')
        for name in ('txstore', 'history', 'cache'):
            current = path / 'mainnet' / 'newindex' / name / 'CURRENT'
            if not current.is_file() or current.stat().st_uid != uid:
                raise RuntimeError(f'{current}: missing or incorrectly owned database')
    elif not (path / 'chainstate' / 'CURRENT').is_file():
        raise RuntimeError('existing Bitcoin chainstate not found')


def core_info():
    cookie = Path('/run/bitcoind/.cookie').read_bytes().strip()
    request = urllib.request.Request(
        'http://127.0.0.1:8332',
        data=b'{"jsonrpc":"1.0","id":"health","method":"getblockchaininfo","params":[]}',
        headers={'Authorization': 'Basic ' + base64.b64encode(cookie).decode(),
                 'Content-Type': 'application/json'})
    with urllib.request.urlopen(request, timeout=5) as response:
        result = json.load(response)
    if result.get('error'):
        raise RuntimeError('Core RPC not ready')
    return result['result']


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('role', choices=('bitcoind', 'electrs'))
    parser.add_argument('command', nargs=argparse.REMAINDER)
    args = parser.parse_args()
    is_electrs = args.role == 'electrs'
    check_database(Path('/data/blockchains/electrs' if is_electrs else '/data/blockchains/BTC'),
                   'electrs' if is_electrs else 'btc', os.getuid(), electrs=is_electrs)
    if is_electrs:
        # A Shepherd dependency means the process started, not RPC readiness.
        deadline = time.monotonic() + 900
        while True:
            try:
                if core_info()['chain'] != 'main':
                    raise SystemExit('Core must be on mainnet')
                break
            except (OSError, ValueError, RuntimeError):
                if time.monotonic() >= deadline:
                    raise SystemExit('Core RPC was not ready within 900 seconds')
                time.sleep(5)
    os.execv(args.command[0], args.command)


if __name__ == '__main__':
    main()
