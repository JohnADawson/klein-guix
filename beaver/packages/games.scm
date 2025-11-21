(define-module (beaver packages games)
  #:use-module (guix packages)
  #:use-module (guix git-download)
  #:use-module (guix gexp)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (guix build-system cmake)
  #:use-module (gnu packages audio)
  #:use-module (gnu packages fontutils)
  #:use-module (gnu packages maths)
  #:use-module (gnu packages pkg-config)
  #:use-module (gnu packages sdl)
  #:use-module (gnu packages xiph))

(define-public serious-proton
  (let* ((commit "49dc33ad0a40d8858db29e2c2052b67d7959591a")
         (revision "0")
         (basis-commit "77b7df8e5df3532a42ef3c76de0c14cc005d0f65")
         (basis-origin
           (origin
             (method git-fetch)
             (uri (git-reference
                   (url "https://github.com/BinomialLLC/basis_universal")
                   (commit basis-commit)))
             (file-name (git-file-name "basis-universal" basis-commit))
             (sha256
              (base32 "0klis7k102kwza742zn4ms8ss7p0fq455m16h74631d7yjmz7jfs")))))
    (package
      (name "serious-proton")
      (version (git-version "0" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "https://github.com/daid/SeriousProton")
               (commit commit)))
         (file-name (git-file-name name version))
         (sha256
          (base32 "095rhwzkfml5sspnxbmjj201pjr7bnj40p4nid2w5vw04f0x1fn4"))))
      (build-system cmake-build-system)
      (arguments
       (list
         #:configure-flags
         #~(list "-DWITH_GLM=system"
                 "-DWITH_FREETYPE2=system"
                 "-DWITH_OPUS=system")
         #:phases #~(modify-phases %standard-phases
                      (add-after 'unpack 'use-system-basis
                        (lambda* (#:key inputs #:allow-other-keys)
                          (let ((basis (assoc-ref inputs "basis-universal-source")))
                            ;; Skip FetchContent and point to the provided source tree.
                            (substitute* "libs/basis_universal/CMakeLists.txt"
                              (("FetchContent_GetProperties\\(basis\\)")
                               (string-append
                                "set(basis_SOURCE_DIR \"" basis "\")\n"
                                "set(basis_BINARY_DIR \"${CMAKE_BINARY_DIR}/externals/basis\")\n"
                                "set(basis_POPULATED FALSE)\n"
                                "FetchContent_GetProperties(basis)")))
                            (substitute* "libs/basis_universal/CMakeLists.txt"
                              (("FetchContent_Populate\\(basis\\)") "# Fetch disabled")))))
                      (replace 'check (lambda _ #t)))))
      (native-inputs
       `(("pkg-config" ,pkg-config)
         ("basis-universal-source" ,basis-origin)))
      (inputs (list sdl2 glm freetype opus))
      (home-page "https://github.com/daid/SeriousProton")
      (synopsis "C++17 game engine used by EmptyEpsilon")
      (description
       "SeriousProton is a C++17 game engine built on SDL2 that provides
rendering, audio, networking, scripting, and physics components.  It is used
by the EmptyEpsilon game and can be embedded into other CMake projects.")
      (license license:expat))))
