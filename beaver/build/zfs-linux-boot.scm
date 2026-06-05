;;; GNU Guix --- Functional package management for GNU
;;; Copyright (C) 2013-2020, 2024 Ludovic Courtès <ludo@gnu.org>
;;; Copyright (C) 2016 Mark H Weaver <mhw@netris.org>
;;; Copyright (C) 2016 Jan Nieuwenhuizen <janneke@gnu.org>
;;; Copyright (C) 2017, 2019 Mathieu Othacehe <m.othacehe@gmail.com>
;;; Copyright (C) 2019, 2020 Tobias Geerinckx-Rice <me@tobias.gr>
;;; Copyright (C) 2026 Hilton Chain <hako@ultrarare.space>
;;; Copyright (C) 2026 Edouard Klein <edk@beaver-labs.com>
;;;
;;; This file contains early boot code lifted and adapted from GNU Guix pull
;;; request 8346: https://codeberg.org/guix/guix/pulls/8346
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

(define-module (beaver build zfs-linux-boot)
  #:use-module (gnu build file-systems)
  #:use-module (gnu build linux-boot)
  #:use-module (gnu build linux-modules)
  #:use-module (gnu system file-systems)
  #:use-module ((guix build syscalls) #:hide (file-system-type))
  #:use-module (guix build utils)
  #:use-module (ice-9 match)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-26)
  #:export (boot-system))

(define call-with-error-handling
  (@@ (gnu build linux-boot) call-with-error-handling))
(define start-repl
  (@@ (gnu build linux-boot) start-repl))
(define resume-if-hibernated
  (@@ (gnu build linux-boot) resume-if-hibernated))
(define mount-root-file-system
  (@@ (gnu build linux-boot) mount-root-file-system))
(define switch-root
  (@@ (gnu build linux-boot) switch-root))

(define* (boot-system #:key
                      (linux-modules '())
                      linux-module-directory
                      keymap-file
                      qemu-guest-networking?
                      volatile-root?
                      pre-mount
                      (mounts '())
                      (on-error 'debug))
  "Boot an initrd system, preserving a literal root dataset for ZFS roots."
  (define (root-mount-point? fs)
    (string=? (file-system-mount-point fs) "/"))

  (define (device-string->file-system-device device-string root-fs)
    (cond ((and root-fs
                (string=? "zfs" (file-system-type root-fs)))
           device-string)
          ((string-prefix? "/" device-string) device-string)
          ((string-contains device-string ":/") device-string)
          ((uuid device-string) => identity)
          (else (file-system-label device-string))))

  (display "Welcome, this is GNU's early boot Guile.\n")
  (display "Use 'gnu.repl' for an initrd REPL.\n\n")

  (call-with-error-handling
    (lambda ()
      (mount-essential-file-systems)
      (let* ((args       (linux-command-line))
             (to-load    (find-long-option "gnu.load" args))
             (root-fs*   (find root-mount-point? mounts))
             (root-device
              (and=> (find-long-option "root" args)
                     (cut device-string->file-system-device <> root-fs*)))
             (rootfstype (find-long-option "rootfstype" args))
             (rootflags  (find-long-option "rootflags" args))
             (fsck.mode  (find-long-option "fsck.mode" args)))

        (unless (or root-fs* (and root-device rootfstype))
          (error "no root file system or 'root' and 'rootfstype' parameters"))

        (define root-fs
          (if root-fs*
              (file-system
                (inherit root-fs*)
                (device (or root-device (file-system-device root-fs*)))
                (type (or rootfstype (file-system-type root-fs*)))
                (options (or rootflags (file-system-options root-fs*))))
              (file-system
                (device root-device)
                (mount-point "/")
                (type rootfstype)
                (options rootflags))))

        (define (check? fs)
          (match fsck.mode
            ("skip" #f)
            ("force" #t)
            (_ (file-system-check? fs))))

        (define (skip-check-if-clean? fs)
          (match fsck.mode
            ("force" #f)
            (_ (file-system-skip-check-if-clean? fs))))

        (define (repair fs)
          (let ((arg (find-long-option "fsck.repair" args)))
            (if arg
                (match arg
                  ("no" #f)
                  ("yes" #t)
                  (_ 'preen))
                (file-system-repair fs))))

        (when (member "gnu.repl" args)
          (start-repl))

        (display "loading kernel modules...\n")
        (load-linux-modules-from-directory linux-modules
                                           linux-module-directory)

        (when keymap-file
          (let ((status (system* "loadkeys" keymap-file)))
            (unless (zero? status)
              (format (current-error-port)
                      "warning: 'loadkeys' exited with status ~a~%"
                      status))))

        (when qemu-guest-networking?
          (unless (configure-qemu-networking)
            (display "network interface is DOWN\n")))

        (let ((root-delay (and=> (find-long-option "rootdelay" args)
                                 string->number)))
          (when root-delay
            (format #t "Pausing for rootdelay=~a seconds before mounting the root file system...\n"
                    root-delay)
            (sleep root-delay)))

        (when (procedure? pre-mount)
          (unless (pre-mount)
            (error "pre-mount actions failed")))

        (unless (or (member "hibernate=noresume" args)
                    (member "noresume" args))
          (false-if-exception
           (resume-if-hibernated (find-long-option "resume" args))))

        (unless (file-exists? "/root")
          (mkdir "/root"))

        (setenv "EXT2FS_NO_MTAB_OK" "1")

        (mount-root-file-system
         (canonicalize-device-spec (file-system-device root-fs))
         (file-system-type root-fs)
         #:volatile-root? volatile-root?
         #:flags (mount-flags->bit-mask (file-system-flags root-fs))
         #:options (file-system-options root-fs)
         #:check? (check? root-fs)
         #:skip-check-if-clean? (skip-check-if-clean? root-fs)
         #:repair (repair root-fs))

        (for-each (lambda (fs)
                    (mount-file-system fs
                                       #:check? (check? fs)
                                       #:skip-check-if-clean?
                                       (skip-check-if-clean? fs)
                                       #:repair (repair fs)))
                  (remove root-mount-point? mounts))

        (setenv "EXT2FS_NO_MTAB_OK" #f)

        (if to-load
            (begin
              (switch-root "/root")
              (format #t "loading '~a'...\n" to-load)
              (primitive-load to-load)
              (format (current-error-port)
                      "boot program '~a' terminated, rebooting~%"
                      to-load)
              (sleep 2)
              (reboot))
            (begin
              (display "no boot file passed via 'gnu.load'\n")
              (display "entering a warm and cozy REPL\n")
              (start-repl)))))
    #:on-error on-error))
