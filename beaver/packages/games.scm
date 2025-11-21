(define-module (beaver packages games)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (guix git-download)
  #:use-module (guix gexp)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (guix build-system cmake)
  #:use-module (gnu packages audio)
  #:use-module (gnu packages gl)
  #:use-module (gnu packages fontutils)
  #:use-module (gnu packages graphics)
  #:use-module (gnu packages maths)
  #:use-module (gnu packages python)
  #:use-module (gnu packages pkg-config)
  #:use-module (gnu packages sdl)
  #:use-module (gnu packages xiph))

(define serious-proton-basis-origin
  (let ((commit "77b7df8e5df3532a42ef3c76de0c14cc005d0f65"))
    (origin
      (method git-fetch)
      (uri (git-reference
            (url "https://github.com/BinomialLLC/basis_universal")
            (commit commit)))
      (file-name (git-file-name "basis-universal" commit))
      (sha256
       (base32 "0klis7k102kwza742zn4ms8ss7p0fq455m16h74631d7yjmz7jfs")))))

(define-public serious-proton
  (let* ((commit "49dc33ad0a40d8858db29e2c2052b67d7959591a")
         (revision "0")
         (basis-origin serious-proton-basis-origin))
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

(define-public meshoptimizer
  (package
    (name "meshoptimizer")
    (version "0.25")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/zeux/meshoptimizer")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1j1iwys6p5ymj287q0l0rix2bs18b4mi7dwpj97dw06yp5gnmkb9"))))
    (build-system cmake-build-system)
    (arguments (list #:tests? #f)) ; no upstream tests
    (home-page "https://github.com/zeux/meshoptimizer")
    (synopsis "Mesh optimization library for faster rendering")
    (description
     "Meshoptimizer provides algorithms to optimize triangle meshes for faster
GPU rendering, along with tools to reduce mesh complexity and storage size.")
    (license license:expat)))

(define-public emptyepsilon
  (let* ((commit "8bbe6325df6a33baf1691e9f7d6e50a1f0db1d24")
         (revision "0"))
    (package
      (name "emptyepsilon")
      (version (git-version "2025.06.27PR" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "https://github.com/daid/EmptyEpsilon")
               (commit commit)))
         (file-name (git-file-name name version))
         (sha256
          (base32 "1llhaxgj21618g1fcpphnm2djqvjld5n4f1vpgx76samvi7c2a9g"))))
      (build-system cmake-build-system)
      (arguments
       (list
        #:tests? #f                     ; no upstream tests
        #:configure-flags
        #~(let ((sp-dir (or (getenv "SERIOUS_PROTON_DIR")
                             (string-append (getcwd) "/SeriousProton"))))
            (list (string-append "-DSERIOUS_PROTON_DIR=" sp-dir)
                  "-DWITH_DISCORD=OFF"
                  "-DWITH_GLM=system"
                  "-DWITH_OPUS=system"
                  "-DWITH_FREETYPE2=system"))
        #:phases
        #~(modify-phases %standard-phases
            (add-after 'unpack 'prepare-serious-proton
              (lambda* (#:key inputs #:allow-other-keys)
                (use-modules (guix build utils))
                (let* ((sp-dir (string-append (getcwd) "/SeriousProton"))
                       (sp-src (assoc-ref inputs "serious-proton-source"))
                       (basis (assoc-ref inputs "basis-universal-source")))
                  (copy-recursively sp-src sp-dir)
                  ;; Point SeriousProton's bundled basis_universal CMakeLists
                  ;; at the provided source tree to avoid network downloads.
                  (substitute* (string-append sp-dir "/libs/basis_universal/CMakeLists.txt")
                    (("FetchContent_GetProperties\\(basis\\)")
                     (string-append
                      "set(basis_SOURCE_DIR \"" basis "\")\n"
                      "set(basis_BINARY_DIR \"${CMAKE_BINARY_DIR}/externals/basis\")\n"
                      "set(basis_POPULATED FALSE)\n"
                      "FetchContent_GetProperties(basis)"))
                    (("FetchContent_Populate\\(basis\\)")
                     "# Fetch disabled"))
                  ;; Disallow upstream LTO flags so we can use the standard
                  ;; binutils wrappers.
                  (substitute* (string-append sp-dir "/CMakeLists.txt")
                    (("-flto") ""))
                  (let ((root-link (string-append (dirname (getcwd)) "/SeriousProton")))
                    (when (file-exists? root-link)
                      (delete-file-recursively root-link))
                    (symlink sp-dir root-link))
                  (setenv "SERIOUS_PROTON_DIR" sp-dir)
                  #t)))
            (add-after 'prepare-serious-proton 'use-system-meshoptimizer
              (lambda _
                (invoke "python3" "-c"
                        (string-append
                         "from pathlib import Path\n"
                         "import sys\n"
                         "p = Path('CMakeLists.txt')\n"
                         "text = p.read_text()\n"
                         "start = text.find('# Meshoptimizer')\n"
                         "marker = '\\nset(GUI_LIB_SOURCES'\n"
                         "end = text.find(marker, start)\n"
                         "if start == -1 or end == -1:\n"
                         "    sys.exit('meshoptimizer block not found')\n"
                         "new = '''# Meshoptimizer\\n"
                         "find_package(meshoptimizer CONFIG REQUIRED)\\n"
                         "if(TARGET meshoptimizer::meshoptimizer)\\n"
                         "  add_library(meshoptimizer ALIAS meshoptimizer::meshoptimizer)\\n"
                         "endif()\\n\\n'''\n"
                         "result = text[:start] + new + text[end+1:]\n"
                         "p.write_text(result)\n"))
                #t))
            (add-before 'configure 'set-cmake-binutils
              (lambda* (#:key inputs #:allow-other-keys)
                (use-modules (guix build utils))
                (let ((gcc-ar (search-input-file inputs "/bin/gcc-ar"))
                      (gcc-ranlib (search-input-file inputs "/bin/gcc-ranlib"))
                      (gcc-nm (search-input-file inputs "/bin/gcc-nm")))
                  (for-each (lambda (pair) (apply setenv pair))
                            `(("AR" ,gcc-ar)
                              ("RANLIB" ,gcc-ranlib)
                              ("NM" ,gcc-nm)
                              ("CMAKE_AR" ,gcc-ar)
                              ("CMAKE_RANLIB" ,gcc-ranlib)
                              ("CMAKE_NM" ,gcc-nm))))
                #t)))))
      (native-inputs
       (list (list "pkg-config" pkg-config)
             (list "python" python)))
      (inputs
       (list (list "freetype" freetype)
             (list "glm" glm)
             (list "mesa" mesa)
             (list "meshoptimizer" meshoptimizer)
             (list "opus" opus)
             (list "sdl2" sdl2)
             (list "basis-universal-source" serious-proton-basis-origin)
             (list "serious-proton-source" (package-source serious-proton))))
      (home-page "https://emptyepsilon.org")
      (synopsis "Open-source spaceship bridge simulator")
      (description
       "EmptyEpsilon is an open-source spaceship bridge simulator where the
players assume the roles of a starship crew, working together to operate the
ship and complete objectives.  It supports multi-station play and scripting
of missions and scenarios.")
      (license license:gpl2+))))
