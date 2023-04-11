(define-module (beaver packages plan9)
  #:use-module (guix build-system gnu)
  #:use-module (guix git-download)
  #:use-module (guix packages)
  #:use-module (guix utils)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages base)
  #:use-module (gnu packages perl)
  #:use-module (gnu packages xorg))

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
