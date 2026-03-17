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
  #:use-module (gnu packages compression)
  #:use-module (gnu packages gtk)
  #:use-module (gnu packages audio)
  #:use-module (gnu packages pulseaudio)
  #:use-module (gnu packages video)
  #:use-module (gnu packages mp3)
  #:use-module (gnu packages cpp)
  #:use-module (gnu packages linux)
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

(define-public basilisk-emulator
  (let ((commit "e596e21583e488d8997f71e3b8509eb51792977e")
        (revision "0"))
    (package
      (name "basilisk-emulator")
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

(define-public basilisk-system7-image
  (package
    (name "basilisk-system7-image")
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
           #~'(("System7_5_3.img" "share/basilisk/System7_5_3.img"))))
    (home-page "https://archive.org/details/AppleMacintoshSystem753")
    (synopsis "Disk image for Macintosh System 7.5.3")
    (description
     "This package provides the System 7.5.3 Macintosh disk image in the
store, for use with Basilisk II.")
    (license #f)))

(define-public basilisk-rom-quadra-centris-610-650-800
  (package
    (name "basilisk-rom-quadra-centris-610-650-800")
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
                "share/basilisk/roms/Quadra-Centris-610-650-800.ROM"))))
    (home-page "https://archive.org/details/macroms")
    (synopsis "Quadra/Centris ROM for 68k Macintosh emulators")
    (description
     "This package provides a 1 MiB Quadra/Centris Macintosh ROM image for
use with Basilisk II.")
    (license #f)))

(define-public basilisk-system7
  (package
    (name "basilisk-system7")
    (version (package-version basilisk-system7-image))
    (source #f)
    (build-system trivial-build-system)
    (arguments
     (list
      #:builder
      #~(begin
          (let* ((out (assoc-ref %outputs "out"))
                 (bin (string-append out "/bin"))
                 (script (string-append bin "/basilisk-system7"))
                 (bash #$(file-append bash-minimal "/bin/bash"))
                 (mkdir #$(file-append coreutils "/bin/mkdir"))
                 (cp #$(file-append coreutils "/bin/cp"))
                 (rm #$(file-append coreutils "/bin/rm"))
                 (chmod-bin #$(file-append coreutils "/bin/chmod"))
                 (mktemp #$(file-append coreutils "/bin/mktemp"))
                 (basilisk #$(file-append basilisk-emulator "/bin/BasiliskII"))
                 (base-image #$(file-append basilisk-system7-image
                                            "/share/basilisk/System7_5_3.img"))
                 (default-rom #$(file-append basilisk-rom-quadra-centris-610-650-800
                                              "/share/basilisk/roms/Quadra-Centris-610-650-800.ROM")))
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
                (display "state_dir=\"${XDG_STATE_HOME:-$HOME/.local/state}/basilisk-system7\"\n" port)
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
                (display "run_dir=\"$($MKTEMP -d \"${XDG_RUNTIME_DIR:-/tmp}/basilisk-system7.XXXXXX\")\"\n" port)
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
     "This package installs the @command{basilisk-system7} command, which
launches Basilisk II using a writable user-state image layered from a base
System 7.5.3 disk image kept immutable in the store.  It uses a bundled
Quadra/Centris ROM from the store by default.  The ROM can be overridden
through BASILISKII_ROM or as the first command argument.")
    (license license:gpl2+)))

(define-public basilisk-prince-of-persia-image
  (package
    (name "basilisk-prince-of-persia-image")
    (version "1.0")
    (source
     (origin
       (method url-fetch)
       (uri "https://archive.org/download/PrinceOfPersia_img/PrinceOfPersia.img")
       (sha256
        (base32 "1sdwslzlq6sgh9k39jj06m7hjjnkzabqkks15dr1gs015x1h0dm5"))))
    (build-system copy-build-system)
    (arguments
     (list
      #:install-plan
      #~'(("PrinceOfPersia.img" "share/basilisk/PrinceOfPersia.img"))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'install-manual-word-list
            (lambda* (#:key outputs #:allow-other-keys)
              (let* ((word-list
                      (string-append (assoc-ref outputs "out")
                                     "/share/basilisk/PrinceOfPersia-word-list.txt"))
                     (lines
                      '("1, 1, 4 - T - TIME"
                        " 1, 2, 5 - V - Vizier"
                        " 1, 5, 7 - J - Jaffar"
                        " 1, 7, 5 - S - Sultan's"
                        " 2, 1, 1 - G - Getting"
                        " 2, 2, 2 - U - using"
                        " 2, 3, 3 - A - are"
                        " 2, 4, 2 - Y - your"
                        " 3, 1, 2 - B - button"
                        " 3, 1, 4 - A - access"
                        " 3, 4, 3 - P - Persia"
                        " 3, 5, 7 - I - installed"
                        " 4, 1, 2 - T - the"
                        " 4, 2, 2 - C - configuration"
                        " 4, 3, 1 - H - highlight"
                        " 4, 4, 2 - S - Select"
                        " 5, 1, 1 - M - Menu"
                        " 5, 3, 3 - B - Bar"
                        " 5, 5, 2 - S - start"
                        " 5, 6, 4 - P - play"
                        " 7, 1, 2 - Y - Your"
                        " 7, 2, 1 - M - Macintosh"
                        " 7, 3, 6 - P - progress"
                        " 7, 7, 3 - H - have"
                        "12, 1, 2 - F - Fighting"
                        "12, 2, 3 - C - come"
                        "12, 3, 5 - D - draw"
                        "12, 4, 4 - T - the"
                        "13, 2, 4 - M - maximum"
                        "13, 2, 6 - F - from"
                        "13, 6, 6 - K - key"
                        "13, 7, 1 - E - Every"
                        "14, 2, 2 - R - row"
                        "14, 3, 1 - C - current"
                        "14, 4, 5 - D - disappears"
                        "14, 5, 4 - G - game"
                        "16, 1, 2 - T - the"
                        "16, 2, 1 - J - Jordan"
                        "16, 3, 1 - K - Karateka"
                        "16, 4, 2 - N - new")))
                (call-with-output-file word-list
                  (lambda (port)
                    ;; Classic Mac text editors expect CR line endings.
                    (for-each (lambda (line)
                                (display line port)
                                (display "\r" port))
                              lines)))
                #t))))))
    (home-page "https://archive.org/details/PrinceOfPersia_img")
    (synopsis "Disk image containing Prince of Persia for classic Macintosh")
    (description
     "This package provides a Prince of Persia Macintosh disk image in the
store for use with Basilisk II.")
    (license #f)))

(define-public basilisk-system7-prince-of-persia
  (package
    (name "basilisk-system7-prince-of-persia")
    (version (string-append (package-version basilisk-system7-image) ".0"))
    (source #f)
    (build-system trivial-build-system)
    (arguments
     (list
      #:builder
      #~(begin
          (let* ((out (assoc-ref %outputs "out"))
                 (bin (string-append out "/bin"))
                 (script (string-append bin "/basilisk-system7-prince-of-persia"))
                 (bash #$(file-append bash-minimal "/bin/bash"))
                 (mkdir #$(file-append coreutils "/bin/mkdir"))
                 (cp #$(file-append coreutils "/bin/cp"))
                 (rm #$(file-append coreutils "/bin/rm"))
                 (chmod-bin #$(file-append coreutils "/bin/chmod"))
                 (mktemp #$(file-append coreutils "/bin/mktemp"))
                 (basilisk #$(file-append basilisk-emulator "/bin/BasiliskII"))
                 (system-base-image #$(file-append basilisk-system7-image
                                                   "/share/basilisk/System7_5_3.img"))
                 (game-image #$(file-append basilisk-prince-of-persia-image
                                            "/share/basilisk/PrinceOfPersia.img"))
                 (extfs-dir #$(file-append basilisk-prince-of-persia-image
                                           "/share/basilisk"))
                 (default-rom #$(file-append basilisk-rom-quadra-centris-610-650-800
                                              "/share/basilisk/roms/Quadra-Centris-610-650-800.ROM")))
            (system* mkdir "-p" bin)
            (call-with-output-file script
              (lambda (port)
                (format port "#!~a~%set -eu~%~%" bash)
                (format port "BASILISK='~a'~%" basilisk)
                (format port "SYSTEM_BASE_IMAGE='~a'~%" system-base-image)
                (format port "GAME_IMAGE='~a'~%" game-image)
                (format port "EXTFS_DIR='~a'~%" extfs-dir)
                (format port "DEFAULT_ROM='~a'~%" default-rom)
                (format port "MKDIR='~a'~%" mkdir)
                (format port "CP='~a'~%" cp)
                (format port "RM='~a'~%" rm)
                (format port "CHMOD='~a'~%" chmod-bin)
                (format port "MKTEMP='~a'~%~%" mktemp)
                (display "rom_path=\"${BASILISKII_ROM:-$DEFAULT_ROM}\"\n" port)
                (display "if [ ! -f \"$rom_path\" ]; then\n" port)
                (display "  echo \"ROM file does not exist: $rom_path\" >&2\n" port)
                (display "  exit 2\n" port)
                (display "fi\n\n" port)
                (display "state_dir=\"${XDG_STATE_HOME:-$HOME/.local/state}/basilisk-system7-prince-of-persia\"\n" port)
                (display "\"$MKDIR\" -p \"$state_dir\"\n" port)
                (display "rw_system_image=\"$state_dir/System7_5_3-prince-of-persia-rw.img\"\n\n" port)
                (display "if [ \"${BASILISK_SYSTEM7_PRINCE_OF_PERSIA_RESET:-0}\" = \"1\" ]; then\n" port)
                (display "  \"$RM\" -f \"$rw_system_image\"\n" port)
                (display "fi\n\n" port)
                (display "if [ ! -f \"$rw_system_image\" ]; then\n" port)
                (display "  if ! \"$CP\" --reflink=auto \"$SYSTEM_BASE_IMAGE\" \"$rw_system_image\" 2>/dev/null; then\n" port)
                (display "    \"$CP\" \"$SYSTEM_BASE_IMAGE\" \"$rw_system_image\"\n" port)
                (display "  fi\n" port)
                (display "fi\n\n" port)
                (display "\"$CHMOD\" u+w \"$rw_system_image\"\n\n" port)
                (display "run_dir=\"$($MKTEMP -d \"${XDG_RUNTIME_DIR:-/tmp}/basilisk-system7-prince-of-persia.XXXXXX\")\"\n" port)
                (display "prefs_file=\"$run_dir/prefs\"\n" port)
                (display "trap '\"$RM\" -f \"$prefs_file\"; \"$RM\" -rf \"$run_dir\"' EXIT INT TERM\n\n" port)
                (display ": >\"$prefs_file\"\n\n" port)
                (display "exec \"$BASILISK\" \\\n" port)
                (display "  --config \"$prefs_file\" \\\n" port)
                (display "  --rom \"$rom_path\" \\\n" port)
                (display "  --disk \"$rw_system_image\" \\\n" port)
                (display "  --disk \"$GAME_IMAGE\" \\\n" port)
                (display "  --extfs \"$EXTFS_DIR\" \\\n" port)
                (display "  --screen \"${BASILISKII_SCREEN:-win/1024/768}\" \\\n" port)
                (display "  --ramsize \"${BASILISKII_RAMSIZE:-8388608}\" \\\n" port)
                (display "  --frameskip \"${BASILISKII_FRAMESKIP:-0}\" \\\n" port)
                (display "  --jit false \\\n" port)
                (display "  --nosound \"${BASILISKII_NOSOUND:-false}\" \\\n" port)
                (display "  \"$@\"\n" port)))
            (chmod script #o555)
            #t))))
    (home-page "https://github.com/kanjitalk755/macemu")
    (synopsis "Run Basilisk II System 7.5.3 with Prince of Persia media")
    (description
     "This package installs the @command{basilisk-system7-prince-of-persia}
command.  It boots Basilisk II with a bundled Quadra/Centris ROM, a writable
System 7.5.3 overlay image in @file{$XDG_STATE_HOME}, and the immutable Prince
of Persia disk image from the store mounted via @code{--disk}.  The extfs mount
is set to the package's store directory containing the Prince of Persia image
and companion word list text file.  The dedicated state directory keeps this
game's System 7 preferences and save data separate from other Basilisk II
setups.")
    (license license:gpl2+)))

(define-public basilisk-lemmings-image
  (package
    (name "basilisk-lemmings-image")
    (version "1.0")
    (source
     (origin
       (method url-fetch)
       (uri "https://archive.org/download/mac_lemmings_1/mac_lemmings.img")
       (sha256
        (base32 "1zcjikb4gbi1km307gnil3ixr5qch6ps4926gmblgn2wsgdvvran"))))
    (build-system copy-build-system)
    (arguments
     (list #:install-plan
           #~'(("mac_lemmings.img" "share/basilisk/mac_lemmings.img"))))
    (home-page "https://archive.org/details/mac_lemmings_1")
    (synopsis "Disk image containing Lemmings for classic Macintosh")
    (description
     "This package provides a Macintosh Lemmings disk image in the store for
use with Basilisk II.")
    (license #f)))

(define-public basilisk-system7-lemmings
  (package
    (name "basilisk-system7-lemmings")
    (version (string-append (package-version basilisk-system7-image) ".0"))
    (source #f)
    (build-system trivial-build-system)
    (arguments
     (list
      #:builder
      #~(begin
          (let* ((out (assoc-ref %outputs "out"))
                 (bin (string-append out "/bin"))
                 (script (string-append bin "/basilisk-system7-lemmings"))
                 (bash #$(file-append bash-minimal "/bin/bash"))
                 (mkdir #$(file-append coreutils "/bin/mkdir"))
                 (cp #$(file-append coreutils "/bin/cp"))
                 (rm #$(file-append coreutils "/bin/rm"))
                 (chmod-bin #$(file-append coreutils "/bin/chmod"))
                 (mktemp #$(file-append coreutils "/bin/mktemp"))
                 (basilisk #$(file-append basilisk-emulator "/bin/BasiliskII"))
                 (system-base-image #$(file-append basilisk-system7-image
                                                   "/share/basilisk/System7_5_3.img"))
                 (game-image #$(file-append basilisk-lemmings-image
                                            "/share/basilisk/mac_lemmings.img"))
                 (extfs-dir #$(file-append basilisk-lemmings-image
                                           "/share/basilisk"))
                 (default-rom #$(file-append basilisk-rom-quadra-centris-610-650-800
                                              "/share/basilisk/roms/Quadra-Centris-610-650-800.ROM")))
            (system* mkdir "-p" bin)
            (call-with-output-file script
              (lambda (port)
                (format port "#!~a~%set -eu~%~%" bash)
                (format port "BASILISK='~a'~%" basilisk)
                (format port "SYSTEM_BASE_IMAGE='~a'~%" system-base-image)
                (format port "GAME_IMAGE='~a'~%" game-image)
                (format port "EXTFS_DIR='~a'~%" extfs-dir)
                (format port "DEFAULT_ROM='~a'~%" default-rom)
                (format port "MKDIR='~a'~%" mkdir)
                (format port "CP='~a'~%" cp)
                (format port "RM='~a'~%" rm)
                (format port "CHMOD='~a'~%" chmod-bin)
                (format port "MKTEMP='~a'~%~%" mktemp)
                (display "rom_path=\"${BASILISKII_ROM:-$DEFAULT_ROM}\"\n" port)
                (display "if [ ! -f \"$rom_path\" ]; then\n" port)
                (display "  echo \"ROM file does not exist: $rom_path\" >&2\n" port)
                (display "  exit 2\n" port)
                (display "fi\n\n" port)
                (display "state_dir=\"${XDG_STATE_HOME:-$HOME/.local/state}/basilisk-system7-lemmings\"\n" port)
                (display "\"$MKDIR\" -p \"$state_dir\"\n" port)
                (display "rw_system_image=\"$state_dir/System7_5_3-lemmings-rw.img\"\n\n" port)
                (display "if [ \"${BASILISK_SYSTEM7_LEMMINGS_RESET:-0}\" = \"1\" ]; then\n" port)
                (display "  \"$RM\" -f \"$rw_system_image\"\n" port)
                (display "fi\n\n" port)
                (display "if [ ! -f \"$rw_system_image\" ]; then\n" port)
                (display "  if ! \"$CP\" --reflink=auto \"$SYSTEM_BASE_IMAGE\" \"$rw_system_image\" 2>/dev/null; then\n" port)
                (display "    \"$CP\" \"$SYSTEM_BASE_IMAGE\" \"$rw_system_image\"\n" port)
                (display "  fi\n" port)
                (display "fi\n\n" port)
                (display "\"$CHMOD\" u+w \"$rw_system_image\"\n\n" port)
                (display "run_dir=\"$($MKTEMP -d \"${XDG_RUNTIME_DIR:-/tmp}/basilisk-system7-lemmings.XXXXXX\")\"\n" port)
                (display "prefs_file=\"$run_dir/prefs\"\n" port)
                (display "trap '\"$RM\" -f \"$prefs_file\"; \"$RM\" -rf \"$run_dir\"' EXIT INT TERM\n\n" port)
                (display ": >\"$prefs_file\"\n\n" port)
                (display "exec \"$BASILISK\" \\\n" port)
                (display "  --config \"$prefs_file\" \\\n" port)
                (display "  --rom \"$rom_path\" \\\n" port)
                (display "  --disk \"$rw_system_image\" \\\n" port)
                (display "  --disk \"$GAME_IMAGE\" \\\n" port)
                (display "  --extfs \"$EXTFS_DIR\" \\\n" port)
                (display "  --screen \"${BASILISKII_SCREEN:-win/1024/768}\" \\\n" port)
                (display "  --ramsize \"${BASILISKII_RAMSIZE:-8388608}\" \\\n" port)
                (display "  --frameskip \"${BASILISKII_FRAMESKIP:-0}\" \\\n" port)
                (display "  --jit false \\\n" port)
                (display "  --nosound \"${BASILISKII_NOSOUND:-false}\" \\\n" port)
                (display "  \"$@\"\n" port)))
            (chmod script #o555)
            #t))))
    (home-page "https://github.com/kanjitalk755/macemu")
    (synopsis "Run Basilisk II System 7.5.3 with Lemmings media")
    (description
     "This package installs the @command{basilisk-system7-lemmings} command.
It boots Basilisk II with a bundled Quadra/Centris ROM, a writable System
7.5.3 overlay image in @file{$XDG_STATE_HOME}, and the immutable Lemmings disk
image from the store mounted via @code{--disk}.  The extfs mount is set to the
package's store directory containing the Lemmings image.  The dedicated state
directory keeps this game's System 7 preferences and save data separate from
other Basilisk II setups.")
    (license license:gpl2+)))


(define-public uzdoom
  (let ((commit "fd3fcf897e72f96ca6d953a9cfa06a30ba7a38e7"))
    (package
      (name "uzdoom")
      (version (git-version "nightly" "0" commit))
      (source
       (origin
         (method url-fetch)
         (uri "https://github.com/UZDoom/UZDoom/archive/fd3fcf897e72f96ca6d953a9cfa06a30ba7a38e7.tar.gz")
         (file-name
          (string-append name "-" version ".tar.gz"))
         (sha256
          (base32 "0pr9kxxh8lqsmm4aqr9f7sfh2wsqcw9i973f9svdnwgpq4fp72wq"))))
      (build-system cmake-build-system)
      (arguments
       (list
        #:tests? #f
        #:configure-flags
        #~(list
           "-DBUILD_NONFREE=ON"
           "-DCMAKE_INSTALL_LIBDIR=lib"
           "-DFORCE_NO_LTO=ON"
           "-DPK3_QUIET_ZIPDIR=ON"
           (string-append
            "-DCMAKE_CXX_FLAGS="
            "-DSHARE_DIR=\\\"" #$output "/share\\\" "
            "-DGUIX_OUT_PK3=\\\"" #$output "/share/games/uzdoom\\\"")
           "-DCPPDAP_USE_EXTERNAL_NLOHMANN_JSON_PACKAGE=ON"
           "-DDYN_GTK=OFF"
           "-DDYN_SNDFILE=OFF"
           "-DDYN_MPG123=OFF")
        #:phases
        #~(modify-phases %standard-phases
            (add-after 'unpack 'patch-source
              (lambda _
                ;; Use the system bzip2.
                (delete-file-recursively "libraries/bzip2")

                ;; Prefer the data files from the current output before any
                ;; stale paths recorded in the user's configuration.
                (substitute* "src/common/utility/findfile.cpp"
                  (("\n\tif \\(config != nullptr && config->SetSection\\(\"FileSearch\\.Directories\"\\)\\)\n")
                   (string-append
                    "\n#ifdef GUIX_OUT_PK3\n"
                    "\tBFSwad.Format(\"%s/%s\", GUIX_OUT_PK3, file);\n"
                    "\tif (DirEntryExists(BFSwad.GetChars()))\n"
                    "\t{\n"
                    "\t\treturn BFSwad.GetChars();\n"
                    "\t}\n"
                    "#endif\n"
                    "\n\tif (config != nullptr && config->SetSection(\"FileSearch.Directories\"))\n")))))
            (add-after 'install 'remove-bundled-cppdap-artifacts
              (lambda _
                (for-each
                 (lambda (file)
                   (when (file-exists? file)
                     (if (directory-exists? file)
                         (delete-file-recursively file)
                         (delete-file file))))
                 (list (string-append #$output "/include/dap")
                       (string-append #$output "/lib/cmake/cppdap")
                       (string-append #$output "/lib/libcppdap.a")))))
            (add-after 'remove-bundled-cppdap-artifacts 'wrap-launcher
              (lambda* (#:key inputs #:allow-other-keys)
                (let* ((bin (string-append #$output "/bin/uzdoom"))
                       (real (string-append #$output "/bin/uzdoom-real"))
                       (shell (which "sh"))
                       (openal
                        (dirname
                         (search-input-file inputs "lib/libopenal.so.1"))))
                  (rename-file bin real)
                  (call-with-output-file bin
                    (lambda (port)
                      (format port "#!~a~%" shell)
                      (format port "export LD_LIBRARY_PATH=\"~a${LD_LIBRARY_PATH:+:}$LD_LIBRARY_PATH\"~%" openal)
                      (display "extra_paths=${GUIX_UZDOOM_PATHS:-}\n" port)
                      (display "if [ -n \"$extra_paths\" ]; then\n" port)
                      (display "  old_ifs=$IFS\n" port)
                      (display "  IFS=:\n" port)
                      (display "  set -- \"$@\"\n" port)
                      (display "  for path in $extra_paths; do\n" port)
                      (display "    if [ -d \"$path\" ]; then\n" port)
                      (display "      for file in \"$path\"/*.pk3; do\n" port)
                      (display "        if [ -f \"$file\" ]; then\n" port)
                      (display "          set -- -file \"$file\" \"$@\"\n" port)
                      (display "        fi\n" port)
                      (display "      done\n" port)
                      (display "    elif [ -f \"$path\" ]; then\n" port)
                      (display "      set -- -file \"$path\" \"$@\"\n" port)
                      (display "    fi\n" port)
                      (display "  done\n" port)
                      (display "  IFS=$old_ifs\n" port)
                      (display "fi\n" port)
                      (format port "exec \"~a\" \"$@\"~%" real)))
                  (chmod bin #o555)))))))
      (native-inputs
       (list pkg-config
             python))
      (inputs
       (list alsa-lib
             bzip2
             gtk+
             libsndfile
             libvpx
             mesa
             mpg123
             nlohmann-json
             openal
             sdl2
             zlib))
      (home-page "https://github.com/UZDoom/UZDoom")
      (synopsis "Fork of the GZDoom Doom source port")
      (description
       "UZDoom is a fork of GZDoom, a source port of Doom with a modern
renderer, advanced mapping features, and the ZScript language.  This channel
build keeps UZDoom's nonfree brightmaps, widescreen graphics, and bundled
game-support assets enabled.")
      (supported-systems '("x86_64-linux" "i686-linux"))
      (license (list license:gpl3+
                     license:lgpl3+
                     license:bsd-3
                     license:expat
                     license:asl2.0
                     license:cc-by-sa4.0
                     (license:non-copyleft
                      "file://wadsrc_bm/static/license.md"
                      "Brightmaps derived from original game content.")
                     (license:non-copyleft
                      "file://wadsrc_widepix/static/license.md"
                      "WidePix derived from original game content.")
                     (license:non-copyleft
                      "file://wadsrc_extra/nonfree/license.md"
                      "Extra game-support assets derived from original game content.")
                     (license:non-copyleft
                      "file://docs/licenses/dumb.txt"
                      "DUMB license, explicitly GPL compatible."))))))

(define-public uzdoom-voxelii
  (package
    (name "uzdoom-voxelii")
    (version "2.4")
    (source
     (origin
       (method url-fetch)
       (uri "https://dump.rdklein.fr/VoxelDoom_v2.4.pk3.zip")
       (sha256
        (base32
         "14b3ld3nxm0is7ylvr5b717mik61rzb156mwqknp5dz19f4bj5xz"))))
    (build-system trivial-build-system)
    (arguments
     (list
      #:modules '((guix build utils))
      #:builder
      #~(begin
          (use-modules (guix build utils))
          (let* ((out (assoc-ref %outputs "out"))
                 (share (string-append out "/share/games/uzdoom/addons/voxelii"))
                 (unzip (search-input-file %build-inputs "/bin/unzip")))
            (mkdir-p share)
            (invoke unzip "-j" #$source "VoxelDoom_v2.4.pk3" "-d" share)))))
    (native-search-paths
     (list (search-path-specification
            (variable "GUIX_UZDOOM_PATHS")
            (files '("share/games/uzdoom/addons/voxelii")))))
    (propagated-inputs
     (list uzdoom))
    (native-inputs
     (list unzip))
    (home-page
     "https://www.moddb.com/mods/voxel-doom-ii/addons/voxel-doom-ii-with-parallax-textures")
    (synopsis "Voxel Doom II mod package for UZDoom")
    (description
     "This package installs the Voxel Doom II with Parallax Textures addon for
UZDoom and exports it through the GUIX_UZDOOM_PATHS search path so that the
UZDoom launcher wrapper loads it automatically.")
    (license
     (license:non-copyleft
      "https://www.moddb.com/mods/voxel-doom-ii/addons/voxel-doom-ii-with-parallax-textures"
      "Voxel Doom II addon package from ModDB; upstream does not provide a
clear free-software redistribution license."))))


(define-public uzdoom-flashlightpp
  (package
    (name "uzdoom-flashlightpp")
    (version "9.1")
    (source
     (origin
       (method url-fetch)
       (uri "https://dump.rdklein.fr/flashlight_plus_plus_v9_1.7z")
       (sha256
        (base32
         "1kpmlnj225v6kdl3gw5n8mfgcl346mdngyiw7mmfqm0ckiry08ha"))))
    (build-system trivial-build-system)
    (arguments
     (list
      #:modules '((guix build utils))
      #:builder
      #~(begin
          (use-modules (guix build utils))
          (let* ((out (assoc-ref %outputs "out"))
                 (share (string-append out "/share/games/uzdoom/addons/flashlightpp"))
                 (sevenzip (search-input-file %build-inputs "/bin/7z")))
            (mkdir-p share)
            (invoke sevenzip "e" "-y" (string-append "-o" share) #$source
                    "flashlight_plus_plus_v9_1.pk3")))))
    (native-search-paths
     (list (search-path-specification
            (variable "GUIX_UZDOOM_PATHS")
            (files '("share/games/uzdoom/addons/flashlightpp")))))
    (propagated-inputs
     (list uzdoom))
    (native-inputs
     (list 7zip))
    (home-page
     "https://www.moddb.com/games/doom/addons/flashlight-plus-plus")
    (synopsis "Flashlight++ addon package for UZDoom")
    (description
     "This package installs the Flashlight++ addon for UZDoom and exports it
through the GUIX_UZDOOM_PATHS search path so that the UZDoom launcher wrapper
loads it automatically.")
    (license
     (license:non-copyleft
      "https://www.moddb.com/games/doom/addons/flashlight-plus-plus"
      "Flashlight++ addon package from ModDB; upstream does not provide a
clear free-software redistribution license."))))

(define kdoom-ini
  (plain-file
   "kdoom.ini"
   "[IWADSearch.Directories]

[FileSearch.Directories]

[SoundfontSearch.Directories]

[Global.Autoload]

[doom.Autoload]

[GlobalSettings]
I_FriendlyWindowTitle=1
allowsingleplayerscripts=true
autoloadbrightmaps=true
autoloadlights=true
autoloadwidescreen=true
cl_run=true
defaultargs=
defaultiwad=
defaultnetaddress=
defaultnetargs=
defaultnetiwad=
disableautoload=true
freelook=true
i_loadsupportwad=true
inter_subtitles=true
invertmouse=false
invertmousex=false
lookstrafe=false
m_forward=1
m_pitch=1
m_sensitivity_x=2
m_sensitivity_y=2
m_side=2
m_use_mouse=1
map_point_coordinates=true
mouse_capturemode=1
queryiwad=true
queryiwad_key=shift
r_dynlights=true
r_models=true
r_multithreaded=1
save_dir=
screenshot_dir=
show_messages=true
snd_backend=openal
snd_channels=128
snd_efx=true
snd_enabled=true
snd_mastervolume=0.5
snd_musicvolume=1
snd_sfxvolume=1
vid_activeinbackground=false
vid_fullscreen=true
vid_lowerinbackground=true
vid_maxfps=500
vid_preferbackend=1
vid_rendermode=4
vid_vsync=true

[Doom.ConsoleVariables]
adl_auto_arpeggio=false
adl_bank=14
adl_custom_bank=
adl_use_custom_bank=false
adl_use_genmidi=false
crosshair=2
gl_aalines=false
gl_bloom=true
gl_bloom_amount=1.4
gl_coronas=true
gl_exposure_base=0.35
gl_exposure_min=0.35
gl_exposure_scale=1.3
gl_exposure_speed=0.05
gl_fogmode=2
gl_fxaa=4
gl_interpolate_model_frames=true
gl_light_models=true
gl_light_particles=true
gl_light_shadowmap=true
gl_light_sprites=true
gl_lights=true
gl_multisample=8
gl_multithread=true
gl_precache=true
gl_scale_viewport=true
gl_seamless=true
gl_shadowmap_filter=3
gl_shadowmap_quality=4096
gl_ssao=3
gl_ssao_portals=1
gl_ssao_strength=1
gl_texture_filter=6
gl_texture_filter_anisotropic=16
gl_texture_hqresize_maxinputsize=1024
gl_texture_hqresize_mt_height=4
gl_texture_hqresize_mt_width=16
gl_texture_hqresize_multithread=true
gl_texture_hqresize_targets=15
gl_texture_hqresizemode=6
gl_texture_hqresizemult=6
gl_tonemap=1
gl_weaponlight=8
hud_althud=true
hud_althud_forceinternal=true
hud_althudscale=0
hud_aspectscale=true
hud_oldscale=false
hud_scale=-1
hud_scalefactor=1
hud_showammo=2
hud_showitems=true
hud_showmonsters=true
hud_showsecrets=true
hud_showstats=true
hud_showtime=1
hud_showtimestat=1
hud_showweapons=true
lookspring=false
movebob=0.1
paletteflash=0
pickup_fade_scalar=1
powerup_fade_scalar=1
r_deathcamera=false
r_drawfuzz=1
r_maxparticles=10000
r_portal_recursions=8
r_radarclipper=false
r_skymode=2
r_vanillatrans=0
saved_screenblocks=11
saved_showmessages=true
screenblocks=11
show_obituaries=true
snd_menuvolume=0.6
st_oldouch=false
st_scale=-1
transsouls=0.75
ui_screenborder_classic_scaling=true
uiscale=0
vid_allowtrueultrawide=1
vid_cursor=None
vid_nopalsubstitutions=false
wi_cleantextscale=false
wi_percents=true
wi_showtotaltime=true
wipetype=1

[Doom.LocalServerInfo]
compatflags=0
compatflags2=0
forcewater=false
maxviewpitch=90
r_dithertransparency=false
r_radarclipper=false
sv_corpsequeuesize=64
sv_disableautohealth=false
sv_dropstyle=0
sv_smartaim=0

[Doom.ConfigOnlyVariables]

[Doom.UnknownConsoleVariables]

[Doom.ConsoleAliases]
Name=FPP_Toggle
Command=netevent flashlight_plus_toggle

[Doom.Bindings]
1=slot 1
2=slot 2
3=slot 3
4=slot 4
5=slot 5
6=slot 6
7=slot 7
8=slot 8
9=slot 9
0=slot 0
-=sizedown
Equals=sizeup
Tab=togglemap
Z=+forward
E=+use
T=messagemode
LeftBracket=invprev
RightBracket=invnext
Enter=invuse
Q=+moveleft
S=+back
D=+moveright
`=toggleconsole
Shift=+speed
\\=+showscores
X=crouch
Space=+jump
CapsLock=toggle cl_run
F=netevent flashlight_plus_toggle
F1=menu_help
F2=menu_save
F3=menu_load
F4=menu_options
F5=menu_display
F6=quicksave
F7=menu_endgame
F8=togglemessages
F9=quickload
F10=menu_quit
F11=bumplight
F12=spynext
SysRq=screenshot
Pause=pause
Home=land
PgUp=+moveup
End=centerview
PgDn=+lookup
Ins=+movedown
Del=+lookdown
Mouse1=+attack
Mouse2=+altattack
Mouse3=+gb_toggle_weapon_menu
MWheelUp=weapprev
MWheelDown=weapnext
MWheelRight=invnext
MWheelLeft=invprev
LStickRight=+moveright
LStickLeft=+moveleft
LStickDown=+back
LStickUp=+forward
RStickRight=+right
RStickLeft=+left
RStickDown=+lookdown
RStickUp=+lookup
DPadUp=slot 1
DPadDown=invuse
DPadLeft=invprev
DPadRight=invnext
Pad_Start=menu_main
Pad_Back=togglemap
RThumb=+zoom
LShoulder=weapprev
RShoulder=weapnext
LTrigger=+altattack
RTrigger=+attack
Pad_A=+use
Pad_B=crouch
Pad_X=+reload
Pad_Y=+jump
Paddle_1=slot 2
Paddle_2=slot 3
Paddle_3=slot 4
Paddle_4=slot 5
Guide=pause
Pad_Touchpad=togglemap

[Doom.DoubleBindings]

[Doom.AutomapBindings]
0=am_gobig
-=+am_zoomout
Equals=+am_zoomin
P=am_toggletexture
F=am_togglefollow
G=am_togglegrid
C=am_clearmarks
M=am_setmark
KP-=+am_zoomout
KP+=+am_zoomin
UpArrow=+am_panup
LeftArrow=+am_panleft
RightArrow=+am_panright
DownArrow=+am_pandown
MWheelUp=am_zoom 1.2
MWheelDown=am_zoom -1.2
DPadUp=+am_panup
DPadDown=+am_pandown
DPadLeft=+am_panleft
DPadRight=+am_panright
LShoulder=+am_zoomout
RShoulder=+am_zoomin
Pad_A=am_setmark
Pad_B=am_clearmarks
Pad_X=am_togglefollow

[Doom.Player.Mod]
cheello_parallaxtextures=true
cl_flashlight_plus_color=78 78 b4
cl_flashlight_plus_color_2_mult=2
cl_flashlight_plus_inner=32
cl_flashlight_plus_inner_2=0
cl_flashlight_plus_intensity=512
cl_flashlight_plus_intensity_2=512
cl_flashlight_plus_location=2
cl_flashlight_plus_outer=40
cl_flashlight_plus_outer_2=15
cl_flashlight_plus_second_beam=true
cl_fpp_alertmonsters=true
cl_fpp_attenuated=false
cl_fpp_custpos_x=0
cl_fpp_custpos_y=0
cl_fpp_custpos_z=0
cl_fpp_interpolate=true
cl_fpp_noise=false
cl_fpp_noise_min=0.9
cl_fpp_sound=0
cl_fpp_sway_damping=1
cl_fpp_sway_inertia=1
cl_fpp_sway_spring=1
cl_fpp_sway_type=0
gb_mouse_in_wheel=true
gb_view_type=1

[Doom.LocalServerInfo.Mod]
cheello_explosionvoxel=true
cheello_monsterfaceskiller=true
cheello_monsterpitchtotarget=false
cheello_precachevoxels=false
cheello_smoothmonsterrotation=false
cheello_spherevoxel=true
cheello_spinningpickups=1

[Doom.ConfigOnlyVariables.Mod]

[Doom.FPPBind.Bindings]
F=FPP_Toggle

[Doom.FPPBind.DoubleBindings]
"))

(define-public uzdoom-gearbox
  (package
    (name "uzdoom-gearbox")
    (version "0.7.3")
    (source
     (origin
       (method url-fetch)
       (uri
        "https://github.com/mmaulwurff/gearbox/releases/download/v0.7.3/gearbox-0.7.3.pk3")
       (sha256
        (base32
         "0rc2jk1w9mk52xs4ribvp8nl16lq8dy2627r8yi14xlf9a73ba3f"))))
    (build-system trivial-build-system)
    (arguments
     (list
      #:modules '((guix build utils))
      #:builder
      #~(begin
          (use-modules (guix build utils))
          (let* ((out (assoc-ref %outputs "out"))
                 (share (string-append out "/share/games/uzdoom/addons/gearbox")))
            (mkdir-p share)
            (copy-file #$source
                       (string-append share "/gearbox-0.7.3.pk3"))))))
    (native-search-paths
     (list (search-path-specification
            (variable "GUIX_UZDOOM_PATHS")
            (files '("share/games/uzdoom/addons/gearbox")))))
    (propagated-inputs
     (list uzdoom))
    (home-page "https://github.com/mmaulwurff/gearbox")
    (synopsis "Gearbox weapon and inventory wheel for UZDoom")
    (description
     "This package installs Gearbox, a weapon and inventory selection addon for
UZDoom, and exports it through the GUIX_UZDOOM_PATHS search path so that the
UZDoom launcher wrapper can load it automatically.")
    (license license:gpl3)))

(define-public kdoom
  (package
    (name "kdoom")
    (version "0")
    (source #f)
    (build-system trivial-build-system)
    (arguments
     (list
      #:modules '((guix build utils))
      #:builder
      #~(begin
          (use-modules (guix build utils))
          (let* ((out (assoc-ref %outputs "out"))
                 (bin (string-append out "/bin"))
                 (share (string-append out "/share/kdoom"))
                 (launcher (string-append bin "/kdoom"))
                 (config (string-append share "/kdoom.ini"))
                 (shell (search-input-file %build-inputs "/bin/sh"))
                 (cp (search-input-file %build-inputs "/bin/cp"))
                 (chmod-bin (search-input-file %build-inputs "/bin/chmod"))
                 (mkdir (search-input-file %build-inputs "/bin/mkdir"))
                 (mktemp (search-input-file %build-inputs "/bin/mktemp"))
                 (rm (search-input-file %build-inputs "/bin/rm"))
                 (uzdoom (search-input-file %build-inputs "/bin/uzdoom"))
                 (voxel
                  (search-input-file
                   %build-inputs
                   "/share/games/uzdoom/addons/voxelii/VoxelDoom_v2.4.pk3"))
                 (flashlight
                  (search-input-file
                   %build-inputs
                   "/share/games/uzdoom/addons/flashlightpp/flashlight_plus_plus_v9_1.pk3"))
                 (gearbox
                  (search-input-file
                   %build-inputs
                   "/share/games/uzdoom/addons/gearbox/gearbox-0.7.3.pk3")))
            (mkdir-p bin)
            (mkdir-p share)
            (copy-file #$kdoom-ini config)
            (call-with-output-file launcher
              (lambda (port)
                (format port "#!~a~%" shell)
                (format
                 port
                 "export GUIX_UZDOOM_PATHS='~a:~a:~a'~%"
                 gearbox
                 flashlight
                 voxel
                 )
                (format
                 port
                 "tmpdir=\"$(~a -d \"${TMPDIR:-/tmp}/kdoom.XXXXXX\")\" || exit 1~%"
                 mktemp)
                (format
                 port
                 "cleanup() { status=$?; ~a -rf \"$tmpdir\"; exit $status; }~%"
                 rm)
                (format port "trap cleanup EXIT HUP INT TERM~%")
                (format
                 port
                 "~a ~a \"$tmpdir/kdoom.ini\"~%"
                 cp
                 config)
                (format
                 port
                 "~a u+w \"$tmpdir/kdoom.ini\"~%"
                 chmod-bin)
                (format
                 port
                 "'~a' -config \"$tmpdir/kdoom.ini\" \"$@\"~%"
                 uzdoom
                 )
                (format port "exit $?~%")))
            (chmod launcher #o555)))))
    (inputs
     (list uzdoom
           coreutils
           uzdoom-gearbox
           uzdoom-voxelii
           uzdoom-flashlightpp))
    (native-inputs
     (list bash-minimal))
    (home-page "https://github.com/UZDoom/UZDoom")
    (synopsis "Curated UZDoom launcher with bundled config and addon set")
    (description
     "KDOOM is a thin launcher package around UZDoom.  It forces an embedded,
pathless configuration derived from the local UZDoom setup and enables the
Voxel Doom II, Flashlight++, and Gearbox addons through explicit command-line
loading.")
    (license license:expat)))
