#!/usr/bin/env bash
# Build and boot a minimal ZFS-root operating system through a vanilla Guix.
#
# os/zfs-root presents its root dataset through a pseudo-file-system proxy at
# the operating-system boundary.  This lets vanilla Guix retain its normal
# safety checks for every other file system; the custom initrd restores the
# proxy to a real ZFS mount before boot.
set -euo pipefail

usage() {
    cat <<'EOF'
test-zfs-root-vm.sh [--build-only | --direct-boot]

Builds a minimal operating-system transformed by (beaver system zfs)'s
os/zfs-root helper.  With --build-only, stop after proving that vanilla Guix can
lower the transformed system and its GRUB configuration.  By default, provision
a ZFS disk in one QEMU guest, install the transformed GRUB bootloader, then boot
from that disk in a second guest and wait for the ZFS-BOOT-OK sentinel.

With --direct-boot, retain the same provisioning step but bypass GRUB for the
second guest by passing the kernel and initrd directly to QEMU.  This is a
diagnostic mode for distinguishing GRUB failures from initrd or ZFS failures.

The full boot path is:
  1. create a disk with an MBR partition table;
  2. create a ZFS pool named rpool;
  3. copy the built system closure and grub.cfg to rpool/ROOT/guix;
  4. run the GRUB installer supplied by the transformed bootloader;
  5. boot from the virtual disk through BIOS, GRUB, the initrd, and ZFS;
  6. wait for the guest sentinel service.

This exercises GRUB's ZFS reader, the kernel, initrd pool import, root mount,
activation, and ZFS services without requiring ZFS support in the host kernel.
EOF
}

build_only=false
direct_boot=false
case "${1-}" in
    "")
        ;;
    --build-only)
        build_only=true
        ;;
    --direct-boot)
        direct_boot=true
        ;;
    -h|--help)
        usage
        exit 0
        ;;
    *)
        usage >&2
        exit 1
        ;;
esac

tmpdir="$(mktemp -d "${TMPDIR:-/tmp}/beaver-zfs-vm.XXXXXX")"
if [[ -n "${ZFS_TEST_KEEP_TMP-}" ]]; then
    printf 'keeping test artifacts in %s\n' "$tmpdir"
else
    trap 'rm -rf "$tmpdir"' EXIT
fi
repo_root="$(cd "$(dirname "$0")/.." && pwd)"

os_scm="$tmpdir/zfs-mwe.scm"
cat > "$os_scm" <<'EOF'
(use-modules (beaver system zfs)
             (gnu bootloader)
             (gnu bootloader grub)
             (gnu services)
             (gnu services base)
             (gnu services shepherd)
             (gnu system)
             (gnu system file-systems)
             (gnu system shadow)
             (guix gexp))

(define zfs-boot-ok-service
  (simple-service
   'zfs-boot-ok
   shepherd-root-service-type
   (list
    (shepherd-service
     (provision '(zfs-boot-ok))
     (requirement '(root-file-system))
     (one-shot? #t)
     (start #~(lambda _
                (call-with-output-file "/dev/console"
                  (lambda (port)
                    (display "ZFS-BOOT-OK\n" port)
                    (force-output port)))
                (system* "/run/current-system/profile/sbin/halt" "-p")
                #t))))))

(define %zfs-mwe-os
  (os/zfs-root
   (operating-system
     (host-name "zfs-mwe")
     (timezone "UTC")
     (locale "en_US.utf8")
     (kernel-arguments (cons "console=ttyS0" %default-kernel-arguments))
     (bootloader
      (bootloader-configuration
       (bootloader grub-bootloader)
       (targets '("/dev/vda"))
       (terminal-inputs '(serial))
       (terminal-outputs '(serial))
       (serial-unit 0)
       (serial-speed 115200)))
     (file-systems
      (cons (file-system
              (mount-point "/")
              (device "/dev/vda1")
              (type "ext4"))
            %base-file-systems))
     (users %base-user-accounts)
     (packages %base-packages)
     (services (cons zfs-boot-ok-service %base-services)))
   "rpool/ROOT/guix"))

%zfs-mwe-os
EOF

system="$(guix system build -L "$repo_root" "$os_scm")"
printf '%s\n' "$system"

bootcfg_scm="$tmpdir/bootcfg.scm"
cat > "$bootcfg_scm" <<'EOF'
(use-modules (gnu system))
(primitive-load (getenv "ZFS_TEST_OS"))
(operating-system-bootcfg %zfs-mwe-os)
EOF
bootcfg="$(ZFS_TEST_OS="$os_scm" \
    guix build -L "$repo_root" -f "$bootcfg_scm")"
printf '%s\n' "$bootcfg"

# Lower the transformed bootloader's installer as a normal store program.  The
# provisioning guest executes this exact program through its read-only 9p view
# of the host store, avoiding a second copy of Guix and GRUB in the initrd.
installer_scm="$tmpdir/grub-installer.scm"
cat > "$installer_scm" <<'EOF'
(use-modules (gnu bootloader)
             (gnu system)
             (guix gexp)
             (guix modules))
(primitive-load (getenv "ZFS_TEST_OS"))
(let* ((config (operating-system-bootloader %zfs-mwe-os))
       (loader (bootloader-configuration-bootloader config))
       (package (bootloader-package loader))
       (installer (bootloader-installer loader)))
  (program-file
   "install-grub-zfs"
   (with-imported-modules
       (source-module-closure '((guix build utils)))
     #~(begin
         (use-modules (guix build utils))
         (let ((install-grub #$installer))
           (install-grub #$package "/dev/vda" "/target"))))))
EOF
grub_installer="$(ZFS_TEST_OS="$os_scm" \
    guix build -L "$repo_root" -f "$installer_scm")"
printf '%s\n' "$grub_installer"

# The proxy must remain inert after switch-root while the boot metadata must
# retain the real dataset name.  These assertions catch accidental changes to
# either half of the proxy/initrd contract before starting the expensive VM
# stages.
proxy_fstab_entry="$(printf 'rpool/ROOT/guix\t/\ttmpfs\tnoauto')"
if ! grep -F "$proxy_fstab_entry" "$system/etc/fstab" >/dev/null; then
    printf 'missing inert ZFS root proxy in %s/etc/fstab\n' "$system" >&2
    exit 1
fi
if ! grep -F '(root-device "rpool/ROOT/guix")' \
        "$system/parameters" >/dev/null; then
    printf 'ZFS dataset missing from %s/parameters\n' "$system" >&2
    exit 1
fi

if "$build_only"; then
    exit 0
fi

for command in qemu-system-x86_64 timeout; do
    if ! command -v "$command" >/dev/null; then
        printf 'missing command: %s\n' "$command" >&2
        printf 'run this test in: guix shell guix qemu coreutils -- %s\n' "$0" >&2
        exit 1
    fi
done

closure_file="$tmpdir/closure"
{
    guix gc --requisites "$system"
    guix gc --requisites "$bootcfg"
    printf '%s\n' "$bootcfg"
} | sort -u > "$closure_file"

provision_scm="$tmpdir/provision.scm"
cat > "$provision_scm" <<'EOF'
(use-modules (beaver packages zfs)
             (gnu build linux-boot)
             (gnu packages base)
             (gnu packages disk)
             (gnu system)
             (gnu system linux-initrd)
             (guix gexp)
             (guix modules)
             (ice-9 rdelim))

(primitive-load (getenv "ZFS_TEST_OS"))

(define closure
  (call-with-input-file (getenv "ZFS_TEST_CLOSURE")
    (lambda (port)
      (let loop ((result '()))
        (let ((line (read-line port)))
          (if (eof-object? line)
              (reverse result)
              (loop (cons (basename line) result))))))))

(define kernel (operating-system-kernel %zfs-mwe-os))
(define bootcfg-name (basename (getenv "ZFS_TEST_BOOTCFG")))
(define grub-installer-name
  (basename (getenv "ZFS_TEST_GRUB_INSTALLER")))
(define modules '("virtio_pci" "virtio_blk" "9p" "9pnet" "9pnet_virtio"))
(define kodir
  ((@@ (gnu system linux-initrd) flat-linux-module-directory)
   kernel modules))

(expression->initrd
 (with-imported-modules
     (source-module-closure
      '((gnu build linux-boot)
        (gnu build linux-modules)
        (guix build utils)))
   #~(begin
       (use-modules (gnu build linux-boot)
                    (gnu build linux-modules)
                    (guix build utils)
                    ((guix build syscalls) #:hide (file-system-type)))

       (mount-essential-file-systems)
       (load-linux-modules-from-directory '#$modules #$kodir)
       (invoke #$(file-append parted "/sbin/parted")
               "--script" "/dev/vda"
               "mklabel" "msdos"
               "mkpart" "primary" "1MiB" "100%")
       (sleep 2)
       ;; Restrict the pool to features understood by the GRUB version used by
       ;; this channel.  OpenZFS resolves the named compatibility profile via
       ;; ZPOOL_COMPATIBILITY; without it, the initrd's reduced environment may
       ;; not find compatibility.d even though the profile ships with ZFS.
       (setenv "ZPOOL_COMPATIBILITY"
               #$(file-append zfs "/share/zfs/compatibility.d"))
       (invoke #$(file-append zfs "/sbin/zpool")
               "create" "-f"
               "-o" "cachefile=none"
               "-o" "compatibility=grub2"
               "-O" "mountpoint=none" "rpool" "/dev/vda1")
       (invoke #$(file-append zfs "/sbin/zfs")
               "create" "-o" "mountpoint=none" "rpool/ROOT")
       (invoke #$(file-append zfs "/sbin/zfs")
               "create" "-o" "mountpoint=legacy" "rpool/ROOT/guix")
       (invoke #$(file-append zfs "/sbin/zpool")
               "set" "bootfs=rpool/ROOT/guix" "rpool")

       (mkdir-p "/target")
       (mount "rpool/ROOT/guix" "/target" "zfs")
       (mkdir-p "/target/gnu/store")
       ;; Mount the host store over the initrd's store after all kernel modules
       ;; are loaded.  Store references in the external installer retain their
       ;; canonical /gnu/store paths and therefore execute without rewriting.
       (mount "hoststore" "/gnu/store" "9p" 0
              "trans=virtio,version=9p2000.L,cache=loose")
       (for-each
        (lambda (item)
          (format #t "copying ~a~%" item)
          (invoke #$(file-append coreutils "/bin/cp")
                  "-a"
                  (string-append "/gnu/store/" item)
                  "/target/gnu/store/"))
        '#$closure)

       ;; Install the exact GRUB variant returned by os/zfs-root.  Copying the
       ;; already-generated configuration mirrors `guix system reconfigure':
       ;; the file names the system closure, kernel, initrd, and ZFS root that
       ;; the second guest must use.  Running the transformed installer here
       ;; also verifies that its embedded ZFS modules fit in the MBR gap.
       (mkdir-p "/target/boot/grub")
       (copy-file (string-append "/target/gnu/store/" #$bootcfg-name)
                  "/target/boot/grub/grub.cfg")
       (invoke (string-append "/gnu/store/" #$grub-installer-name))
       (display "GRUB-INSTALL-OK\n")
       (force-output)
       (sync)
       (umount "/target")
       (invoke #$(file-append zfs "/sbin/zpool") "export" "rpool")
       (display "ZFS-PROVISION-OK\n")
       (force-output)
       (reboot))))
EOF

provision_initrd="$(ZFS_TEST_OS="$os_scm" \
    ZFS_TEST_CLOSURE="$closure_file" \
    ZFS_TEST_BOOTCFG="$bootcfg" \
    ZFS_TEST_GRUB_INSTALLER="$grub_installer" \
    guix build -L "$repo_root" -f "$provision_scm")"

disk="$tmpdir/zfs-root.img"
truncate -s 6G "$disk"

provision_log="$tmpdir/provision.log"
timeout 300 qemu-system-x86_64 \
    -machine accel=tcg -m 3072 -smp 2 -nographic -no-reboot -nic none \
    -kernel "$system/kernel/bzImage" \
    -initrd "$provision_initrd/initrd.cpio.gz" \
    -append 'console=ttyS0' \
    -drive "file=$disk,format=raw,if=virtio" \
    -virtfs local,path=/gnu/store,mount_tag=hoststore,security_model=none,readonly=on \
    2>&1 | tee "$provision_log"
grep -q 'ZFS-PROVISION-OK' "$provision_log"
grep -q 'GRUB-INSTALL-OK' "$provision_log"

boot_log="$tmpdir/boot.log"
set +e
if "$direct_boot"; then
    timeout 180 qemu-system-x86_64 \
        -machine accel=tcg -m 3072 -smp 2 -nographic -no-reboot -nic none \
        -kernel "$system/kernel/bzImage" \
        -initrd "$system/initrd" \
        -append "console=ttyS0 root=rpool/ROOT/guix rootfstype=zfs gnu.system=$system gnu.load=$system/boot" \
        -drive "file=$disk,format=raw,if=virtio" \
        2>&1 | tee "$boot_log"
else
    timeout 180 qemu-system-x86_64 \
        -machine accel=tcg -m 3072 -smp 2 -nographic -no-reboot -nic none \
        -boot c \
        -drive "file=$disk,format=raw,if=virtio" \
        2>&1 | tee "$boot_log"
fi
qemu_status=${PIPESTATUS[0]}
set -e

if ! grep -q 'ZFS-BOOT-OK' "$boot_log"; then
    printf 'ZFS root VM did not emit its boot sentinel (qemu status %s).\n' \
        "$qemu_status" >&2
    exit 1
fi

printf 'ZFS root VM booted successfully: %s\n' "$system"
