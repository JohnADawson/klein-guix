(define-module (beaver packages scheme-xyz)
  #:use-module (guix packages)
  #:use-module (guix build-system gerbil)
  #:use-module (beaver packages gerbil)
  #:use-module (beaver packages xlsxio)
  #:use-module (gnu packages base);FIXME for coreutils
  #:use-module (gnu packages curl)
  #:use-module (guix git-download)
  #:use-module ((guix licenses) #:prefix license:))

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
    (version "1.6.2")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://gitlab.com/edouardklein/denatting.git")
             (commit version)))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1d1kv13b8kp2xa3iyq08p9jl4cl22qpj0jqxw87jyjknn5lj5hpj"))))
    (native-inputs
     `(("curl" ,curl)));Needed to test the package
    (propagated-inputs
     `(("gerbil" ,gerbil)
       ("xlsxio" ,xlsxio)
       ("coreutils" ,coreutils);FIXME denatting needs the 'date' command line utility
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
