(define-module (beaver packages games)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (guix git-download)
  #:use-module (guix gexp)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (guix build-system gnu)
  #:use-module (guix build-system copy)
  #:use-module (guix build-system trivial)
  #:use-module (guix build-system cmake)
  #:use-module (gnu packages autotools)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages base)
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

(define-public basiliskII
  (let ((commit "e596e21583e488d8997f71e3b8509eb51792977e")
        (revision "0"))
    (package
      (name "basiliskII")
      (version (git-version "1.0" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "https://github.com/kanjitalk755/macemu")
               (commit commit)))
         (file-name (git-file-name name version))
         (sha256
          (base32 "1ixbcafgd1j138067ag4f9l49l72gxkk3gf18mk2y18w6lhpq580"))))
      (build-system gnu-build-system)
      (arguments
       (list
        #:tests? #f
        #:configure-flags
        #~(list "--with-gtk=no"
                "--with-esd=no"
                "--without-libvhd"
                "--without-vdeplug"
                "--disable-jit-compiler")
        #:phases
        #~(modify-phases %standard-phases
            (add-after 'unpack 'enter-unix-build-dir
              (lambda _
                (chdir "BasiliskII/src/Unix")))
            (add-after 'enter-unix-build-dir 'patch-autogen
              (lambda _
                (substitute* "autogen.sh"
                  (("./configure \"\\$@\"")
                   "sh ./configure \"$@\""))))
            (add-after 'patch-autogen 'patch-scsi-header
              (lambda _
                ;; linux/../scsi/sg.h does not exist in Guix sysroots.
                (substitute* "Linux/scsi_linux.cpp"
                  (("<linux/\\.\\./scsi/sg\\.h>")
                   "<scsi/sg.h>"))))
            (delete 'bootstrap)
            (replace 'configure
              (lambda* (#:key outputs configure-flags #:allow-other-keys)
                (let ((out (assoc-ref outputs "out")))
                  (setenv "CONFIG_SHELL" (which "sh"))
                  (setenv "SHELL" (which "sh"))
                  (apply invoke "sh" "./autogen.sh"
                         (append (list (string-append "--prefix=" out))
                                 configure-flags))))))))
      (native-inputs
       (list autoconf automake pkg-config))
      (inputs (list sdl2))
      (home-page "https://github.com/kanjitalk755/macemu")
      (synopsis "Open-source 68k Macintosh emulator")
      (description
       "Basilisk II is an open-source 68k Macintosh emulator that can run
classic Mac OS releases on modern systems.  It requires a compatible ROM image
provided by the user.")
      (license license:gpl2+))))

(define-public basiliskII-system7-image
  (package
    (name "basiliskII-system7-image")
    (version "7.5.3")
    (source
     (origin
       (method url-fetch)
       (uri "https://archive.org/download/AppleMacintoshSystem753/System7_5_3.img")
       (sha256
        (base32 "11zc6ci95m0c66ywic9699h7g7sqmq00bd60fqs4qihdb5p9fw3s"))))
    (build-system copy-build-system)
    (arguments
     (list #:install-plan
           #~'(("System7_5_3.img" "share/basiliskII/System7_5_3.img"))))
    (home-page "https://archive.org/details/AppleMacintoshSystem753")
    (synopsis "Disk image for Macintosh System 7.5.3")
    (description
     "This package provides the System 7.5.3 Macintosh disk image in the
store, for use with Basilisk II.")
    (license #f)))

(define-public basiliskII-rom-quadra-centris-610-650-800
  (package
    (name "basiliskII-rom-quadra-centris-610-650-800")
    (version "1993-02")
    (source
     (origin
       (method url-fetch)
       (uri "https://archive.org/download/macroms/Mac_ROMs.zip/Mac_ROMs%2F68k%2F1M%2F1993-02%20-%20F1ACAD13%20-%20Quadra%2C%20Centris%20610%2C650%2C800.ROM")
       (file-name "Quadra-Centris-610-650-800.ROM")
       (sha256
        (base32 "1jh9dgnm332vny9yj3bqb9jsgqh9kqcfq8w00z7mdrllnlzpbb85"))))
    (build-system copy-build-system)
    (arguments
     (list #:install-plan
           #~'(("Quadra-Centris-610-650-800.ROM"
                "share/basiliskII/roms/Quadra-Centris-610-650-800.ROM"))))
    (home-page "https://archive.org/details/macroms")
    (synopsis "Quadra/Centris ROM for 68k Macintosh emulators")
    (description
     "This package provides a 1 MiB Quadra/Centris Macintosh ROM image for
use with Basilisk II.")
    (license #f)))

(define-public basiliskII-system7
  (package
    (name "basiliskII-system7")
    (version (package-version basiliskII-system7-image))
    (source #f)
    (build-system trivial-build-system)
    (arguments
     (list
      #:builder
      #~(begin
          (let* ((out (assoc-ref %outputs "out"))
                 (bin (string-append out "/bin"))
                 (script (string-append bin "/basiliskII-system7"))
                 (bash #$(file-append bash-minimal "/bin/bash"))
                 (mkdir #$(file-append coreutils "/bin/mkdir"))
                 (cp #$(file-append coreutils "/bin/cp"))
                 (rm #$(file-append coreutils "/bin/rm"))
                 (chmod-bin #$(file-append coreutils "/bin/chmod"))
                 (mktemp #$(file-append coreutils "/bin/mktemp"))
                 (basilisk #$(file-append basiliskII "/bin/BasiliskII"))
                 (base-image #$(file-append basiliskII-system7-image
                                            "/share/basiliskII/System7_5_3.img"))
                 (default-rom #$(file-append basiliskII-rom-quadra-centris-610-650-800
                                              "/share/basiliskII/roms/Quadra-Centris-610-650-800.ROM")))
            (system* mkdir "-p" bin)
            (call-with-output-file script
              (lambda (port)
                (format port "#!~a~%set -eu~%~%" bash)
                (format port "BASILISK='~a'~%" basilisk)
                (format port "BASE_IMAGE='~a'~%" base-image)
                (format port "DEFAULT_ROM='~a'~%" default-rom)
                (format port "MKDIR='~a'~%" mkdir)
                (format port "CP='~a'~%" cp)
                (format port "RM='~a'~%" rm)
                (format port "CHMOD='~a'~%" chmod-bin)
                (format port "MKTEMP='~a'~%~%" mktemp)
                (display "if [ $# -gt 0 ]; then\n" port)
                (display "  rom_path=\"$1\"\n" port)
                (display "  shift\n" port)
                (display "elif [ -n \"${BASILISKII_ROM:-}\" ]; then\n" port)
                (display "  rom_path=\"$BASILISKII_ROM\"\n" port)
                (display "else\n" port)
                (display "  rom_path=\"$DEFAULT_ROM\"\n" port)
                (display "fi\n\n" port)
                (display "if [ ! -f \"$rom_path\" ]; then\n" port)
                (display "  echo \"ROM file does not exist: $rom_path\" >&2\n" port)
                (display "  exit 2\n" port)
                (display "fi\n\n" port)
                (display "state_dir=\"${XDG_STATE_HOME:-$HOME/.local/state}/basiliskII-system7\"\n" port)
                (display "\"$MKDIR\" -p \"$state_dir\"\n" port)
                (display "rw_image=\"$state_dir/System7_5_3-rw.img\"\n\n" port)
                (display "if [ \"${BASILISKII_SYSTEM7_RESET:-0}\" = \"1\" ]; then\n" port)
                (display "  \"$RM\" -f \"$rw_image\"\n" port)
                (display "fi\n\n" port)
                (display "if [ ! -f \"$rw_image\" ]; then\n" port)
                (display "  if ! \"$CP\" --reflink=auto \"$BASE_IMAGE\" \"$rw_image\" 2>/dev/null; then\n" port)
                (display "    \"$CP\" \"$BASE_IMAGE\" \"$rw_image\"\n" port)
                (display "  fi\n" port)
                (display "fi\n\n" port)
                (display "\"$CHMOD\" u+w \"$rw_image\"\n\n" port)
                (display "run_dir=\"$($MKTEMP -d \"${XDG_RUNTIME_DIR:-/tmp}/basiliskII-system7.XXXXXX\")\"\n" port)
                (display "prefs_file=\"$run_dir/prefs\"\n" port)
                (display "trap '\"$RM\" -f \"$prefs_file\"; \"$RM\" -rf \"$run_dir\"' EXIT INT TERM\n\n" port)
                (display "cat >\"$prefs_file\" <<EOF\n" port)
                (display "rom $rom_path\n" port)
                (display "disk $rw_image\n" port)
                (display "extfs ${BASILISKII_EXTFS:-$HOME}\n" port)
                (display "screen ${BASILISKII_SCREEN:-win/1024/768}\n" port)
                (display "ramsize ${BASILISKII_RAMSIZE:-8388608}\n" port)
                (display "frameskip 0\n" port)
                (display "jit false\n" port)
                (display "nosound false\n" port)
                (display "EOF\n\n" port)
                (display "exec \"$BASILISK\" --config \"$prefs_file\" \"$@\"\n" port)))
            (chmod script #o555)
            #t))))
    (home-page "https://github.com/kanjitalk755/macemu")
    (synopsis "Run Basilisk II with a prepackaged Macintosh System 7.5.3 image")
    (description
     "This package installs the @command{basiliskII-system7} command, which
launches Basilisk II using a writable user-state image layered from a base
System 7.5.3 disk image kept immutable in the store.  It uses a bundled
Quadra/Centris ROM from the store by default.  The ROM can be overridden
through BASILISKII_ROM or as the first command argument.")
    (license license:gpl2+)))
