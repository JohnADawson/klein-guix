(define-module (beaver packages lisp-xyz)
  #:use-module (gnu packages gl)
  #:use-module (gnu packages lisp)
  #:use-module (gnu packages lisp-xyz)
  #:use-module (guix build-system asdf)
  #:use-module (guix gexp)
  #:use-module (guix git-download)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (guix packages)
  #:use-module (guix utils))

(define-public sbcl-qua
  (let ((commit "1e64d867feb152b1c49447639579aa75211b3d48")
        (revision "0"))
    (package
      (name "sbcl-qua")
      (version (git-version "0.0.0" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "https://github.com/hahahahaman/qua")
               (commit commit)))
         (file-name (git-file-name "cl-qua" version))
         (sha256
          (base32 "1jc2w0bmg7ijvhypqibpbifs31n46ch0l8q78b7120mcq23wicai"))))
      (build-system asdf-build-system/sbcl)
      (inputs
       (list sbcl-alexandria
             sbcl-iterate))
      (home-page "https://github.com/hahahahaman/qua")
      (synopsis "Entity component system for Common Lisp")
      (description
       "Qua is an experimental entity component system for Common Lisp.")
      ;; Upstream declares this as "licenceless Rider" in qua.asd and does
      ;; not ship a dedicated license file.
      (license (license:non-copyleft #f "See qua.asd")))))

(define-public sbcl-defenum
  (let ((commit "893dbdca4a76342ae24dcd73aacede79a2ccd159")
        (revision "0"))
    (package
      (name "sbcl-defenum")
      (version (git-version "0.0.0" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "https://git.code.sf.net/p/defenum/code")
               (commit commit)))
         (file-name (git-file-name "cl-defenum" version))
         (sha256
          (base32 "1h6wqdca9f0scwm9qsnhh9hsqsr2cnk9p3qhsjk3gh1p6ah6bd3c"))))
      (build-system asdf-build-system/sbcl)
      (home-page "https://defenum.sourceforge.net/")
      (synopsis "Enumerated types for Common Lisp")
      (description
       "DEFENUM provides C++ and Java style enumerated types for Common Lisp.")
      (license license:bsd-2))))

(define-public sbcl-turtle-geometry
  (let ((commit "2661956a23987b07099c26eacf948f35ab8d46ed")
        (revision "1"))
    (package
      (name "sbcl-turtle-geometry")
      (version (git-version "0.0.0" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "https://github.com/edouardklein/turtle-geometry")
               (commit commit)))
         (file-name (git-file-name "turtle-geometry" version))
         (sha256
          (base32 "16zv4k0yqyssp6f04dmsa8b1mrv8k45z837xkgicigzf0nldjjzc"))))
      (build-system asdf-build-system/sbcl)
      (arguments
       (list
        #:tests? #f
        #:phases
        #~(modify-phases %standard-phases
            (add-after 'unpack 'muffle-compile-warnings
              (lambda _
                (substitute* "turtle-geometry.asd"
                  ((":license \"MIT\"")
                   (string-append
                    ":license \"MIT\"\n"
                    "  :around-compile (lambda (thunk)\n"
                    "                    (handler-bind ((warning #'muffle-warning))\n"
                    "                      (funcall thunk)))"))))))))
      (inputs
       (list sbcl-alexandria
             sbcl-bordeaux-threads
             sbcl-cl-fad
             sbcl-cl-opengl
             sbcl-defenum
             sbcl-glkit
             sbcl-iterate
             sbcl-qua
             sbcl-sdl2
             sbcl-sdl2-ttf
             sbcl-sdl2kit
             sbcl-trivial-garbage
             sbcl-trivial-main-thread))
      (home-page "https://github.com/edouardklein/turtle-geometry")
      (synopsis "Logo-inspired turtle geometry in Common Lisp")
      (description
       "Turtle Geometry provides Logo-inspired turtle drawing functionality in
Common Lisp using SDL2 and OpenGL.")
      (license license:expat))))
