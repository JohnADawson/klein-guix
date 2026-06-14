#!/usr/bin/env bash
# Build an outer Guix System VM that starts a nested libvirt VM and verifies a
# writable virtio-9p mount in the nested guest.
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
config="$repo_root/tests/virtio9p-system.scm"
timeout_seconds="${VIRTIO9P_TEST_TIMEOUT:-3600}"
tmpdir="$(mktemp -d "$repo_root/.virtio9p-test.XXXXXX")"
guix_command="${GUIX:-guix}"
qemu_pid=""

cleanup() {
    if [[ -n "$qemu_pid" ]] && kill -0 "$qemu_pid" 2>/dev/null; then
        kill "$qemu_pid" 2>/dev/null || true
        wait "$qemu_pid" 2>/dev/null || true
    fi
    if [[ -n "${VIRTIO9P_TEST_KEEP_TMP:-}" ]]; then
        printf 'keeping test artifacts in %s\n' "$tmpdir"
    else
        rm -rf "$tmpdir"
    fi
}
trap cleanup EXIT

for command in grep qemu-img qemu-system-x86_64 virt-xml-validate xmllint; do
    if ! command -v "$command" >/dev/null; then
        printf 'missing command: %s\n' "$command" >&2
        printf 'run in: GUIX=$(command -v guix) guix shell qemu libvirt libxml2 coreutils grep bash -- %s\n' "$0" >&2
        exit 69
    fi
done

if ! "$guix_command" --version >/dev/null 2>&1; then
    printf 'unusable Guix command: %s\n' "$guix_command" >&2
    exit 69
fi

system="$("$guix_command" system build -L "$repo_root" "$config")"
xml="$system/etc/libvirt/qemu/toto0.xml"
virt-xml-validate "$xml" domain
grep -F "<filesystem type='mount' accessmode='squash'>" "$xml" >/dev/null
grep -F "<source dir='/srv/virtio9p-share'/>" "$xml" >/dev/null
grep -F "<target dir='hostshare'/>" "$xml" >/dev/null

store_image="$("$guix_command" system image -L "$repo_root" \
    --image-type=mbr-qcow2-btrfs \
    --image-size=12GiB \
    "$config")"
writable_image="$tmpdir/virtio9p-outer.qcow2"
qemu-img convert -O qcow2 "$store_image" "$writable_image"

boot_log="$tmpdir/boot.log"
qemu-system-x86_64 \
    -machine accel=tcg \
    -cpu max \
    -m 6144 \
    -smp 4 \
    -nographic \
    -no-reboot \
    -nic none \
    -drive "if=none,id=guix-root-disk,file=$writable_image,format=qcow2" \
    -device "virtio-blk-pci,drive=guix-root-disk,serial=guix-root" \
    >"$boot_log" 2>&1 &
qemu_pid=$!

deadline=$((SECONDS + timeout_seconds))
while kill -0 "$qemu_pid" 2>/dev/null; do
    if grep -q 'VIRTIO9P-E2E-OK' "$boot_log"; then
        break
    fi
    if ((SECONDS >= deadline)); then
        break
    fi
    sleep 1
done

if grep -q 'VIRTIO9P-E2E-OK' "$boot_log"; then
    kill "$qemu_pid" 2>/dev/null || true
    wait "$qemu_pid" 2>/dev/null || true
    qemu_pid=""
    printf 'virtio-9p nested VM test passed: %s\n' "$system"
    exit 0
fi

if kill -0 "$qemu_pid" 2>/dev/null; then
    reason="timed out after ${timeout_seconds} seconds"
else
    reason="QEMU exited before the success marker"
fi

printf 'virtio-9p nested VM test failed: %s\n' "$reason" >&2
tail -n 200 "$boot_log" >&2
exit 1
