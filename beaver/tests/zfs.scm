;;; GNU Guix --- Functional package management for GNU
;;; Copyright (C) 2026 Edouard Klein <edk@beaver-labs.com>
;;;
;;; This file is part of the Beaver Labs Guix channel.
;;;
;;; The Beaver Labs Guix channel is free software; you can redistribute it
;;; and/or modify it under the terms of the GNU General Public License as
;;; published by the Free Software Foundation; either version 3 of the License,
;;; or (at your option) any later version.

(define-module (beaver tests zfs)
  #:use-module (beaver packages zfs)
  #:use-module (beaver system zfs)
  #:use-module (gnu bootloader)
  #:use-module (gnu bootloader grub)
  #:use-module (gnu packages)
  #:use-module (gnu services)
  #:use-module (gnu system)
  #:use-module (gnu system file-systems)
  #:use-module (guix packages)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-64))

(define %base-test-os
  (operating-system
    (host-name "zfs-test")
    (timezone "UTC")
    (locale "en_US.utf8")
    (bootloader
     (bootloader-configuration
      (bootloader grub-bootloader)
      (targets '("/dev/vda" "/dev/vdb"))))
    (file-systems
     (cons (file-system
             (mount-point "/")
             (device "/dev/vda1")
             (type "ext4"))
           %base-file-systems))))

(define %zfs-test-os
  (os/zfs-root %base-test-os "rpool/ROOT/guix"))

(define %root-file-system
  (find (lambda (fs)
          (string=? "/" (file-system-mount-point fs)))
        (operating-system-file-systems %zfs-test-os)))

(test-begin "zfs-system")

(test-equal "root file system is a safety-check proxy for the ZFS dataset"
  '("rpool/ROOT/guix" "tmpfs" "noauto" #t #t #f)
  (list (file-system-device %root-file-system)
        (file-system-type %root-file-system)
        (file-system-options %root-file-system)
        (file-system-needed-for-boot? %root-file-system)
        (file-system-mount? %root-file-system)
        (file-system-check? %root-file-system)))

(test-assert "ZFS root proxy is a vanilla Guix pseudo file system"
  (member (file-system-type %root-file-system)
          %pseudo-file-system-types))

;; Keep these two predicates aligned with vanilla Guix's local and SSH deploy
;; safety checks.  The ZFS root alone must be excluded from both checks: it is
;; not a host-visible path and it is not a block device that Linux can inspect
;; for required modules.  The remaining file systems are still checked by
;; Guix because os/zfs-root does not alter their types.
(test-assert "ZFS root proxy is excluded from the availability probe"
  (not (and (file-system-mount? %root-file-system)
            (not (member (file-system-type %root-file-system)
                         %pseudo-file-system-types)))))

(test-assert "ZFS root proxy is excluded from the deploy module probe"
  (not (and (file-system-needed-for-boot? %root-file-system)
            (not (member (file-system-type %root-file-system)
                         %pseudo-file-system-types)))))

(test-equal "only the root file system is proxied"
  1
  (count (lambda (fs)
           (and (string=? "/" (file-system-mount-point fs))
                (string=? "tmpfs" (file-system-type fs))
                (string=? "rpool/ROOT/guix" (file-system-device fs))))
         (operating-system-file-systems %zfs-test-os)))

(test-assert "kernel is marked as ZFS-enabled"
  (assq-ref (package-properties (operating-system-kernel %zfs-test-os))
            'with-zfs?))

(test-assert "initrd modules include ZFS"
  (and (member "zfs" (operating-system-initrd-modules %zfs-test-os))
       (member "spl" (operating-system-initrd-modules %zfs-test-os))))

(test-assert "ZFS service is added"
  (find (lambda (service)
          (eq? (service-kind service) zfs-service-type))
        (operating-system-user-services %zfs-test-os)))

(test-assert "GRUB installer is wrapped"
  (not (eq? (bootloader-installer
             (bootloader-configuration-bootloader
              (operating-system-bootloader %zfs-test-os)))
            (bootloader-installer grub-bootloader))))

(test-equal "GRUB targets are preserved"
  '("/dev/vda" "/dev/vdb")
  (bootloader-configuration-targets
   (operating-system-bootloader %zfs-test-os)))

(test-end "zfs-system")
