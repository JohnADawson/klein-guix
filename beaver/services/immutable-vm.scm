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
  #:use-module (beaver services vm)
  #:use-module (gnu packages linux)
  #:use-module (gnu packages virtualization)
  #:use-module (gnu services)
  #:use-module (gnu services base)
  #:use-module (gnu services shepherd)
  #:use-module (gnu system)
  #:use-module (gnu system file-systems)
  #:use-module (gnu system vm)
  #:use-module (guix gexp)
  #:use-module (guix records)
  #:use-module (ice-9 format)
  #:use-module (ice-9 match)
  #:use-module (ice-9 regex)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-13)
  #:export (immutable-vm
            immutable-vm?
            immutable-vm-name
            immutable-vm-operating-system
            immutable-vm-qemu
            immutable-vm-memory
            immutable-vm-vcpu
            immutable-vm-bridge
            immutable-vm-user
            immutable-vm-mac-address
            immutable-vm-additional-disks
            immutable-vm-virtio9p
            immutable-vm-autostart?
            immutable-vm-volatile?
            immutable-vm-full-boot?
            immutable-vm-disk-image-size
            immutable-vm-qemu-options
            immutable-vm-tap-name
            immutable-vm-runtime-directory
            %immutable-vm-state-root
            %immutable-vm-persistent-directories
            %immutable-vm-persistent-files
            immutable-vm-state-directory
            immutable-vm-configuration
            immutable-vm-configuration?
            immutable-vm-configuration-vms
            immutable-vm-service-type))

(define-record-type* <immutable-vm>
  immutable-vm make-immutable-vm
  immutable-vm?
  (name             immutable-vm-name)
  (operating-system immutable-vm-operating-system)
  (qemu             immutable-vm-qemu (default qemu))
  (memory           immutable-vm-memory (default 1024))
  (vcpu             immutable-vm-vcpu (default 1))
  (bridge           immutable-vm-bridge)
  (user             immutable-vm-user (default "nobody"))
  (mac-address      immutable-vm-mac-address (default #f))
  (additional-disks immutable-vm-additional-disks (default '()))
  (virtio9p         immutable-vm-virtio9p (default #f))
  (autostart?       immutable-vm-autostart? (default #t))
  ;; Low-level knobs intentionally retained for callers below os/tenant-vms.
  (volatile?        immutable-vm-volatile? (default #t))
  (full-boot?       immutable-vm-full-boot? (default #f))
  (disk-image-size  immutable-vm-disk-image-size (default 'guess))
  (qemu-options     immutable-vm-qemu-options (default '())))

(define-record-type* <immutable-vm-configuration>
  immutable-vm-configuration make-immutable-vm-configuration
  immutable-vm-configuration?
  (vms immutable-vm-configuration-vms (default '())))

(define %mac-address-regexp
  (make-regexp "^([0-9a-fA-F]{2}:){5}[0-9a-fA-F]{2}$"))

(define (assert-absolute-path what name path)
  (unless (and (string? path) (string-prefix? "/" path))
    (error what "must be an absolute path" name path)))

(define (effective-mac-address vm)
  (or (immutable-vm-mac-address vm)
      (deterministic-mac-address (immutable-vm-name vm))))

(define (validate-immutable-vm vm)
  (unless (immutable-vm? vm)
    (error "invalid immutable VM configuration" vm))
  (let* ((name (immutable-vm-name vm))
         (memory (immutable-vm-memory vm))
         (vcpu (immutable-vm-vcpu vm))
         (bridge (immutable-vm-bridge vm))
         (owner (immutable-vm-user vm))
         (disks (immutable-vm-additional-disks vm))
         (options (immutable-vm-qemu-options vm))
         (size (immutable-vm-disk-image-size vm))
         (mac (effective-mac-address vm)))
    (unless (and (string? name) (not (string-null? name))
                 (not (member name '("." "..")))
                 (not (string-contains name "/")))
      (error "immutable VM name must be a non-empty path component" name))
    (unless (operating-system? (immutable-vm-operating-system vm))
      (error "immutable VM operating-system must be an operating-system record"
             name))
    (unless (and (integer? memory) (positive? memory))
      (error "immutable VM memory must be a positive integer (MiB)" name memory))
    (unless (and (integer? vcpu) (positive? vcpu))
      (error "immutable VM vcpu must be a positive integer" name vcpu))
    (unless (and (string? bridge) (not (string-null? bridge)))
      (error "immutable VM bridge must be a non-empty string" name bridge))
    (unless (and (string? owner) (not (string-null? owner)))
      (error "immutable VM user must be a non-empty string" name owner))
    (unless (regexp-exec %mac-address-regexp mac)
      (error "immutable VM MAC address must be in aa:bb:cc:dd:ee:ff format"
             name mac))
    (unless (list? disks)
      (error "immutable VM additional-disks must be a list" name disks))
    (for-each (lambda (path)
                (assert-absolute-path "immutable VM additional disk" name path))
              disks)
    (unless (= (length disks) (length (delete-duplicates disks)))
      (error "immutable VM additional-disks contains duplicates" name disks))
    (normalize-virtio9p-shares name (immutable-vm-virtio9p vm)
                              #:reserved-tags (list %immutable-vm-state-tag))
    (unless (and (list? options) (every string? options))
      (error "immutable VM qemu-options must be a list of strings" name options))
    (unless (boolean? (immutable-vm-autostart? vm))
      (error "immutable VM autostart? must be a boolean" name))
    (unless (or (eq? size 'guess) (and (integer? size) (positive? size)))
      (error "immutable VM disk-image-size must be 'guess or a positive integer"
             name size)))
  vm)

(define (assert-unique-names vms)
  (fold (lambda (vm names)
          (let ((name (immutable-vm-name (validate-immutable-vm vm))))
            (if (member name names)
                (error "duplicate immutable VM name" name)
                (cons name names))))
        '() vms))

(define (immutable-vm-tap-name vm)
  (vm-name->tap-name (immutable-vm-name vm)))

(define (immutable-vm-runtime-directory vm)
  (string-append "/run/immutable-vm/" (immutable-vm-name vm)))

(define %immutable-vm-state-root "/var/lib/immutable-vms")
(define %immutable-vm-persistent-directories
  '("/home" "/var/log" "/var/lib" "/etc/ssh"))
(define %immutable-vm-persistent-files '("/etc/machine-id"))
(define %immutable-vm-state-tag "immutable-persistence")

(define (immutable-vm-state-directory name)
  "Return the conventional persistence directory for VM NAME."
  (string-append %immutable-vm-state-root "/" name))

(define (operating-system-with-persistence os)
  ;; The image supplies the rest of /var, including Guix's profile links.
  ;; Bind only state directories, before account and service activation.
  ;; /run is unsuitable for the staging mount: Guix cleans it at boot.
  (operating-system
    (inherit os)
    (file-systems
     (cons (file-system
             (device %immutable-vm-state-tag)
             (mount-point "/.persistence")
             (type "9p")
             ;; This dataset belongs exclusively to one running guest.
             ;; Cache data/metadata and permit writable mappings for desktop
             ;; databases.  Do not edit host-side files while it is running.
             (options "trans=virtio,version=9p2000.L,cache=loose")
             (check? #f)
             (needed-for-boot? #t))
           (operating-system-file-systems os)))
    (services
     (cons
      (simple-service 'immutable-vm-persistence boot-service-type
        (with-imported-modules '((guix build utils) (guix build syscalls))
          #~(begin
              (use-modules (guix build utils) (guix build syscalls))
              (chown "/.persistence" 0 0)
              (chmod "/.persistence" #o700)
              (for-each
               (lambda (path)
                 (let ((source (string-append "/.persistence" path)))
                   (if (file-is-directory? source)
                       (mkdir-p path)
                       (begin
                         (mkdir-p (dirname path))
                         (close-port (open-file path "a"))))
                   (mount source path "none" MS_BIND)
                   ;; mapped-xattr changes guest metadata, not host ownership.
                   (chown path 0 0)
                   (chmod path (if (file-is-directory? source) #o755 #o644))))
               '#$(append %immutable-vm-persistent-directories
                          %immutable-vm-persistent-files)))))
      (operating-system-user-services os)))))

(define (additional-disk-options disks)
  (append-map
   (lambda (path)
     (list "-drive" (string-append "file=" path ",format=raw,if=virtio")))
   disks))

(define (qemu-option-escape value)
  ;; QEMU key/value options escape a literal comma by doubling it.
  (string-join (string-split value #\,) ",,"))

(define (shell-quote-argument value)
  ;; system-qemu-image/shared-store-script joins OPTIONS into a shell command.
  (string-append "'" (string-join (string-split value #\') "'\\''") "'"))

(define* (virtio9p-options share #:optional (id "fs9p"))
  (match share
    (#f '())
    ((source tag)
     (list "-fsdev"
           (shell-quote-argument
            (string-append "local,id=" id ",path=" (qemu-option-escape source)
                           ",security_model=mapped-xattr"))
           "-device"
           (shell-quote-argument
            (string-append "virtio-9p-pci,fsdev=" id ",mount_tag="
                           (qemu-option-escape tag)))))))

(define (managed-qemu-options vm)
  (let* ((runtime (immutable-vm-runtime-directory vm))
         (tap (immutable-vm-tap-name vm))
         (mac (effective-mac-address vm)))
    (append
     (list "-smp" (number->string (immutable-vm-vcpu vm))
           "-netdev" (string-append "tap,id=net0,ifname=" tap
                                    ",script=no,downscript=no")
           "-device" (string-append "virtio-net-pci,netdev=net0,mac=" mac)
           "-vnc" (string-append "unix:" runtime "/vnc.sock")
           "-monitor" (string-append "unix:" runtime
                                     "/monitor.sock,server=on,wait=off")
           "-chardev" (string-append "socket,path=" runtime
                                     "/qga.sock,server=on,wait=off,id=qga0")
           "-device" "virtio-serial"
           "-device" "virtserialport,chardev=qga0,name=org.qemu.guest_agent.0")
     (additional-disk-options (immutable-vm-additional-disks vm))
     (virtio9p-options
      (list (immutable-vm-state-directory (immutable-vm-name vm))
            %immutable-vm-state-tag)
      "immutable-state")
     (let ((shares (normalize-virtio9p-shares
                    (immutable-vm-name vm) (immutable-vm-virtio9p vm)
                    #:reserved-tags (list %immutable-vm-state-tag))))
       (append-map (lambda (share index)
                     (virtio9p-options share
                                       (string-append "fs9p-" (number->string index))))
                   shares (iota (length shares))))
     ;; Deliberately last: this is an operator-owned escape hatch.
     (immutable-vm-qemu-options vm))))

(define (immutable-vm-lowering-arguments vm system target)
  (let ((vm (validate-immutable-vm vm)))
    (list #:system system
          #:target target
          #:qemu (immutable-vm-qemu vm)
          #:graphic? #t
          #:volatile? (immutable-vm-volatile? vm)
          #:memory-size (immutable-vm-memory vm)
          #:mappings '()
          #:full-boot? (immutable-vm-full-boot? vm)
          #:options (managed-qemu-options vm)
          #:disk-image-size (immutable-vm-disk-image-size vm))))

(define-gexp-compiler (immutable-vm-compiler (vm <immutable-vm>) system target)
  (apply system-qemu-image/shared-store-script
         (operating-system-with-persistence (immutable-vm-operating-system vm))
         (immutable-vm-lowering-arguments vm system target)))

(define (immutable-vm-etc-files config)
  (let ((vms (immutable-vm-configuration-vms config)))
    (assert-unique-names vms)
    (map (lambda (vm)
           (list (string-append "immutable-vm/" (immutable-vm-name vm)) vm))
         vms)))

(define (immutable-vm-action name documentation socket-file command
                             expect-response?)
  (shepherd-action
   (name name)
   (documentation documentation)
   (procedure
    #~(lambda (_)
        (catch 'system-error
          (lambda ()
            (let ((socket (socket AF_UNIX SOCK_STREAM 0)))
              (connect socket AF_UNIX #$socket-file)
              (display #$command socket)
              (force-output socket)
              (let ((ok? (or (not #$expect-response?)
                             (pair? (car (select (list socket) '() '() 2))))))
                (close-port socket)
                (unless ok?
                  (format (current-error-port)
                          "VM control action timed out waiting for a response~%"))
                ok?)))
          (lambda (key . args)
            (format (current-error-port) "VM control action failed: ~a ~s~%"
                    key args)
            #f))))))

(define (immutable-vm-shepherd-service vm)
  (let* ((vm (validate-immutable-vm vm))
         (name (immutable-vm-name vm))
         (owner (immutable-vm-user vm))
         (bridge (immutable-vm-bridge vm))
         (tap (immutable-vm-tap-name vm))
         (mac (effective-mac-address vm))
         (tap-mac (mac-address->tap-mac-address mac))
         (runtime (immutable-vm-runtime-directory vm))
         (monitor (string-append runtime "/monitor.sock"))
         (qga (string-append runtime "/qga.sock"))
         (gc-root (string-append "/run/immutable-vm-gcroots/" name))
         (indirect-gc-root
          (string-append "/var/guix/gcroots/auto/immutable-vm-" name))
         (provision (string->symbol (string-append "vm-" name)))
         (documentation (format #f "Run the immutable QEMU guest ~a." name))
         (ip (file-append iproute "/sbin/ip"))
         (log-file (string-append "/var/log/" name "-immutable-vm.log")))
    (shepherd-service
     (provision (list provision))
     (requirement (list 'user-processes (bridge->service-provision bridge)))
     (documentation documentation)
     (modules '((guix build utils)))
     (start
      #~(lambda _
          (define (remove-if-present path)
            (when (false-if-exception (lstat path)) (delete-file path)))
          (define passwd (getpwnam #$owner))
          (define uid (passwd:uid passwd))
          (define gid (passwd:gid passwd))
          ;; Recover cleanly after a host crash or an unobserved guest exit.
          (when (file-exists? #$runtime)
            (delete-file-recursively #$runtime))
          (mkdir-p #$runtime)
          (chmod #$runtime #o700)
          (chown #$runtime uid gid)
          (mkdir-p "/run/immutable-vm-gcroots")
          (mkdir-p "/var/guix/gcroots/auto")
          (remove-if-present #$gc-root)
          (remove-if-present #$indirect-gc-root)
          ;; Reproduce Guix's indirect-root layout without requiring a live
          ;; guix-daemon: the collector follows links below gcroots/auto to a
          ;; runtime symlink, and removes them itself once that link is stale.
          ;; The current system already roots VM while these links are made.
          (symlink #$vm #$gc-root)
          (symlink #$gc-root #$indirect-gc-root)
          ;; A stale TAP can only be left by an unclean host shutdown.
          (system* #$ip "link" "delete" #$tap)
          (invoke #$ip "tuntap" "add" "dev" #$tap "mode" "tap"
                  "user" #$owner "group" #$owner)
          (invoke #$ip "link" "set" "dev" #$tap "address" #$tap-mac)
          (invoke #$ip "link" "set" "dev" #$tap "master" #$bridge)
          (invoke #$ip "link" "set" "dev" #$tap "up")
          ((make-forkexec-constructor
            (list #$vm)
            #:user #$owner
            #:group #$owner
            #:supplementary-groups '("kvm")
            #:log-file #$log-file))))
     (stop
      #~(lambda (process)
          (define pid (process-id process))
          (define (send-command path command expect-response?)
            (catch 'system-error
              (lambda ()
                (let ((socket (socket AF_UNIX SOCK_STREAM 0)))
                  (connect socket AF_UNIX path)
                  (display command socket)
                  (force-output socket)
                  (let ((ok? (or (not expect-response?)
                                 (pair? (car (select (list socket)
                                                     '() '() 2))))))
                    (close-port socket)
                    ok?)))
              (lambda _ #f)))
          (define (alive?)
            (catch 'system-error
              (lambda () (kill pid 0) #t)
              (lambda _ #f)))
          ;; Prefer the guest agent, then fall back to an ACPI power button.
          (unless (send-command
                   #$qga
                   "{\"execute\":\"guest-shutdown\",\"arguments\":{\"mode\":\"powerdown\"}}\n"
                   #f)
            (send-command #$monitor "system_powerdown\n" #f))
          (let loop ((remaining 30))
            (cond
             ((not (alive?)) #t)
             ((zero? remaining) (kill pid SIGKILL))
             (else (sleep 1) (loop (- remaining 1)))))
          (false-if-exception (waitpid pid))
          (system* #$ip "link" "delete" #$tap)
          (when (false-if-exception (lstat #$indirect-gc-root))
            (delete-file #$indirect-gc-root))
          (when (false-if-exception (lstat #$gc-root)) (delete-file #$gc-root))
          (false-if-exception (delete-file-recursively #$runtime))
          #f))
     (actions
      (list
       (immutable-vm-action
        'reboot "Ask the immutable guest agent to reboot."
        qga
        "{\"execute\":\"guest-shutdown\",\"arguments\":{\"mode\":\"reboot\"}}\n"
        #f)
       (immutable-vm-action
        'reset "Force an immutable guest virtual hardware reset."
        monitor "system_reset\n" #f)))
     (respawn? #f)
     (auto-start? (immutable-vm-autostart? vm)))))

(define (immutable-vm-shepherd-services config)
  (let ((vms (immutable-vm-configuration-vms config)))
    (assert-unique-names vms)
    (map immutable-vm-shepherd-service vms)))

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
   (description "Install shared-store QEMU launchers and tenant-owned Shepherd
services for immutable Guix guests.  Runtime TAP, VNC, monitor and guest-agent
sockets are managed by Shepherd; a restart is required to apply a replacement
launcher.")))

;;; immutable-vm.scm ends here
