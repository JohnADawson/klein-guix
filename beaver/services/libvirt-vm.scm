;;; GNU Guix --- Functional package management for GNU
;;; Copyright © 2026 Edouard Klein <edk@beaver-labs.com>

(define-module (beaver services libvirt-vm)
  #:use-module (gnu services)
  #:use-module (gnu packages virtualization)
  #:use-module (guix gexp)
  #:use-module (guix records)
  #:use-module (ice-9 format)
  #:use-module (ice-9 match)
  #:use-module (ice-9 regex)
  #:use-module (rnrs arithmetic bitwise)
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
            libvirt-vm-domain-configuration-autostart?
            libvirt-vm-domain-configuration-dac-owner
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
  (autostart?   libvirt-vm-domain-configuration-autostart?
                (default #f)))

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

(define (assert-unique-vm-names vms)
  (fold (lambda (vm names)
          (let ((name (libvirt-vm-domain-configuration-name vm)))
            (if (member name names)
                (error "duplicate libvirt VM name" name)
                (cons name names))))
        '()
        vms))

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
         (autostart? (libvirt-vm-domain-configuration-autostart? vm))
         (mac-address (or (libvirt-vm-domain-configuration-mac-address vm)
                          (deterministic-mac-address name))))
    (unless (and (string? name) (not (string-null? name)))
      (error "libvirt VM name must be a non-empty string" name))
    (unless (and (integer? memory) (> memory 0))
      (error "libvirt VM memory must be a positive integer (MiB)" name memory))
    (unless (and (integer? vcpu) (> vcpu 0))
      (error "libvirt VM vcpu must be a positive integer" name vcpu))
    (unless (and (string? image-path)
                 (string-prefix? "/" image-path))
      (error "libvirt VM image-path must be an absolute path" name image-path))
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

(define (libvirt-vm-domain-configuration-dac-owner vm)
  "Return the DAC user/group pair implied by VM's static libvirt seclabel."
  (let ((user (libvirt-vm-domain-configuration-vnc-socket-user vm)))
    `((user . ,user)
      (group . ,user))))

(define (libvirt-vm->xml vm)
  (let* ((name (xml-escape (libvirt-vm-domain-configuration-name vm)))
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
          (xml-escape (libvirt-vm-domain-configuration-disk-format vm))))
    (string-append
     "<domain type='" domain-type "'>\n"
     "  <name>" name "</name>\n"
     "  <memory unit='MiB'>" memory "</memory>\n"
     "  <currentMemory unit='MiB'>" memory "</currentMemory>\n"
     "  <vcpu placement='static'>" vcpu "</vcpu>\n"
     "  <os>\n"
     "    <type arch='x86_64'>hvm</type>\n"
     "    <boot dev='hd'/>\n"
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
     "      <serial>guix-root</serial>\n"
     "      <address type='pci' domain='0x0000' bus='0x00' slot='0x04' function='0x0'/>\n"
     "    </disk>\n"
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
  (define base-etc-files
    `(("libvirt/secrets"
       ,(computed-file
         "libvirt-secrets"
         #~(mkdir #$output)))
      ("libvirt/nwfilter"
       ,(file-append libvirt "/etc/libvirt/nwfilter"))))
  (let ((vms (libvirt-vm-configuration-vms config)))
    (assert-unique-vm-names vms)
    (append base-etc-files
            (append-map
             (lambda (vm)
               (let* ((name (libvirt-vm-domain-configuration-name vm))
                      (xml-file-name (string-append name ".xml"))
                      (xml-source
                       (plain-file xml-file-name
                                   (libvirt-vm->xml vm)))
                      (xml-entry
                       `(,(string-append "libvirt/qemu/" xml-file-name)
                         ,xml-source)))
                 (if (libvirt-vm-domain-configuration-autostart? vm)
                     (cons xml-entry
                           (list
                            `(,(string-append "libvirt/qemu/autostart/" xml-file-name)
                              ,xml-source)))
                     (list xml-entry))))
             vms))))

(define libvirt-vm-service-type
  (service-type
  (name 'libvirt-vm)
   (extensions
    (list (service-extension etc-service-type
                             libvirt-vm-etc-files)))
   (compose concatenate)
   (extend (lambda (config additional-vms)
             (libvirt-vm-configuration
              (inherit config)
              (vms (append (libvirt-vm-configuration-vms config)
                           additional-vms)))))
   (default-value (libvirt-vm-configuration))
   (description "Install declarative libvirt domain definitions in
@file{/etc/libvirt/qemu}.  When @code{autostart?} is true, install the matching
entry in @file{/etc/libvirt/qemu/autostart}.  Extend this service with
additional @code{libvirt-vm-domain-configuration} records provided as
lists.  Also install declarative @file{/etc/libvirt/secrets} and
@file{/etc/libvirt/nwfilter}.")))
