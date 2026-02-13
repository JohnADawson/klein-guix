;;; GNU Guix --- Functional package management for GNU
;;; Copyright © 2026 Edouard Klein <edk@beaver-labs.com>

(define-module (gnu services libvirt-vm)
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
            libvirt-vm-domain-configuration-vnc-socket-directory
            libvirt-vm-domain-configuration-mac-address
            libvirt-vm-domain-configuration-domain-type
            libvirt-vm-domain-configuration-disk-format
            libvirt-vm-domain-configuration-autostart?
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
  (vnc-socket-directory
                libvirt-vm-domain-configuration-vnc-socket-directory
                (default "default"))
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

(define (valid-vnc-socket-directory? value)
  (and (string? value)
       (not (string-null? value))
       (not (string-prefix? "/" value))
       (not (string-contains value ".."))
       (not (string-contains value "\0"))))

(define (libvirt-vm-vnc-socket-path vm)
  (string-append
   "/run/libvirt/vnc/"
   (libvirt-vm-domain-configuration-vnc-socket-directory vm)
   "/"
   (libvirt-vm-domain-configuration-name vm)
   ".sock"))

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
         (vnc-socket-directory
          (libvirt-vm-domain-configuration-vnc-socket-directory vm))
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
    (unless (valid-vnc-socket-directory? vnc-socket-directory)
      (error "libvirt VM vnc-socket-directory must be a relative directory name"
             name
             vnc-socket-directory))
    (unless (boolean? autostart?)
      (error "libvirt VM autostart? must be a boolean" name autostart?))
    (unless (regexp-exec %mac-address-regexp mac-address)
      (error "libvirt VM MAC address must be in aa:bb:cc:dd:ee:ff format"
             name
             mac-address))
    mac-address))

(define (libvirt-vm->xml vm)
  (let* ((name (xml-escape (libvirt-vm-domain-configuration-name vm)))
         (memory (number->string (libvirt-vm-domain-configuration-memory vm)))
         (image-path (xml-escape (libvirt-vm-domain-configuration-image-path vm)))
         (vcpu (number->string (libvirt-vm-domain-configuration-vcpu vm)))
         (bridge (xml-escape (libvirt-vm-domain-configuration-bridge vm)))
         (mac-address (xml-escape (validate-libvirt-vm-domain vm)))
         (vnc-socket-path (xml-escape (libvirt-vm-vnc-socket-path vm)))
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
     "  <on_poweroff>destroy</on_poweroff>\n"
     "  <on_reboot>restart</on_reboot>\n"
     "  <on_crash>destroy</on_crash>\n"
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
     "    <graphics type='vnc' socket='" vnc-socket-path "'>\n"
     "      <listen type='socket' socket='" vnc-socket-path "'/>\n"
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
     vms)))

(define (libvirt-vm-activation _config)
  (let ((vnc-socket-directories
         (delete-duplicates
          (map (lambda (vm)
                 (string-append "/run/libvirt/vnc/"
                                (libvirt-vm-domain-configuration-vnc-socket-directory vm)))
               (libvirt-vm-configuration-vms _config)))))
  #~(begin
      (use-modules (guix build utils)
                   (ice-9 ftw))

      (define (ensure-directory path)
        ;; If a previous generation left PATH as a symlink to the store,
        ;; replace it with a mutable directory.
        (when (false-if-exception (readlink path))
          (delete-file path))
        (mkdir-p path))

      (define nwfilter-directory "/etc/libvirt/nwfilter")
      (define nwfilter-defaults
        (string-append #$libvirt "/etc/libvirt/nwfilter"))

      (mkdir-p "/etc/libvirt")
      (ensure-directory "/etc/libvirt/secrets")
      (ensure-directory nwfilter-directory)
      (mkdir-p "/run/libvirt/vnc")
      (for-each mkdir-p '#$vnc-socket-directories)

      ;; Seed missing default nwfilter definitions from the libvirt package.
      (for-each
       (lambda (file)
         (let ((source (string-append nwfilter-defaults "/" file))
               (target (string-append nwfilter-directory "/" file)))
           (unless (file-exists? target)
             (copy-file source target))))
       (scandir nwfilter-defaults
                (lambda (name)
                  (not (member name '("." "..")))))))))

(define libvirt-vm-service-type
  (service-type
  (name 'libvirt-vm)
   (extensions
    (list (service-extension etc-service-type
                             libvirt-vm-etc-files)
          (service-extension activation-service-type
                             libvirt-vm-activation)))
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
lists.  Ensure mutable @file{/etc/libvirt/secrets} and
@file{/etc/libvirt/nwfilter} exist, and seed missing default nwfilters from
libvirt.")))
