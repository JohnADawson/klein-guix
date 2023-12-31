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
  #:use-module (gnu system setuid)
  #:use-module (gnu packages tls)
  #:use-module (gnu packages linux)
  #:use-module (gnu packages admin)
  #:use-module (gnu packages version-control)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-9)
  #:use-module (srfi srfi-9 gnu)
  #:use-module (ice-9 match)
  #:use-module (beaver functional-services)
  #:use-module (beaver packages plan9)
  #:use-module (beaver packages unix)
  #:export (minimal-container
            very-minimal-container
            minimal-ovh
            openssh-root-key
            packages
            http-reverse-proxy
            %cert-fullchain
            %cert-privkey
            https-reverse-proxy
            http-static-content
            https-static-content
            mumble
            users
            groups
            os/mkdir-p
            os/file
            nobody-like-user
            ssh-user
            os/setuid
            os/setcap
            suc-private-channel
            suc-public-channel
            suc-dropbox-channel
            os/git
            os/hostname
            os/permaudit
            os/9mount
            os/mount.9p
            join-the-tilde-club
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

(define very-minimal-container
  (-> minimal-container
      (remove-service guix)))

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
        (packages
         (append
          (list (specification->package "nss-certs"))
          %base-packages))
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
      (add-service dhcp-client)))))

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

(define* (http-reverse-proxy os #:key 
                             (from-host "localhost")
                             (from-port 80)
                             (to-host "localhost")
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
                ,(format #f "error_log ~a.error.log error;" from-host)
                ,(format #f "access_log ~a.access.log;" from-host)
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
                              (to-host "localhost")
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
                       ,(format #f "error_log ~a.error.log error;" from-host)
                       ,(format #f "access_log ~a.access.log;" from-host)
                       ,@loc-conf-strings)))))
            (raw-content raw-content)
            (ssl-certificate fullchain-path)
            (ssl-certificate-key privkey-path))))))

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
                      ,(format #f "error_log ~a.error.log error;" from-host)
                      ,(format #f "access_log ~a.access.log;" from-host)
                      ,(string-append "autoindex " (if allow-dir-listing "on" "off") ";")
                      ,@loc-conf-strings)))))
           (raw-content raw-content))))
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
                        ,(format #f "error_log ~a.error.log error;" from-host)
                        ,(format #f "access_log ~a.access.log;" from-host)
                        ,(string-append "autoindex " (if allow-dir-listing "on" "off") ";")
                        ,@loc-conf-strings)))))
             (raw-content raw-content)
             (ssl-certificate fullchain-path)
             (ssl-certificate-key privkey-path))))
     (os/mkdir-p to-dir #:mode #o550 #:owner "nginx" #:group "nginx"))))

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
copied to /run/setuid-programs owned by OWNER:GROUP, with base mode MODE and has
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
                         (let ([target (string-append "/run/setuid-programs"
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
copied to /run/setuid-programs owned by OWNER:GROUP, with mode MODE and has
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
                         (let ([target (string-append "/run/setuid-programs"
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

(define (os/git os)
    "Return a copy of OS (an operating-system) edited in such a way that a user
and group named git exist. Anybody can log is as git through SSH, with no
password or keys.  If everything works right, git should be quite
powerless (no shell, no port forward, etc.), and should only be able to be
used to access git repositories on the os through ssh."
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
                    #:group "users")
        (modify-service openssh
         (password-authentication? #f)
         (allow-empty-passwords? #t)
         (extra-content "
Match User git
    PasswordAuthentication yes
    AuthenticationMethods none
    PermitEmptyPasswords yes
    AllowAgentForwarding no
    AllowTcpForwarding no
    PermitTunnel no
    X11Forwarding no
"))
        ;; As a workaround for this bug: https://issues.guix.gnu.org/64648 we
        ;; provide anonymou git:// access as well, for all repos in /srv/git.
        ;; This is far from ideal. I would like to use SSH only.
        (extend-service
         shepherd-root
         (list (shepherd-service
                (documentation "Run the git-daemon.")
                (requirement '(networking))
                (provision '(git-daemon))
                (start #~(make-forkexec-constructor
                          (list #$(file-append
                                   git
                                   "/bin/git") "daemon" "--base-path=/srv/git" "--export-all")
                          #:user "git"
                          #:group "git"
                          #:log-file "/var/log/git-daemon.log"))
                (stop #~(make-kill-destructor)))))))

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

