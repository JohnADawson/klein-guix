(define-module (beaver packages python-xyz)
  #:use-module (guix packages)
  #:use-module (guix utils)
  #:use-module (guix gexp)
  #:use-module (guix modules)
  #:use-module (gnu packages)
  #:use-module (gnu system)
  #:use-module (gnu system accounts)
  #:use-module (gnu system shadow)
  #:use-module (gnu services)
  #:use-module (gnu services shepherd)
  #:use-module (guix profiles)
  #:use-module (guix records)
  #:use-module (guix download)
  #:use-module (guix git-download)
  #:use-module (guix build-system trivial)
  #:use-module (guix build-system copy)
  #:use-module (guix build-system gnu)
  #:use-module (guix build-system python)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages tls)
  #:use-module (gnu packages compression)
  #:use-module (gnu packages dbm)
  #:use-module (gnu packages sqlite)
  #:use-module (gnu packages readline)
  #:use-module (gnu packages tcl)
  #:use-module (gnu packages base)
  #:use-module (gnu packages pkg-config)
  #:use-module (gnu packages admin)
  #:use-module (gnu packages linux)
  #:use-module (gnu packages check)
  #:use-module (gnu packages python)
  #:use-module (gnu packages python-build)
  #:use-module (gnu packages python-web)
  #:use-module (gnu packages python-xyz)
  #:use-module (gnu packages python-science)
  #:use-module (gnu packages python-crypto)
  #:use-module (gnu packages protobuf)
  #:use-module (gnu packages curl)
  #:use-module (gnu packages libffi)
  #:use-module (gnu packages xml)
  #:use-module (gnu packages crypto)
  #:use-module (gnu packages autotools)
  #:use-module (gnu services web)
  #:use-module (beaver system)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (ice-9 popen)
  #:use-module (ice-9 match)
  #:use-module (ice-9 rdelim)
  #:use-module (ice-9 textual-ports)
  #:use-module (srfi srfi-9)
  #:use-module (srfi srfi-9 gnu)
  #:export (requisomatic-webapp medecinsengreve-webapp))

(define-public python-ipaddr
  (package
    (name "python-ipaddr")
    (version "2.2.0")
    (source
      (origin
        (method url-fetch)
        (uri (pypi-uri "ipaddr" version))
        (sha256
          (base32
            "1ml8r8z3f0mnn381qs1snbffa920i9ycp6mm2am1d3aqczkdz4j0"))))
    (build-system python-build-system)
    (home-page "https://github.com/google/ipaddr-py")
    (synopsis
      "Google's IP address manipulation library")
    (description
      "Google's IP address manipulation library")
    (license license:asl2.0)))

(define-public python-ipwhois
  (package
    (name "python-ipwhois")
    (version "1.2.0")
    (source
      (origin
        (method url-fetch)
        (uri (pypi-uri "ipwhois" version))
        (sha256
          (base32
            "1gjbr2bbarhz47nk8kqpnz4cci8gp3imd54f0hd20hc07gpky7l3"))))
    (build-system python-build-system)
    (propagated-inputs
      `(("python-dnspython" ,python-dnspython-1.16)
        ("python-ipaddr" ,python-ipaddr)))
    (home-page "https://github.com/secynic/ipwhois")
    (synopsis
      "Retrieve and parse whois data for IPv4 and IPv6 addresses.")
    (description
      "Retrieve and parse whois data for IPv4 and IPv6 addresses.")
    (license license:bsd-3)))

(define-public python-markdown2
  (package
    (name "python-markdown2")
    (version "2.4.0")
    (source
      (origin
        (method url-fetch)
        (uri (pypi-uri "markdown2" version))
        (sha256
          (base32
            "06wvhai41in8xdvwmn97d6d0fyvlhsqyj0agd27zdrj4wpq6kmr8"))))
    (build-system python-build-system)
    (home-page
      "https://github.com/trentm/python-markdown2")
    (synopsis
      "A fast and complete Python implementation of Markdown")
    (description
      "A fast and complete Python implementation of Markdown")
    (license license:expat)))

(define-public python-secretary
  (package
    (name "python-secretary")
    (version "ebaa46b1378a21af6cfd914a1804b359ddd9a3e5")
    (source
      (origin
        (method git-fetch)
      (uri (git-reference
            (url "https://github.com/Jenselme/secretary")
            ;; Fork of the official https://github.com/christopher-ramirez/secretary
            ;; The fork works with the new version of jinja
            (commit version)))
      (file-name (git-file-name name version))
      (sha256
       (base32 "1bdp70kkc9ihc5hzn1nvqcdrfx5rvwq3c1sj49b2r4djc1arpy3i"))))
    (build-system python-build-system)
    (propagated-inputs
      `(("python-jinja2" ,python-jinja2)
        ("python-markdown2" ,python-markdown2)))
    (arguments
     `(#:phases
       (modify-phases %standard-phases
         (delete 'check))))
    (home-page
      "https://github.com/christopher-ramirez/secretary")
    (synopsis
      "Take the power of Jinja2 templates to OpenOffice or LibreOffice.")
    (description
      "Take the power of Jinja2 templates to OpenOffice or LibreOffice.")
    (license license:expat)))

(define *requisomatic-version* "1.0.3")

(define-public requisomatic
  (package
   (name "requisomatic")
   (version *requisomatic-version*)
   (source
    (origin
      (method git-fetch)
      (uri (git-reference
            (url "https://gitlab.com/edouardklein/requisomatic")
             (commit version)))
      (file-name (git-file-name name version))
      (sha256
       (base32 "1krwhvpxcbq9xyhphb9pfn6w6qkkkrsxlnlpblvnmqcn0ql6sczp"))))
   (propagated-inputs `(("python" ,python)
                        ("python-flask" ,python-flask)
                        ("python-ipwhois" ,python-ipwhois)
                        ("python-pandas" ,python-pandas)
                        ("python-pygments" ,python-pygments)
                        ("python-secretary" ,python-secretary)
                        ("curl" ,curl)))
   (build-system copy-build-system)
   (arguments
    `(#:install-plan '(("./" "bin/requisomatic"))
      #:phases
      (modify-phases %standard-phases
        (add-before
            'build 'check
          (lambda* (#:key outputs #:allow-other-keys)
            (let* ((dir (string-append
                         (assoc-ref outputs "out")
                         "/bin/requisomatic")))
              (chdir dir)
              (invoke "make" "test")
              #t))))))
   (synopsis "Quickly edit multiple subpoenas")
   (description
    "Give IP, get supboenas.")
   (home-page "https://gitlab.com/edouardklein/requisomatic")
   (license license:agpl3+)))

(define serviceable-requisomatic
  (package
   (name "serviceable-requisomatic")
   (version *requisomatic-version*)
   (source #f)
   (propagated-inputs
    `(("requisomatic" ,requisomatic)
      ("gunicorn" ,gunicorn)
      ("bash" ,bash)))
   (build-system trivial-build-system)
   (arguments
    `(#:modules ((guix build utils))
      #:builder
      (begin
        (use-modules (guix build utils))
        (let* ((bash (assoc-ref %build-inputs "bash"))
               (requisomatic (assoc-ref %build-inputs "requisomatic"))
               (dir (string-append (assoc-ref %outputs "out") "/bin"))
               (fname (string-append dir "/requisomatic-server")))
          (mkdir-p  dir)
          (with-output-to-file fname
            (lambda _
              (display (string-append "#!" bash "/bin/bash\n"))
              (display "source /run/current-system/profile/etc/profile\n")
              (display "REQUISOMATIC_DB_FILE=$1 gunicorn --bind=$2 --pid=$3 requisomatic:app\n")))
          (chmod fname #o755)
          #t))))
   (synopsis "A custom package to run requisomatic as a server")
   (description #f)
   (license #f)
   (home-page #f)))

(define-record-type* <requisomatic-configuration>
  requisomatic-configuration make-requisomatic-configuration
  requisomatic-configuation?
  (user          requisomatic-configuration-user
                 (default "requisomatic"))         ;string
  (group         requisomatic-configuration-group         ;string
                 (default "requisomatic"))
  (db-file       requisomatic-db-file   ; path
                 (default "/var/lib/requisomatic/db.sqlite3"))
  (log-file      requisomatic-log-file ;path
                 (default "/var/log/requisomatic.log"))
  (bind-to       requisomatic-bind-to  ; https://docs.gunicorn.org/en/stable/run.html#commonly-used-arguments
                 ;; see the --bind option of gunicorn
                 (default "127.0.0.1:8000"))
  (pid-file      requisomatic-pid-file ;path
                 (default "/var/run/requisomatic/gunicorn.pid")))

(define requisomatic-shepherd
  (match-lambda
   (($ <requisomatic-configuration> user group db-file log-file bind-to pid-file)
    (with-imported-modules (source-module-closure
                            '((guix build utils)
                              (gnu build shepherd)
                              (gnu system file-systems)))
      (list (shepherd-service
             (provision '(requisomatic))
             (requirement '(user-processes networking))
             (documentation (string-append "Run the requisomatic web server with gunicorn"))
             (auto-start? #t)
             (start #~(begin
                        (format #t "coucou************************************\n")
                        (use-modules (guix build utils)
                                     (gnu build shepherd)
                                     (gnu system file-systems))
                        (make-forkexec-constructor
                         '(#$(file-append serviceable-requisomatic "/bin/requisomatic-server") #$db-file #$bind-to #$pid-file)
                         #:directory (string-append #$requisomatic "/bin/requisomatic/")
                         #:pid-file #$pid-file
                         #:log-file #$log-file
                         #:user #$user
                         #:group #$group
                         )))
             (stop #~(make-kill-destructor))))))))

(define requisomatic-activation
  (match-lambda
   (($ <requisomatic-configuration> user group db-file log-file bind-to pid-file)
    (with-imported-modules '((guix build utils))
      #~(begin
           (use-modules (guix build utils))
           (let ((db-dir  (dirname #$db-file))
                 (pid-dir (dirname #$pid-file)))
             (mkdir-p db-dir)
             (chown db-dir (passwd:uid (getpwnam #$user)) (group:gid (getgrnam #$group)))
             (mkdir-p pid-dir)
             (chown pid-dir (passwd:uid (getpwnam #$user)) (group:gid (getgrnam #$group)))))))))

(define requisomatic-account
  (match-lambda
   (($ <requisomatic-configuration> user group db-file log-file bind-to pid-file)
    (list
     (user-group
      (name group))
     (user-account
      (name user)
      (group group))))))

(define requisomatic-service-type
  (service-type (name 'requisomatic)
                (extensions
                 (list (service-extension shepherd-root-service-type
                                          requisomatic-shepherd)
                       (service-extension activation-service-type
                                          requisomatic-activation)
                       (service-extension account-service-type
                                          requisomatic-account)
                       (service-extension profile-service-type
                                          (const (list serviceable-requisomatic)))))
                (default-value (requisomatic-configuration))
                (description "Run the requisomatic web application with gunicorn.")))

(define* (requisomatic-webapp os #:key
                                     (user "requisomatic")
                                     (group "requisomatic")
                                     (pid-file "/var/run/requisomatic/gunicorn.pid")
                                     (db-file "/var/lib/requisomatic/db.sqlite3")
                                     (port 8000)
                                     (ip "127.0.0.1")
                                     (log-file "/var/log/requisomatic.log"))
  (operating-system
    (inherit os)
    (services
     (cons (service requisomatic-service-type
                    (requisomatic-configuration
                     (user user)
                     (group group)
                     (db-file db-file)
                     (log-file log-file)
                     (pid-file pid-file)
                     (bind-to (format #f "~a:~a" ip port))))
           (operating-system-user-services os)))))

(define-public python-dice
  (package
    (name "python-dice")
    (version "3.1.2")
    (source (origin
              (method url-fetch)
              (uri (pypi-uri "dice" version))
              (sha256
               (base32
                "1x6lqlijdi65cg49dpplmiksn36v0a91c4bkhqqgc9vkzmy4gpz3"))))
    (build-system python-build-system)
    (propagated-inputs (list python-docopt python-pyparsing python-pytest))
    (home-page "https://github.com/borntyping/python-dice")
    (synopsis "A library for parsing and evaluating dice notation")
    (description
     "This package provides a library for parsing and evaluating dice notation")
    (license license:expat)))

(define-public python-coincurve
  (package
    (name "python-coincurve")
    (version "18.0.0")
    (source
     (origin
       ;; (method url-fetch)
       ;; (uri (pypi-uri "coincurve" version))
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/ofek/coincurve")
             (commit "2dfea673835e524ffaeb11dc1c2aecaf23188195")))
       (sha256
        (base32 "0sclzqcjbx09asbmls7zxdq2yydyz3ycq4nab8v36wnvz1qvrx3a"))))
    (build-system python-build-system)
    (arguments
     `(#:phases
       (modify-phases %standard-phases
         (add-before 'build 'setenv
           (lambda* (#:key inputs #:allow-other-keys)
             (let ((libsecp256k1 (assoc-ref inputs "libsecp256k1")))
               ;; Make the build find our version of the lib instead of downloading it
               (setenv "LIB_DIR" (string-append libsecp256k1 "/lib"))
               ;; Trick install_egg_info into thinking the source code of the lib is there
               (mkdir-p "libsecp256k1/")
               (invoke "touch" "libsecp256k1/autogen.sh")
               #t)))
         (delete 'check))))
    (native-inputs (list autoconf automake libtool libsecp256k1 ))
    (propagated-inputs (list libsecp256k1 python-asn1crypto python-cffi python-requests))
    (home-page "")
    (synopsis "Cross-platform Python CFFI bindings for libsecp256k1")
    (description "Cross-platform Python CFFI bindings for libsecp256k1")
    (license #f)))

(define-public python-green
  (package
    (name "python-green")
    (version "3.4.3")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "green" version))
       (sha256
        (base32 "19k8fc97yy65702ny46alwnvbg425jnmh6k0vm8kicawgfvx0rc8"))))
    (build-system python-build-system)
    (propagated-inputs (list python-colorama python-coverage python-lxml
                             python-unidecode))
    (home-page "https://github.com/CleanCut/green")
    (synopsis "Green is a clean, colorful, fast python test runner.")
    (description "Green is a clean, colorful, fast python test runner.")
    (license license:expat)))

(define-public python-btcrecover
  (package
    (name "python-btcrecover")
    (version "1.12.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/3rdIteration/btcrecover")
             (commit "74fee3f0c38f8bd05e187012f51b1ad26ca9a145")))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1av40kb5v9yrv7qm4wpa75v0bxwk86mscf02s07sakj7ma0x6kn8"))))
    (propagated-inputs (list python-coincurve python-green python-protobuf python-pycryptodome
                             python-requests python))
    (build-system copy-build-system)
    (arguments
     `(#:install-plan '(("./" "bin/btcrecover"))
       #:phases
       (modify-phases %standard-phases
         (add-before
             'build 'check
           (lambda* (#:key outputs #:allow-other-keys)
             (let* ((dir (string-append
                          (assoc-ref outputs "out")
                          "/bin/btcrecover")))
               (chdir dir)
               (setenv "HOME" (getcwd))
               (invoke "python3" "run-all-tests.py" "-vv")
               #t))))))
    (synopsis "Open source wallet password and seed recovery tool.")
   (description
    "For seed based recovery, this is primarily useful in situations where you have lost/forgotten parts of your mnemonic, or have made an error transcribing it. (So you are either seeing an empty wallet or gettign an error that your seed is invalid)

For wallet password or passphrase recovery, it is primarily useful if you have a reasonable idea about what your password might be.")
   (home-page "https://btcrecover.readthedocs.io")
   (license #f)))

(define-public python-bip32
  (package
    (name "python-bip32")
    (version "3.4")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/darosior/python-bip32")
             (commit "1492d39312f1d9630363c292f6ab8beb8ceb16dd")))
       (sha256
        (base32 "048zwh1i11jbs6h8j8sqbl7kx5hcyhr7i61mq5snl3fpbr3hmid3"))))
    (build-system python-build-system)
    (propagated-inputs (list python-base58 python-coincurve))
    (home-page "http://github.com/darosior/python-bip32")
    (synopsis "Minimalistic implementation of the BIP32 key derivation scheme")
    (description
     "Minimalistic implementation of the BIP32 key derivation scheme")
    (license license:expat)))


(define-public python-3.11
  (package
    (name "python-3.11")
    (version "3.11.10")
    (source
     (origin
       (method url-fetch)
       (uri (string-append "https://www.python.org/ftp/python/" version
                           "/Python-" version ".tar.xz"))
       (sha256
        (base32 "0wp3psmpmxnhhi76pk9y44p021aadjh4j2fb2ldfc019j5p3b907"))
       (patches (search-patches "python-3-deterministic-build-info.patch"))
       (modules '((guix build utils)))
       (snippet '(begin
                   ;; Delete the bundled copy of libexpat.
                   (delete-file-recursively "Modules/expat")
                   (substitute* "Modules/Setup"
                     ;; Link Expat instead of embedding the bundled one.
                     (("^#pyexpat.*")
                      "pyexpat pyexpat.c -lexpat\n"))
                   ;; Delete windows binaries
                   (for-each delete-file
                             (find-files "Lib/distutils/command" "\\.exe$"))))))
    (outputs '("out" "tk" ;tkinter; adds 50 MiB to the closure
               "idle")) ;programming environment; weighs 5MB
    (build-system gnu-build-system)
    (arguments
     `(#:tests? #f
       #:configure-flags (list "--enable-shared" ;allow embedding
                               "--with-system-expat" ;for XML support
                               "--with-system-ffi" ;build ctypes
                               "--with-ensurepip=install" ;install pip and setuptools
                               "--with-computed-gotos" ;main interpreter loop optimization
                               "--enable-unicode=ucs4"
                               "--without-static-libpython"
                               "--enable-loadable-sqlite-extensions"

                               ;; FIXME: These flags makes Python significantly faster,
                               ;; but leads to non-reproducible binaries.
                               "--with-lto"   ;increase size by 20MB, but 15% speedup
                                "--enable-optimizations"

                               ;; Prevent the installed _sysconfigdata.py from retaining
                               ;; a reference to coreutils.
                               "INSTALL=install -c"
                               "MKDIR_P=mkdir -p"

                               ;; Disable runtime check failing if cross-compiling, see:
                               ;; https://lists.yoctoproject.org/pipermail/poky/2013-June/008997.html
                               ,@(if (%current-target-system)
                                     '("ac_cv_buggy_getaddrinfo=no"
                                       "ac_cv_file__dev_ptmx=no"
                                       "ac_cv_file__dev_ptc=no")
                                     '())
                               ;; -fno-semantic-interposition reinstates some
                               ;; optimizations by gcc leading to around 15% speedup.
                               ;; This is the default starting from python 3.10.
                               "CFLAGS=-fno-semantic-interposition"
                               (string-append "LDFLAGS=-Wl,-rpath="
                                              (assoc-ref %outputs "out")
                                              "/lib"
                                              " -fno-semantic-interposition"
                                              " -lffi"))
       #:modules ((ice-9 ftw)
                  (ice-9 match)
                  (guix build utils)
                  (guix build gnu-build-system))

       #:phases (modify-phases %standard-phases
                  ,@(if (system-hurd?)
                        `((add-after 'unpack
                                     'disable-multi-processing
                                     (lambda _
                                       (substitute* "Makefile.pre.in"
                                         (("-j0")
                                          "-j1")))))
                        '())
                  (add-before 'configure 'patch-lib-shells
                    (lambda _
                      ;; This variable is used in setup.py to enable cross compilation
                      ;; specific switches. As it is not set properly by configure
                      ;; script, set it manually.
                      ,@(if (%current-target-system)
                            '((setenv "_PYTHON_HOST_PLATFORM" ""))
                            '())
                      ;; Filter for existing files, since some may not exist in all
                      ;; versions of python that are built with this recipe.
                      (substitute* (filter file-exists?
                                           '("Lib/subprocess.py"
                                             "Lib/popen2.py"
                                             "Lib/distutils/tests/test_spawn.py"
                                             "Lib/test/support/__init__.py"
                                             "Lib/test/test_subprocess.py"))
                        (("/bin/sh")
                         (which "sh")))))
                  (add-before 'configure 'do-not-record-configure-flags
                    (lambda* (#:key configure-flags #:allow-other-keys)
                      ;; Remove configure flags from the installed '_sysconfigdata.py'
                      ;; and 'Makefile' so we don't end up keeping references to the
                      ;; build tools.
                      ;;
                      ;; Preserve at least '--with-system-ffi' since otherwise the
                      ;; thing tries to build libffi, fails, and we end up with a
                      ;; Python that lacks ctypes.
                      (substitute* "configure"
                        (("^CONFIG_ARGS=.*$")
                         (format #f "CONFIG_ARGS='~a'\n"
                                 (if (member "--with-system-ffi"
                                             configure-flags)
                                     "--with-system-ffi" ""))))))
                  (add-before 'check 'pre-check
                    (lambda _
                      ;; 'Lib/test/test_site.py' needs a valid $HOME
                      (setenv "HOME"
                              (getcwd))))
                  (add-after 'unpack 'set-source-file-times-to-1980
                    ;; XXX One of the tests uses a ZIP library to pack up some of the
                    ;; source tree, and fails with "ZIP does not support timestamps
                    ;; before 1980".  Work around this by setting the file times in the
                    ;; source tree to sometime in early 1980.
                    (lambda _
                      (let ((circa-1980 (* 10 366 24 60 60)))
                        (ftw "."
                             (lambda (file stat flag)
                               (utime file circa-1980 circa-1980) #t)))))
                  (add-after 'unpack 'remove-windows-binaries
                    (lambda _
                      ;; Delete .exe from embedded .whl (zip) files
                      (for-each (lambda (whl)
                                  (let ((dir "whl-content")
                                        (circa-1980 (* 10 366 24 60 60)))
                                    (mkdir-p dir)
                                    (with-directory-excursion dir
                                      (let ((whl (string-append "../" whl)))
                                        (invoke "unzip" whl)
                                        (for-each delete-file
                                                  (find-files "." "\\.exe$"))
                                        (delete-file whl)
                                        ;; Reset timestamps to prevent them from ending
                                        ;; up in the Zip archive.
                                        (ftw "."
                                             (lambda (file stat flag)
                                               (utime file circa-1980
                                                      circa-1980) #t))
                                        (apply invoke "zip" "-X" whl
                                               (find-files "."
                                                           #:directories? #t))))
                                    (delete-file-recursively dir)))
                                (find-files "Lib/ensurepip" "\\.whl$"))))
                  (add-after 'install 'remove-tests
                    ;; Remove 25 MiB of unneeded unit tests.  Keep test_support.*
                    ;; because these files are used by some libraries out there.
                    (lambda* (#:key outputs #:allow-other-keys)
                      (let ((out (assoc-ref outputs "out")))
                        (match (scandir (string-append out "/lib")
                                        (lambda (name)
                                          (string-prefix? "python" name)))
                          ((pythonX.Y)
                           (let ((testdir (string-append out "/lib/" pythonX.Y
                                                         "/test")))
                             (with-directory-excursion testdir
                               (for-each delete-file-recursively
                                         (scandir testdir
                                                  (match-lambda
                                                    ((or "." "..")
                                                     #f)
                                                    ("support" #f)
                                                    (file (not (string-prefix?
                                                                "test_support."
                                                                file))))))
                               (call-with-output-file "__init__.py"
                                 (const #t))))
                           (let ((libdir (string-append out "/lib/" pythonX.Y)))
                             (for-each (lambda (directory)
                                         (let ((dir (string-append libdir "/"
                                                                   directory)))
                                           (when (file-exists? dir)
                                             (delete-file-recursively dir))))
                                       '("email/test" "ctypes/test"
                                         "unittest/test"
                                         "tkinter/test"
                                         "sqlite3/test"
                                         "bsddb/test"
                                         "lib-tk/test"
                                         "json/tests"
                                         "distutils/tests"))))))))
                  (add-after 'remove-tests 'move-tk-inter
                    (lambda* (#:key outputs inputs #:allow-other-keys)
                      ;; When Tkinter support is built move it to a separate output so
                      ;; that the main output doesn't contain a reference to Tcl/Tk.
                      (let ((out (assoc-ref outputs "out"))
                            (tk (assoc-ref outputs "tk")))
                        (when tk
                          (match (find-files out "tkinter.*\\.so")
                            ((tkinter.so)
                             ;; The .so is in OUT/lib/pythonX.Y/lib-dynload, but we
                             ;; want it under TK/lib/pythonX.Y/site-packages.
                             (let* ((len (string-length out))
                                    (target (string-append tk "/"
                                                           (string-drop (dirname
                                                                         (dirname
                                                                          tkinter.so))
                                                                        len)
                                                           "/site-packages")))
                               (install-file tkinter.so target)
                               (delete-file tkinter.so))))
                          ;; Remove explicit store path references.
                          (let ((tcl (assoc-ref inputs "tcl"))
                                (tk (assoc-ref inputs "tk")))
                            (substitute* (find-files (string-append out "/lib")
                                          "^(_sysconfigdata_.*\\.py|Makefile)$")
                              (((string-append "-L" tk "/lib"))
                               "")
                              (((string-append "-L" tcl "/lib"))
                               "")))))))
                  (add-after 'move-tk-inter 'move-idle
                    (lambda* (#:key outputs #:allow-other-keys)
                      ;; when idle is built, move it to a separate output to save some
                      ;; space (5MB)
                      (let ((out (assoc-ref outputs "out"))
                            (idle (assoc-ref outputs "idle")))
                        (when idle
                          (for-each (lambda (file)
                                      (let ((target (string-append idle
                                                                   "/bin/"
                                                                   (basename
                                                                    file))))
                                        (install-file file
                                                      (dirname target))
                                        (delete-file file)))
                                    (find-files (string-append out "/bin")
                                                "^idle"))
                          (match (find-files out "^idlelib$"
                                             #:directories? #t)
                            ((idlelib)
                             (let* ((len (string-length out))
                                    (target (string-append idle "/"
                                                           (string-drop
                                                            idlelib len)
                                                           "/site-packages")))
                               (mkdir-p (dirname target))
                               (rename-file idlelib target))))))))
                  (add-after 'move-idle 'rebuild-bytecode
                    (lambda* (#:key outputs #:allow-other-keys)
                      (let ((out (assoc-ref outputs "out")))
                        ;; Disable hash randomization to ensure the generated .pycs
                        ;; are reproducible.
                        (setenv "PYTHONHASHSEED" "0")

                        (for-each (lambda (output)
                                    ;; XXX: Delete existing pycs generated by the build
                                    ;; system beforehand because the -f argument does
                                    ;; not necessarily overwrite all files, leading to
                                    ;; indeterministic results.
                                    (for-each (lambda (pyc)
                                                (delete-file pyc))
                                              (find-files output "\\.pyc$"))

                                    (apply invoke
                                           `(,,(if (%current-target-system)
                                                   "python3"
                                                   '(string-append out
                                                     "/bin/python3")) "-m"
                                             "compileall"
                                             "-o"
                                             "0"
                                             "-o"
                                             "1"
                                             "-o"
                                             "2"
                                             "-f" ;force rebuild
                                             "--invalidation-mode=unchecked-hash"
                                             ;; Don't build lib2to3, because it's
                                             ;; Python 2 code.
                                             "-x"
                                             "lib2to3/.*"
                                             ,output)))
                                  (map cdr outputs)))))
                  (add-before 'check 'set-TZDIR
                    (lambda* (#:key inputs native-inputs #:allow-other-keys)
                      ;; test_email requires the Olson time zone database.
                      (setenv "TZDIR"
                              (string-append (assoc-ref (or native-inputs
                                                            inputs) "tzdata")
                                             "/share/zoneinfo"))))
                  (add-after 'install 'install-sitecustomize.py
                    ,(customize-site version)))))
    (inputs (list bzip2
                  expat
                  gdbm
                  libffi ;for ctypes
                  sqlite ;for sqlite extension
                  openssl
                  readline
                  zlib
                  tcl
                  tk)) ;for tkinter
    (native-inputs `(("tzdata" ,tzdata-for-tests)
                     ("unzip" ,unzip)
                     ("zip" ,(@ (gnu packages compression) zip))
                     ("pkg-config" ,pkg-config)
                     ("sitecustomize.py" ,(local-file (search-auxiliary-file
                                                       "python/sitecustomize.py")))
                     ;; When cross-compiling, a native version of Python itself is needed.
                     ,@(if (%current-target-system)
                           `(("python" ,this-package)
                             ("which" ,which))
                           '())))
    (native-search-paths
     (list (guix-pythonpath-search-path version)
           ;; Used to locate tzdata by the zoneinfo module introduced in
           ;; Python 3.9.
           (search-path-specification
            (variable "PYTHONTZPATH")
            (files (list "share/zoneinfo")))))
    (home-page "https://www.python.org")
    (synopsis "High-level, dynamically-typed programming language")
    (description
     "Python is a remarkably powerful dynamic programming language that
is used in a wide variety of application domains.  Some of its key
distinguishing features include: clear, readable syntax; strong
introspection capabilities; intuitive object orientation; natural
expression of procedural code; full modularity, supporting hierarchical
packages; exception-based error handling; and very high level dynamic
data types.")
    (properties '((cpe-name . "python")))
    (license license:psfl)))

(define-public medecinsengreve
  (package
    (name "medecinsengreve")
    (version "0.4.2")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://gitlab.com/edouardklein/medecinsengreve.fr")
             (commit version)))
       (file-name (git-file-name name version))
       (sha256
        (base32 "0y80x6yxmz7rclplf2mpcrbi9794403ch7lm1pypr84pfpx1wk64"))))
    (build-system gnu-build-system)
    (arguments
     (list
      #:tests? #f
      #:phases
      #~(modify-phases %standard-phases
          (delete 'configure)
          (delete 'build)
          (delete 'check)
          (replace 'install
            (lambda* (#:key outputs #:allow-other-keys)
              (use-modules (guix build utils))
              (let* ((out (assoc-ref outputs "out"))
                     (appdir (string-append out "/share/medecinsengreve"))
                     (bindir (string-append out "/bin")))
                (mkdir-p appdir)
                ;; gnu-build-system builds out-of-tree, so during 'install' we
                ;; are typically in the build directory, with sources in
                ;; ../source. Fall back to "." for robustness.
                (let ((src (if (file-exists? "../source") "../source" ".")))
                  (copy-recursively src appdir))
                (mkdir-p bindir)

	                (call-with-output-file (string-append bindir "/medecinsengreve")
	                  (lambda (port)
	                    (format port "#!/bin/sh\n")
	                    (format port "set -e\n")
	                    (format port "[ -r /run/current-system/profile/etc/profile ] && . /run/current-system/profile/etc/profile\n")
	                    (format port "set -u\n")
	                    (format port "STATE_DIR=\"${MEDECINSENGREVE_STATE_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/medecinsengreve}\"\n")
	                    (format port "STATIC_DIR=\"${STATIC_DIR:-$STATE_DIR/static}\"\n")
	                    (format port "TMP_DIR=\"$STATE_DIR/tmp\"\n")
	                    (format port "PID_FILE=\"${PID_FILE:-$STATE_DIR/gunicorn.pid}\"\n")
	                    (format port "GUNICORN_WORKERS=\"${GUNICORN_WORKERS:-2}\"\n")
	                    (format port "mkdir -p \"$STATIC_DIR\" \"$TMP_DIR\"\n")
	                    (format port "mkdir -p \"$(dirname \"$PID_FILE\")\"\n")
	                    (format port "export STRIKE_DB=\"${STRIKE_DB:-$STATE_DIR/strike.sqlite}\"\n")
	                    (format port "export CONTACT_DB=\"${CONTACT_DB:-$STATE_DIR/contact.sqlite}\"\n")
	                    (format port "export INDEX_REBUILD_FLAG=\"${INDEX_REBUILD_FLAG:-$TMP_DIR/index-rebuild.flag}\"\n")
	                    (format port "export EXPORT_ACTIVE_TOKENS_PATH=\"${EXPORT_ACTIVE_TOKENS_PATH:-$TMP_DIR/export-active-tokens.tsv}\"\n")
	                    (format port "export EXPORT_STAGING_DIR=\"${EXPORT_STAGING_DIR:-$TMP_DIR}\"\n")
	                    (format port "export STATIC_DIR\n")
	                    (format port "if [ ! -f \"$STATIC_DIR/invalid-inputs.html\" ]; then cp \"~a/static/invalid-inputs.html\" \"$STATIC_DIR/invalid-inputs.html\"; fi\n" appdir)
	                    (format port "if [ ! -f \"$STATIC_DIR/app.css\" ]; then cp \"~a/static/app.css\" \"$STATIC_DIR/app.css\"; fi\n" appdir)
                            (format port "if [ ! -f \"$STATIC_DIR/requisition.html\" ]; then cp \"~a/static/requisition.html\" \"$STATIC_DIR/requisition.html\"; fi\n" appdir)
	                    (format port "if [ ! -f \"$STATIC_DIR/jm-logo-only.svg\" ]; then cp \"~a/static/jm-logo-only.svg\" \"$STATIC_DIR/jm-logo-only.svg\"; fi\n" appdir)
	                    (format port "if [ ! -d \"$STATIC_DIR/kit\" ]; then cp -r \"~a/static/kit\" \"$STATIC_DIR/kit\"; fi\n" appdir)
	                    (format port "if [ ! -f \"$STATIC_DIR/index.html\" ]; then PYTHONPATH=\"~a${PYTHONPATH:+:$PYTHONPATH}\" python3 \"~a/index.py\" --once --db-path \"$STRIKE_DB\" --output \"$STATIC_DIR/index.html\"; fi\n" appdir appdir)
	                    (format port "export PYTHONPATH=\"~a${PYTHONPATH:+:$PYTHONPATH}\"\n" appdir)
	                    (format port "HOST=\"${HOST:-127.0.0.1}\"\n")
	                    (format port "PORT=\"${PORT:-5000}\"\n")
	                    (format port "exec \"~a\" --workers \"$GUNICORN_WORKERS\" --bind \"$HOST:$PORT\" --pid \"$PID_FILE\" --access-logfile - --error-logfile - app:app\n"
	                            #$(file-append gunicorn "/bin/gunicorn"))))
                (chmod (string-append bindir "/medecinsengreve") #o555)

	                (call-with-output-file (string-append bindir "/medecinsengreve-index-watch")
	                  (lambda (port)
	                    (format port "#!/bin/sh\n")
	                    (format port "set -e\n")
	                    (format port "[ -r /run/current-system/profile/etc/profile ] && . /run/current-system/profile/etc/profile\n")
	                    (format port "set -u\n")
	                    (format port "STATE_DIR=\"${MEDECINSENGREVE_STATE_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/medecinsengreve}\"\n")
	                    (format port "STATIC_DIR=\"${STATIC_DIR:-$STATE_DIR/static}\"\n")
	                    (format port "TMP_DIR=\"$STATE_DIR/tmp\"\n")
	                    (format port "mkdir -p \"$STATIC_DIR\" \"$TMP_DIR\"\n")
	                    (format port "export STRIKE_DB=\"${STRIKE_DB:-$STATE_DIR/strike.sqlite}\"\n")
                    (format port "export INDEX_REBUILD_FLAG=\"${INDEX_REBUILD_FLAG:-$TMP_DIR/index-rebuild.flag}\"\n")
                    (format port "if [ ! -f \"$STATIC_DIR/invalid-inputs.html\" ]; then cp \"~a/static/invalid-inputs.html\" \"$STATIC_DIR/invalid-inputs.html\"; fi\n" appdir)
                    (format port "if [ ! -f \"$STATIC_DIR/app.css\" ]; then cp \"~a/static/app.css\" \"$STATIC_DIR/app.css\"; fi\n" appdir)
                    (format port "if [ ! -f \"$STATIC_DIR/requisition.html\" ]; then cp \"~a/static/requisition.html\" \"$STATIC_DIR/requisition.html\"; fi\n" appdir)
                    (format port "if [ ! -f \"$STATIC_DIR/jm-logo-only.svg\" ]; then cp \"~a/static/jm-logo-only.svg\" \"$STATIC_DIR/jm-logo-only.svg\"; fi\n" appdir)
                    (format port "if [ ! -d \"$STATIC_DIR/kit\" ]; then cp -r \"~a/static/kit\" \"$STATIC_DIR/kit\"; fi\n" appdir)
                    (format port "export PYTHONPATH=\"~a${PYTHONPATH:+:$PYTHONPATH}\"\n" appdir)
                    (format port "exec python3 \"~a/index.py\" --db-path \"$STRIKE_DB\" --output \"$STATIC_DIR/index.html\" --flag \"$INDEX_REBUILD_FLAG\" --interval \"${INDEX_DEBOUNCE_SECONDS:-1.0}\"\n" appdir)))
	                (chmod (string-append bindir "/medecinsengreve-index-watch") #o555)
	                #t))))))
	    (propagated-inputs
	     (list python
	           gunicorn
	           python-flask
	           python-seaborn
	           python-matplotlib
	           python-pandas))
    (home-page "https://medecinsengreve.fr/")
    (synopsis "Flask web app for strike declarations")
    (description
     "A small Flask web application to record strike intent declarations and
render a static homepage via an index watcher.")
    (license license:agpl3+)))

;; --- System service ---------------------------------------------------------

(define-record-type* <medecinsengreve-configuration>
  medecinsengreve-configuration make-medecinsengreve-configuration
  medecinsengreve-configuration?
  (user             medecinsengreve-user             (default "medecinsengreve"))
  (group            medecinsengreve-group            (default "medecinsengreve"))

  ;; Where the service keeps its mutable state (DBs, static output, temp files).
  (state-directory  medecinsengreve-state-directory  (default "/var/lib/medecinsengreve"))
  (static-directory medecinsengreve-static-directory (default "/var/lib/medecinsengreve/static"))
  (tmp-directory    medecinsengreve-tmp-directory    (default "/var/lib/medecinsengreve/tmp"))

  ;; App configuration (mirrors config.py; values are passed via env vars).
  (months           medecinsengreve-months           (default '("2026-01" "2026-02")))
  (rpps-hashes      medecinsengreve-rpps-hashes      (default "/var/lib/medecinsengreve/rpps_hashes.txt"))
  (salt             medecinsengreve-salt             (default ""))
  (max-field-length medecinsengreve-max-field-length (default 1024))
  (max-selected-dates medecinsengreve-max-selected-dates
                      (default 62)) ; 2 months * 31 days by default
  (static-index-path medecinsengreve-static-index-path
                     (default "/var/lib/medecinsengreve/static/index.html"))

  ;; App endpoints.
  (host             medecinsengreve-host             (default "127.0.0.1"))
  (port             medecinsengreve-port             (default 5000))
  (pid-file         medecinsengreve-pid-file         (default "/var/run/medecinsengreve/gunicorn.pid"))
  (gunicorn-workers medecinsengreve-gunicorn-workers (default 2))

  ;; Databases.
  (strike-db        medecinsengreve-strike-db        (default "/var/lib/medecinsengreve/strike.sqlite"))
  (contact-db       medecinsengreve-contact-db       (default "/var/lib/medecinsengreve/contact.sqlite"))

  ;; Index watcher configuration.
  (index-rebuild-flag medecinsengreve-index-rebuild-flag
                      (default "/var/lib/medecinsengreve/tmp/index-rebuild.flag"))
  (index-interval     medecinsengreve-index-interval
                      (default 1.0))

  ;; `/export.zip` authentication config (mirrors config.py; values are passed via env vars).
  (export-auth-salt            medecinsengreve-export-auth-salt
                               (default "test-salt"))
  (export-inactive-auth-hashes medecinsengreve-export-inactive-auth-hashes
                               (default '("d8547d5eb00490babe8e8dfd60b22bc5865e8b025bbb429de14c9c5992a77f56")))
  (export-active-tokens-path   medecinsengreve-export-active-tokens-path
                               (default "/var/lib/medecinsengreve/tmp/export-active-tokens.tsv"))
  (export-token-ttl-seconds    medecinsengreve-export-token-ttl-seconds
                               (default 5.0))
  (export-token-cookie-name    medecinsengreve-export-token-cookie-name
                               (default "export_token"))

  ;; Logs.
  (log-directory    medecinsengreve-log-directory    (default "/var/log/medecinsengreve"))
  (app-log-file     medecinsengreve-app-log-file     (default "/var/log/medecinsengreve/app.log"))
  (index-log-file   medecinsengreve-index-log-file   (default "/var/log/medecinsengreve/index.log"))

  ;; Nginx integration (optional, used when nginx service is present).
  (domains          medecinsengreve-domains          (default '("medecinsengreve.fr")))
  (nginx-htpasswd   medecinsengreve-nginx-htpasswd   (default "/etc/nginx/medecinsengreve.htpasswd"))
  (nginx-listen     medecinsengreve-nginx-listen     (default 80))
  (nginx-cert-paths medecinsengreve-nginx-cert-paths (default '())))

(define medecinsengreve-accounts
  (match-lambda
    (($ <medecinsengreve-configuration> user group
                                       _state-dir _static-dir _tmp-dir
                                       _months _rpps-hashes _salt _max-field _max-days _static-index
                                       _host _port _pid-file _gunicorn-workers
                                       _strike-db _contact-db
                                       _flag-path _interval
                                       _export-auth-salt _export-inactive _export-tokens _export-ttl _export-cookie
                                       _log-dir _app-log _index-log
                                       _domains _htpasswd _listen _cert-paths)
     (list
      (user-group (name group))
      (user-account
       (name user)
       (group group)
       (system? #t)
       (comment "medecinsengreve service user"))))))

(define medecinsengreve-activation
  (match-lambda
    (($ <medecinsengreve-configuration> user group state-dir static-dir tmp-dir months rpps-hashes _salt _max-field _max-days static-index _host _port pid-file _gunicorn-workers
                                        strike-db contact-db flag-path _interval
                                        _export-auth-salt _export-inactive export-tokens _export-ttl _export-cookie
                                        log-dir _app-log _index-log _domains _htpasswd _listen _cert-paths)
     (with-imported-modules '((guix build utils))
       #~(begin
           (use-modules (guix build utils))
           (define (uid name) (passwd:uid (getpwnam name)))
           (define (gid name) (group:gid (getgrnam name)))
           (for-each mkdir-p (list #$state-dir #$static-dir #$tmp-dir #$log-dir (dirname #$pid-file)))
           (chown #$state-dir (uid #$user) (gid #$group))
           (chown #$static-dir (uid #$user) (gid #$group))
           (chown #$tmp-dir (uid #$user) (gid #$group))
           (chown #$log-dir (uid #$user) (gid #$group))
           (chown (dirname #$pid-file) (uid #$user) (gid #$group))
           ;; Ensure parent directories exist for paths we expect to create.
           (mkdir-p (dirname #$strike-db))
           (mkdir-p (dirname #$contact-db))
           (mkdir-p (dirname #$flag-path))
           (mkdir-p (dirname #$rpps-hashes))
           (mkdir-p (dirname #$export-tokens))
           (mkdir-p (dirname #$static-index))
           #t)))))

(define (medecinsengreve-env config)
  (match config
    (($ <medecinsengreve-configuration> _user _group state-dir static-dir tmp-dir months rpps-hashes salt max-field max-days static-index host port pid-file gunicorn-workers
                                        strike-db contact-db flag-path interval
                                        export-auth-salt export-inactive export-tokens export-ttl export-cookie
                                        _log-dir _app-log _index-log _domains _htpasswd _listen _cert-paths)
     (list
      (string-append "MEDECINSENGREVE_STATE_DIR=" state-dir)
      (string-append "STATIC_DIR=" static-dir)
      (string-append "STRIKE_DB=" strike-db)
      (string-append "CONTACT_DB=" contact-db)
      (string-append "INDEX_REBUILD_FLAG=" flag-path)
      (string-append "INDEX_DEBOUNCE_SECONDS=" (number->string interval))
      (string-append "MONTHS=" (string-join months ","))
      (string-append "RPPS_HASHES=" rpps-hashes)
      (string-append "SALT=" salt)
      (string-append "MAX_FIELD_LENGTH=" (number->string max-field))
      (string-append "MAX_SELECTED_DATES=" (number->string max-days))
      (string-append "STATIC_INDEX=" static-index)
      (string-append "EXPORT_AUTH_SALT=" export-auth-salt)
      (string-append "EXPORT_INACTIVE_AUTH_HASHES=" (string-join export-inactive ","))
      (string-append "EXPORT_ACTIVE_TOKENS_PATH=" export-tokens)
      (string-append "EXPORT_TOKEN_TTL_SECONDS=" (number->string export-ttl))
      (string-append "EXPORT_TOKEN_COOKIE_NAME=" export-cookie)
      (string-append "EXPORT_STAGING_DIR=" tmp-dir)
      (string-append "HOST=" host)
      (string-append "PORT=" (number->string port))
      (string-append "PID_FILE=" pid-file)
      (string-append "GUNICORN_WORKERS=" (number->string gunicorn-workers))))))

(define medecinsengreve-shepherd-services
  (match-lambda
    ((and config ($ <medecinsengreve-configuration> user group _state-dir _static-dir _tmp-dir _months _rpps-hashes _salt _max-field _max-days _static-index _host _port _pid-file _gunicorn-workers
                                                    _strike-db _contact-db _flag-path _interval
                                                    _export-auth-salt _export-inactive _export-tokens _export-ttl _export-cookie
                                                    _log-dir app-log index-log _domains _htpasswd _listen _cert-paths))
     (with-imported-modules (source-module-closure
                             '((gnu build shepherd)
                               (guix build utils)))
       (list
        (shepherd-service
         (provision '(medecinsengreve-index-watch))
         (requirement '(user-processes))
         (documentation "Rebuild static index.html when data changes.")
         (auto-start? #t)
         (start #~(begin
                    (use-modules (gnu build shepherd))
                    (make-forkexec-constructor
                     (list #$(file-append medecinsengreve "/bin/medecinsengreve-index-watch"))
                     #:environment-variables '#$(medecinsengreve-env config)
                     #:user #$user
                     #:group #$group
                     #:log-file #$index-log)))
         (stop #~(make-kill-destructor)))

        (shepherd-service
         (provision '(medecinsengreve))
         (requirement '(user-processes networking medecinsengreve-index-watch))
         (documentation "Run the medecinsengreve web application via gunicorn.")
         (auto-start? #t)
         (start #~(begin
                    (use-modules (gnu build shepherd))
                    (make-forkexec-constructor
                     (list #$(file-append medecinsengreve "/bin/medecinsengreve"))
                     #:environment-variables '#$(medecinsengreve-env config)
                     #:user #$user
                     #:group #$group
                     #:log-file #$app-log)))
         (stop #~(make-kill-destructor))))))))

(define (medecinsengreve-nginx-servers config)
  (match config
    (($ <medecinsengreve-configuration> _user _group _state-dir static-dir _tmp-dir _months _rpps-hashes _salt _max-field _max-days _static-index host port _pid-file _gunicorn-workers
                                        _strike-db _contact-db _flag-path _interval
                                        _export-auth-salt _export-inactive _export-tokens _export-ttl _export-cookie
                                        _log-dir _app-log _index-log domains htpasswd listen cert-paths)
     (define server-names
       (if (and (list? domains) (pair? domains))
           domains
           (error "medecinsengreve-nginx-servers: domains must be a non-empty list" domains)))
     (define proxy-headers
       (list
        "proxy_set_header Host $host;"
        "proxy_set_header X-Real-IP $remote_addr;"
        "proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;"
        "proxy_set_header X-Forwarded-Proto $scheme;"))
     (define app-proxy-body
       (cons (format #f "proxy_pass http://~a:~a;" host port)
             proxy-headers))
     (define auth-proxy-body
       (append
        (list
         "auth_basic \"Restricted Access\";"
         (format #f "auth_basic_user_file ~a;" htpasswd)
         (format #f "proxy_pass http://~a:~a;" host port))
        proxy-headers))
     (define https-redirect-body
       (list "return 301 https://$host$request_uri;"))
     (define (resolve-fullchain domain)
       (cond
        [(%cert-fullchain) ((%cert-fullchain) domain)]
        [else (string-append "/etc/ssl/certs/" domain "/fullchain.cer")]))
     (define (resolve-privkey domain)
       (cond
        [(%cert-privkey) ((%cert-privkey) domain)]
        [else (string-append "/etc/ssl/certs/" domain "/privkey.pem")]))
     (define (cert-paths-for domain)
       (let ((entry (assoc domain cert-paths)))
         (if entry
             (cdr entry)
             (cons (resolve-fullchain domain)
                   (resolve-privkey domain)))))
     (define http-server
       (nginx-server-configuration
        (listen (list (format #f "~a" listen)))
        (server-name server-names)
        ;; Make the static directory the only server-level `root`.
        (root static-dir)
        (index (list "index.html"))
        (locations
         (list
          ;; Named location used as an internal fallback target for `try_files`.
          (nginx-named-location-configuration
           (name "medecinsengreve_app")
           (body app-proxy-body))

          ;; Default: serve static from `root`, then proxy if missing.
          (nginx-location-configuration
           (uri "/")
           (body (list "try_files $uri $uri/ @medecinsengreve_app;")))

          ;; Force HTTPS for authenticated endpoints.
          (nginx-location-configuration
           (uri "^~ /dashboard")
           (body https-redirect-body))

          (nginx-location-configuration
           (uri "= /export.zip")
           (body https-redirect-body))))))
     (define (https-server domain)
       (let* ((paths (cert-paths-for domain))
              (fullchain-path (car paths))
              (privkey-path (cdr paths)))
         (nginx-server-configuration
          (listen (list (format #f "~a ssl" 443)))
          (server-name (list domain))
          (root static-dir)
          (index (list "index.html"))
          (locations
           (list
            (nginx-named-location-configuration
             (name "medecinsengreve_app")
             (body app-proxy-body))

            (nginx-location-configuration
             (uri "/")
             (body (list "try_files $uri $uri/ @medecinsengreve_app;")))

            (nginx-location-configuration
             (uri "^~ /dashboard")
             (body auth-proxy-body))

            (nginx-location-configuration
             (uri "= /export.zip")
             (body auth-proxy-body))))
          (ssl-certificate fullchain-path)
          (ssl-certificate-key privkey-path))))
     (append
      (list http-server)
      (map https-server server-names)))))

(define-public medecinsengreve-service-type
  (service-type
   (name 'medecinsengreve)
   (extensions
    (list (service-extension account-service-type medecinsengreve-accounts)
          (service-extension activation-service-type medecinsengreve-activation)
          (service-extension shepherd-root-service-type medecinsengreve-shepherd-services)
          ;; If nginx is present in the OS, add our server block to it.
          (service-extension nginx-service-type medecinsengreve-nginx-servers)
          (service-extension profile-service-type (const (list medecinsengreve)))))
   (default-value (medecinsengreve-configuration))
   (description "Run the medecinsengreve webapp (index watcher + gunicorn app server) and optionally extend nginx.")))

(define* (medecinsengreve-webapp os #:key
                                (domains '("medecinsengreve.fr"))
                                (user "medecinsengreve")
                                (group "medecinsengreve")
                                (host "127.0.0.1")
                                (port 5000)
                                (pid-file "/var/run/medecinsengreve/gunicorn.pid")
                                (gunicorn-workers 2)
                                (listen 80)
                                (state-directory "/var/lib/medecinsengreve")
                                (static-directory "/var/lib/medecinsengreve/static")
                                (tmp-directory "/var/lib/medecinsengreve/tmp")
                                (months '("2026-01"))
                                (rpps-hashes "/var/lib/medecinsengreve/rpps_hashes.txt")
                                (salt #f)
                                (max-field-length 1024)
                                (max-selected-dates 62)
                                (static-index-path "/var/lib/medecinsengreve/static/index.html")
                                (strike-db "/var/lib/medecinsengreve/strike.sqlite")
                                (contact-db "/var/lib/medecinsengreve/contact.sqlite")
                                (index-rebuild-flag "/var/lib/medecinsengreve/tmp/index-rebuild.flag")
                                (index-interval 1.0)
                                (export-auth-salt #f)
                                (export-inactive-auth-hashes '())
                                (export-active-tokens-path "/var/lib/medecinsengreve/tmp/export-active-tokens.tsv")
                                (export-token-ttl-seconds 5.0)
                                (export-token-cookie-name "export_token")
                                (log-directory "/var/log/medecinsengreve")
                                (app-log-file "/var/log/medecinsengreve/app.log")
                                (index-log-file "/var/log/medecinsengreve/index.log")
                                (nginx-htpasswd "/etc/nginx/medecinsengreve.htpasswd"))
  "Return a copy of OS with the medecinsengreve service added.

If nginx is already enabled in OS, the service automatically extends it with a
server block that serves the static directory and proxies dynamic routes to the
Flask app, with Basic Auth on /dashboard and /export.zip, and HTTPS enforced for
those endpoints. DOMAINS is a list of hostnames; HTTPS server blocks are
generated per domain so each one can use its own certificate paths."
  (let* ([domains
          (if (and (list? domains) (pair? domains))
              domains
              (error "medecinsengreve-webapp: domains must be a non-empty list" domains))]
         [cert-paths
          (map
           (lambda (domain)
             (let ([fullchain-path
                    (cond
                     [(%cert-fullchain) ((%cert-fullchain) domain)]
                     [else (string-append "/etc/ssl/certs/" domain "/fullchain.cer")])]
                   [privkey-path
                    (cond
                     [(%cert-privkey) ((%cert-privkey) domain)]
                     [else (string-append "/etc/ssl/certs/" domain "/privkey.pem")])])
               (cons domain (cons fullchain-path privkey-path))))
           domains)])
    (format #t "DBG cert privkey ~a " %cert-privkey)
    (operating-system
      (inherit os)
      (services
       (cons
        (service medecinsengreve-service-type
                 (medecinsengreve-configuration
                  (domains domains)
                  (user user)
                  (group group)
                  (host host)
                  (port port)
                  (pid-file pid-file)
                  (gunicorn-workers gunicorn-workers)
                  (nginx-listen listen)
                  (state-directory state-directory)
                  (static-directory static-directory)
                  (tmp-directory tmp-directory)
                  (months months)
                  (rpps-hashes rpps-hashes)
                  (salt salt)
                  (max-field-length max-field-length)
                  (max-selected-dates max-selected-dates)
                  (static-index-path static-index-path)
                  (strike-db strike-db)
                  (contact-db contact-db)
                  (index-rebuild-flag index-rebuild-flag)
                  (index-interval index-interval)
                  (export-auth-salt export-auth-salt)
                  (export-inactive-auth-hashes export-inactive-auth-hashes)
                  (export-active-tokens-path export-active-tokens-path)
                  (export-token-ttl-seconds export-token-ttl-seconds)
                  (export-token-cookie-name export-token-cookie-name)
                  (log-directory log-directory)
                  (app-log-file app-log-file)
                  (index-log-file index-log-file)
                  (nginx-htpasswd nginx-htpasswd)
                  (nginx-cert-paths cert-paths)))
        (operating-system-user-services os))))))
