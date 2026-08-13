;;; GNU Guix --- Functional package management for GNU
;;; Copyright © 2026 Edouard Klein <edk@beaver-labs.com>

(define-module (beaver services libvirt-vm)
  #:use-module (gnu services)
  #:use-module (gnu services shepherd)
  #:use-module (gnu packages base)
  #:use-module (gnu packages virtualization)
  #:use-module (gcrypt hash)
  #:use-module (guix gexp)
  #:use-module (guix records)
  #:use-module (ice-9 format)
  #:use-module (ice-9 match)
  #:use-module (ice-9 regex)
  #:use-module (rnrs arithmetic bitwise)
  #:use-module (rnrs bytevectors)
  #:use-module (srfi srfi-1)
  #:export (libvirt-vm-domain-configuration
            libvirt-vm-domain-configuration?
            libvirt-vm-domain-configuration-name
            libvirt-vm-domain-configuration-memory
            libvirt-vm-domain-configuration-image-path
            libvirt-vm-domain-configuration-vcpu
            libvirt-vm-domain-configuration-bridge
            libvirt-vm-domain-configuration-vnc-socket-user
            libvirt-vm-domain-configuration-mac-address
            libvirt-vm-domain-configuration-domain-type
            libvirt-vm-domain-configuration-disk-format
            libvirt-vm-domain-configuration-additional-disks
            libvirt-vm-domain-configuration-virtio9p
            libvirt-vm-domain-configuration-autostart?
            libvirt-vm-domain-configuration-dac-owner
            libvirt-vm-domain-name->uuid
            libvirt-vm-configuration
            libvirt-vm-configuration?
            libvirt-vm-configuration-vms
            libvirt-vm-service-type))


;;;
;;; Libvirt VM domain declarations.
;;;

(define-record-type* <libvirt-vm-domain-configuration>
  libvirt-vm-domain-configuration make-libvirt-vm-domain-configuration
  libvirt-vm-domain-configuration?
  (name         libvirt-vm-domain-configuration-name)
  (memory       libvirt-vm-domain-configuration-memory
                (default 1024))           ; MiB
  (image-path   libvirt-vm-domain-configuration-image-path)
  (vcpu         libvirt-vm-domain-configuration-vcpu
                (default 1))
  (bridge       libvirt-vm-domain-configuration-bridge)
  (vnc-socket-user
                libvirt-vm-domain-configuration-vnc-socket-user
                (default "nobody"))
  (mac-address  libvirt-vm-domain-configuration-mac-address
                (default #f))
  (domain-type  libvirt-vm-domain-configuration-domain-type
                (default 'kvm))           ; 'kvm | 'qemu | string
  (disk-format  libvirt-vm-domain-configuration-disk-format
                (default "qcow2"))
  (additional-disks
                libvirt-vm-domain-configuration-additional-disks
                (default '()))          ; Extra raw virtio disks, not bootable.
  (virtio9p     libvirt-vm-domain-configuration-virtio9p
                (default #f))           ; (HOST-DIRECTORY MOUNT-TAG) or #f.
  (autostart?   libvirt-vm-domain-configuration-autostart?
                (default #t)))          ; Shepherd auto-start, not libvirt XML autostart

(define-record-type* <libvirt-vm-configuration>
  libvirt-vm-configuration make-libvirt-vm-configuration
  libvirt-vm-configuration?
  (vms          libvirt-vm-configuration-vms
                (default '())))

(define %mac-address-regexp
  (make-regexp "^([0-9a-fA-F]{2}:){5}[0-9a-fA-F]{2}$"))

(define (xml-escape str)
  (let loop ((chars (string->list str))
             (result '()))
    (match chars
      (()
       (string-concatenate (reverse result)))
      ((#\& . rest)
       (loop rest (cons "&amp;" result)))
      ((#\< . rest)
       (loop rest (cons "&lt;" result)))
      ((#\> . rest)
       (loop rest (cons "&gt;" result)))
      ((#\' . rest)
       (loop rest (cons "&apos;" result)))
      ((#\" . rest)
       (loop rest (cons "&quot;" result)))
      ((char . rest)
       (loop rest (cons (string char) result))))))

(define (byte->hex byte)
  (format #f "~2,'0x" byte))

(define %uuid-url-namespace
  ;; RFC 9562, section 6.6: the standard URL namespace UUID.
  (u8-list->bytevector
   '(#x6b #xa7 #xb8 #x11 #x9d #xad #x11 #xd1
     #x80 #xb4 #x00 #xc0 #x4f #xd4 #x30 #xc8)))

(define %libvirt-vm-uuid-name-prefix
  "maximus.guix-hosting.com/")

(define (bytevector-concatenate-two first second)
  (let* ((first-length (bytevector-length first))
         (second-length (bytevector-length second))
         (result (make-bytevector (+ first-length second-length))))
    (bytevector-copy! first 0 result 0 first-length)
    (bytevector-copy! second 0 result first-length second-length)
    result))

(define (bytevector-range->hex bytevector start end)
  (string-concatenate
   (map (lambda (index)
          (byte->hex (bytevector-u8-ref bytevector index)))
        (iota (- end start) start))))

(define (libvirt-vm-domain-name->uuid name)
  "Return the RFC 9562 UUIDv5 derived from libvirt domain NAME.

The canonical UUID name combines the deployment host and domain name under
the standard URL namespace.  Consequently the result can be reproduced by
UUID implementations in other languages."
  (unless (and (string? name) (not (string-null? name)))
    (error "libvirt VM name must be a non-empty string" name))
  (let* ((uuid-name
          (string-append %libvirt-vm-uuid-name-prefix name))
         (digest
          (bytevector-hash
           (bytevector-concatenate-two %uuid-url-namespace
                                       (string->utf8 uuid-name))
           (hash-algorithm sha1))))
    ;; UUIDv5 uses the first 128 SHA-1 bits, with the version and RFC variant
    ;; bits imposed afterward (RFC 9562, sections 5.5 and 4.1).
    (bytevector-u8-set!
     digest 6
     (logior #x50 (logand #x0f (bytevector-u8-ref digest 6))))
    (bytevector-u8-set!
     digest 8
     (logior #x80 (logand #x3f (bytevector-u8-ref digest 8))))
    (string-append
     (bytevector-range->hex digest 0 4) "-"
     (bytevector-range->hex digest 4 6) "-"
     (bytevector-range->hex digest 6 8) "-"
     (bytevector-range->hex digest 8 10) "-"
     (bytevector-range->hex digest 10 16))))

(define (deterministic-mac-address name)
  (define (mac-byte salt)
    (logand #xff (abs (string-hash (string-append name ":" salt)))))
  ;; 52:54 is the common QEMU locally-administered OUI prefix.
  (string-append
   "52:54:"
   (byte->hex (mac-byte "1")) ":"
   (byte->hex (mac-byte "2")) ":"
   (byte->hex (mac-byte "3")) ":"
   (byte->hex (mac-byte "4"))))

(define (domain-type->string type)
  (match type
    ((? symbol? value)
     (symbol->string value))
    ((? string? value)
     value)
    (other
     (error "invalid libvirt VM domain type, expected symbol or string" other))))

(define (bridge->service-provision bridge)
  (if (string-prefix? "vbr-" bridge)
      (string->symbol
       (string-append "vbridge-"
                      (substring bridge (string-length "vbr-"))))
      (error "cannot derive bridge service provision from bridge name" bridge)))

(define (vm->service-provision vm)
  (string->symbol
   (string-append "vm-"
                  (libvirt-vm-domain-configuration-name vm))))

(define (assert-unique-vm-names vms)
  (fold (lambda (vm names)
          (let ((name (libvirt-vm-domain-configuration-name vm)))
            (if (member name names)
                (error "duplicate libvirt VM name" name)
                (cons name names))))
        '()
        vms))

(define (assert-absolute-path field-name name path)
  (unless (and (string? path)
               (string-prefix? "/" path))
    (error field-name "must be an absolute path" name path)))

(define (assert-unique-paths field-name name paths)
  (let loop ((remaining paths)
             (seen '()))
    (match remaining
      (()
       #t)
      ((path . rest)
       (if (member path seen)
           (error field-name "must not contain duplicate paths" name path)
           (loop rest (cons path seen)))))))

(define (validate-additional-disks name image-path disks)
  (unless (list? disks)
    (error "libvirt VM additional-disks must be a list" name disks))
  (for-each (lambda (path)
              (assert-absolute-path "libvirt VM additional disk path" name path))
            disks)
  (assert-unique-paths "libvirt VM additional-disks" name disks)
  (when (member image-path disks)
    (error "libvirt VM additional-disks must not include the boot image"
           name
           image-path))
  disks)

(define (validate-virtio9p name share)
  (match share
    (#f #f)
    (((? string? source) (? string? target))
     (assert-absolute-path "libvirt VM virtio9p source" name source)
     (when (string-null? target)
       (error "libvirt VM virtio9p target must be a non-empty string"
              name
              target))
     share)
    (_
     (error "libvirt VM virtio9p must be #f or a (source target) list"
            name
            share))))

(define (validate-libvirt-vm-domain vm)
  (unless (libvirt-vm-domain-configuration? vm)
    (error "invalid libvirt VM domain configuration" vm))
  (let* ((name (libvirt-vm-domain-configuration-name vm))
         (memory (libvirt-vm-domain-configuration-memory vm))
         (image-path (libvirt-vm-domain-configuration-image-path vm))
         (vcpu (libvirt-vm-domain-configuration-vcpu vm))
         (bridge (libvirt-vm-domain-configuration-bridge vm))
         (vnc-socket-user
          (libvirt-vm-domain-configuration-vnc-socket-user vm))
         (additional-disks
          (libvirt-vm-domain-configuration-additional-disks vm))
         (virtio9p
          (libvirt-vm-domain-configuration-virtio9p vm))
         (autostart? (libvirt-vm-domain-configuration-autostart? vm))
         (mac-address (or (libvirt-vm-domain-configuration-mac-address vm)
                          (deterministic-mac-address name))))
    (unless (and (string? name) (not (string-null? name)))
      (error "libvirt VM name must be a non-empty string" name))
    (unless (and (integer? memory) (> memory 0))
      (error "libvirt VM memory must be a positive integer (MiB)" name memory))
    (unless (and (integer? vcpu) (> vcpu 0))
      (error "libvirt VM vcpu must be a positive integer" name vcpu))
    (assert-absolute-path "libvirt VM image-path" name image-path)
    (validate-additional-disks name image-path additional-disks)
    (validate-virtio9p name virtio9p)
    (unless (and (string? bridge) (not (string-null? bridge)))
      (error "libvirt VM bridge must be a non-empty string" name bridge))
    (unless (and (string? vnc-socket-user) (not (string-null? vnc-socket-user)))
      (error "libvirt VM vnc-socket-user must be a non-empty string"
             name
             vnc-socket-user))
    (unless (boolean? autostart?)
      (error "libvirt VM autostart? must be a boolean" name autostart?))
    (unless (regexp-exec %mac-address-regexp mac-address)
      (error "libvirt VM MAC address must be in aa:bb:cc:dd:ee:ff format"
             name
             mac-address))
    mac-address))

(define (disk-index->target-device index)
  "Return a virtio disk target name for zero-based INDEX: vda, vdb, ..., vdaa."
  (define (index->letters n)
    (let* ((q (quotient n 26))
           (r (modulo n 26))
           (letter (integer->char (+ (char->integer #\a) r))))
      (if (zero? q)
          (string letter)
          (string-append (index->letters (- q 1))
                         (string letter)))))
  (string-append "vd" (index->letters index)))

(define (additional-disk->xml path index)
  (string-append
   "    <disk type='file' device='disk'>\n"
   "      <driver name='qemu' type='raw'/>\n"
   "      <source file='" (xml-escape path) "'/>\n"
   "      <target dev='" (disk-index->target-device index)
   "' bus='virtio'/>\n"
   "    </disk>\n"))

(define (virtio9p->xml share)
  (match share
    (#f "")
    ((source target)
     (string-append
      "    <filesystem type='mount' accessmode='squash'>\n"
      "      <driver type='path'/>\n"
      "      <source dir='" (xml-escape source) "'/>\n"
      "      <target dir='" (xml-escape target) "'/>\n"
      "    </filesystem>\n"))))

(define (libvirt-vm-domain-configuration-dac-owner vm)
  "Return the DAC user/group pair implied by VM's static libvirt seclabel."
  (let ((user (libvirt-vm-domain-configuration-vnc-socket-user vm)))
    `((user . ,user)
      (group . ,user))))

(define (libvirt-vm->xml vm)
  (let* ((raw-name (libvirt-vm-domain-configuration-name vm))
         (name (xml-escape raw-name))
         (uuid (libvirt-vm-domain-name->uuid raw-name))
         (memory (number->string (libvirt-vm-domain-configuration-memory vm)))
         (image-path (xml-escape (libvirt-vm-domain-configuration-image-path vm)))
         (vcpu (number->string (libvirt-vm-domain-configuration-vcpu vm)))
         (bridge (xml-escape (libvirt-vm-domain-configuration-bridge vm)))
         (vnc-socket-user
          (xml-escape (libvirt-vm-domain-configuration-vnc-socket-user vm)))
         (dac-owner (libvirt-vm-domain-configuration-dac-owner vm))
         (mac-address (xml-escape (validate-libvirt-vm-domain vm)))
         (domain-type (xml-escape
                       (domain-type->string
                        (libvirt-vm-domain-configuration-domain-type vm))))
         (disk-format
          (xml-escape (libvirt-vm-domain-configuration-disk-format vm)))
         (additional-disks
          (libvirt-vm-domain-configuration-additional-disks vm))
         (virtio9p
          (libvirt-vm-domain-configuration-virtio9p vm)))
    ;; Validate before string generation, so malformed extra disks fail at the
    ;; same boundary as malformed primary disks.
    (validate-libvirt-vm-domain vm)
    (string-append
     "<domain type='" domain-type "'>\n"
     "  <name>" name "</name>\n"
     "  <uuid>" uuid "</uuid>\n"
     "  <memory unit='MiB'>" memory "</memory>\n"
     "  <currentMemory unit='MiB'>" memory "</currentMemory>\n"
     "  <vcpu placement='static'>" vcpu "</vcpu>\n"
     "  <os>\n"
     "    <type arch='x86_64'>hvm</type>\n"
     "  </os>\n"
     "  <features>\n"
     "    <acpi/>\n"
     "    <apic/>\n"
     "  </features>\n"
     ;; QEMU/KVM only supports 'destroy' and 'restart' for on_poweroff/on_reboot.
     "  <on_poweroff>destroy</on_poweroff>\n"
     "  <on_reboot>restart</on_reboot>\n"
     "  <on_crash>preserve</on_crash>\n"
     "  <seclabel type='static' model='dac' relabel='yes'>\n"
     "    <label>" (xml-escape (assoc-ref dac-owner 'user))
     ":" (xml-escape (assoc-ref dac-owner 'group)) "</label>\n"
     "  </seclabel>\n"
     "  <devices>\n"
     "    <emulator>/run/current-system/profile/bin/qemu-system-x86_64</emulator>\n"
     "    <disk type='file' device='disk'>\n"
     "      <driver name='qemu' type='" disk-format "'/>\n"
     "      <source file='" image-path "'/>\n"
     "      <target dev='vda' bus='virtio'/>\n"
     "      <boot order='1'/>\n"
     "      <serial>guix-root</serial>\n"
     "      <address type='pci' domain='0x0000' bus='0x00' slot='0x04' function='0x0'/>\n"
     "    </disk>\n"
     (string-concatenate
      (map additional-disk->xml
           additional-disks
           (iota (length additional-disks) 1)))
     (virtio9p->xml virtio9p)
     "    <interface type='bridge'>\n"
     "      <mac address='" mac-address "'/>\n"
     "      <source bridge='" bridge "'/>\n"
     "      <model type='virtio'/>\n"
     "      <address type='pci' domain='0x0000' bus='0x00' slot='0x03' function='0x0'/>\n"
     "    </interface>\n"
     "    <serial type='pty'>\n"
     "      <target type='isa-serial' port='0'/>\n"
     "    </serial>\n"
     "    <console type='pty'>\n"
     "      <target type='serial' port='0'/>\n"
     "    </console>\n"
     "    <channel type='unix'>\n"
     "      <target type='virtio' name='org.qemu.guest_agent.0'/>\n"
     "    </channel>\n"
     "    <graphics type='vnc'>\n"
     "      <listen type='socket'/>\n"
     "    </graphics>\n"
     "    <video>\n"
     "      <model type='vga' vram='16384' heads='1' primary='yes'/>\n"
     "    </video>\n"
     "    <rng model='virtio'>\n"
     "      <backend model='random'>/dev/urandom</backend>\n"
     "    </rng>\n"
     "  </devices>\n"
     "</domain>\n")))

(define (libvirt-vm-etc-files config)
  (let ((vms (libvirt-vm-configuration-vms config)))
    (assert-unique-vm-names vms)
    (append
     ;; Libvirt's own activation snippet expects these directories to already
     ;; exist under /etc/libvirt, and in Guix system VMs /etc/libvirt itself is
     ;; a store-backed tree.  Creating placeholder files here ensures that
     ;; /etc/libvirt/qemu/networks and /etc/libvirt/secrets exist without
     ;; relying on a later mutable activation step that would fail against the
     ;; store-backed symlink.
     `(("libvirt/qemu/networks/.keep"
        ,(plain-file "libvirt-qemu-networks.keep" ""))
       ("libvirt/nwfilter/.keep"
        ,(plain-file "libvirt-nwfilter.keep" ""))
       ("libvirt/secrets/.keep"
        ,(plain-file "libvirt-secrets.keep" "")))
     (map (lambda (vm)
            (let ((name (libvirt-vm-domain-configuration-name vm)))
              (list (string-append "libvirt/qemu/" name ".xml")
                    (plain-file (string-append name ".xml")
                                (libvirt-vm->xml vm)))))
          vms))))

(define (libvirt-vm-status-action vm provision requirement documentation)
  (let ((domain-name (libvirt-vm-domain-configuration-name vm))
        (virsh (file-append libvirt "/bin/virsh"))
        (timeout (file-append coreutils "/bin/timeout")))
    (shepherd-action
     (name 'status)
     (documentation "Query libvirt for the current VM state.")
     (procedure
      #~(lambda (_)
          (setenv "LC_ALL" "C")
          (setenv "LANG" "C")

          (define (libvirt-ready?)
            (zero? (system* #$timeout "3"
                            #$virsh "-c" "qemu:///system"
                            "--readonly" "list" "--all" "--name")))

          (define (domstate)
            (let* ((port (open-pipe* OPEN_READ #$timeout "3"
                                     #$virsh "-c" "qemu:///system"
                                     "--readonly" "domstate" #$domain-name))
                   (output (get-string-all port))
                   (status (close-pipe port)))
              (if (zero? status)
                  (string-trim-both output)
                  "unreachable")))

          (define (running-state? state)
            (member state
                    '("running" "blocked" "paused" "in shutdown" "pmsuspended")))

          (let* ((state (if (libvirt-ready?) (domstate) "unreachable"))
                 (running? (running-state? state)))
            (list 'service
                  '(version 0)
                  (list 'provides '#$provision)
                  (list 'requires '#$requirement)
                  '(respawn? #f)
                  (list 'docstring #$documentation)
                  '(enabled? #t)
                  (list 'running (if running? state #f))
                  '(conflicts ())
                  '(last-respawns ())
                  '(status-changes ())
                  '(startup-failures ())
                  (list 'status (if running? 'running 'stopped))
                  '(one-shot? #f)
                  '(transient? #f)
                  '(respawn-limit #f)
                  '(respawn-delay #f))))))))

(define (libvirt-vm-custom-actions vm)
  (let ((domain-name (libvirt-vm-domain-configuration-name vm))
        (virsh (file-append libvirt "/bin/virsh"))
        (timeout (file-append coreutils "/bin/timeout")))
    (list
     (libvirt-vm-status-action
      vm
      (list (vm->service-provision vm))
      (list 'libvirtd
            (bridge->service-provision
             (libvirt-vm-domain-configuration-bridge vm)))
      (format #f "Manage the libvirt domain ~a." domain-name))
     (shepherd-action
      (name 'reboot)
      (documentation "Ask the guest to reboot via libvirt.")
      (procedure
       #~(lambda (_)
           (setenv "LC_ALL" "C")
           (setenv "LANG" "C")
           (zero? (system* #$timeout "10"
                           #$virsh "-c" "qemu:///system"
                           "reboot" #$domain-name)))))
     (shepherd-action
      (name 'reset)
      (documentation "Force a virtual hardware reset via libvirt.")
      (procedure
       #~(lambda (_)
           (setenv "LC_ALL" "C")
           (setenv "LANG" "C")
           (zero? (system* #$timeout "10"
                           #$virsh "-c" "qemu:///system"
                           "reset" #$domain-name))))))))

(define (libvirt-vm-shepherd-service vm)
  (let* ((domain-name (libvirt-vm-domain-configuration-name vm))
         (bridge (libvirt-vm-domain-configuration-bridge vm))
         (provision (vm->service-provision vm))
         (requirement (list 'libvirtd (bridge->service-provision bridge)))
         (documentation (format #f "Manage the libvirt domain ~a." domain-name))
         (virsh (file-append libvirt "/bin/virsh")))
    (shepherd-service
     (documentation documentation)
     (provision (list provision))
     (requirement requirement)
     (auto-start? (libvirt-vm-domain-configuration-autostart? vm))
     (respawn? #f)
     (modules
      '((shepherd service)
        ((guix build utils) #:hide (delete))
        (guix build syscalls)
        (ice-9 popen)
        (ice-9 textual-ports)
        (srfi srfi-13)))
     (start
      #~(lambda _
          (setenv "LC_ALL" "C")
          (setenv "LANG" "C")

          (define timeout-bin #$(file-append coreutils "/bin/timeout"))
          (define libvirt-wait-seconds 30)

          (define (libvirt-ready?)
            (zero? (system* timeout-bin "3"
                            #$virsh "-c" "qemu:///system"
                            "--readonly" "list" "--all" "--name")))

          (define (wait-for-libvirt)
            (let loop ((remaining libvirt-wait-seconds))
              (cond
               ((libvirt-ready?) #t)
               ((zero? remaining)
                (error "libvirt did not become ready in time" #$domain-name))
               (else
                (sleep 1)
                (loop (- remaining 1))))))

          (define (domstate)
            (let* ((port (open-pipe* OPEN_READ timeout-bin "3"
                                     #$virsh "-c" "qemu:///system"
                                     "--readonly" "domstate" #$domain-name))
                   (output (get-string-all port))
                   (status (close-pipe port)))
              (and (zero? status)
                   (string-trim-both output))))

          (define (running-state? state)
            (member state
                    '("running" "blocked" "paused" "in shutdown" "pmsuspended")))

          (wait-for-libvirt)

          (let ((state (domstate)))
            (unless (running-state? state)
              (invoke timeout-bin "20"
                      #$virsh "-c" "qemu:///system" "start" #$domain-name))
            #$domain-name)))
     (stop
      #~(lambda (_)
          (setenv "LC_ALL" "C")
          (setenv "LANG" "C")

          (define timeout-bin #$(file-append coreutils "/bin/timeout"))
          (define libvirt-wait-seconds 30)
          (define shutdown-wait-seconds 30)

          (define (libvirt-ready?)
            (zero? (system* timeout-bin "3"
                            #$virsh "-c" "qemu:///system"
                            "--readonly" "list" "--all" "--name")))

          (define (wait-for-libvirt)
            (let loop ((remaining libvirt-wait-seconds))
              (cond
               ((libvirt-ready?) #t)
               ((zero? remaining) #f)
               (else
                (sleep 1)
                (loop (- remaining 1))))))

          (define (domstate)
            (let* ((port (open-pipe* OPEN_READ timeout-bin "3"
                                     #$virsh "-c" "qemu:///system"
                                     "--readonly" "domstate" #$domain-name))
                   (output (get-string-all port))
                   (status (close-pipe port)))
              (if (zero? status)
                  (string-trim-both output)
                  "undefined")))

          (define (running-state? state)
            (member state
                    '("running" "blocked" "paused" "in shutdown" "pmsuspended")))

          (when (wait-for-libvirt)
            (let ((state (domstate)))
              (when (running-state? state)
                (invoke timeout-bin "20"
                        #$virsh "-c" "qemu:///system" "shutdown" #$domain-name)
                (let loop ((remaining shutdown-wait-seconds))
                  (let ((current (domstate)))
                    (cond
                     ((not (running-state? current))
                      #t)
                     ((zero? remaining)
                      (invoke timeout-bin "20"
                              #$virsh "-c" "qemu:///system" "destroy"
                              #$domain-name))
                     (else
                      (sleep 1)
                      (loop (- remaining 1)))))))))
          #f))
     (actions (libvirt-vm-custom-actions vm)))))

(define (libvirt-vm-shepherd-services config)
  (let ((vms (libvirt-vm-configuration-vms config)))
    (assert-unique-vm-names vms)
    (map libvirt-vm-shepherd-service vms)))

(define libvirt-vm-service-type
  (service-type
   (name 'libvirt-vm)
   (extensions
    (list (service-extension etc-service-type
                             libvirt-vm-etc-files)
          (service-extension shepherd-root-service-type
                             libvirt-vm-shepherd-services)))
   (compose concatenate)
   (extend (lambda (config additional-vms)
             (libvirt-vm-configuration
              (inherit config)
              (vms (append (libvirt-vm-configuration-vms config)
                           additional-vms)))))
   (default-value (libvirt-vm-configuration))
   (description "Install declarative libvirt domain definitions under
@file{/etc/libvirt/qemu} and register a matching Shepherd service for each
domain.  The Shepherd service owns VM auto-start and shutdown behavior; the
libvirt XML itself remains persistent but is not installed in
@file{/etc/libvirt/qemu/autostart}.  Extend this service with additional
@code{libvirt-vm-domain-configuration} records provided as lists.")))
