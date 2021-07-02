(define-module (beaver packages scheme-xyz)
  #:use-module (gnu)
  #:use-module (srfi srfi-9)
  #:use-module (srfi srfi-9 gnu)
  #:use-module (guix packages)
  #:use-module (guix build-system gerbil)
  #:use-module (beaver packages gerbil)
  #:use-module (beaver packages xlsxio)
  #:use-module (gnu packages base);FIXME for coreutils
  #:use-module (gnu packages curl)
  #:use-module (gnu packages statistics)
  #:use-module (guix git-download)
  #:use-module (guix records)
  #:use-module (guix modules)
  #:use-module (ice-9 match)
  #:use-module (gnu services)
  #:use-module (gnu services shepherd)
  #:use-module (gnu system shadow)
  #:use-module ((guix licenses) #:prefix license:)
  #:export (denatting-webapp))

(define-public gerbil-srfi-54
  (package
    (name "gerbil-srfi-54")
    (version "git")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/hckiang/srfi-54")
             (commit "master")))
       (file-name (git-file-name name version))
       (sha256
        (base32 "0k1ddfhvbmf9njxm1ybs61n9kpzjvha2j63mf756r7b3x5rk51b0"))))
    (build-system gerbil-build-system)
    (synopsis "SRFI-54 for Gerbil Scheme")
    (description "This SRFI introduces the CAT procedure that converts any object
to a string.  It takes one object as the first argument and accepts a variable
number of optional arguments, unlike the procedure called FORMAT.")
    (home-page "https://github.com/hckiang/srfi-54")
    (license license:lgpl3)))

(define-public gerbil-denatting
  (package
    (name "gerbil-denatting")
    (version "1.10.3")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://gitlab.com/edouardklein/denatting.git")
             (commit version)))
       (file-name (git-file-name name version))
       (sha256
        (base32 "13d19cnhsqknpwnqwdsrjbxppgzmng68yicrnffd8wh3w7jqxksp"))))
    (native-inputs
     `(("curl" ,curl)));Needed to test the package
    (propagated-inputs
     `(("gerbil" ,gerbil)
       ("xlsxio" ,xlsxio)
       ("libxls" ,libxls)
       ("tzdata" ,tzdata);FIXME denatting needs the 'date' command line utility
       ("gerbil-srfi-54" ,gerbil-srfi-54)))
    (build-system gerbil-build-system)
    (arguments
     `(#:phases
       (modify-phases %standard-phases
         (add-after 'wrap 'rewrap ;Allow denat to find xlsxio's shared object
           ; and the correct timezone information
           (lambda* (#:key inputs outputs #:allow-other-keys)
             (let ((denat (string-append (assoc-ref outputs "out") "/bin/denat"))
                   (xlsxio (string-append (assoc-ref inputs "xlsxio") "/lib"))
                   (tzdir (string-append (assoc-ref inputs "tzdata")
                                         "/share/zoneinfo")))
               (wrap-program denat
                 `("LD_LIBRARY_PATH" = (,xlsxio))
                 `("TZDIR" = (,tzdir))))))
         (add-after 'rewrap 'check
           (lambda* (#:key inputs outputs #:allow-other-keys)
             (let ((bin (string-append (assoc-ref outputs "out") "/bin/")))
               (setenv "PATH" (string-append bin ":" (getenv "PATH")))
               (invoke "make" "test")))))))
    (synopsis "Find who is hiding behind a mobile IPv4")
    (description "Denatting is a Europol-backed project whose goal is to allow
investigators in participating countries to discover which Internet Service Provider
(ISP) client is responsible for a set of network events as reported by content
providers within the legal framework of a judicial investigation.")
    (home-page "https://gitlab.com/edouardklein/denatting")
    (license license:agpl3+)))


(define* (denatting-webapp os #:key
                           (user "denatting")
                           (group "denatting")
                           (port 8000)
                           (log-file "/var/log/denatting/denatting.log"))
  (define-record-type* <denatting-configuration>
    denatting-configuration make-denatting-configuration
    denatting-configuation?
    (user          denatting-configuration-user
                   (default "denatting"))         ;string
    (group         denatting-configuration-group         ;string
                   (default "denatting"))
    (log-file      denatting-log-file ;path
                   (default "/var/log/denatting/denatting.log"))
    (port          denatting-port ;string
                   (default "8000")))

  (define denatting-shepherd
    (match-lambda
     (($ <denatting-configuration> user group log-file port)
      (with-imported-modules (source-module-closure
                              '((guix build utils)
                                (gnu build shepherd)
                                (gnu system file-systems)))
        (list (shepherd-service
               (provision '(denatting))
               (requirement '(user-processes networking))
               (documentation (string-append "Run the denatting web server"))
               (auto-start? #t)
               (start #~(begin
                          (use-modules (guix build utils)
                                       (gnu build shepherd)
                                       (gnu system file-systems))
                          (make-forkexec-constructor/container
                           '(#$(file-append gerbil-denatting "/bin/denat") "--port" #$port)
                           #:log-file #$log-file
                           #:user #$user
                           #:group #$group
                           )))
               (stop #~(make-kill-destructor))))))))

  (define denatting-activation
    (match-lambda
     (($ <denatting-configuration> user group log-file port)
      (with-imported-modules '((guix build utils))
        #~(begin
            (use-modules (guix build utils))
            (let ((log-dir  (dirname #$log-file)))
              (mkdir-p log-dir)
              (chown log-dir (passwd:uid (getpwnam #$user)) (group:gid (getgrnam #$group)))))))))

  (define denatting-account
    (match-lambda
     (($ <denatting-configuration> user group log-file port)
      (list
       (user-group
        (name group))
       (user-account
        (name user)
        (group group))))))

  (define denatting-service-type
    (service-type (name 'denatting)
                  (extensions
                   (list (service-extension shepherd-root-service-type
                                            denatting-shepherd)
                         (service-extension activation-service-type
                                            denatting-activation)
                         (service-extension account-service-type
                                            denatting-account)
                         (service-extension profile-service-type
                                            (const (list gerbil-denatting)))))
                  (default-value (denatting-configuration))
                  (description "Run the denatting web application.")))
  (set-fields os
              ((operating-system-user-services) (cons (service denatting-service-type
                                                               (denatting-configuration
                                                                (user user)
                                                                (group group)
                                                                (log-file log-file)
                                                                (port (format #f "~a" port))))
                                                      (operating-system-user-services os)))))
