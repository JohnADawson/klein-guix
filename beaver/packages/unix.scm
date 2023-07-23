(define-module (beaver packages unix)
  #:use-module (guix build-system gnu)
  #:use-module (guix git)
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
  #:use-module (gnu packages emacs)
  #:use-module (gnu packages admin)
  #:use-module (gnu packages xorg))

(define-public permaudit
  (let ((revision "1")
        (commit "5bec3a0cb6de511f05e63d26a0b404db6f38dd1f"))
    (package
      (name "permaudit")
      (version (git-version "20230714" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "git://the-dam.org/permaudit")
            (commit commit)))
         (file-name (git-file-name name version))
         (sha256
          (base32 "1b9s4zmch4vsx92birchwvzla9nws4fg4i9y017k7nda2kznvk6a"))))
      (build-system gnu-build-system)
      (arguments
       `(#:tests? #f                    ; no tests
         #:phases
         (modify-phases %standard-phases
          (add-after 'configure 'fix-path ;; replace the hard coded path to
                                          ;; permaudit.sh
            (lambda* (#:key inputs outputs #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (bin (string-append out "/bin")))
                (substitute* "permaudit_wrapper.c"
                  (("/usr/bin/permaudit.sh")
                   (string-append bin "/permaudit.sh"))))))
           (replace 'install            ; no install target
             (lambda* (#:key outputs #:allow-other-keys)
               (let* ((out (assoc-ref outputs "out"))
                      (bin (string-append out "/bin")))
                 ;; Those chmod won't be respected in the store anyway
                 ;; (the store is read-only, and you can't setuid a binary in it)
                 ;; but this is the spirit of upstream's makefile target "install"
                 (chmod "permaudit.sh" #o644)
                 (install-file "permaudit.sh" bin)
                 (chmod "permaudit" #o4754)
                 (install-file "permaudit" bin)
                 (mkdir-p (string-append out "/share/man/man1/"))
                 (copy-file "permaudit.1.man" (string-append out "/share/man/man1/permaudit.1"))))))))
      (inputs
       (list bash-minimal coreutils findutils sudo))
      (native-inputs
       (list emacs ;; org->man conversion
             which))
      (synopsis "Permission audit tool")
      (home-page "https://the-dam.org/docs/explanations/permaudit.html")
      (description
       "Permaudit lets you see who can read or write on the specified directory.")
      (license license:agpl3+))))
