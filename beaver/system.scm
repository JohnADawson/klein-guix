(define-module (beaver system)
  #:use-module (guix gexp)
  #:use-module (guix modules)
  #:use-module (guix records)
  #:use-module (gnu)
  #:use-module (gnu system)
  #:use-module (gnu services)
  #:use-module (gnu services web)
  #:use-module (gnu services base)
  #:use-module (gnu services certbot)
  #:use-module (gnu services shepherd)
  #:use-module (gnu services ssh)
  #:use-module (gnu services networking)
  #:use-module (gnu services telephony)
  #:use-module (gnu bootloader)
  #:use-module (gnu bootloader grub)
  #:use-module (gnu system file-systems)
  #:use-module (gnu system shadow)
  #:use-module (gnu packages tls)
  #:use-module (gnu packages admin)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-9)
  #:use-module (srfi srfi-9 gnu)
  #:use-module (ice-9 match)
  #:export (minimal-container
            minimal-ovh
            packages
            http-reverse-proxy
            https-reverse-proxy
            http-static-content
            https-static-content
            mumble
            users
            groups
            activation
            os/mkdir-p
            ensure-file-existence
            nobody-like-user
            ssh-user
            ->
            ))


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

(define (openssh-root-key os pubkeyfile)
  "Return a copy of OS (an operating-system) modified in such a way that an
openssh server is started, allowing root login with the given public key (in a
file-like object)."
  (add-services
   os
   (service openssh-service-type
            (openssh-configuration
             (permit-root-login 'prohibit-password)
             (password-authentication? #f)
             (x11-forwarding? #t)
             (authorized-keys
              `(("root" ,pubkeyfile)))))))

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
     (operating-system
       (locale "en_US.utf8")
       (timezone "UTC")
       (keyboard-layout (keyboard-layout "fr"))
       (host-name "minimal-ovh")
       (packages
        (append
         (list (specification->package "nss-certs"))
         %base-packages))
       (services
        (cons
         (service dhcp-client-service-type)
         %base-services))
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
                 (device "/dev/sda2")
                 (type "ext4"))
               %base-file-systems))))))

(define (add-services os . services)
  "Add the given services to the given os"
  (operating-system
    (inherit os)
    (services
     (append
      services
      (operating-system-user-services os)))))

(define (packages os . packages)
  "Return a copy of OS (an operating-system) edited in such a way that the given packages are globally available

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

(define* (nobody-like-user os username)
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
                 (group "nogroup")
                 (home-directory "/var/empty")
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

(define (activation os name gexp)
  "Return a copy of OS (an operating-system) in which GEXP
is run at activation time."
  (add-services
   os
   (simple-service name activation-service-type gexp)))

(define* (os/mkdir-p os path #:key mode (owner -1) (group -1))
  "Return a copy of OS (an operating system) in which there is a directory at
PATH, optionally chmoded to MODE and/or chowned to OWNER."
  (activation
   os
   (format #f "mkdir -p ~a" path)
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

(define* (ensure-file-existence os path #:key mode (owner -1) (group -1))
  "Return a copy os OS (an operating system) in which there is a file at PATH,
optionally chmoded to MODE and/or chowned to OWNER.

If the file already exists, its contents are left untouched, but it is chowned
and chmoded."
  (activation
   os
   (format #f "ensure the existence of ~a" path)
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
      (add-services @ (map (lambda (keyfile)
                             (simple-service
                              (format #f "ssh key ~a for user ~a" keyfile user)
                              openssh-service-type
                              `((,user ,(if (string? keyfile)
                                            (local-file keyfile)
                                            keyfile)))))
                           keys))))

(define* (http-reverse-proxy os #:key 
                             (from-host "localhost")
                             (from-port 80)
                             (to-host "localhost")
                             (to-port 8000)
                             (raw-content '())
                             (loc-conf-strings '()))
  "Return a copy of OS (an operating-system) edited in such a way that nginx is reverse-proxying the connections it receives at FROM-HOST:FROM-PORT to TO-HOST:TO-PORT."
  (add-services
   os
   (simple-service
    (format #f "http-reverse-proxy-~a:~a->~a:~a"
            from-host from-port to-host to-port)
    nginx-service-type
    (list (nginx-server-configuration
           (listen `(,(format #f "~a" from-port)))
           (server-name `(,from-host))
           (locations
            (list
             (nginx-location-configuration
              (uri "/")
              (body `(,(format #f "proxy_pass http://~a:~a;"
                               to-host to-port)
                      ,(format #f "error_log ~a.error.log error;" from-host)
                      ,(format #f "access_log ~a.access.log;" from-host)
                      ,@loc-conf-strings)))))
           (raw-content raw-content))))))

(define* (https-reverse-proxy os #:key
                              from-host
                              (fullchain-path #f)
                              (privkey-path #f)
                              (from-port 443)
                              (to-host "localhost")
                              (to-port 8000)
                              (raw-content '())
                              (loc-conf-strings '()))
  "Return a copy of OS (an operating-system) edited in such a way that nginx is reverse-proxying the https connections it receives at FROM-HOST:FROM-PORT to TO-HOST:TO-PORT.

Unless specified otherwise, ssl certs and key files are looked for in /etc/ssl/certs/FROM-HOST/fullchain.pem and /etc/ssl/private/FROM-HOST/privkey.pem, respectively."
  (let ((fullchain-path
         (or fullchain-path
             (string-append "/etc/ssl/certs/" from-host "/fullchain.pem")))
        (privkey-path
         (or privkey-path
             (string-append "/etc/ssl/private" from-host "/privkey.pem"))))
    (add-services
     os
     (simple-service
      (format #f "https-reverse-proxy-~a:~a->~a:~a"
              from-host from-port to-host to-port)
      nginx-service-type
      (list (nginx-server-configuration
             (listen `(,(format #f "~a ssl" from-port)))
             (server-name `(,from-host))
             (locations
              (list
               (nginx-location-configuration
                (uri "/")
                (body `(,(format #f "proxy_pass http://~a:~a;"
                                 to-host to-port)
                        ,(format #f "error_log ~a.error.log error;" from-host)
                        ,(format #f "access_log ~a.access.log;" from-host)
                        ,@loc-conf-strings)))))
             (raw-content raw-content)
             (ssl-certificate fullchain-path)
             (ssl-certificate-key privkey-path)))))))

(define* (http-static-content os #:key
                              from-host
                              (from-port 80)
                              (to-dir "/var/www")
                              (allow-dir-listing #f)
                              (raw-content '())
                              (loc-conf-strings '()))
  "Return a copy of OS (an operating-system) edited in such a way that nginx is serving static content from TO-DIR on FROM-HOST:FROM-PORT."
  (->
   os
   (add-services
    (simple-service
     (format #f "http-static-content-~a:~a->~a"
             from-host from-port to-dir)
     nginx-service-type
     (list (nginx-server-configuration
            (listen `(,(format #f "~a" from-port)))
            (server-name `(,from-host))
            (locations
             (list
              (nginx-location-configuration
               (uri "/")
               (body `(,(format #f "root ~a;" to-dir)
                       "index index.html;"
                       ,(format #f "error_log ~a.error.log error;" from-host)
                       ,(format #f "access_log ~a.access.log;" from-host)
                       ,(string-append "autoindex " (if allow-dir-listing "on" "off") ";")
                       ,@loc-conf-strings)))))
            (raw-content raw-content)))))
   (os/mkdir-p to-dir #:mode #o550 #:owner "nginx" #:group "nginx")))

(define* (https-static-content os #:key
                              from-host
                              (fullchain-path #f)
                              (privkey-path #f)
                              (from-port 443)
                              (to-dir "/var/www")
                              (allow-dir-listing #f)
                              (raw-content '())
                              (loc-conf-strings '()))
  "Return a copy of OS (an operating-system) edited in such a way that nginx is serving static content from TO-DIR on FROM-HOST:FROM-PORT.

Unless specified otherwise, ssl certs and key files are looked for in /etc/ssl/certs/FROM-HOST/fullchain.pem and /etc/ssl/private/FROM-HOST/privkey.pem, respectively."
  (let ((fullchain-path
         (or fullchain-path
             (string-append "/etc/ssl/certs/" from-host "/fullchain.pem")))
        (privkey-path
         (or privkey-path
             (string-append "/etc/ssl/private" from-host "/privkey.pem"))))
    (->
     os
     (add-services
      (simple-service
       (format #f "https-static-content:~a:~a->~a"
               from-host from-port to-dir)
       nginx-service-type
       (list (nginx-server-configuration
              (listen `(,(format #f "~a ssl" from-port)))
              (server-name `(,from-host))
              (locations
               (list
                (nginx-location-configuration
                 (uri "/")
                 (body `(,(format #f "root ~a;" to-dir)
                         "index index.html;"
                         ,(format #f "error_log ~a.error.log error;" from-host)
                         ,(format #f "access_log ~a.access.log;" from-host)
                         ,(string-append "autoindex " (if allow-dir-listing "on" "off") ";")
                         ,@loc-conf-strings)))))
              (raw-content raw-content)
              (ssl-certificate fullchain-path)
              (ssl-certificate-key privkey-path)))))
     (os/mkdir-p to-dir #:mode #o550 #:owner "nginx" #:group "nginx"))))

(define* (mumble os #:key
                 (welcome "Mumble Mumble")
                 (password "hunter2")
                 (fullchain-path #f)
                 (privkey-path #f)
                 (port 64738))
  "Return a copy of OS (an operating-system) edited in such a way that a mumble server is running."
  (add-services
   os
   (service mumble-server-service-type
            (mumble-server-configuration
             (welcome-text welcome)
             (port port)
             (server-password password)
             (ssl-cert fullchain-path)
             (ssl-key privkey-path)))))
