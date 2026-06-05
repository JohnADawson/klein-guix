;;; GNU Guix --- Functional package management for GNU
;;; Copyright (C) 2013-2020, 2024 Ludovic Courtès <ludo@gnu.org>
;;; Copyright (C) 2016 Mark H Weaver <mhw@netris.org>
;;; Copyright (C) 2016 Jan Nieuwenhuizen <janneke@gnu.org>
;;; Copyright (C) 2017, 2019 Mathieu Othacehe <m.othacehe@gmail.com>
;;; Copyright (C) 2019, 2020 Tobias Geerinckx-Rice <me@tobias.gr>
;;; Copyright (C) 2026 Hilton Chain <hako@ultrarare.space>
;;; Copyright (C) 2026 Edouard Klein <edk@beaver-labs.com>
;;;
;;; This file contains ZFS system integration code lifted and adapted from
;;; GNU Guix pull request 8346:
;;; https://codeberg.org/guix/guix/pulls/8346
;;;
;;; This file is part of the Beaver Labs Guix channel.
;;;
;;; The Beaver Labs Guix channel is free software; you can redistribute it
;;; and/or modify it under the terms of the GNU General Public License as
;;; published by the Free Software Foundation; either version 3 of the License,
;;; or (at your option) any later version.
;;;
;;; The Beaver Labs Guix channel is distributed in the hope that it will be
;;; useful, but WITHOUT ANY WARRANTY; without even the implied warranty of
;;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General
;;; Public License for more details.
;;;
;;; You should have received a copy of the GNU General Public License along
;;; with the Beaver Labs Guix channel.  If not, see
;;; <http://www.gnu.org/licenses/>.

(define-module (beaver system zfs)
  #:use-module (beaver packages zfs)
  #:use-module (gnu bootloader)
  #:use-module (gnu bootloader grub)
  #:use-module (gnu packages disk)
  #:use-module (gnu packages linux)
  #:use-module (gnu services)
  #:use-module (gnu system)
  #:use-module (gnu system file-systems)
  #:use-module (gnu system keyboard)
  #:use-module (gnu system linux-initrd)
  #:use-module (gnu system mapped-devices)
  #:use-module (guix gexp)
  #:use-module (guix modules)
  #:use-module ((guix store) #:select (%store-prefix))
  #:use-module (ice-9 match)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-26)
  #:export (zfs-base-initrd
            os/zfs-root
            grub-zfs-bootloader
            bootloader-configuration-with-zfs-grub))

(define expression->initrd
  (@@ (gnu system linux-initrd) expression->initrd))
(define flat-linux-module-directory
  (@@ (gnu system linux-initrd) flat-linux-module-directory))

(define (file-system-type-modules fs)
  (if (string=? "zfs" (file-system-type fs))
      '("zfs" "spl")
      (file-system-modules (list fs))))

(define (zfs-pool-name dataset)
  (match (string-split dataset #\/)
    ((pool _ ...) pool)
    (_ (error "invalid ZFS dataset" dataset))))

(define (zfs-file-system? fs)
  (string=? "zfs" (file-system-type fs)))

;; Vanilla Guix assumes that every mounted file system whose device is a
;; string names a path visible to the machine running `guix system'.  A ZFS
;; dataset name is deliberately a string too, but it is neither a device node
;; nor a host path, so the safety checks try to stat(2) names such as
;; "rpool/ROOT/guix".  `guix deploy' performs the analogous probe remotely and
;; additionally asks Linux which initrd modules are needed by that "device".
;; Both operations are category errors for a ZFS dataset.
;;
;; We cannot add the upstream <zfs-dataset> record to an unpatched Guix: core
;; procedures such as file-system-device->string and device->sexp would not
;; know how to serialize a record defined by this channel.  Instead, the OS
;; returned by os/zfs-root contains a narrowly-scoped proxy.  Its type is
;; "tmpfs", one of vanilla Guix's pseudo file-system types, while its device
;; remains the human-readable dataset name.  Consequently:
;;
;;   * local `guix system init/reconfigure' and remote `guix deploy' omit only
;;     this entry from path and block-device checks;
;;   * all checks for ordinary file systems and mapped devices remain active;
;;   * the proxy's fstab entry carries "noauto", so generic mount -a calls can
;;     never place a tmpfs over the already-mounted ZFS root;
;;   * boot parameters still contain the literal dataset as root=...; and
;;   * zfs-base-initrd changes the proxy back to type "zfs" before serializing
;;     its private list of early-boot mounts.
;;
;; The proxy must therefore never be consumed by a stock initrd.  It is an
;; implementation detail of os/zfs-root and is paired with zfs-base-initrd in
;; the same operating-system transformation.
(define %zfs-root-proxy-type "tmpfs")

(define (zfs-root-proxy? fs dataset)
  "Return true when FS is the pseudo-root representing ZFS DATASET.

This predicate intentionally checks the mount point, type, and device.  The
strict match prevents a genuine tmpfs mount elsewhere in the system from
being rewritten as ZFS by the custom initrd."
  (and (string=? "/" (file-system-mount-point fs))
       (string=? %zfs-root-proxy-type (file-system-type fs))
       (string? (file-system-device fs))
       (string=? dataset (file-system-device fs))))

(define (restore-zfs-root-file-system fs dataset)
  "Return FS with the os/zfs-root proxy for DATASET restored to type ZFS.

The proxy-only `noauto' option is cleared as part of the conversion.  The
early-boot mount must mount the dataset, whereas the generated /etc/fstab entry
must never be acted upon after the initrd has switched to the real root."
  (if (zfs-root-proxy? fs dataset)
      (file-system
        (inherit fs)
        (type "zfs")
        (options #f))
      fs))

(define (zfs-dataset-file-system? fs)
  (and (zfs-file-system? fs)
       (string? (file-system-device fs))))

(define (zfs-pools file-systems)
  (delete-duplicates
   (map (compose zfs-pool-name file-system-device)
        (filter zfs-dataset-file-system? file-systems))))

(define* (zfs-raw-initrd file-systems
                         #:key
                         (linux linux-libre)
                         (linux-modules '())
                         (pre-mount #t)
                         (mapped-devices '())
                         (keyboard-layout #f)
                         (helper-packages '())
                         qemu-networking?
                         volatile-root?
                         (on-error 'debug)
                         (zfs-package zfs))
  "Return a raw initrd that can import ZFS pools before mounting root."
  (define device-mapping-commands
    (map (lambda (md)
           (let* ((source  (mapped-device-source md))
                  (targets (mapped-device-targets md))
                  (type    (mapped-device-type md))
                  (open    (mapped-device-kind-open type)))
             (apply open source targets
                    (mapped-device-arguments md))))
         mapped-devices))

  (define file-system-scan-commands
    (let ((types (map file-system-type file-systems)))
      (append
       (if (member "btrfs" types)
           (list #~(system* (string-append #$btrfs-progs/static
                                           "/bin/btrfs")
                            "device" "scan"))
           '())
       (map (lambda (pool)
              #~(system* #$(file-append zfs-package "/sbin/zpool")
                         "import" "-N" #$pool))
            (zfs-pools file-systems)))))

  (define kodir
    (flat-linux-module-directory linux linux-modules))

  (expression->initrd
   (with-imported-modules (source-module-closure
                           '((beaver build zfs-linux-boot)
                             (guix build utils)
                             (guix build bournish)
                             (gnu system file-systems)
                             (gnu build file-systems))
                           #:select? (lambda (module)
                                       (memq (first module)
                                             '(beaver gnu guix))))
     #~(begin
         (use-modules (beaver build zfs-linux-boot)
                      (gnu system file-systems)
                      ((guix build utils) #:hide (delete))
                      (guix build bournish)
                      (srfi srfi-1)
                      (srfi srfi-26)
                      #$@(append-map (compose mapped-device-kind-modules
                                              mapped-device-type)
                                     mapped-devices))

         (with-output-to-port (%make-void-port "w")
           (lambda ()
             (set-path-environment-variable "PATH" '("bin" "sbin")
                                            '#$helper-packages)))

         (parameterize ((current-warning-port (%make-void-port "w")))
           (boot-system #:mounts
                        (map spec->file-system
                             '#$(map file-system->spec file-systems))
                        #:pre-mount (lambda ()
                                      (and #$pre-mount
                                           #$@device-mapping-commands
                                           #$@file-system-scan-commands))
                        #:linux-modules '#$linux-modules
                        #:linux-module-directory '#$kodir
                        #:keymap-file #+(and=> keyboard-layout
                                               keyboard-layout->console-keymap)
                        #:qemu-guest-networking? #$qemu-networking?
                        #:volatile-root? '#$volatile-root?
                        #:on-error '#$on-error))))
   #:name "zfs-raw-initrd"))

(define* (zfs-base-initrd file-systems
                          #:key
                          (linux linux-libre)
                          (linux-modules '())
                          (mapped-devices '())
                          (keyboard-layout #f)
                          qemu-networking?
                          volatile-root?
                          (extra-modules '())
                          (on-error 'debug)
                          root-dataset
                          (zfs-package zfs))
  "Return a generic initrd with ZFS pool import support.

When ROOT-DATASET is supplied, restore the pseudo-file-system proxy installed
by `os/zfs-root' to a real ZFS file system before computing modules, helper
packages, pool imports, and the early-boot mount specification.  Keeping this
conversion inside the initrd constructor lets an unpatched Guix safely inspect
and deploy the operating-system object without teaching Guix core about a new
dataset record type."
  (define file-systems*
    (if root-dataset
        (map (cut restore-zfs-root-file-system <> root-dataset) file-systems)
        file-systems))

  (define linux-modules*
    `(,@linux-modules
      ,@(append-map file-system-type-modules file-systems*)
      ,@(if volatile-root? '("overlay") '())
      ,@extra-modules))

  (define helper-packages
    (append (file-system-packages file-systems*
                                  #:volatile-root? volatile-root?)
            (if keyboard-layout
                (list loadkeys-static)
                '())))

  (zfs-raw-initrd file-systems*
                  #:linux linux
                  #:linux-modules linux-modules*
                  #:mapped-devices mapped-devices
                  #:helper-packages helper-packages
                  #:keyboard-layout keyboard-layout
                  #:qemu-networking? qemu-networking?
                  #:volatile-root? volatile-root?
                  #:on-error on-error
                  #:zfs-package zfs-package))

(define install-grub-zfs
  #~(lambda (bootloader device mount-point)
      (let ((grub (string-append bootloader "/sbin/grub-install"))
            (install-dir (string-append mount-point "/boot"))
            (old-path (or (getenv "PATH") "")))
        ;; grub-probe maps a mounted dataset back to its pool vdevs by running
        ;; `zpool'.  Bootloader installers normally inherit it from the system
        ;; profile, but installers also run in sparse environments such as the
        ;; Guix installer and this module's VM test.  Use the same ZFS package
        ;; as the kernel module and service rather than relying on ambient
        ;; host tools.  Requesting full vdev paths also lets GRUB canonicalize
        ;; pools built from persistent /dev/disk/by-id names, as on Maximus.
        (setenv "PATH"
                (string-append #$zfs "/sbin:"
                               #$zfs "/bin:"
                               old-path))
        (setenv "ZPOOL_VDEV_NAME_PATH" "YES")
        (if device
            (begin
              (setenv "GRUB_ENABLE_CRYPTODISK" "y")
              (invoke/quiet grub "--no-floppy" "--target=i386-pc"
                            "--modules=zfs part_msdos part_gpt biosdisk ext2 normal"
                            "--boot-directory" install-dir
                            device))
            (let ((fonts (string-append install-dir "/grub/fonts")))
              (mkdir-p fonts)
              (copy-file (string-append bootloader "/share/grub/unicode.pf2")
                         (string-append fonts "/unicode.pf2"))
              (copy-recursively (string-append bootloader "/lib/")
                                install-dir))))))

(define install-grub-zfs-disk-image
  #~(lambda (bootloader root-index image)
      (let ((grub-mkimage (string-append bootloader "/bin/grub-mkimage"))
            (modules '("biosdisk" "part_msdos" "fat" "ext2" "zfs"))
            (grub-bios-setup (string-append bootloader "/sbin/grub-bios-setup"))
            (root-device (format #f "hd0,msdos~a" root-index))
            (boot-img (string-append bootloader "/lib/grub/i386-pc/boot.img"))
            (device-map "device.map"))
        (apply invoke grub-mkimage
               "-O" "i386-pc"
               "-o" "core.img"
               "-p" (format #f "(~a)/boot/grub" root-device)
               modules)
        (call-with-output-file device-map
          (lambda (port)
            (format port "(hd0) ~a~%" image)))
        (copy-file boot-img "boot.img")
        (invoke grub-bios-setup
                "-m" device-map
                "-r" root-device
                "-d" "."
                image))))

(define grub-zfs-bootloader
  (bootloader
   (inherit grub-bootloader)
   (installer install-grub-zfs)
   (disk-image-installer install-grub-zfs-disk-image)))

(define (zfs-grub-configuration-file-generator generator dataset)
  "Wrap GENERATOR so its active GRUB root searches select DATASET's pool.

Vanilla Guix emits `search --file' commands for string-valued file-system
devices.  GRUB can load grub.cfg from a ZFS dataset because grub-install embeds
that dataset in its prefix, but `search --file' scans only the pool's selected
boot dataset and cannot rediscover an arbitrary nested root dataset.  Upstream
Guix solves this by recognizing its <zfs-dataset> record in grub-root-search.
This channel cannot add that core record, so it performs the equivalent narrow
rewrite on the generated configuration.  Commented localization searches are
left untouched.  The pool must have its `bootfs' property set to DATASET."
  (let* ((parts (string-split dataset #\/))
         (pool (first parts))
         (path (string-join (drop parts 1) "/"))
         ;; GRUB addresses a file in a non-root ZFS dataset as
         ;; /DATASET/PATH@/path/inside/the/dataset.  This is the same prefix
         ;; produced by patched Guix's btrfs-store-subvolume-file-name.
         (store-directory-prefix
          (and (not (zero? (string-length path)))
               (string-append "/" path "@"))))
    (define (replace-store-directory-prefix arguments)
      (let loop ((arguments arguments))
        (match arguments
          (() (list #:store-directory-prefix store-directory-prefix))
          ((key value rest ...)
           (if (eq? key #:store-directory-prefix)
               (cons* key store-directory-prefix rest)
               (cons* key value (loop rest)))))))

    (lambda (config entries . arguments)
      (let ((grub.cfg
             (apply generator config entries
                    (replace-store-directory-prefix arguments))))
        (computed-file
         "grub.cfg"
         (with-imported-modules '((guix build utils))
           #~(begin
               (use-modules (guix build utils))
               (copy-file #$grub.cfg #$output)
               (chmod #$output #o644)
               (substitute* #$output
                 (("^([ \t]*)search --file --set [^\n]*" _ indentation)
                  (string-append
                   indentation
                   #$(string-append "search --label --set " pool)))))))))))

(define* (bootloader-configuration-with-zfs-grub config
                                                 #:optional dataset)
  (let ((base-bootloader (bootloader-configuration-bootloader config)))
    (if (eq? 'grub (bootloader-name base-bootloader))
        (bootloader-configuration
         (inherit config)
         (bootloader (bootloader
                      (inherit base-bootloader)
                      (installer install-grub-zfs)
                      (disk-image-installer install-grub-zfs-disk-image)
                      (configuration-file-generator
                       (if dataset
                           (zfs-grub-configuration-file-generator
                            (bootloader-configuration-file-generator
                             base-bootloader)
                            dataset)
                           (bootloader-configuration-file-generator
                            base-bootloader))))))
        (error "os/zfs-root only knows how to wrap grub-bootloader"
               (bootloader-name base-bootloader)))))

(define (replace-root-file-system file-systems dataset)
  "Replace the root in FILE-SYSTEMS with a vanilla-Guix-safe proxy for DATASET.

The proxy is changed back to type `zfs' by zfs-base-initrd.  See
%zfs-root-proxy-type for the full rationale and invariants."
  (map (lambda (fs)
         (if (string=? "/" (file-system-mount-point fs))
             (file-system
               (inherit fs)
               (device dataset)
               (type %zfs-root-proxy-type)
               ;; Vanilla Guix always emits its root record in /etc/fstab.
               ;; `noauto' makes that unavoidable proxy entry inert.
               (options "noauto")
               (needed-for-boot? #t)
               (check? #f))
             fs))
       file-systems))

(define (remove-zfs-services services)
  (remove (lambda (service)
            (eq? (service-kind service) zfs-service-type))
          services))

(define* (os/zfs-root os dataset
                      #:key
                      (zfs zfs)
                      (auto-mount? #t)
                      (volumes? #t)
                      (wrap-bootloader? #t))
  "Return OS modified to boot from the ZFS DATASET on vanilla Guix.

The returned system uses a documented pseudo-file-system proxy for its root so
that `guix system init', `guix system reconfigure', and `guix deploy' retain
their normal safety checks without treating DATASET as a host path or block
device.  The installed custom initrd recognizes that exact proxy, restores its
type to ZFS, imports the pool, and mounts DATASET before switching root.

All non-root file systems retain their original records and therefore remain
subject to vanilla Guix's availability and initrd-module checks."
  (unless (string? dataset)
    (error "os/zfs-root expects DATASET to be a string" dataset))
  (let* ((bootloader (operating-system-bootloader os))
         (services (remove-zfs-services (operating-system-user-services os))))
    (operating-system
      (inherit os)
      (kernel (linux-with-zfs (operating-system-kernel os) zfs))
      (initrd (lambda (file-systems . rest)
                (apply zfs-base-initrd file-systems
                       #:root-dataset dataset
                       #:zfs-package zfs
                       rest)))
      (initrd-modules
       (delete-duplicates
        (append '("zfs" "spl") (operating-system-initrd-modules os))))
      (bootloader
       (if wrap-bootloader?
           (bootloader-configuration-with-zfs-grub bootloader dataset)
           bootloader))
      (file-systems
       (replace-root-file-system (operating-system-file-systems os)
                                 dataset))
      (services
       (cons (service zfs-service-type
                      (zfs-configuration
                       (zfs zfs)
                       (auto-mount? auto-mount?)
                       (volumes? volumes?)
                       (kernel-has-zfs-module? #t)))
             services)))))
