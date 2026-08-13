;;; GNU Guix --- Functional package management for GNU
;;; Copyright © 2026 Edouard Klein <edk@beaver-labs.com>
;;;
;;; This file is part of GNU Guix.
;;;
;;; GNU Guix is free software; you can redistribute it and/or modify it
;;; under the terms of the GNU General Public License as published by
;;; the Free Software Foundation; either version 3 of the License, or (at
;;; your option) any later version.
;;;
;;; GNU Guix is distributed in the hope that it will be useful, but
;;; WITHOUT ANY WARRANTY; without even the implied warranty of
;;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;;; GNU General Public License for more details.
;;;
;;; You should have received a copy of the GNU General Public License
;;; along with GNU Guix.  If not, see <http://www.gnu.org/licenses/>.

(define-module (beaver services immutable-vm)
  #:use-module (gnu packages virtualization)
  #:use-module (gnu services)
  #:use-module (gnu services shepherd)
  #:use-module (gnu system vm)
  #:use-module (guix gexp)
  #:use-module (guix records)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-13)
  #:export (immutable-vm
            immutable-vm?
            immutable-vm-name
            immutable-vm-operating-system
            immutable-vm-qemu
            immutable-vm-graphic?
            immutable-vm-volatile?
            immutable-vm-memory-size
            immutable-vm-mappings
            immutable-vm-full-boot?
            immutable-vm-disk-image-size
            immutable-vm-qemu-options
            immutable-vm-auto-start?
            immutable-vm-configuration
            immutable-vm-configuration?
            immutable-vm-configuration-vms
            immutable-vm-service-type))


;;;
;;; Store-backed `guix system vm' scripts.
;;;

(define-record-type* <immutable-vm>
  immutable-vm make-immutable-vm
  immutable-vm?
  (name            immutable-vm-name)
  (operating-system immutable-vm-operating-system)
  (qemu            immutable-vm-qemu
                   (default qemu))
  (graphic?        immutable-vm-graphic?
                   (default #t))
  ;; These defaults match (guix scripts system), including its volatile VM
  ;; root and automatically sized image.
  (volatile?       immutable-vm-volatile?
                   (default #t))
  (memory-size     immutable-vm-memory-size
                   (default 512))
  (mappings        immutable-vm-mappings
                   (default '()))
  (full-boot?      immutable-vm-full-boot?
                   (default #f))
  (disk-image-size immutable-vm-disk-image-size
                   (default 'guess))
  (qemu-options    immutable-vm-qemu-options
                   (default '()))
  (auto-start?     immutable-vm-auto-start?
                   (default #t)))

(define-record-type* <immutable-vm-configuration>
  immutable-vm-configuration make-immutable-vm-configuration
  immutable-vm-configuration?
  (vms immutable-vm-configuration-vms
       (default '())))

(define (validate-immutable-vm vm)
  (unless (immutable-vm? vm)
    (error "invalid immutable VM configuration" vm))
  (let ((name (immutable-vm-name vm))
        (memory-size (immutable-vm-memory-size vm))
        (disk-image-size (immutable-vm-disk-image-size vm)))
    (unless (and (string? name)
                 (not (string-null? name))
                 (not (member name '("." "..")))
                 (not (string-contains name "/")))
      (error "immutable VM name must be a non-empty path component" name))
    (unless (and (integer? memory-size) (positive? memory-size))
      (error "immutable VM memory-size must be a positive integer" name
             memory-size))
    (unless (or (eq? 'guess disk-image-size)
                (and (integer? disk-image-size)
                     (positive? disk-image-size)))
      (error "immutable VM disk-image-size must be 'guess or a positive integer"
             name disk-image-size))
    (unless (boolean? (immutable-vm-auto-start? vm))
      (error "immutable VM auto-start? must be a boolean" name
             (immutable-vm-auto-start? vm))))
  vm)

(define (assert-unique-names vms)
  (fold (lambda (vm names)
          (let ((name (immutable-vm-name (validate-immutable-vm vm))))
            (if (member name names)
                (error "duplicate immutable VM name" name)
                (cons name names))))
        '()
        vms))

(define (immutable-vm-lowering-arguments vm system target)
  (let* ((vm (validate-immutable-vm vm))
         (disk-image-size (immutable-vm-disk-image-size vm))
         (arguments
          (list #:system system
                #:target target
                #:qemu (immutable-vm-qemu vm)
                #:graphic? (immutable-vm-graphic? vm)
                #:volatile? (immutable-vm-volatile? vm)
                #:memory-size (immutable-vm-memory-size vm)
                #:mappings (immutable-vm-mappings vm)
                #:full-boot? (immutable-vm-full-boot? vm)
                #:options (immutable-vm-qemu-options vm))))
    (append arguments (list #:disk-image-size disk-image-size))))

(define-gexp-compiler (immutable-vm-compiler
                       (vm <immutable-vm>) system target)
  ;; This is the same procedure used for the `vm' action by
  ;; (guix scripts system).  In particular, do not reproduce its image or
  ;; QEMU command construction here.  The compiler turns its store monad into
  ;; a file-like object in the system derivation's lowering context.
  (apply system-qemu-image/shared-store-script
         (immutable-vm-operating-system vm)
         (immutable-vm-lowering-arguments vm system target)))

(define (immutable-vm-etc-files config)
  (define vms (immutable-vm-configuration-vms config))
  (assert-unique-names vms)
  (map (lambda (vm)
         (list (string-append "immutable-vm/"
                              (immutable-vm-name vm))
               vm))
       vms))

(define (immutable-vm-shepherd-service vm)
  (let* ((vm (validate-immutable-vm vm))
         (name (immutable-vm-name vm))
         (provision
          (string->symbol (string-append name "-immutable-vm")))
         (documentation
          (string-append "Run the " name " immutable Guix VM."))
         (log-file
          (string-append "/var/log/" name "-immutable-vm.log")))
    (shepherd-service
     (provision (list provision))
     (requirement '(user-processes))
     (documentation documentation)
     (start #~(make-forkexec-constructor
               (list #$vm)
               #:log-file #$log-file))
     (stop #~(make-kill-destructor))
     (respawn? #f)
     (auto-start? (immutable-vm-auto-start? vm)))))

(define (immutable-vm-shepherd-services config)
  (define vms (immutable-vm-configuration-vms config))
  (assert-unique-names vms)
  (map immutable-vm-shepherd-service vms))

(define immutable-vm-service-type
  (service-type
   (name 'immutable-vm)
   (extensions
    (list (service-extension etc-service-type immutable-vm-etc-files)
          (service-extension shepherd-root-service-type
                             immutable-vm-shepherd-services)))
   (compose concatenate)
   (extend (lambda (config additional-vms)
             (immutable-vm-configuration
              (inherit config)
              (vms (append (immutable-vm-configuration-vms config)
                           additional-vms)))))
   (default-value (immutable-vm-configuration))
   (description "Build named, store-backed QEMU launcher scripts with the
same @code{system-qemu-image/shared-store-script} procedure used by
@command{guix system vm}, and install them below @file{/etc/immutable-vm}.
Each VM also has a Shepherd service named @code{@var{name}-immutable-vm}.
The @code{vms} field is a list of @code{immutable-vm} records.")))

;;; immutable-vm.scm ends here
