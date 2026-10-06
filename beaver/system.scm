(define-module (beaver system)
  #:use-module (beaver utils)
  #:use-module (beaver channels)
  #:use-module (guix gexp)
  #:use-module (guix modules)
  #:use-module (guix channels)
  #:use-module (guix deprecation)
  #:use-module (guix records)
  #:use-module (guix ci)
  #:use-module (gnu)
  #:use-module (gnu system)
  #:use-module (gnu services)
  #:use-module (gnu services web)
  #:use-module (gnu services base)
  #:use-module (gnu services certbot)
  #:use-module (gnu services shepherd)
  #:use-module (gnu services ssh)
  #:use-module (gnu services networking)
  #:use-module (gnu services virtualization)
  #:use-module (beaver services immutable-vm)
  #:use-module (beaver services libvirt-vm)
  #:use-module (beaver services vm)
  #:use-module (beaver services ndppd)
  #:use-module (gnu services telephony)
  #:use-module (gnu services sysctl)
  #:use-module (gnu bootloader)
  #:use-module (gnu bootloader grub)
  #:use-module (gnu system file-systems)
  #:use-module (gnu system shadow)
  #:use-module (gnu system setuid)
  #:use-module (gnu packages tls)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages package-management)
  #:use-module (gnu packages lsof)
  #:use-module (gnu packages linux)
  #:use-module (gnu packages admin)
  #:use-module (gnu packages version-control)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-9)
  #:use-module (srfi srfi-9 gnu)
  #:use-module (srfi srfi-26)
  #:use-module (srfi srfi-34)
  #:use-module (ice-9 match)
  #:use-module (ice-9 regex)
  #:use-module (gcrypt hash)
  #:use-module (rnrs bytevectors)
  #:use-module (beaver functional-services)
  #:use-module (beaver packages hosting)
  #:use-module (beaver packages plan9)
  #:use-module (beaver packages unix)
  #:use-module ((beaver system zfs) #:prefix zfs-system:)
  #:export (%beaverlabs-channels
            %beaverlabs+nonguix-channels
            set-channels
            add-channels
            set-substitutes
            add-substitutes
            set-authorized-keys
            add-authorized-keys
            beaverlabs-channels
            beaverlabs+nonguix-channels
            add-hpc-channel
            minimal-container
            very-minimal-container
            minimal-ovh
            minimal-ovh-debug
            minimal-guix-hosting-com
            minimal-immutable-vm
            openssh-root-key
            packages
            http-reverse-proxy
            %cert-fullchain
            %cert-privkey
            https-reverse-proxy
            httpx-reverse-proxy
            http-static-content
            https-static-content
            httpx-static-content
            mumble
            users
            groups
            os/mkdir-p
            os/file
            nobody-like-user
            ssh-user
            ssh-gh-user
            os/tenant-vms
            vm-domain-name
            lookup-customer
            ip-suffix->ipv6-hextet
            tenant-vm-image-path
            tenant-vm-disk-format
            tenant-vm-immutable?
            tenant-vm-immutable-vm
            tenant-vm-libvirt-domain
            os/setuid
            os/setcap
            suc-private-channel
            suc-public-channel
            suc-dropbox-channel
            os/git
            os/authenticated-git
            os/hostname
            os/permaudit
            os/9mount
            os/mount.9p
            os/tenant-vbridge
            os/zfs-root
            join-the-tilde-club
            users-in-group
            os/listen
            os/shepherd-service
            listen/echo
            os/profile
            os/9p-serve
            listen/finger
            listen/finger/hello
            listen/finger/inspect
            listen/finger/snail
            listen/finger/user-default
            listen/git-daemon
            ->
            ))

(define-deprecated %beaverlabs-channels
  set-channels
  (list %beaverlabs
        %latest-compatible-guix))

(define-deprecated %beaverlabs+nonguix-channels
  set-channels
  (list %latest-compatible-nonguix
        %beaverlabs
        %latest-compatible-guix))

(define os/zfs-root zfs-system:os/zfs-root)

(define (arguments->list arguments)
  ;; Allows one to pass either a single arg, or a list of args, or multipe
  ;; args to a function.
  (append-map (lambda (argument)
                (if (list? argument)
                    argument
                    (list argument)))
              arguments))

(define (set-channels os . channel-arguments)
  "Replace OS's channels with CHANNEL-ARGUMENTS and return the resulting OS."
  (let ((selected-channels (arguments->list channel-arguments)))
    (modify-service os guix
                    (channels selected-channels)
                    (guix (if (find guix-channel? selected-channels)
                              (guix-for-channels selected-channels)
                              (guix-configuration-guix
                               (service-configuration os guix)))))))

(define (add-channels os . channel-arguments)
  "Add CHANNEL-ARGUMENTS to OS's channels and return the resulting OS."
  (apply set-channels
         os
         (append (arguments->list channel-arguments)
                 (or (guix-configuration-channels
                      (service-configuration os guix))
                     '()))))

(define (set-substitutes os . substitute-arguments)
  "Replace OS's Guix substitute URLs with SUBSTITUTE-ARGUMENTS."
  (modify-service os guix
                  (substitute-urls (arguments->list substitute-arguments))))

(define (add-substitutes os . substitute-arguments)
  "Add SUBSTITUTE-ARGUMENTS to OS's Guix substitute URLs."
  (set-substitutes
   os
   (append (arguments->list substitute-arguments)
           (guix-configuration-substitute-urls
            (service-configuration os guix)))))

(define (set-authorized-keys os . key-arguments)
  "Replace OS's authorized substitute keys with KEY-ARGUMENTS."
  (modify-service os guix
                  (authorized-keys (arguments->list key-arguments))))

(define (add-authorized-keys os . key-arguments)
  "Add KEY-ARGUMENTS to OS's authorized substitute keys."
  (set-authorized-keys
   os
   (append (arguments->list key-arguments)
           (guix-configuration-authorized-keys
            (service-configuration os guix)))))

(define-deprecated (beaverlabs-channels os)
  set-channels
  (set-channels os %beaverlabs %latest-compatible-guix))

(define-deprecated (beaverlabs+nonguix-channels os)
  set-channels
  (set-channels os
                %latest-compatible-nonguix
                %beaverlabs
                %latest-compatible-guix))

(define-deprecated (add-hpc-channel os)
  add-channels
  (add-authorized-keys
   (add-substitutes
    (add-channels os %latest-compatible-hpc)
    %hpc-substitute)
   %hpc-key))

;; This operating system does nothing, but contains
;; all that is needed to run other services on it.
;; It could (FIXME:should!) probably be made leaner
;; by removing unneeded utilities, documentation, the guix daemon, etc.
(define minimal-container
  (operating-system
    (host-name "minimal-container")
    (timezone "UTC")
    (locale "en_US.utf8")
    (bootloader (bootloader-configuration
                 (bootloader grub-bootloader)))
    (file-systems %base-file-systems)
    (users %base-user-accounts)
    (packages %base-packages)
    (services %base-services)))

;; From https://gist.github.com/emanon-was/ed12f6023e2d6328334a
(define-syntax ->
  (syntax-rules (@)
    ((_ x) x)
    ((_ x (form @ more ...)) (apply form x more ...)) ; list to args, @ chosen for similarity with ,@ in quasiquoted exprs
    ((_ x (form more ...)) (form x more ...))
    ((_ x form) (form x))
    ((_ x form more ...) (-> (-> x form) more ...))))

(define very-minimal-container
  (-> minimal-container
      (remove-service guix)
      (remove-service udev)
      (remove-service urandom-seed)))

(define (openssh-root-key os pubkeyfile)
  "Return a copy of OS (an operating-system) modified in such a way that an
openssh server is started, allowing root login with the given public key (in a
file-like object)."
  (add-service os openssh
   (permit-root-login 'prohibit-password)
   (password-authentication? #f)
   (x11-forwarding? #t)
   (authorized-keys
    `(("root" ,pubkeyfile)))))

(define minimal-ovh-debug
  ;; This function of one argument returns an operating system that does
  ;; nothing, but contains all the necessary boilerplate to be run on an OVH
  ;; VPS and have other services added to it.
  ;;
  ;;Its only argument SSH-PUBLIC-KEY can be a string (of the form,
  ;;e.g. ssh-rsa AAAAB3...fPShQ== toto) or a file-like object.
  ;;
  ;; Note that when called with no argument, no ssh server will be started by
  ;; the returned operating-system and you need to add one by chaining the
  ;; call to MINIMAL-OVH with e.g. OPENSSH-ROOT-KEY or SSH-USER, if you want
  ;; to be able to connect to your VPS.
  (match-lambda*
    (((? string? ssh-public-key))
     (->
      (minimal-ovh)  ;; Recursive call with no args
      (openssh-root-key (plain-file "root.pub" ssh-public-key))))
    ((ssh-public-key)  ;; Assume file-like object
     (->
      (minimal-ovh)  ;; Recursive call with no args
      (openssh-root-key ssh-public-key)))
    (() ;; No args, return the base OS with no ssh server
     (->
      (operating-system
        (locale "en_US.utf8")
        (timezone "UTC")
        (keyboard-layout (keyboard-layout "fr"))
        (host-name "minimal-ovh")
        (bootloader
         (bootloader-configuration
          (bootloader grub-bootloader)
          (targets '("/dev/sda"))
          (keyboard-layout keyboard-layout)))
        (initrd-modules
         (append '("virtio_scsi") %base-initrd-modules))
        (file-systems
         (cons (file-system
                 (mount-point "/")
                 (device
                  (if (access? "/dev/sda2" F_OK)
                      ;; As of 2022-08-28 OVH vps don't have a bios boot partition anymore
                      ;; but support is needed for VPSs created before this date
                     "/dev/sda2" "/dev/sda1"))
                 (type "ext4"))
               %base-file-systems)))
      (add-service dhcpcd)))))

(define minimal-ovh
  ;; This function of one argument returns an operating system that does
  ;; nothing, but contains all the necessary boilerplate to be run on an OVH
  ;; VPS and have other services added to it.
  ;;
  ;;Its only argument SSH-PUBLIC-KEY can be a string (of the form,
  ;;e.g. ssh-rsa AAAAB3...fPShQ== toto) or a file-like object.
  ;;
  ;; Note that when called with no argument, no ssh server will be started by
  ;; the returned operating-system and you need to add one by chaining the
  ;; call to MINIMAL-OVH with e.g. OPENSSH-ROOT-KEY or SSH-USER, if you want
  ;; to be able to connect to your VPS.
  (match-lambda*
    (((? string? ssh-public-key))
     (->
      (minimal-ovh)  ;; Recursive call with no args
      (openssh-root-key (plain-file "root.pub" ssh-public-key))))
    ((ssh-public-key)  ;; Assume file-like object
     (->
      (minimal-ovh)  ;; Recursive call with no args
      (openssh-root-key ssh-public-key)))
    (() ;; No args, return the base OS with no ssh server
     (->
      (operating-system
        (locale "en_US.utf8")
        (timezone "UTC")
        (keyboard-layout (keyboard-layout "fr"))
        (host-name "minimal-ovh")
        (bootloader
         (bootloader-configuration
          (bootloader grub-bootloader)
          (targets '("/dev/sda"))
          (keyboard-layout keyboard-layout)))
        (initrd-modules
         (append '("virtio_scsi") %base-initrd-modules))
        (file-systems
         (cons (file-system
                 (mount-point "/")
                 (device
                  (if (access? "/dev/sda2" F_OK)
                      ;; As of 2022-08-28 OVH vps don't have a bios boot partition anymore
                      ;; but support is needed for VPSs created before this date
                     "/dev/sda2" "/dev/sda1"))
                 (type "ext4"))
               %base-file-systems)))
      (add-service dhcpcd)))))

(define minimal-guix-hosting-com
  ;; Minimal VM-friendly base for mbr-qcow2-btrfs images.
  ;; No SSH service and no tenant-specific networking configuration.
  (operating-system
    (locale "en_US.utf8")
    (timezone "UTC")
    (keyboard-layout (keyboard-layout "us"))
    (host-name "minimal-guix-hosting-com")
    (bootloader
     (bootloader-configuration
      (bootloader grub-bootloader)
      ;; Expected VM disk wiring:
      ;;   -drive if=none,id=guix-root-disk,file=IMAGE.qcow2,format=qcow2
      ;;   -device virtio-blk-pci,drive=guix-root-disk,serial=guix-root
      ;; This makes the whole-disk node stable at:
      ;;   /dev/disk/by-id/virtio-guix-root
      (targets '("/dev/disk/by-id/virtio-guix-root"))
      (keyboard-layout keyboard-layout)))
    (initrd-modules
     (append '("virtio_blk" "btrfs")
             %base-initrd-modules))
    (kernel-arguments '("console=tty0" "console=ttyS0,115200n8"))
    (file-systems
     (cons (file-system
             (mount-point "/")
             ;; Keep the root file-system label aligned with the disk serial.
             (device (file-system-label "guix-root"))
             (type "btrfs"))
           %base-file-systems))
    (users %base-user-accounts)
    (packages %base-packages)
    (services %base-services)))

(define minimal-immutable-vm
  ;; The immutable-vm service adds persistence and Guix supplies the shared
  ;; store and volatile root.  Networking and desktop services belong to the
  ;; derived guest OS, not this base.
  (operating-system
    (locale "en_US.utf8")
    (timezone "GMT")
    (keyboard-layout (keyboard-layout "fr"))
    (host-name "minimal-immutable-vm")
    ;; 9p-backed SQLite WAL failed with 7.1; 6.18 plus the persistence
    ;; service's exclusive cache mode passes the desktop storage probes.
    (kernel linux-libre-6.18)
    (bootloader
     (bootloader-configuration
       (bootloader grub-bootloader)
       ;; Required by the OS record; the default launcher boots directly.
       (targets '("/dev/vda"))
       (keyboard-layout keyboard-layout)))
    ;; Unlike the libvirt template, this launcher has no serial console.
    (kernel-arguments '("console=tty0" "ipv6.disable=1"))
    (file-systems
     (cons (file-system
             (mount-point "/")
             (device "/dev/vda1")
             (type "ext4"))
           %base-file-systems))
    (users (cons (user-account (inherit %root-account) (password "*"))
                 %base-user-accounts))
    (skeletons
     (cons
      `(".bash_profile"
         ,(plain-file "immutable-bash-profile"
            "# /etc/profile supplies the immutable system's search paths.\nif [ -f ~/.profile ]; then . ~/.profile; fi\nif [ -f ~/.bashrc ]; then . ~/.bashrc; fi\n"))
      ;; The stock Bash skeleton invokes the absent Guix client at login.
      (alist-delete ".bash_profile" (default-skeletons))))
    (services (modify-services %base-services (delete guix-service-type)))))

(define (packages os . packages)
  "Return a copy of OS (an operating-system) edited in such a way that the given
packages are globally available

FIXME: Use a profile-service-type, e.g. add
 (service-extension profile-service-type
                                          (const (list package1 etc.)))
to the os' services.
"
  (operating-system
    (inherit os)
    (packages
     (append packages (operating-system-packages os)))))

(define* (users os #:rest users)
  "Return a copy of OS (an operating-system) edited in such a way that the given
users exist on the system.

Users can be given as usernames (strings), or user-accounts records.

If a user with the same name as provided already exist, no modification is made
to the system, even if the other fields of the user-account record differ."
  (operating-system
    (inherit os)
    (users
     (append
      (filter (lambda (x) x)  ; Remove #f entries
              (map (match-lambda
                     ((? string? username)
                      (if (member username
                                  (map user-account-name (operating-system-users os)))
                          #f
                          (user-account
                           (name username)
                           (group "users")
                           (home-directory (string-append "/home/" username)))))
                     ((? user-account? account)
                      (if (member (user-account-name account)
                                  (map user-account-name (operating-system-users os)))
                          #f
                          account)))
                   users))
      (operating-system-users os)))))

(define* (nobody-like-user os username #:key (home "/var/empty"))
  "Return a copy of OS (an operating-system) edited in such a way that a user
named username exists on the system.

This user owns very little on the system, and as such is suitable for owning processes
which shall not be able to impact the system.

If a user of same name already exist on the system, nothing is done."
  (if (member username
              (map user-account-name (operating-system-users os)))
      os
      (users os (user-account
                 (name username)
                 (group username)
                 (home-directory home)
                 (shell (file-append shadow "/sbin/nologin"))))))

(define* (groups os #:rest groups)
   "Return a copy of OS (an operating-system) edited in such a way that the given
groups exist on the system.

Groups can be given as groupnames (strings), or user-group records.

If a group with the same name as provided already exist, no modification is made
to the system, even if the other fields of the user-group record differ."
  (operating-system
    (inherit os)
    (groups
     (append
      (filter (lambda (x) x)  ; Remove #f entries
              (map (match-lambda
                     ((? string? groupname)
                      (if (member groupname
                                  (map user-group-name (operating-system-groups os)))
                          #f
                          (user-group (name groupname))))
                     ((? user-group? group)
                      (if (member (user-group-name group)
                                  (map user-group-name (operating-system-groups os)))
                          #f
                          group)))
                   groups))
      (operating-system-groups os)))))

(define* (os/mkdir-p os path #:key mode (owner -1) (group -1))
  "Return a copy of OS (an operating system) in which there is a directory at
PATH, optionally chmoded to MODE and/or chowned to OWNER."
  (extend-service
   os
   activation
   (with-imported-modules '((guix build utils))
     #~(begin
         (use-modules (guix build utils))
         (mkdir-p #$path)
         (when #$mode
           (chmod #$path #$mode))
         (chown #$path
                (if (string? #$owner)
                    (vector-ref (getpw #$owner) 2)
                    #$owner)  ;; Assume numeric uid
                (if (string? #$group)
                    (vector-ref (getgr #$group) 2)
                    #$group))))))  ;; Assume numeric gid

(define* (os/file os path #:key mode (owner -1) (group -1))
  "Return a copy os OS (an operating system) in which there is a file at PATH,
optionally chmoded to MODE and/or chowned to OWNER.

If the file already exists, its contents are left untouched, but it is chowned
and chmoded."
  (extend-service
   os
   activation
   (with-imported-modules '((guix build utils))
     #~(begin
         (use-modules (guix build utils))
         (unless (stat #$path #f)
           (mkdir-p (dirname #$path))
           (mknod #$path 'regular (if #$mode #$mode #o640) 0))
         (when #$mode
           (chmod #$path #$mode))
         (chown #$path
                (if (string? #$owner)
                    (vector-ref (getpw #$owner) 2)
                    #$owner)  ;; Assume numeric uid
                (if (string? #$group)
                    (vector-ref (getgr #$group) 2)
                    #$group)))))) ;; Assume numeric gid

(define os/groups groups)
;; Needed below because the keyword argument to ssh-user shadows the function
(define* (ssh-user os user #:key (groups '()) keys)
  "Return a copy of OS (an operating-system) edited in such a way that the given
user exists on the system, with the optionally given supplementary groups, and
with the given key file names or file-like objects as SSH public keys."
  (-> os
      (users
       (user-account
        (name user)
        (group "users")
        (supplementary-groups (map (match-lambda
                                     ((? string? groupname) groupname)
                                     ((? user-group? group) (user-group-name group)))
                                   groups))
        (home-directory (string-append "/home/" user))))
      (os/groups @ groups)
      (extend-service
       openssh
       (map (lambda (keyfile)
              `(,user ,(if (string? keyfile)
                           (local-file keyfile)
                           keyfile)))
            keys))))

(define* (ssh-gh-user os user #:key keys
                      (guix-hosting-tui-package guix-hosting-tui))
  "Return a copy of OS edited so USER can authenticate with SSH public keys and
only establish local tunnels to remote Unix sockets.  The account's login
shell is guix-hosting-tui, with no SFTP, no agent forwarding, and no X11."
  (-> os
      (groups user)
      (users
       (user-account
        (name user)
        (group user)
        ;; Tenant-owned QEMU processes run under this DAC identity, so they
        ;; need access to /dev/kvm when the generated domain type is 'kvm'.
        (supplementary-groups '("kvm"))
        (home-directory "/var/empty")
        (shell (file-append guix-hosting-tui-package
                            "/bin/guix-hosting-tui"))))
      (extend-service
       openssh
       (map (lambda (keyfile)
              `(,user ,(if (string? keyfile)
                           (local-file keyfile)
                           keyfile)))
            keys))
      (modify-service
       openssh
       config =>
       (extra-content
        (string-append
         (openssh-configuration-extra-content config)
         "
Match User " user "
    PasswordAuthentication no
    AllowAgentForwarding no
    AllowTcpForwarding local
    AllowStreamLocalForwarding local
    GatewayPorts no
    PermitListen none
    PermitTunnel no
    PermitUserRC no
    PermitTTY yes
    X11Forwarding no
    Subsystem sftp /dev/null
")))))

(define %tenant-vm-common-keys
  (list #:username #:id #:ip-suffix #:memory #:vcpu #:autostart?
        #:mac-address #:disks #:virtio9p))

(define %tenant-vm-mutable-keys
  (list #:image-path #:disk-format #:domain-type))

(define %tenant-vm-immutable-keys
  (list #:os #:qemu-options))

(define (validate-tenant-vm-plist vm)
  (let ((immutable? (plist-has-key? vm #:os)))
    (let loop ((rest vm) (seen '()))
      (match rest
        (() #t)
        (((? keyword? key) value tail ...)
         (when (member key seen)
           (error "duplicate VM property" key vm))
         (unless (member key (append %tenant-vm-common-keys
                                     (if immutable?
                                         %tenant-vm-immutable-keys
                                         %tenant-vm-mutable-keys)))
           (error (if immutable?
                      "unsupported immutable VM property"
                      "unsupported mutable VM property")
                  key vm))
         (loop tail (cons key seen)))
        (_ (error "invalid VM property list" vm))))
    (for-each (lambda (key)
                (unless (plist-has-key? vm key)
                  (error "missing mandatory VM property" key vm)))
              (list #:username #:id #:ip-suffix))
    immutable?))

(define (tenant-vm-immutable? vm)
  "Return true when VM is an immutable tenant VM, as selected by #:os."
  (validate-tenant-vm-plist vm))

(define (vm-domain-name vm)
  (let ((username (plist-ref vm #:username))
        (id (plist-ref vm #:id)))
    (unless (string? username)
      (error "VM #:username must be a string" vm))
    (unless (integer? id)
      (error "VM #:id must be an integer domain suffix" vm))
    (string-append username (number->string id))))

(define (lookup-customer customers username)
  (or (find (lambda (customer)
              (equal? (plist-ref customer #:username) username))
            customers)
      (error "no customer found for VM username" username)))

(define (ip-suffix->ipv6-hextet ip-suffix)
  (unless (integer? ip-suffix)
    (error "VM #:ip-suffix must be an integer" ip-suffix))
  (format #f "~x" ip-suffix))

(define* (tenant-vm-image-path vm
                               #:key
                               (image-directory "/var/lib/libvirt/images"))
  (plist-ref vm
             #:image-path
             (string-append image-directory "/"
                            (vm-domain-name vm)
                            ".raw")))

(define* (tenant-vm-disk-format vm
                                #:key
                                (default-disk-format "raw"))
  (plist-ref vm #:disk-format default-disk-format))

(define* (tenant-vm-libvirt-domain vm
                                   #:key
                                   (default-memory 16384)
                                   (default-vcpu 8)
                                   (default-disk-format "raw")
                                   (default-domain-type 'kvm)
                                   (default-autostart? #t)
                                   (image-directory "/var/lib/libvirt/images"))
  (when (validate-tenant-vm-plist vm)
    (error "cannot construct a libvirt domain from an immutable VM" vm))
  (let* ((tenant (plist-ref vm #:username))
         (domain-id (vm-domain-name vm))
         (ip-suffix (plist-ref vm #:ip-suffix))
         (memory (plist-ref vm #:memory default-memory))
         (vcpu (plist-ref vm #:vcpu default-vcpu))
         (disk-format (tenant-vm-disk-format vm
                                             #:default-disk-format
                                             default-disk-format))
         (domain-type (plist-ref vm #:domain-type default-domain-type))
         (autostart? (plist-ref vm #:autostart? default-autostart?))
         (image-path (tenant-vm-image-path vm
                                           #:image-directory image-directory))
         (additional-disks (plist-ref vm #:disks '()))
         (virtio9p (plist-ref vm #:virtio9p #f))
         (mac-address (plist-ref vm #:mac-address #f)))
    (unless (string? tenant)
      (error "VM #:username must be a string" vm))
    (libvirt-vm-domain-configuration
     (name domain-id)
     (memory memory)
     (image-path image-path)
     (disk-format disk-format)
     (additional-disks additional-disks)
     (virtio9p virtio9p)
     (mac-address mac-address)
     (user tenant)
     (domain-type domain-type)
     (vcpu vcpu)
     (bridge (format #f "vbr-~a" ip-suffix))
     (autostart? autostart?))))

(define* (tenant-vm-immutable-vm vm
                                 #:key
                                 (default-memory 16384)
                                 (default-vcpu 8)
                                 (default-autostart? #t))
  "Lower an immutable tenant VM plist to an immutable-vm record."
  (unless (validate-tenant-vm-plist vm)
    (error "cannot construct an immutable VM without #:os" vm))
  (let ((tenant (plist-ref vm #:username))
        (ip-suffix (plist-ref vm #:ip-suffix)))
    (unless (string? tenant)
      (error "VM #:username must be a string" vm))
    (unless (integer? ip-suffix)
      (error "VM #:ip-suffix must be an integer" vm))
    (immutable-vm
     (name (vm-domain-name vm))
     (operating-system (plist-ref vm #:os))
     (memory (plist-ref vm #:memory default-memory))
     (vcpu (plist-ref vm #:vcpu default-vcpu))
     (bridge (format #f "vbr-~a" ip-suffix))
     (user tenant)
     (mac-address (plist-ref vm #:mac-address #f))
     (additional-disks (plist-ref vm #:disks '()))
     (virtio9p (plist-ref vm #:virtio9p #f))
     (autostart? (plist-ref vm #:autostart? default-autostart?))
     (qemu-options (plist-ref vm #:qemu-options '())))))

(define (tenant-names customers vms)
  "Return the distinct tenant name strings referenced by VMS.

CUSTOMERS is the authoritative customer plist list.  VMS is the VM plist list.
Each VM contributes its tenant name directly via #:username.

The returned value has the shape:

  (\"tenant1\" \"tenant2\" ...)

Each tenant appears at most once.  An error is raised if a VM references an
unknown customer."
  (fold-right
   (lambda (vm result)
     (let ((tenant (plist-ref vm #:username)))
       (unless (string? tenant)
         (error "VM #:username must be a string" vm))
       (lookup-customer customers tenant)
       (if (member tenant result)
           result
           (cons tenant result))))
   '()
   vms))

(define (network-suffixes vms)
  "Return the distinct integer IP suffixes referenced by VMS.

VMS is the VM plist list.  The returned value has the shape:

  (1 7 42 ...)

Each suffix appears at most once.  VMs sharing a suffix are expected to share
the corresponding network bridge.  An error is raised if a VM carries a
non-integer #:ip-suffix."
  (fold-right
   (lambda (vm result)
     (let ((ip-suffix (plist-ref vm #:ip-suffix)))
       (unless (integer? ip-suffix)
         (error "VM #:ip-suffix must be an integer" vm))
       (if (member ip-suffix result)
           result
           (cons ip-suffix result))))
   '()
   vms))

(define (libvirt-dynamic-ownership os)
  "Return a copy of OS with libvirt's QEMU driver configured to honor
per-domain Discretionary Access Control (DAC) ownership.

Tenant VM definitions install a static DAC seclabel in their libvirt XML.
With `dynamic_ownership = 1', libvirt/QEMU changes onwnership of the VM
resources it creates, including the auto-generated VNC Unix socket, to the
tenant user and group named in that seclabel.  That lets each tenant access
their own VNC socket without any activation-time chmod/chown fixups, while
keeping other tenants out."
  (extend-service
   os
   etc
   `(("libvirt/qemu.conf"
      ,(plain-file
        "qemu.conf"
        "dynamic_ownership = 1\nvnc_auto_unix_socket = 1\n")))))

(define (libvirt-tenant-services os)
  "Return a copy of OS with libvirt and virtlog added for the tenant wrapper
model.

The setgid wrapper enforces per-user domain ownership based on the real UID of
the caller, so libvirt's UNIX socket authorization is intentionally kept at
plain UNIX permissions without polkit in the middle.  The R/W socket remains
group-writable only to the `libvirt' group, which the setgid wrapper adopts
immediately before invoking virsh."
  (assert-missing-service os libvirt)
  (assert-missing-service os virtlog)
  (-> os
      (add-service libvirt
                   (requirement '(dbus-system))  ;; FIXME.1 Isn't this the default ? Is it necessary to specify it here ?
                   (auth-unix-ro "none")
                   (auth-unix-rw "none")
                   (unix-sock-group "libvirt")
                   (unix-sock-ro-perms "0777")
                   (unix-sock-rw-perms "0770")
                   (access-drivers '()))
      (add-service virtlog)))

(define* (os/tenant-vms os customers vms
                        #:key
                        (upstream-interface "eno1")
                        (ipv6-prefix "2a13:9500:15d")
                        (ipv4-prefix "150.241.142")
                        (ipv4-host-address "150.241.142.51")
                        (image-directory "/var/lib/libvirt/images")
                        (default-memory 16384)
                        (default-vcpu 8)
                        (default-disk-format "raw")
                        (default-domain-type 'kvm)
                        (default-autostart? #t)
                        (guix-hosting-tui-package guix-hosting-tui))
  "Attach mutable and immutable tenant VMs to OS from one VM inventory.

CUSTOMERS are keyed by #:username and include at least #:ssh-key.  VMS include
at least #:username, #:ip-suffix and numeric #:id.  The tenant SSH user / group
namespace comes directly from VM #:username.  The libvirt domain name is
USERNAME concatenated with the numeric ID suffix.  Network bridges are keyed by
VM #:ip-suffix, so VMs sharing a suffix share the same bridge even if they
belong to different tenants.  Each suffix bridge gets an IPv6 /64 under
IPV6-PREFIX and, when IPV4-PREFIX is a string, one public IPv4 /32 under that
prefix.  Multiple VMs sharing a suffix may all use IPv6 because their domain id
selects the host part; only one of them may configure the suffix IPv4 address.
An entry carrying #:os is an immutable shared-store QEMU VM; an entry without
#:os is a mutable libvirt VM.  Common optional fields are #:memory, #:vcpu,
#:autostart?, #:mac-address, #:disks, and #:virtio9p.  Mutable-only fields are
#:image-path, #:disk-format, and #:domain-type.  Immutable-only #:qemu-options
is an operator-owned escape hatch appended after managed QEMU arguments.

This function remains the sole owner of tenant users and bridges.  It installs
libvirt infrastructure only when at least one mutable VM is present."
  (for-each validate-tenant-vm-plist vms)
  (let ((names (map vm-domain-name vms)))
    (unless (= (length names) (length (delete-duplicates names)))
      (error "duplicate tenant VM domain name" names)))
  (let* ((mutable-vms (remove tenant-vm-immutable? vms))
         (immutable-vms (filter tenant-vm-immutable? vms))
         (os-with-libvirt
          (if (null? mutable-vms)
              os
              (-> os
                  (libvirt-tenant-services)
                  (libvirt-dynamic-ownership)
                  (os/setuid (file-append guix-hosting-tui-package
                                          "/bin/guix-hosting-action")
                             #:setuid? #f
                             #:setgid? #t
                             #:group "libvirt"
                             #:target "guix-hosting-action")
                  (add-service libvirt-vm))))
         (os* (if (null? immutable-vms)
                  os-with-libvirt
                  (add-service os-with-libvirt immutable-vm)))
         (tenants (tenant-names customers vms))
         (suffixes (network-suffixes vms))
         (os-with-tenants
          (fold-right
           (lambda (name result)
             (let* ((customer (lookup-customer customers name))
                    (ssh-key (plist-ref customer #:ssh-key)))
               (unless (string? ssh-key)
                 (error "customer #:ssh-key must be a string" customer))
               (ssh-gh-user
                result
                name
                #:guix-hosting-tui-package guix-hosting-tui-package
                #:keys (list
                        (plain-file (string-append name ".pub")
                                    ssh-key)))))
           os*
           tenants))
         (os-with-networks
          (fold-right
           (lambda (ip-suffix result)
             (os/tenant-vbridge
              result
              upstream-interface
              (format #f "~a:~a::/64"
                      ipv6-prefix
                      (ip-suffix->ipv6-hextet ip-suffix))
              ip-suffix
              #:ipv4-address
              (and ipv4-prefix
                   (format #f "~a.~a/32" ipv4-prefix ip-suffix))
              #:ipv4-host-address
              (and ipv4-prefix ipv4-host-address)))
           os-with-tenants
           suffixes)))
    (let ((with-mutable-vms
           (fold-right
            (lambda (vm result)
              (extend-service
               result libvirt-vm
               (list
                (tenant-vm-libvirt-domain
                 vm
                 #:default-memory default-memory
                 #:default-vcpu default-vcpu
                 #:default-disk-format default-disk-format
                 #:default-domain-type default-domain-type
                 #:default-autostart? default-autostart?
                 #:image-directory image-directory))))
            os-with-networks
            mutable-vms)))
      (fold-right
       (lambda (vm result)
         (extend-service
          result immutable-vm
          (list
           (tenant-vm-immutable-vm
            vm
            #:default-memory default-memory
            #:default-vcpu default-vcpu
            #:default-autostart? default-autostart?))))
       with-mutable-vms
       immutable-vms))))

(define* (http-reverse-proxy os #:key 
                             (from-host "127.0.0.1")
                             (from-port 80)
                             (to-host "127.0.0.1")
                             (to-port 8000)
                             (raw-content '())
                             (loc-conf-strings '()))
  "Return a copy of OS (an operating-system) edited in such a way that nginx is
reverse-proxying the connections it receives at FROM-HOST:FROM-PORT to
TO-HOST:TO-PORT."
  (extend-service
   os
   nginx
   (list
    (nginx-server-configuration
     (listen `(,(format #f "~a" from-port)))
     (server-name `(,from-host))
     (locations
      (list
       (nginx-location-configuration
        (uri "/")
        (body `(,(format #f "proxy_pass http://~a:~a;"
                         to-host to-port)
                ,(format #f "error_log /var/log/nginx/~a.error.log error;" from-host)
                ,(format #f "access_log /var/log/nginx/~a.access.log;" from-host)
                ,@loc-conf-strings)))))
     (raw-content raw-content)))))

;; %cert-* functions allow for the users to parametrize the places
;; where the ssl files are, without having to pass them as arguments everywhere
(define %cert-fullchain (make-parameter #f))
(define %cert-privkey (make-parameter #f))

(define* (https-reverse-proxy os #:key
                              from-host
                              (fullchain-path #f)
                              (privkey-path #f)
                              (from-port 443)
                              (to-host "127.0.0.1")
                              (to-port 8000)
                              (raw-content '())
                              (loc-conf-strings '()))
  "Return a copy of OS (an operating-system) edited in such a way that nginx is
reverse-proxying the https connections it receives at FROM-HOST:FROM-PORT to
TO-HOST:TO-PORT.

Unless specified otherwise, ssl certs and key files are looked for in
/etc/ssl/certs/FROM-HOST/fullchain.cer and
/etc/ssl/private/FROM-HOST/privkey.pem, respectively.

The path can be passed as strings, or as functions of the domain name that
should return a string, or via the %cert-fullchain or %cert-privkey
functions."
  (let ([fullchain-path
         (cond
          [(string? fullchain-path) fullchain-path]
          [(procedure? fullchain-path) (fullchain-path from-host)]
          [(%cert-fullchain) ((%cert-fullchain) from-host)]
          [else (string-append "/etc/ssl/certs/" from-host "/fullchain.cer")])]
        [privkey-path
         (cond
          [(string? privkey-path) privkey-path]
          [(procedure? privkey-path) (privkey-path from-host)]
          [(%cert-privkey) ((%cert-privkey) from-host)]
          [else (string-append "/etc/ssl/certs/" from-host "/privkey.pem")])])
    (extend-service
     os
     nginx
     (list (nginx-server-configuration
            (listen `(,(format #f "~a ssl" from-port)))
            (server-name `(,from-host))
            (locations
             (list
              (nginx-location-configuration
               (uri "/")
               (body `(,(format #f "proxy_pass http://~a:~a;"
                                to-host to-port)
                       ,(format #f "error_log /var/log/nginx/~a.error.log error;" from-host)
                       ,(format #f "access_log /var/log/nginx/~a.access.log;" from-host)
                       ,@loc-conf-strings)))))
            (raw-content raw-content)
            (ssl-certificate fullchain-path)
            (ssl-certificate-key privkey-path))))))


(define* (httpx-reverse-proxy os #:key
                              from-host
                              (fullchain-path #f)
                              (privkey-path #f)
                              (to-host "127.0.0.1")
                              (to-port 8000)
                              (raw-content '())
                              (loc-conf-strings '()))
  "Return a copy of OS (an operating-system) edited in such a way that nginx is
reverse-proxying the https and http connections it receives at
FROM-HOST:80 (http) and FROM-HOST:443 (https) to TO-HOST:TO-PORT.

Unless specified otherwise, ssl certs and key files are looked for in
/etc/ssl/certs/FROM-HOST/fullchain.cer and
/etc/ssl/private/FROM-HOST/privkey.pem, respectively.

The path can be passed as strings, or as functions of the domain name that
should return a string, or via the %cert-fullchain or %cert-privkey
functions."
    (-> os
        (https-reverse-proxy #:from-host from-host
                             #:fullchain-path fullchain-path
                             #:privkey-path privkey-path
                             #:to-host to-host
                             #:to-port to-port
                             #:raw-content raw-content
                             #:loc-conf-strings loc-conf-strings)
        (http-reverse-proxy #:from-host from-host
                            #:to-host to-host
                            #:to-port to-port
                            #:raw-content raw-content
                            #:loc-conf-strings loc-conf-strings)))

(define* (http-static-content os #:key
                              from-host
                              (from-port 80)
                              (to-dir "/var/www")
                              (allow-dir-listing #f)
                              (raw-content '())
                              (loc-conf-strings '())
                              (nomkdir #f))
  "Return a copy of OS (an operating-system) edited in such a way that nginx is serving static content from TO-DIR on FROM-HOST:FROM-PORT."
  (->
   os
   (extend-service
    nginx
    (list (nginx-server-configuration
           (listen `(,(format #f "~a" from-port)))
           (server-name `(,from-host))
           (locations
            (list
             (nginx-location-configuration
              (uri "/")
              (body `(,(format #f "root ~a;" to-dir)
                      "index index.html;"
                      ,(format #f "error_log /var/log/nginx/~a.error.log error;" from-host)
                      ,(format #f "access_log /var/log/nginx/~a.access.log;" from-host)
                      ,(string-append "autoindex " (if allow-dir-listing "on" "off") ";")
                      ,@loc-conf-strings)))))
           (raw-content raw-content))))
   ((lambda (os)
      (if nomkdir
          os
          (os/mkdir-p os to-dir #:mode #o551 #:owner "nginx" #:group "nginx"))))))

(define* (https-static-content os #:key
                              from-host
                              (fullchain-path #f)
                              (privkey-path #f)
                              (from-port 443)
                              (to-dir "/var/www")
                              (allow-dir-listing #f)
                              (raw-content '())
                              (loc-conf-strings '())
                              (nomkdir #f))
  "Return a copy of OS (an operating-system) edited in such a way that nginx is
serving static content from TO-DIR on FROM-HOST:FROM-PORT.

Unless specified otherwise, ssl certs and key files are looked for in
/etc/ssl/certs/FROM-HOST/fullchain.cer and
/etc/ssl/private/FROM-HOST/privkey.pem, respectively.

The path can be passed as strings, or as functions of the domain name that
should return a string, or via the %cert-fullchain or %cert-privkey
functions."
  (let ([fullchain-path
         (cond
          [(string? fullchain-path) fullchain-path]
          [(procedure? fullchain-path) (fullchain-path from-host)]
          [(%cert-fullchain) ((%cert-fullchain) from-host)]
          [else (string-append "/etc/ssl/certs/" from-host "/fullchain.cer")])]
        [privkey-path
         (cond
          [(string? privkey-path) privkey-path]
          [(procedure? privkey-path) (privkey-path from-host)]
          [(%cert-privkey) ((%cert-privkey) from-host)]
          [else (string-append "/etc/ssl/certs/" from-host "/privkey.pem")])])
    (->
     os
     (extend-service
      nginx
      (list (nginx-server-configuration
             (listen `(,(format #f "~a ssl" from-port)))
             (server-name `(,from-host))
             (locations
              (list
               (nginx-location-configuration
                (uri "/")
                (body `(,(format #f "root ~a;" to-dir)
                        "index index.html;"
                        ,(format #f "error_log /var/log/nginx/~a.error.log error;" from-host)
                        ,(format #f "access_log /var/log/nginx/~a.access.log;" from-host)
                        ,(string-append "autoindex " (if allow-dir-listing "on" "off") ";")
                        ,@loc-conf-strings)))))
             (raw-content raw-content)
             (ssl-certificate fullchain-path)
             (ssl-certificate-key privkey-path))))
     ((lambda (os)
        (if nomkdir
            os
            (os/mkdir-p os to-dir #:mode #o551 #:owner "nginx" #:group "nginx")))))))

(define* (httpx-static-content os #:key
                               from-host
                               (fullchain-path #f)
                               (privkey-path #f)
                               (to-dir "/var/www")
                               (allow-dir-listing #f)
                               (raw-content '())
                               (loc-conf-strings '())
                               (nomkdir #f))
  "Return a copy of OS (an operating-system) edited in such a way that nginx is
serving static content from TO-DIR on FROM-HOST:80 (http) and FROM-HOST:443 (https).

Unless specified otherwise, ssl certs and key files are looked for in
/etc/ssl/certs/FROM-HOST/fullchain.cer and
/etc/ssl/private/FROM-HOST/privkey.pem, respectively.

The path can be passed as strings, or as functions of the domain name that
should return a string, or via the %cert-fullchain or %cert-privkey
functions."
  (-> os
      (https-static-content #:from-host from-host
                            #:fullchain-path fullchain-path
                            #:privkey-path privkey-path
                            #:to-dir to-dir
                            #:allow-dir-listing allow-dir-listing
                            #:raw-content raw-content
                            #:loc-conf-strings loc-conf-strings
                            #:nomkdir nomkdir)
      (http-static-content #:from-host from-host
                           #:to-dir to-dir
                           #:raw-content raw-content
                           #:allow-dir-listing allow-dir-listing
                           #:loc-conf-strings loc-conf-strings
                           #:nomkdir nomkdir)))
(define* (mumble os #:key
                 (welcome "Mumble Mumble")
                 (password "hunter2")
                 (domain #f)
                 (fullchain-path #f)
                 (privkey-path #f)
                 (port 64738))
  " Return a copy of OS (an operating-system) edited in such a way that a mumble
server is running.

Unless specified otherwise, ssl certs and key files are looked for in
/etc/ssl/certs/FROM-HOST/fullchain.cer and
/etc/ssl/private/FROM-HOST/privkey.pem, respectively.

The path can be passed as strings, or as functions of the domain name that
should return a string, or via the %cert-fullchain or %cert-privkey
functions."
  (let ([fullchain-path
         (cond
          [(string? fullchain-path) fullchain-path]
          [(procedure? fullchain-path) (fullchain-path domain)]
          [(%cert-fullchain) ((%cert-fullchain) domain)]
          [else (string-append "/etc/ssl/certs/" domain "/fullchain.cer")])]
        [privkey-path
         (cond
          [(string? privkey-path) privkey-path]
          [(procedure? privkey-path) (privkey-path domain)]
          [(%cert-privkey) ((%cert-privkey) domain)]
          [else (string-append "/etc/ssl/certs/" domain "/privkey.pem")])])
    (add-service
     os
     mumble-server
     (welcome-text welcome)
     (port port)
     (server-password password)
     (ssl-cert fullchain-path)
     (ssl-key privkey-path))))

(define %setuid-nb 0)
;; Dirty hack to have os/setuid register a different symbol for each setuid service it adds

(define* (os/setuid os program #:key (mode #o555) (owner 0) (group 0)
                    (setuid? #t) (setgid? #f) (target #f))
  "Return a copy os OS (an operating system) in which the given PROGRAM is
copied to /run/privileged/bin owned by OWNER:GROUP, with base mode MODE and has
its setuid (and optionally its setgid) bit set."
  ;; FIXME The whole setuid machinery is duplicated here, because of this bug
  ;; https://issues.guix.gnu.org/63904
  ;; which should be solved once this
  ;; https://issues.guix.gnu.org/62726
  ;; is merged, at which point we may fall back to extend-service setuid-program
  ;; with the caveat that the target keyword argument of this function
  ;; is not available in upstream's setuid machinery yet.
  (let ([provides (string->symbol (string-append "setuid-program-" (format #f "~a" %setuid-nb)))])
    (set! %setuid-nb (+ 1 %setuid-nb))
    ;(format #t "program is ~a, target is ~a, setuid nb is now ~a, provides is ~a~%" program target %setuid-nb provides)
    (extend-service
     os
     shepherd-root
     (with-imported-modules (source-module-closure
                             '((guix build utils)))
       (list (shepherd-service
              (documentation (format #f "setuid ~a" %setuid-nb))
              (provision `(,provides))
              (requirement '(file-systems))
              (one-shot? #t)
              (modules '((guix build utils)))
              (start #~(lambda ()
                         (let ([target (string-append "/run/privileged/bin"
                                                      "/" (if #$target #$target (basename #$program)))]
                               [mode (+ #$mode
                                         (if #$setuid? #o4000 0)
                                       (if #$setgid? #o2000 0))]
                               [owner (if (string? #$owner)
                                          (vector-ref (getpw #$owner) 2)
                                          #$owner)] ;; Assume numeric uid
                               [group (if (string? #$group)
                                          (vector-ref (getgr #$group) 2)
                                          #$group)]) ;; Assume numeric gid
                           (copy-file #$program target)
                           (chown target owner group)
                           (chmod target mode))))))))))

(define* (os/setcap os program capstring #:key (mode #o555) (owner 0) (group 0)
                    (target #f))
  "Return a copy os OS (an operating system) in which the given PROGRAM is
copied to /run/privileged/bin owned by OWNER:GROUP, with mode MODE and has
setcap CAPSTRING run on it.
This is very similar to what is done in os/setuid."
  (let ([provides (string->symbol (string-append "setcap-program-" (format #f "~a" %setuid-nb)))])
    (set! %setuid-nb (+ 1 %setuid-nb))
    (extend-service
     os
     shepherd-root
     (with-imported-modules (source-module-closure
                             '((guix build utils)))
       (list (shepherd-service
              (documentation (format #f "setcap ~a" %setuid-nb))
              (provision `(,provides))
              (requirement '(file-systems))
              (one-shot? #t)
              (modules '((guix build utils)))
              (start #~(lambda ()
                         (let ([target (string-append "/run/privileged/bin"
                                                      "/" (if #$target #$target (basename #$program)))]
                               [owner (if (string? #$owner)
                                          (vector-ref (getpw #$owner) 2)
                                          #$owner)] ;; Assume numeric uid
                               [group (if (string? #$group)
                                          (vector-ref (getgr #$group) 2)
                                          #$group)]) ;; Assume numeric gid
                           (copy-file #$program target)
                           (chown target owner group)
                           (chmod target #$mode)
                           (invoke (string-append #+libcap "/sbin/setcap") #$capstring target))))))))))


  (define* (suc-private-channel os group name)
    "Return a copy of OS (an operating-system) edited in such a way that a private
suc channel named NAME exists: only the members of GROUP will be able to read
or write to it."
    (suc-channel os group group name))

  (define* (suc-dropbox-channel os group name)
    "Return a copy of OS (an operating-system) edited in such a way that a dropbox
suc channel named NAME exists: only members of GROUP will be able to read from
it, but any member of the suc group will be able to write to it (typically to
request access)."
    (suc-channel os "suc" group name))

  (define* (suc-public-channel os name)
    "Return a copy of OS (an operating-system) edited in such a way that a public
suc channel named NAME exists. Any member of the suc group will be able to
read and write to it."
    (suc-channel os "suc" "suc" name))

  (define* (suc-channel os writers readers name)
    "Return a copy of OS (an operating-system) edited in such a way that a suc
channel named NAME exists. Members of group WRITERS will be able to write to
it, members of group READERS will be able to read from it."
  (let ([suc-exe-target-name
         (if (string= writers "suc")
             "suc"
             (format #f "suc_~a" writers))])
    (->
     os
     (packages suc)    ;; Install suc for all users
     (groups writers)  ;; Ensure the writers and readers group exist
     (groups readers)  ;; Do it in two calls to ensure the deduplication mechanism applies
     (nobody-like-user writers)  ;; Ensure a user named like the writers group exists
     ;; Create (if need be), chown, and chmod the channel file
     (os/file (format #f "/var/lib/suc/~a" name) #:mode #o640 #:owner writers #:group readers)
     ;; Ensure the setuid suc binary exists
     (os/setuid (file-append suc "/bin/suc")
                #:target suc-exe-target-name
                #:mode #o554
                #:owner writers
                #:group writers))))

(define (os/_git os)
    "Return a copy of OS (an operating-system) edited in such a way that a user
and group named git exist. git should be quite powerless (no shell, etc.), and
should only be able to be used to access git repositories on the os through
ssh."
    (-> os
        (packages git)
        (groups
         (user-group
          (name "git")
          (system? #t)))
        (users
         (user-account
          (name "git")
          (group "git")
          (home-directory "/srv/git/")
          (shell (file-append git "/bin/git-shell"))
          (system? #t)
          (password "")))
        (os/mkdir-p "/srv/git/"
                    #:mode #o570
                    #:owner "git"
                    #:group "users")))

(define (os/git os)
    "Return a copy of OS (an operating-system) edited in such a way that a user
and group named git exist. Anybody can log is as git through SSH, with no
password or keys.  If everything works right, git should be quite
powerless (no shell, no port forward, etc.), and should only be able to be
used to access git repositories on the os through ssh."
    (-> os
        (os/_git)
        (modify-service openssh
         config =>
         (password-authentication? #f)
         (allow-empty-passwords? #t)
         (extra-content
          (string-append
           (openssh-configuration-extra-content config)
           "
Match User git
    PasswordAuthentication yes
    AuthenticationMethods none
    PermitEmptyPasswords yes
    AllowAgentForwarding no
    AllowTcpForwarding no
    AllowStreamLocalForwarding no
    PermitOpen none
    PermitTunnel no
    PermitTTY no
    X11Forwarding no
    Subsystem sftp /dev/null
")))))


(define* (os/authenticated-git os #:key keys)
  "Return a copy of OS with a restricted git-shell user authenticated by KEYS."
 (-> os
        (os/_git)
        ((lambda (os)
           (if keys
               (extend-service
                os
                openssh
                (map (lambda (keyfile)
                       `("git" ,(if (string? keyfile)
                                    (local-file keyfile)
                                    keyfile)))
                     keys))
               os)))
        (modify-service openssh
         config =>
         (password-authentication? #f)
         (allow-empty-passwords? #f)
         (extra-content
          (string-append
           (openssh-configuration-extra-content config)
           "
Match User git
    PasswordAuthentication no
    AllowAgentForwarding no
    AllowTcpForwarding no
    AllowStreamLocalForwarding no
    PermitOpen none
    PermitTunnel no
    PermitTTY no
    X11Forwarding no
    Subsystem sftp /dev/null
")))))

(define (os/hostname os name)
    "Return a copy of OS (an operating-system) edited in such a way that its
hostname is NAME."
    (operating-system
      (inherit os)
      (host-name name)))

(define (os/permaudit os)
   "Return a copy of OS (an operating-system) edited in such a way that the
permaudit tool is installed, which implies it is setuid root, and the sudoers
files is edited to let root impersonate any group."
   (operating-system
     (inherit
      (-> os
          (packages permaudit)
          (os/setuid (file-append permaudit "/bin/permaudit")
                     #:mode #o554
                     #:owner "root"
                     #:group "users")))
      (sudoers-file (plain-file "sudoers" "root ALL=(ALL:ALL) ALL"))))

(define (os/9mount os)
   "Return a copy of OS (an operating-system) edited in such a way that the
9mount tool suite is installed, which implies it is setuid root."
   (-> os
       (packages 9mount)
       (os/setuid (file-append 9mount "/bin/9mount")
                  #:mode #o555
                  #:owner "root"
                  #:group "users")
       (os/setuid (file-append 9mount "/bin/9bind")
                  #:mode #o555
                  #:owner "root"
                  #:group "users")
       (os/setuid (file-append 9mount "/bin/9umount")
                  #:mode #o555
                  #:owner "root"
                  #:group "users")))

(define (os/mount.9p os)
   "Return a copy of OS (an operating-system) edited in such a way that the
mount.9p wrapper is installed, which implies it is setuid root."
   (operating-system
     (inherit
      (-> os
          (packages mount.9p)
          (os/setuid (file-append mount.9p "/bin/mount.9p")
                     #:mode #o555
                     #:owner "root"
                     #:group "users")))))

(define-record-type* <tenant-vbridge-configuration>
  tenant-vbridge-configuration make-tenant-vbridge-configuration
  tenant-vbridge-configuration?
  (provision          tenant-vbridge-configuration-provision)
  (requirement        tenant-vbridge-configuration-requirement
                      (default '(udev)))
  (bridge-name        tenant-vbridge-configuration-bridge-name)
  (mac-address        tenant-vbridge-configuration-mac-address)
  (upstream-interface tenant-vbridge-configuration-upstream-interface)
  (link-local-address tenant-vbridge-configuration-link-local-address
                      (default "fe80::1/64"))
  (ipv6-range         tenant-vbridge-configuration-ipv6-range)
  (ipv4-address       tenant-vbridge-configuration-ipv4-address
                      (default #f))
  (ipv4-host-address  tenant-vbridge-configuration-ipv4-host-address
                      (default #f)))

(define (tenant-vbridge-shepherd-service config)
  (match-record config <tenant-vbridge-configuration>
    (provision requirement bridge-name mac-address upstream-interface
               link-local-address ipv6-range ipv4-address ipv4-host-address)
    (let ((ip-command (file-append iproute "/sbin/ip")))
      (list
       (shepherd-service
        (documentation
         (format #f "Reconcile the tenant bridge ~a and its routes."
                 bridge-name))
        (provision (list provision))
        (requirement requirement)
        (modules
         '((shepherd service)
           ((guix build utils) #:hide (delete))
           (guix build syscalls)
           (ice-9 popen)
           (ice-9 regex)
           (ice-9 textual-ports)))
        (start
         #~(lambda _
             (define ip #$ip-command)

             (define (command-success? . args)
               (zero? (apply system* ip args)))

             (define (write-proc path value)
               (call-with-output-file path
                 (lambda (port)
                   (display value port))))

             (define (command-output . args)
               (let* ((port (apply open-pipe* OPEN_READ ip args))
                      (output (get-string-all port))
                      (status (close-pipe port)))
                 (unless (zero? status)
                   (error "command failed" (cons ip args) status))
                 output))

             (define (link-exists?)
               (command-success? "link" "show" "dev" #$bridge-name))

             (define (link-description)
               (and (link-exists?)
                    (command-output "-o" "link" "show" "dev" #$bridge-name)))

             (define (attached-port-description)
               (command-output "-o" "link" "show" "master" #$bridge-name))

             (define (bridge-mac-address)
               (let ((description (link-description)))
                 (and description
                      (let ((match (string-match "link/ether ([0-9a-f:]{17})"
                                                 description)))
                        (and match
                             (match:substring match 1))))))

             (define (bridge-up?)
               (let ((description (link-description)))
                 (and description
                      (string-contains description "UP"))))

             (define (ensure-bridge-exists)
               (unless (link-exists?)
                 (invoke ip "link" "add" "name" #$bridge-name "type" "bridge"))
               (unless (link-exists?)
                 (error "bridge was not created" #$bridge-name)))

             (define (ensure-bridge-mac)
               (let ((current (bridge-mac-address)))
                 (unless (and current
                              (string-ci=? current #$mac-address))
                   (let ((ports (attached-port-description)))
                     (unless (string-null? ports)
                       (error "refusing to change bridge MAC while ports are attached"
                              #$bridge-name
                              ports)))
                   (invoke ip "link" "set" "dev" #$bridge-name "down")
                   (invoke ip "link" "set" "dev" #$bridge-name
                           "address" #$mac-address)
                   (let ((after (bridge-mac-address)))
                     (unless (and after (string-ci=? after #$mac-address))
                       (error "bridge MAC mismatch after reconfiguration"
                              #$bridge-name
                              after
                              #$mac-address))))))

             (define (ensure-link-local-address)
               (invoke ip "-6" "addr" "replace" #$link-local-address
                       "dev" #$bridge-name)
               (let ((addresses
                      (command-output "-6" "-o" "addr" "show"
                                      "dev" #$bridge-name
                                      "scope" "link")))
                 (unless (string-contains addresses #$link-local-address)
                   (error "bridge is missing its link-local address"
                          #$bridge-name
                          #$link-local-address
                          addresses))))

             (define (ensure-ipv6-route)
               (invoke ip "-6" "route" "replace" #$ipv6-range
                       "dev" #$bridge-name
                       "scope" "link")
               (let ((routes
                      (command-output "-6" "route" "show"
                                      #$ipv6-range
                                      "dev" #$bridge-name)))
                 (unless (string-contains routes #$ipv6-range)
                   (error "bridge is missing its routed IPv6 prefix"
                          #$bridge-name
                          #$ipv6-range
                          routes))))

             (define (ensure-ipv4-route)
               (when #$ipv4-address
                 ;; IPv4 mirrors the IPv6 NDP-proxy topology configured by
                 ;; os/tenant-vbridge below: each tenant suffix maps to
                 ;; bridge vbr-SUFFIX, while the datacenter ARPs for public
                 ;; IPv4 destinations on the upstream interface.  Maximus
                 ;; answers for tenant /32s upstream, routes them to the suffix
                 ;; bridge, and answers guest ARP for the upstream gateway on
                 ;; the bridge.  The bridge needs a real host-side IPv4 source
                 ;; address as well: without it, Linux can ARP for the guest
                 ;; with "tell 127.0.0.1", and the guest will not learn a usable
                 ;; neighbor entry for return traffic.
                 (when #$ipv4-host-address
                   (invoke ip "addr" "replace"
                           (string-append #$ipv4-host-address "/32")
                           "dev" #$bridge-name))
                 (if #$ipv4-host-address
                     (invoke ip "route" "replace" #$ipv4-address
                             "dev" #$bridge-name
                             "scope" "link"
                             "src" #$ipv4-host-address)
                     (invoke ip "route" "replace" #$ipv4-address
                             "dev" #$bridge-name
                             "scope" "link"))
                 (write-proc
                  (string-append "/proc/sys/net/ipv4/conf/"
                                 #$upstream-interface
                                 "/proxy_arp")
                  "1\n")
                 (write-proc
                  (string-append "/proc/sys/net/ipv4/conf/"
                                 #$bridge-name
                                 "/proxy_arp")
                  "1\n")))

             (define (ensure-bridge-up)
               (invoke ip "link" "set" "dev" #$bridge-name "up")
               (unless (bridge-up?)
                 (error "bridge failed to reach the UP state" #$bridge-name)))

             (ensure-bridge-exists)
             (ensure-bridge-mac)
             (ensure-bridge-up)
             (ensure-link-local-address)
             (ensure-ipv6-route)
             (ensure-ipv4-route)
             #t))
        (stop
         #~(lambda _
             (define ip #$ip-command)

             (define (command-success? . args)
               (zero? (apply system* ip args)))

             (when (command-success? "link" "show" "dev" #$bridge-name)
               (when #$ipv4-address
                 (command-success? "route" "del" #$ipv4-address
                                   "dev" #$bridge-name
                                   "scope" "link")
                 (when #$ipv4-host-address
                   (command-success? "addr" "del"
                                     (string-append #$ipv4-host-address "/32")
                                     "dev" #$bridge-name)))
               (command-success? "-6" "route" "del" #$ipv6-range
                                 "dev" #$bridge-name
                                 "scope" "link")
               (command-success? "-6" "addr" "del" #$link-local-address
                                 "dev" #$bridge-name)
               (command-success? "link" "set" "dev" #$bridge-name "down")
               (invoke ip "link" "delete" "dev" #$bridge-name "type" "bridge"))
             #f))
        (respawn? #f))))))

(define (tenant-vbridge-shepherd-services configs)
  (append-map tenant-vbridge-shepherd-service configs))

(define tenant-vbridge-service-type
  (service-type
   (name 'tenant-vbridge)
   (extensions
    (list (service-extension shepherd-root-service-type
                             tenant-vbridge-shepherd-services)))
   (compose concatenate)
   (extend append)
   (default-value '())
   (description "Create and manage tenant bridge devices for routed virtual
machine networks.")))

(define* (os/tenant-vbridge os upstream-interface ipv6-range ip-suffix
                            #:key ipv4-address ipv4-host-address)
  "Return a copy of OS that creates the bridge for IP-SUFFIX and proxies
IPV6-RANGE from UPSTREAM-INTERFACE to it.  When IPV4-ADDRESS is true, also
route that public IPv4 /32 to the bridge and enable proxy ARP on the upstream
and bridge interfaces.  IPV4-HOST-ADDRESS, when set, is installed as /32 on the
bridge and used as the preferred source for the tenant /32 route.

The bridge is named \"vbr-IP-SUFFIX\", so VMs sharing the same suffix share the
same L2 segment regardless of tenant ownership.  The IPv4 behavior intentionally
matches the suffix-to-bridge coupling in os/tenant-vms above: the datacenter
ARPs for tenant public IPv4 addresses on UPSTREAM-INTERFACE, maximus answers
for those /32s, and the kernel routes packets to vbr-IP-SUFFIX.  The
IPV4-HOST-ADDRESS avoids invalid ARP sender addresses such as 127.0.0.1 when
the host resolves the guest on the bridge."
  (define (u8->hex byte)
    (format #f "~2,'0x" byte))

  (define (name->stable-local-mac seed)
    "Return a deterministic locally-administered unicast MAC derived from SEED."
    (let* ((digest (sha256 (string->utf8 seed)))
           ;; force local-administered (bit 1) + unicast (bit 0)
           (b0 (logior #x02 (logand #xfc (bytevector-u8-ref digest 0))))
           (b1 (bytevector-u8-ref digest 1))
           (b2 (bytevector-u8-ref digest 2))
           (b3 (bytevector-u8-ref digest 3))
           (b4 (bytevector-u8-ref digest 4))
           (b5 (bytevector-u8-ref digest 5)))
      (string-append (u8->hex b0) ":" (u8->hex b1) ":" (u8->hex b2)
                     ":" (u8->hex b3) ":" (u8->hex b4) ":" (u8->hex b5))))

  (let* ((bridge-name (format #f "vbr-~a" ip-suffix))
         (stable-mac (name->stable-local-mac bridge-name))
         (bridge-provision
          (string->symbol (format #f "vbridge-~a" ip-suffix)))
         (proxy
          (ndppd-proxy-configuration
           (interface upstream-interface)
           (router? #t)
           (timeout 500)
           (autowire? #f)
           (promiscuous? #f)
           (rules
            (list (ndppd-rule-configuration
                   (address ipv6-range)
                   (method 'iface)
                   (interface bridge-name))))))
         (os* (if (any (lambda (service)
                         (eq? (service-kind service) ndppd-service-type))
                       (operating-system-user-services os))
                  os
                  (add-service os ndppd))))
    (-> os*
        (extend-service ndppd (list proxy))
        (modify-service
         ndppd
         config => (requirement
                    (delete-duplicates
                     (append (ndppd-configuration-requirement config)
                             (list bridge-provision)))))
        (modify-service
         sysctl
         config => (settings (append
                              (sysctl-configuration-settings config)
                              '(("net.ipv4.ip_forward" . "1")
                                ("net.ipv6.conf.all.forwarding" . "1")
                                ("net.ipv6.conf.default.forwarding" . "1")))))
        (extend-service
         tenant-vbridge
         (list (tenant-vbridge-configuration
                (provision bridge-provision)
                (bridge-name bridge-name)
                (mac-address stable-mac)
                (upstream-interface upstream-interface)
                (ipv6-range ipv6-range)
                (ipv4-address ipv4-address)
                (ipv4-host-address ipv4-host-address)))))))

(define* (join-the-tilde-club os #:key
                              (users #f)
                              (group #f)
                              (domain "the-dam.org"))
  "Create, for each of the given users (or all users in the given group), a
~user dir in /srv/DOMAIN/, with the correct permission for them to share stuff
with the world in it.

It is assumed that a http(s)-static-content already exists that serves
/srv/DOMAIN to the world."
  (let ([users (if users users (users-in-group os group))])
    (let rec ((u users)
              (os os))
      (if (null? u)
          ;; End of recursion, return os
          os
          ;; Create the user's dir and carry on
          (rec (cdr u)
               (os/mkdir-p os
                           (string-append "/srv/" domain "/~" (car u))
                           #:mode #o755 #:owner (car u) #:group "nginx"))))))

(define (create-or-chmod-listen-scripts-and-dirs os mappings streak-length)
  "Extend the activation service in the operating system configuration OS by
creating or modifying the:
  - listen scripts in the /srv/listen directory,
  - the runtime dirs in /run/listen,
  - the log dirs in /var/log/listen.

Each script or dir corresponds to a TCP port from tcp0 to tcp65535.

  The function takes three parameters:
  - os: The operating system configuration object,
  - mappings: A list of user-to-port mappings. Each mapping is a pair
    where the first element is a username, and the second element is
    the starting port number of the range attributed to the user in the
    first element,
  - streak-length: the number of block to try and allocate each user in the
    mappings

  For example, with a big enough streak-length, a mapping of ((\"root\"
0) (\"alice\" 2048) (\"root\" 10000)) would mean that ports 2048-9999
inclusive belong to alice, and all the others belong to root.

  Experience shows that it is unwise to create 65536 directories and files at
each reboot or reconfigure. The STREAK-LENGTH argument can be used to reduce
that number. For example, with a STREAK-LENGTH of 10, the following example
would give ports 0-9 to root, 2048-2057 to alice, and 10000-10009 to root.

  The other ports would be available to root as only root can create files in
the /src/listen directory.

  If a listen script or dir already exists, it is chowned without being
recreated, preserving its contents. The function ensures that each TCP port
has a corresponding listen script with the correct ownership and permissions,
as defined by the provided mappings."
  (extend-service
     os
     activation
     (with-imported-modules '((guix build utils)
                              (ice-9 match))
       #~(begin
           (use-modules (guix build utils)
                        (ice-9 match))
           (define (expand-mappings mappings max-streak-length)
  "Generate a detailed list of port-to-user mappings, possibly covering the entire range
from tcp0 to tcp65535, in blocks of MAX-STREAK-LENGTH.

For performance reasons, it may not be desirable to create all 65536 tcpXXX
files and directories. By setting MAX-STREAK-LENGTH to a small number, blocks of
that length are created at each mapping boundary given in MAPPINGS."
             (let rec ((m (sort mappings (lambda (a b) (< (cadr a) (cadr b)))))
                       ;; The recursive function below assumes the ports are strictly increasing
                       (current-user "root")
                       (current-index 0)
                       (current-streak-length 0)
                       (current-expanded-mappings '()))
               (cond
                ;; End of recursion, return the result
                ((= current-index 65536) (reverse current-expanded-mappings))
                ;; Most common recursion case:
                ;; increase the index and the current streak length,
                ;; and if this streak length is below the maximum,
                ;; add the current mapping to the extended mappings.
                ((or
                  (null? m)
                  (< current-index (cadar m)))
                 (rec m current-user (+ 1 current-index) (+ 1 current-streak-length)
                      (if (< current-streak-length max-streak-length)
                          (cons (list current-user current-index) current-expanded-mappings)
                          current-expanded-mappings)))
                ;; Reached a boundary: remove the pair from m, change the current-user,
                ;; reset the streak-length to 0,
                ;; and call oneself again on the same index, and mappings
                ((= current-index (cadar m))
                 (rec (cdr m) (caar m) current-index 0 current-expanded-mappings)))))

           (for-each (match-lambda
                      ((user port)
                       (let ((script-path (string-append "/srv/listen/tcp"     (number->string port)))
                             (ns-path     (string-append "/srv/listen/tcp"     (number->string port) ".namespace"))
                             (run-path    (string-append "/run/listen/tcp"     (number->string port)))
                             (log-path    (string-append "/var/log/listen/tcp" (number->string port)))
                             (user-id    (vector-ref (getpw user)     2))
                             (listen-gid (vector-ref (getgr "listen") 2)))
                         (when (= 0 (modulo port 10000))
                           (format #t "Creating scripts and dirs for port ~a~%" port))
                         (unless (stat script-path #f)
                           (mknod script-path 'regular #o640 0))
                         (when (eq? (stat:type (lstat script-path)) 'regular)
                           (chown script-path user-id listen-gid))
                         (unless (stat ns-path #f)
                           (mknod ns-path 'regular #o640 0))
                         (when (eq? (stat:type (lstat script-path)) 'regular)
                           (chown ns-path user-id listen-gid))
                         (mkdir-p run-path)
                         (invoke #$(file-append coreutils "/bin/chown") "-R" (string-append user ":listen") run-path)
                         (invoke #$(file-append coreutils "/bin/chmod") "-R" "770" run-path)
                         (mkdir-p log-path)
                         (invoke #$(file-append coreutils "/bin/chown") "-R" (string-append user ":listen") log-path)
                         (invoke #$(file-append coreutils "/bin/chmod") "-R" "570" log-path))))
                     (expand-mappings (quote #$mappings) #$streak-length))))))

(define (username->u16 username)
  "Return a 16 bit unsigned integer from the last two bytes of the sha256 of
username."
  (let* ((hash (sha256 (string->utf8 username)))
         (hash-length (bytevector-length hash)))
    (bytevector-u16-ref hash (- hash-length 2) 'big)))

(define (share-ports-fairly user-list)
  "Return a port mapping, attributing the start port for each username according
to its hash, constrained in the range 2048-49151.

The mapping is a list of pairs, where each pair consists of a username and the
corresponding starting port number.

There is a bias towards the first 18431 (or 18432, I'm too lazy to work it out
properly) ports of the range, because we use the modulo to convert a 16bit
random number (the hash), into a number from 0 to 47104."
  (let* ((port-range-start 2048)
         (port-range-end 49151)  ; inclusive
         (range-size (+ (- port-range-end port-range-start) 1)))

    (define (username->port username)
      (+ port-range-start (modulo (username->u16 username) range-size)))

    (map (lambda (user) (list user (username->port user))) user-list)))

(define (group-name->gid os group-name)
  "Return the GID for a given GROUP-NAME in the operating-system configuration
OS."
  (let ((groups (operating-system-groups os)))
    (let loop ((groups groups))
      (if (null? groups)
          #f  ; Group not found
          (let ((group (car groups)))
            (if (string=? (user-group-name group) group-name)
                (user-group-id group)
                (loop (cdr groups))))))))

(define (users-in-group os group-name)
  "Return a list of usernames from the operating-system configuration OS who
belong to the group GROUP-NAME."
  (let* ((gid (group-name->gid os group-name))
         (users (operating-system-users os)))
    ;(format #t "Users in group ~a (~a) among ~a ~%" group-name gid users)
    (map user-account-name
         (filter (lambda (user)
                   (let ((group (user-account-group user))
                         (groups (user-account-supplementary-groups user)))
                     (or
                      (and (number? group) (number? gid) (= group gid))
                      (and (string? group) (string= group group-name))
                      (member group-name groups))))
                 users))))

(define* (nginx-to-listen-reverse-proxy os mappings #:key (toplevel "the-dam.org"))
  "Extend the given os' nginx configuration to redirect from subdomains to
portnumbers, according to mappings.

 mappings is a list of user-to-port mappings. Each mapping is a pair where the
first element is a username, and the second element is the starting port
number of the range attributed to the user in the first element.

This function calls https-reverse-proxy under the hood, without passing any
arguments about ssl files' location. They will therefore be determined by the
%cert-* paramaters, or fall back to default values."
  (let rec ((m mappings)
            (os os))
    (if (null? m)
        ;; End of recursion, return os
        os
        ;; Add an nginx redirection and carry on
        (rec (cdr m)
             (https-reverse-proxy
              os
              #:from-host (string-append (caar m) "." toplevel)
              #:to-port (cadar m))))))


(define (create-service-aliases os)
  "Extend the activation service in the operating system configuration OS by
creating aliases between service names and tcpXXXX scripts in /srv/listen.

For example, /srv/listen/finger will link to /srv/listen/tcp79.

The mapping between port numbers and protocol names are taken from net-base's
/etc/services file, itself derived from IANA.

Only the mappings for ports below 1024 are considered."
  (extend-service
     os
     activation
     (with-imported-modules '((guix build utils)
                              (beaver utils)
                              (ice-9 rdelim))
       #~(begin
           (use-modules (guix build utils)
                        (ice-9 rdelim)
                        (beaver utils))
           (define (read-lines port)
             "Why is this not part of some standard library ? Scheme is cool, but
I wish it included more batteries."
             (let loop ((line (read-line port))
                        (lines '()))
               (if (eof-object? line)
                   (reverse lines)
                   (loop (read-line port) (cons line lines)))))
           (let* ((etc/services #$(file-append net-base "/etc/services"))
                  (lines (call-with-input-file etc/services read-lines)))
             (for-each
              (lambda (line)
                (catch #t
                  (lambda ()
                    (let* ((trimmed-line (string-trim line))
                           (parts (string-tokenize trimmed-line))
                           (service-name (car parts))
                           (port-protocol (cadr parts))
                           (port (string->number (car (string-split port-protocol #\/)))))
                      (when (< port 1024)
                        (let ((target    (string-append "/srv/listen/tcp" (number->string port)))
                              (link-name (string-append "/srv/listen/"    service-name)))
                          ;;(format #t "Linking ~a -> ~a ~%" link-name target)
                          (safe-symlink target link-name
                                        #:overwrite-if nonexisting-target-or-link))
                        (let ((target    (string-append "/srv/listen/tcp" (number->string port) ".namespace"))
                              (link-name (string-append "/srv/listen/"    service-name          ".namespace")))
                          ;;(format #t "Linking ~a -> ~a ~%" link-name target)
                          (safe-symlink target link-name
                                        #:overwrite-if nonexisting-target-or-link))
                        (let ((target    (string-append "/run/listen/tcp" (number->string port)))
                              (link-name (string-append "/run/listen/"    service-name)))
                          ;;(format #t "Linking ~a -> ~a ~%" link-name target)
                          (safe-symlink target link-name
                                        #:overwrite-if nonexisting-target-or-link))
                        (let ((target    (string-append "/var/log/listen/tcp" (number->string port)))
                              (link-name (string-append "/var/log/listen/"    service-name)))
                          ;;(format #t "Linking ~a -> ~a ~%" link-name target)
                          (safe-symlink target link-name
                                        #:overwrite-if nonexisting-target-or-link)))))
                  ;; The majority of lines are comments or otherwise not
                  ;; service entries, so parsing failures are expected.
                  (lambda _ #f)))
              lines))))))

(define (listen-requirements->shepherd-service requirements)
  "Return a sherpherd service from the list of requirements that makes up the
listen-requirements-service-type configuration"
  (list
   (shepherd-service
    (documentation "Dummy service collecting listen's requirements")
    (requirement requirements)
    (provision '(listen-services))
    (one-shot? #t)
    (start #~(lambda _ #t))
    (stop  #~(lambda _ #t)))))

(define listen-requirements-service-type
  (service-type
   (name 'listen-requirements)
   (description "Collect the shepherd requirements of listen")
   (extensions
    (list
     (service-extension shepherd-root-service-type listen-requirements->shepherd-service)))
   (default-value '())))

(define (register-listen-service os service-name)
  "Register SERVICE-NAME as a requirement to be started before listen can start.

Typically useful for making sure that 9P servers and guix profiles are there
before listen services need them."
   (operating-system
     (inherit os)
     (services
      (modify-services (operating-system-user-services os)
        (listen-requirements-service-type config => (cons service-name config))))))

(define (listen-shepherd os)
  "Return a copy of OS, adding a shepherd service that launches the listen script at boot.

The script ought to be run in a container, but complex interaction between
capabilities and container prevented me from achieving that goal, so the
script is just run normally. (FIXME)"
  (->
   os
   (extend-service
    shepherd-root
    (list
     (shepherd-service
      (documentation "Run the listen daemon, rev 3")
      (requirement '(guix-daemon ;; Needed because listen calls guix
                     networking ;; listen listens on ports
                     listen-services))  ;; Dummy service that must
      ;; be started before listen can
      ;; start
      (provision '(listen))
      (start #~(make-forkexec-constructor
                (list #$(file-append listen "/bin/listen"))
                #:user "listen"
                #:group "listen"
                #:environment-variables '("HOME=/run/listen")
                #:pid-file "/run/listen/listen.pid"
                #:log-file "/var/log/listen/listen.log"))
      (stop #~(make-kill-destructor)))))
   (add-service listen-requirements)))

(define* (os/listen os #:key (domain "the-dam.org"))
  "Return a copy of OS (an operating-system) edited in such a way that the listen
daemon starts at boot, monitoring the /srv/listen/ directory for service scripts to launch."
  (-> os
      (packages listen go-github-com-hugelgupf-p9-cmd-p9ufs the-dam-org-f29p)
      (groups "listen")
      (nobody-like-user "listen" #:home "/run/listen/")
      (os/mkdir-p "/srv/9p"         #:mode #o1777 #:owner "root"   #:group "root")  ;; Just in case it's not already there
      (os/mkdir-p "/srv/listen"     #:mode #o755  #:owner "root"   #:group "root")
      (os/mkdir-p "/var/log/listen" #:mode #o755  #:owner "listen" #:group "users")
      (os/mkdir-p "/run/listen"     #:mode #o755  #:owner "listen" #:group "users")
      (extend-service
       activation
       (with-imported-modules '((beaver utils))
         #~(begin
             (use-modules (beaver utils))
             (safe-symlink #$(file-append listen "/bin/listen.namespace")
                           "/srv/listen/listen.namespace"
                           #:overwrite-if void-broken-or-in-store))))
      (os/profile "/run/listen/profile"
                  #:name 'default-listen-profile
                  #:packages '("guix" "util-linux-with-udev" "bash"
                               "coreutils" "socat"))
      (extend-service boot  ;; Cleanup /run/listen at boot time (which is
                            ;; before activation time when it is created)
                      (with-imported-modules '((guix build utils))
                        #~(when (stat "/run/listen" #f)
                            (delete-file-recursively "/run/listen"))))
      (create-or-chmod-listen-scripts-and-dirs
       (append
        (share-ports-fairly (users-in-group os "users"))
        (list '("root" 49152))) 12)
      (modify-service
       sysctl
       config => (settings (append
                            (sysctl-configuration-settings config)
                            ;; Moving the ephemeral ports range away from its default 32768-60999
                            '(("net.ipv4.ip_local_port_range" . "49152 65535")
                              ;; Privilege ALL THE PORTS
                              ("net.ipv4.ip_unprivileged_port_start" . "49152")))))
      ;; Grant privileged-port-binding capabilities to a wrapper owned and
      ;; executable only by the listen user
      (os/setcap (file-append listen "/bin/with-cap-bind")
                 "cap_net_bind_service=+p"
                 #:mode #o500
                 #:owner "listen"
                 #:group "listen")
      ;; Redirect from https://user.domain to the first port of the user's range
      (nginx-to-listen-reverse-proxy
       (share-ports-fairly (users-in-group os "users"))
       #:toplevel domain)
      (create-service-aliases)
      ;; Shepherd service
      (listen-shepherd)
      (register-listen-service 'default-listen-profile)
      ))

(define* (os/shepherd-service os cmd cwd #:key (name #f))
  "Return a copy of OS, adding a shepherd service that launches CMD in CWD.

CMD is a shell line, given to bash -c.

The user/group under which CMD is run is the owner of CWD."
  (let [(name (or name (car (string-split cmd #\ ))))]
    (extend-service
     os
     shepherd-root
     (list (shepherd-service
            (documentation (string-append "Run the " name " daemon"))
            (requirement '(user-homes))
            (provision (list (string->symbol name)))
            (start #~(make-forkexec-constructor
                      (list #$(file-append
                               bash
                               "/bin/bash") "-c" #$(string-append
                                                    "cd " cwd "; "
                                                    "source /run/current-system/profile/etc/profile; "
                                                    "sudo -u " user " " cmd))
                      ;; FIXME: Using the #:directory keyword argument to
                      ;; make-forkexec-constructor yields the following error:
                      ;; ice-9/boot-9.scm:1683:16: In procedure raise-exception:
                      ;; No applicable method for #<<generic> one-shot-service? (1)> in call (one-shot-service? #f)
                      ;; Until this bug is fixed, we eschew its usage here and instead "cd" our way
                      ;; to the correct directory in the command above.
                      ;; Once the bug is solved in mainstream, do it properly here.
                      ;; #:directory cwd
                      #:user (passwd:name (getpw    (stat:uid (stat #$cwd))))
                      #:group (group:name (getgrgid (stat:gid (stat #$cwd))))
                      #:log-file #$(string-append "/var/log/" name ".log")))
            (stop #~(make-kill-destructor)))))))

(define (listen/echo os)
  "Return a copy of OS, in which listen's echo (tcp7) service is active."
  (extend-service
     os
     activation
     (with-imported-modules '((beaver utils))
       #~(begin
           (use-modules (beaver utils))
           (safe-symlink #$(file-append coreutils "/bin/cat") "/srv/listen/tcp7"
                         #:overwrite-if (lambda (ln) #t))))))

(define* (os/profile os profile #:key (packages '())
                     (name #f) (user "root") (group "root"))
  "Return a copy of OS (an operating-system) edited in such a way that the given
PACKAGES are available in the profile at PROFILE."
  (let [(name (or name
                  (string->symbol (string-append "profile:" (basename profile)))))]
    (extend-service
     os
     shepherd-root
     (list (shepherd-service
            (documentation (string-append "Create profile: " profile))
            (requirement '(user-homes networking guix-daemon))
            (provision (list name))
            (one-shot? #t)
            (start #~(lambda _
                             (invoke "/run/current-system/profile/bin/guix"
                                     "install" (string-append "--profile=" #$profile)
                                     #$@packages))))))))

(define* (os/9p-serve os dir _socket #:key
                      (user "nobody") (read-write "0")
                      (owner "nobody") (group "nogroup") (mode "700")
                      (name #f))
  "Return a copy of OS, adding a shepherd service that runs a 9P server
serving DIR on _SOCKET.

Access control works by first choosing the least privileged USER possible to
run the service, setting READ-WRITE to #t only if necessary, and choosing the
appropriate OWNER, GROUP and MODE for the socket.

There is no 9P authentication. Users able to rw the socket will be able to act
on behalf of USER via the 9P server."
  (->
   os
   (os/mkdir-p dir)
   (os/mkdir-p (dirname _socket))
   (packages go-github-com-hugelgupf-p9-cmd-p9ufs lsof coreutils)
   (extend-service
    shepherd-root
    (list (shepherd-service
           (documentation (string-append "Serve " dir " on " _socket))
            (requirement '(user-homes guix-daemon))
            (provision (list name))
            (start #~(make-forkexec-constructor
                      (list
                       #$(file-append bash "/bin/bash")
                       #$(plain-file "9pserve.sh" "
# It is kind of odd that we have to source the system's profile
# I would have expected it to be the default profile for shepherd services
. /run/current-system/profile/etc/profile
set -euxo pipefail
dir=\"$1\"
socket=\"$2\"
user=\"$3\"
read_write=\"$4\"
owner=\"$5\"
group=\"$6\"
mode=\"$7\"

cd \"$dir\"
if [ -S \"$socket\" ]
then
    if ! lsof \"$socket\" > /dev/null
    then
        # Socket exists but nobody is listening on it: remove it
        rm -f \"$socket\"
    else
        echo Socket $socket exists and somebody is listening on it. Killing myself
        exit 1
    fi
fi
# At this point the socket does not exist, unless there is a race condition
if [ \"$read_write\" == \"0\" ]
then
    container_arg=\"--expose=$dir\"
else
    container_arg=\"--share=$dir\"
fi
sudo -u \"$user\" guix shell --container \"$container_arg\" \
    --share=\"$(dirname \"$socket\")\" \
    --profile=/run/current-system/profile -- \
    p9ufs --root=\"$dir\" -v --unix \"$socket\" &
p9ufs_pid=$!
cleanup () {
     kill -9 \"$p9ufs_pid\"
}
trap cleanup EXIT
sleep 1;
if ! [ -S \"$socket\" ];
then
   sleep 10;
   if ! [ -S \"$socket\" ]
   then
      echo The socket $socket did not appear, killing myself
      exit 1
   fi
fi
chown \"$owner:$group\" \"$socket\"
chmod \"$mode\" \"$socket\"
echo $p9ufs_pid > \"$socket\".pid
wait
")
                       #$dir
                       #$_socket
                       #$user
                       #$read-write
                       #$owner
                       #$group
                       #$mode
                       )
                      #:pid-file #$(string-append _socket ".pid")
                      #:pid-file-timeout 15  ;; The default is too short, the
                                             ;; service is killed during the
                                             ;; 'sleep 10'.
                      #:group #$group
                      #:log-file #$(string-append "/var/log/" (symbol->string name) ".log")
                      ))
            (stop #~(make-kill-destructor)))))))

(define (listen/finger os)
  "Return a copy of OS, in which listen's finger (tcp79) service is active."
  (->
   os
   (groups "finger")
   (nobody-like-user "finger" #:home "/run/listen/tcp79")
   (os/mkdir-p "/srv/finger"           #:mode #o1775 #:owner "finger"   #:group "users")
   (os/mkdir-p "/var/log/listen/tcp79" #:mode #o755  #:owner "listen"   #:group "users")
   (os/mkdir-p "/run/listen/tcp79"     #:mode #o1775 #:owner "listen"   #:group "users")
   (os/9p-serve "/srv/finger/" "/srv/9p/finger" #:name '9p-finger
                #:user "listen" #:owner "listen" #:group "listen" #:mode "700")
   (register-listen-service '9p-finger)
   (extend-service
    activation
    (with-imported-modules '((beaver utils))
      #~(begin
          (use-modules (beaver utils))
          (safe-symlink
           #$(file-append fingerd "/bin/fingerd/tcp79") "/srv/listen/tcp79"
           #:overwrite-if void-broken-or-in-store)
          (safe-symlink
           #$(file-append fingerd "/bin/fingerd/tcp79.namespace") "/srv/listen/tcp79.namespace"
           #:overwrite-if void-broken-or-in-store))))
   (os/profile "/run/listen/tcp79/profile"
               #:name 'finger-profile
               #:packages '("python" "the-dam-org-f29p" "fuse"))
   (register-listen-service 'finger-profile)))

(define (listen/finger/hello os)
  "Return a copy of OS, in which listen's finger (tcp79)'s hello endpoint is
active."
   (extend-service
    os
    activation
    (with-imported-modules '((beaver utils))
      #~(begin
          (use-modules (beaver utils))
          (safe-symlink #$(file-append fingerd "/bin/fingerd/hello") "/srv/finger/hello"
                        #:overwrite-if (lambda (ln) #t))))))

(define (listen/finger/inspect os)
  "Return a copy of OS, in which listen's finger (tcp79)'s inspect endpoint is active."
   (extend-service
    os
    activation
    (with-imported-modules '((beaver utils))
      #~(begin
          (use-modules (beaver utils))
          (safe-symlink #$(file-append fingerd "/bin/fingerd/inspect") "/srv/finger/inspect"
                        #:overwrite-if (lambda (ln) #t))))))

(define (listen/finger/snail os)
  "Return a copy of OS, in which listen's finger (tcp79)'s snail endpoint is active."
  (->
   os
   (extend-service
    activation
    (with-imported-modules '((beaver utils))
      #~(begin
          (use-modules (beaver utils))
          (safe-symlink #$(file-append fingerd "/bin/fingerd/snail") "/srv/finger/snail"
                        #:overwrite-if (lambda (ln) #t)))))
   (os/profile "/run/listen/tcp79/snail.profile"
               #:name 'snail-profile
               #:packages '("pv" "asp"))
   (register-listen-service 'snail-profile)))

(define* (listen/finger/user-default os #:key
                                     (users #f)
                                     (group #f))
  "Create, for each of the given users (or all users in the given group), a
default USER script in /srv/finger/. If something already exists, it is not overwritten."
  (let ([users (if users users (users-in-group os group))])
    (let rec ((u users)
              (os os))
      (if (null? u)
          ;; End of recursion, return os
          os
          ;; Create the user's script and carry on
          (rec (cdr u)
               (extend-service
                os
                activation
                (with-imported-modules '((beaver utils))
                  #~(begin
                      (use-modules (beaver utils))
                      (when (void-broken-or-in-store (string-append "/srv/finger/" #$(car u)))
                        (safe-symlink #$(file-append fingerd "/bin/fingerd/default_script")
                                      (string-append "/srv/finger/" #$(car u))
                                      #:overwrite-if void-broken-or-in-store)
                        (invoke #$(file-append coreutils "/bin/chown")
                                "-h" ;; We chown the link itself, not the target
                                (string-append #$(car u) ":users")
                                (string-append "/srv/finger/" #$(car u))))))))))))

(define (listen/git-daemon os)
  ;; As a workaround for this bug: https://issues.guix.gnu.org/64648 we
  ;; provide anonymous git:// access as well, for all repos in /srv/git.
  ;; This is far from ideal. I would like to use SSH only as provided in os/git.
  "Return a copy of OS, in which listen's git daemon (tcp9418) service is active."
  (->
   os
   ;; Assume user and group git were created elsewhere, typically with os/git.
   ;; Same for /srv/git.
    (os/mkdir-p "/var/log/listen/tcp9418" #:mode #o755  #:owner "listen"   #:group "git")
    (os/mkdir-p "/run/listen/tcp9418"     #:mode #o1770 #:owner "listen"   #:group "git")
    (os/9p-serve "/srv/git/" "/srv/9p/git" #:name '9p-git
                 #:user "git" #:owner "listen" #:group "listen" #:mode "700")
    (register-listen-service '9p-git)
    (os/profile "/run/listen/tcp9418/profile"
                #:name 'git-profile
                #:packages '("git" "iproute2" "coreutils" "bash" "socat"
                             "the-dam-org-f29p" "fuse"))
    (register-listen-service 'git-profile)
    (extend-service
     activation
     (with-imported-modules '((beaver utils))
       #~(begin
           (use-modules (beaver utils))
           (safe-symlink #$(file-append coreutils "/bin/true") "/srv/listen/tcp9418"
                         #:overwrite-if (lambda (ln) #t))
           (when (file-exists? "/srv/listen/tcp9418.namespace")
             (delete-file "/srv/listen/tcp9418.namespace"))
           (copy-file
            #$(plain-file "git-daemon.sh"
                          "#!/usr/bin/env bash
set -euxo pipefail
mkdir -p /srv/git
f29p unix!/srv/9p/git /srv/git &
ip link set lo up
# https://bugs.gentoo.org/932091
GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=safe.directory GIT_CONFIG_VALUE_0=\"*\" git daemon --base-path=/srv/git --export-all&
exec socat -dd UNIX-listen:/run/socket,fork TCP-CONNECT:127.0.0.1:9418
")
            "/srv/listen/tcp9418.namespace")
           (chown "/srv/listen/tcp9418.namespace"
                  (vector-ref (getpw "git") 2)
                  (vector-ref (getgr "listen") 2))
           (chmod "/srv/listen/tcp9418.namespace" #o775))))))
