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
  #:use-module (gnu packages xorg))

(define-public suc
  (let ((revision "3")
        (commit "46ca8c374db338149fe6a82082f7fab7d067d717"))
    (package
      (name "suc")
      (version (git-version "20230719" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "https://gitlab.com/edouardklein/suc")
               (commit commit)))
         (file-name (git-file-name name version))
         (sha256
          (base32 "08m74k4y5zql9m1ff12x6x7pigg7irc0is7xzj950rfn7f0kncz5"))))
      (build-system gnu-build-system)
      (arguments
       `(#:tests? #f                    ; no tests
         #:phases
         (modify-phases %standard-phases
           (add-after
               'configure
               'fix-path ; replace the hard coded path to suc.sh
               (lambda* (#:key inputs outputs #:allow-other-keys)
                 (let* ((out (assoc-ref outputs "out"))
                        (bin (string-append out "/bin")))
                   (substitute* "suc_wrapper.c"
                     (("/usr/bin/suc.sh")
                      (string-append bin "/suc.sh"))))))
           (replace 'install
             (lambda* (#:key outputs #:allow-other-keys)
               (let* ((out (assoc-ref outputs "out"))
                      (bin (string-append out "/bin")))
                 ;; Those chmod won't be respected in the store anyway
                 ;; (the store is read-only, and you can't setuid a binary in it)
                 ;; but this is the spirit of upstream's makefile target "install"
                 (chmod "suc.sh" #o644)
                 (install-file "suc.sh" bin)
                 (chmod "usuc" #o754)
                 (install-file "usuc" bin)
                 (chmod "suc" #o4754)
                 (install-file "suc" bin)))))))
      (propagated-inputs
       (list rlwrap python-pygments))
      (native-inputs
       (list which))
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
