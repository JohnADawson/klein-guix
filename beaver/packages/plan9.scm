(define-module (beaver packages plan9)
  #:use-module (guix build-system gnu)
  #:use-module (guix git-download)
  #:use-module (gnu system)
  #:use-module (gnu system setuid)
  #:use-module (gnu services)
  #:use-module (gnu system shadow)
  #:use-module (guix records)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module (ice-9 match)
  #:use-module (guix utils)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages base)
  #:use-module (gnu packages python-xyz)
  #:use-module (gnu packages readline)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages perl)
  #:use-module (gnu packages xorg)
  #:export (sucf))

(define-public plan9port
  (let ((revision "1")
        (commit "e2a141ae0952c2d28a9f500bb9da6dc72e57be3c"))
    (package
      (name "plan9port")
      (version (git-version "20230123" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "https://github.com/9fans/plan9port")
               (commit commit)))
         (file-name (git-file-name name version))
         (sha256
          (base32 "1pl2b1f4j6zrrilmvx57nwk06hx3rf0sr41drcppqdai1g4c8f3m"))))
      (build-system gnu-build-system)
      (arguments
       `(#:tests? #f                    ; no tests
         #:phases
         (modify-phases %standard-phases
           (delete 'configure)          ; no configure script
           (delete 'build)  ; Install and build are easier to run together, in the final dir.
           (replace 'install            ; no install target
             (lambda* (#:key outputs #:allow-other-keys)
               (let* ((out (assoc-ref outputs "out"))
                      (plan9 (string-append out "/plan9")))
                 (copy-recursively "." plan9)
                 (with-directory-excursion plan9
                   (invoke "./INSTALL" "-r" plan9)
                   (symlink (string-append plan9 "/bin") "../bin")
                   (mkdir-p "../share")
                   (symlink (string-append plan9 "/font") "../share/fonts")
                   (symlink (string-append plan9 "/include") "../include")
                   (symlink (string-append plan9 "/lib") "../lib")
                   (symlink (string-append plan9 "/man") "../share/man"))))))))
      (inputs
       (list which perl))
        ;libx11 libxt))
      (synopsis "A port of many Plan 9 libraries and programs to Unix.")
      (home-page "https://9fans.github.io/plan9port/")
      (description
       "Plan 9 from User Space (aka plan9port) is a port of many Plan 9 programs from their native Plan 9 environment to Unix-like operating systems.")
      (license license:expat))))

(define-public suc
  (let ((revision "2")
        (commit "e8ae78c1f0f42244794c5e649991a5c683e18765"))
    (package
      (name "suc")
      (version (git-version "20230411" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "https://gitlab.com/edouardklein/suc")
               (commit commit)))
         (file-name (git-file-name name version))
         (sha256
          (base32 "0azdw0yz1j7xn4z930ixzh7njjlwfp1hrkvpad8097rj7jznz34z"))))
      (build-system gnu-build-system)
      (arguments
       `(#:tests? #f                    ; no tests
         #:phases
         (modify-phases %standard-phases
           (replace 'configure          ; no configure script but taking this opportunity to replace the hard coded path to suc.sh
             (lambda* (#:key inputs outputs #:allow-other-keys)
               (let* ((out (assoc-ref outputs "out"))
                      (bin (string-append out "/bin"))
                      (bash (assoc-ref inputs "bash-minimal"))
                      (coreutils (assoc-ref inputs "coreutils")))
                 (substitute* "suc_wrapper.c"
                   (("/usr/bin/suc.sh")
                    (string-append bin "/suc.sh"))
                   (("/bin/bash")
                    (string-append bash "/bin/bash")))
                 (substitute* "suc.sh"
                   (("/usr/bin/true")
                    (string-append coreutils "/bin/true"))
                   (("/usr/bin/echo")
                    (string-append coreutils "/bin/echo"))
                   (("/usr/bin/date")
                    (string-append coreutils "/bin/date"))
                   (("/usr/bin/id")
                    (string-append coreutils "/bin/id"))))))
           (replace 'install            ; no install target
             (lambda* (#:key outputs #:allow-other-keys)
               (let* ((out (assoc-ref outputs "out"))
                      (bin (string-append out "/bin")))
                 ;; Those chmod won't be respected in the store anyway
                 ;; (the store is read-only, and you can't setuid a binary in it)
                 ;; but this is the spirit of upstream's makefile target "install"
                 (chmod "suc.sh" #o644)
                 (install-file "suc.sh" bin)
                 (chmod "usuc" #o755)
                 (install-file "usuc" bin)
                 (chmod "suc" #o4755)
                 (install-file "suc" bin)))))))
      (propagated-inputs
       (list rlwrap python-pygments))
      (inputs
       (list bash-minimal coreutils))
        ;which perl))
        ;libx11 libxt))
      (synopsis "The Simple Unix Chat")
      (home-page "https://gitlab.com/edouardklein/suc")
      (description
       "SUC is the simplest implementation of a chat system, relying on the kernel for authentication, access control, and synchronization.

The core is basically a few lines of bash.")
      (license license:expat))))

(define-record-type* <suc-configuration>
  suc-configuration make-suc-configuration
  suc-configuation?
  (user          suc-configuration-user
                 (default "suc"))         ;string
  (group         suc-configuration-group         ;string
                 (default "suc"))
  (chat-dir      suc-configuration-chat-dir   ; path
                 (default "/var/lib/suc/")))

(define suc-activation
  (match-lambda
   (($ <suc-configuration> user group chat-dir)
    (with-imported-modules '((guix build utils))
      #~(begin
          (use-modules (guix build utils))
          (mkdir-p #$chat-dir)
          (chown #$chat-dir (passwd:uid (getpwnam #$user)) (group:gid (getgrnam #$group))))))))

(define suc-account
  (match-lambda
   (($ <suc-configuration> user group chat-dir)
    (list
     (user-group
      (name group))
     (user-account
      (name user)
      (group group))))))

(define suc-service-type
  (service-type (name 'suc)
                (extensions
                 (list
                  (service-extension account-service-type
                                     suc-account)
                  (service-extension activation-service-type
                                     suc-activation)
                  (service-extension profile-service-type
                                     (const (list suc)))))
                (default-value (suc-configuration))
                (description "Create user, group, dirs, and setuid binaries needed by suc")))

(define* (sucf os #:key
              (user "suc")
              (group "suc")
              (chat-dir "/var/lib/suc/"))
  (operating-system
    (inherit os)
    (services
     (cons (service suc-service-type
                    (suc-configuration
                     (user user)
                     (group group)
                     (chat-dir chat-dir)))
           (operating-system-user-services os)))
     (setuid-programs
      (cons (setuid-program (program (file-append suc "/bin/suc"))
;; Does not work: "ERROR: In procedure getpw:
;; In procedure getpw: entry not found"
;; Despite the user "suc" existing in /etc/passwd
;;                            (user "suc")
                            )
            (operating-system-setuid-programs os)))
))
