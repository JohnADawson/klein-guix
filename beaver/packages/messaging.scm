(define-module (beaver packages messaging)
  #:use-module (gnu packages)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages base)
  #:use-module (gnu packages linux)
  #:use-module (gnu packages autotools)
  #:use-module (gnu packages xml)
  #:use-module (gnu packages crypto)
  #:use-module (gnu packages check)
  #:use-module (gnu packages protobuf)
  #:use-module (gnu packages erlang-xyz)
  #:use-module (gnu packages erlang)
  #:use-module (gnu packages glib)
  #:use-module (gnu packages gnome)
  #:use-module (gnu packages python-xyz)
  #:use-module (gnu packages python-web)
  #:use-module (gnu packages python-crypto)
  #:use-module (gnu packages python-check)
  #:use-module (gnu packages libffi)
  #:use-module (gnu packages python-build)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix build-system rebar)
  #:use-module (guix build-system python)
  #:use-module (guix build-system cmake)
  #:use-module (guix build-system pyproject)
  #:use-module (guix git-download)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (guix packages)
  #:use-module (guix utils))

(define-public python-lxml-stubs
  (package
    (name "python-lxml-stubs")
    (version "0.5.1")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "lxml-stubs" version))
       (sha256
        (base32 "17dpx97pvyhyz3x9sdb4sp0ss4jwa7j1q28rnxw15ncjrshjmv70"))))
    (build-system pyproject-build-system)
    (arguments (list #:tests? #f))
    (native-inputs (list python-coverage python-mypy python-pytest
                         python-pytest-mypy-plugins python-setuptools python-wheel))
    (home-page "https://github.com/lxml/lxml-stubs")
    (synopsis "Type annotations for the lxml package")
    (description "Type annotations for the lxml package.")
    (license #f)))

(define-public python-elementpath-4
  (package
    (name "python-elementpath")
    (version "4.1.5")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "elementpath" version))
       (sha256
        (base32
         "13fbpba43nkififma7242a49s4b8frib05n4rwg7bvr99d9drmn2"))))
    (build-system python-build-system)
    ;; The test suite is not run, to avoid a dependency cycle with
    ;; python-xmlschema.
    (arguments `(#:tests? #f))
    (native-inputs (list python-setuptools))
    (home-page
     "https://github.com/sissaschool/elementpath")
    (synopsis
     "XPath 1.0/2.0 parsers and selectors for ElementTree and lxml")
    (description
     "The proposal of this package is to provide XPath 1.0 and 2.0 selectors
for Python's ElementTree XML data structures, both for the standard
ElementTree library and for the @uref{http://lxml.de, lxml.etree} library.

For lxml.etree this package can be useful for providing XPath 2.0 selectors,
because lxml.etree already has its own implementation of XPath 1.0.")
    (license license:expat)))

(define-public python-xmlschema-4
  (package
    (name "python-xmlschema")
    (version "2.5.1")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "xmlschema" version))
       (sha256
        (base32 "10s0li6spvafynjbx9a8wapz91ni45pfvffpib1c4vcbdkg9fx2g"))))
    (build-system pyproject-build-system)
    (arguments (list #:tests? #f))
    (propagated-inputs (list python-elementpath-4))
    (native-inputs (list python-coverage
                         python-flake8
                         python-elementpath-4
                         python-lxml
                         python-lxml-stubs
                         python-mypy
                         python-psutil
                         python-setuptools
                         python-tox
                         python-wheel))
    (home-page #f)
    (synopsis "An XML Schema validator and decoder")
    (description "An XML Schema validator and decoder.")
    (license #f)))




(define-public python-oldmemo
  (package
    (name "python-oldmemo")
    (version "1.1.0")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "Oldmemo" version))
       (sha256
        (base32 "17ig1fyxmn9vr9k0lp87f8kmk4i8pr1b97k4mvzpikjfijxpc6s3"))))
    (build-system pyproject-build-system)
    (arguments (list #:tests? #f))
    (propagated-inputs (list python-cryptography
                             python-doubleratchet
                             python-omemo
                             python-protobuf
                             python-typing-extensions
                             python-x3dh
                             python-xeddsa))
    (native-inputs (list python-setuptools python-wheel))
    (home-page "https://github.com/Syndace/python-oldmemo")
    (synopsis
     "Backend implementation of the namespace `eu.siacs.conversations.axolotl` for python-omemo.")
    (description
     "Backend implementation of the namespace `eu.siacs.conversations.axolotl` for
python-omemo.")
    (license #f)))

(define-public libxeddsa
  (package
    (name "libxeddsa")
    (version "2.0.0")
    (source (origin
              (method git-fetch)
              (uri (git-reference
                    (url "https://github.com/Syndace/libxeddsa")
                    (commit (string-append "v" version))))
              (file-name (git-file-name name version))
              (sha256
               (base32
                "1bnq6k3yhv9d2ikbl757vh29cvsdny2rhfbc2i8wnhk7km5vxp4i"))))
    (build-system cmake-build-system)
    (native-inputs (list libsodium))
    (synopsis "osef")
    (description
     "osef")
    (license license:isc)
    (home-page "osef")))

(define-public python-x3dh
  (package
    (name "python-x3dh")
    (version "1.1.0")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "X3DH" version))
       (sha256
        (base32 "0g0da2dda3shnwn1v66zdwxl5hxzryzbgrlg84rfsw70bsnp0gvs"))))
    (build-system pyproject-build-system)
    (arguments (list #:tests? #f))
    (propagated-inputs (list python-cryptography python-pydantic
                             python-typing-extensions python-xeddsa))
    (native-inputs (list python-setuptools python-wheel))
    (home-page "https://github.com/Syndace/python-x3dh")
    (synopsis
     "A Python implementation of the Extended Triple Diffie-Hellman key agreement protocol.")
    (description
     "This package provides a Python implementation of the Extended Triple
Diffie-Hellman key agreement protocol.")
    (license license:expat)))

(define-public python-xeddsa
  (package
    (name "python-xeddsa")
    (version "1.1.0")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "XEdDSA" version))
       (sha256
        (base32 "1cda8qk2isk4ny66kd196f3l6gxw3bpj98p77x3ri7qx0z1mw4qm"))))
    (build-system pyproject-build-system)
    (arguments (list #:tests? #f))
    (propagated-inputs (list python-cffi))
    (native-inputs (list python-cffi python-setuptools python-wheel libsodium libxeddsa))
    (home-page "https://github.com/Syndace/python-xeddsa")
    (synopsis "Python bindings to libxeddsa.")
    (description "Python bindings to libxeddsa.")
    (license license:expat)))

(define-public python-omemo
  (package
    (name "python-omemo")
    (version "1.2.0")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "OMEMO" version))
       (sha256
        (base32 "09cxrnc83nvmjsw8hmc9z9rr955frv71p7hq258gxpbxrr2gdr21"))))
    (build-system pyproject-build-system)
    (arguments (list #:tests? #f))
    (propagated-inputs (list python-typing-extensions python-xeddsa))
    (native-inputs (list python-setuptools python-wheel))
    (home-page "https://github.com/Syndace/python-omemo")
    (synopsis
     "A Python implementation of the OMEMO Multi-End Message and Object Encryption protocol.")
    (description
     "This package provides a Python implementation of the OMEMO Multi-End Message and
Object Encryption protocol.")
    (license license:expat)))

(define-public python-doubleratchet
  (package
    (name "python-doubleratchet")
    (version "1.1.0")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "DoubleRatchet" version))
       (sha256
        (base32 "1hbcnp70h728l8hblglcwxd3ymkfdbf8nh8z4cmfdbgb03qvs64k"))))
    (build-system pyproject-build-system)
    (arguments (list #:tests? #f))
    (propagated-inputs (list python-cryptography python-pydantic
                             python-typing-extensions))
    (native-inputs (list python-setuptools python-wheel))
    (home-page "https://github.com/Syndace/python-doubleratchet")
    (synopsis "A Python implementation of the Double Ratchet algorithm.")
    (description
     "This package provides a Python implementation of the Double Ratchet algorithm.")
    (license license:expat)))

(define-public python-twomemo
  (package
    (name "python-twomemo")
    (version "1.1.0")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "Twomemo" version))
       (sha256
        (base32 "0s4avbbhbr144dxvaqy7mkz99q6qmz8p6n84d35s40yzi53jld9f"))))
    (build-system pyproject-build-system)
    (arguments (list #:tests? #f))
    (propagated-inputs (list python-doubleratchet
                             python-omemo
                             python-protobuf
                             python-typing-extensions
                             python-x3dh
                             python-xeddsa))
    (native-inputs (list python-setuptools python-wheel))
    (home-page "https://github.com/Syndace/python-twomemo")
    (synopsis
     "Backend implementation of the namespace `urn:xmpp:omemo:2` for python-omemo.")
    (description
     "Backend implementation of the namespace `urn:xmpp:omemo:2` for python-omemo.")
    (license license:expat)))



(define-public python-slixmpp-omemo
  (package
    (name "python-slixmpp-omemo")
    (version "1.2.2")
    (source
     (origin
       (method git-fetch)
       (uri
        (git-reference
         (url "https://github.com/Syndace/slixmpp-omemo")
         (commit
          (string-append "v" version))))
       (file-name
        (git-file-name name version))
       (sha256
        (base32 "07a2ip224vnrh7f85iygdxg6ndwyw77jk1n4ja19ds3jmldjybrh"))))
    (build-system python-build-system)
    (arguments
     `(
       #:tests? #f
       ))
    ;;  `(#:phases
    ;;    (modify-phases %standard-phases
    ;;      (add-after 'unpack 'patch
    ;;        (lambda _
    ;;          (substitute* "setup.py"
    ;;            (("'CC', 'cc'")
    ;;             "'CC', 'gcc'"))
    ;;          #t)))))
    ;; (native-inputs
    ;;  `(("cython" ,python-cython)
    ;;    ("gnupg" ,gnupg)
    ;;    ("pkg-config" ,pkg-config)))
    (propagated-inputs
     (list python-slixmpp
           python-twomemo
           python-oldmemo
           python-xmlschema-4
    ;;        python-aiohttp
    ;;        python-cryptography
    ;;        python-defusedxml
    ;;        python-emoji
    ;;        python-pyasn1
    ;;        python-pyasn1-modules
    ))
    ;; (inputs
    ;;  (list libidn python)) ; We are building a Python extension.
    (native-inputs (list python-setuptools))
    (synopsis "osef")
    (description "osef")
    (home-page "https://github.com/Syndace/slixmpp-omemo")
    (license license:expat)))

(define-public python-nbxmpp-6
  (package
    (name "python-nbxmpp")
    (version "6.1.1")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "nbxmpp" version))
       (sha256
         (base32 "1rjswsizj93r71xqm0j4sa2zy14dcjxyshrb9dzxc3268qqf1wxn"))))
    (build-system pyproject-build-system)
    (arguments
     (list
      #:phases
      #~(modify-phases %standard-phases
          ;; XXX: This probably should be an option for pyproject-build-system
          (replace 'check
            (lambda* (#:key tests? #:allow-other-keys)
              (when tests? (invoke "python" "-m" "unittest" "-v")))))))
    (native-inputs
     (list python-setuptools
           python-wheel))
    (inputs
     (list glib
           glib-networking
           libsoup-minimal
           python-gssapi
           python-idna
           python-packaging
           python-precis-i18n
           python-pygobject))
    (synopsis "Non-blocking XMPP Module")
    (description "Python-nbxmpp is a Python library that provides a way for
Python applications to use the XMPP network.  This library was initially a fork
of xmpppy.")
    (home-page "https://dev.gajim.org/gajim/python-nbxmpp")
    (license license:gpl3+)))

(define-public erlang-xmpp-1.10
  (package
    (name "erlang-xmpp")
    (version "1.10.0")
    (source
     (origin
       (method url-fetch)
       (uri (hexpm-uri "xmpp" version))
       (sha256
        (base32 "11bxrc7ziczz8ms5rp8c3j9zrv1q5dzkysslz3c4jxp9iwxy9snf"))))
    (build-system rebar-build-system)
    (inputs (list erlang-ezlib
                  erlang-fast-tls
                  erlang-fast-xml
                  erlang-idna
                  erlang-p1-utils
                  erlang-stringprep))
    (native-inputs (list erlang-pc erlang-provider-asn1))
    (arguments
     (list
      #:phases
      #~(modify-phases %standard-phases
          (add-before 'build 'set-environment
            (lambda _
              (setenv "HOME" "/tmp")
              (setenv "CC" "gcc"))))))
    (synopsis "XMPP parsing and serialization library for Erlang/Elixir")
    (description "This package provides XMPP parsing and serialization library
for Erlang/Elixir.")
    (home-page "https://hex.pm/packages/xmpp")
    (license license:asl2.0)))

;; (define-public ejabberd
;;   (package
;;     (name "ejabberd-mod")
;;     (version "25.04")
;;     (source
;;      (origin
;;        (method git-fetch)
;;        (uri (git-reference
;;              (url "https://github.com/processone/ejabberd")
;;              (commit version)))
;;        (file-name (git-file-name name version))
;;        (sha256
;;         ;;(base32 "1l82d8l4ck60vijzirl4xkyc2wv28jnq6amwi8dralm7r218hg7m"))))
;;         (base32 "1yn4i7vc9nwa4p5xyvj7abmainc9431zfl3vr8jwbg1dn687k2q4"))))
;;     (build-system rebar-build-system)
;;     (inputs (list bash-minimal coreutils procps sed))
;;     (native-inputs
;;      (list autoconf
;;            automake
;;            erlang-base64url
;;            erlang-cache-tab
;;            erlang-eimp
;;            erlang-epam
;;            erlang-eredis
;;            erlang-esip
;;            erlang-ezlib
;;            erlang-fast-tls
;;            erlang-fast-xml
;;            erlang-fast-yaml
;;            erlang-idna
;;            erlang-jiffy
;;            erlang-jose
;;            erlang-luerl
;;            erlang-mqtree
;;            erlang-p1-acme
;;            erlang-p1-mysql
;;            erlang-p1-oauth2
;;            erlang-p1-pgsql
;;            erlang-p1-utils
;;            erlang-pc
;;            erlang-pkix
;;            erlang-provider-asn1
;;            erlang-stringprep
;;            erlang-stun
;;            erlang-sqlite3
;;            erlang-unicode-util-compat
;;            erlang-xmpp-1.10
;;            erlang-yconf
;;            python
;;            python-omemo-dr
;;            python-lxml
;;            python-beautifulsoup4
;;            python-pygments
;;            python-cryptography
;;            python-typeguard
;;            ))
;;     (arguments
;;      (list
;;       #:phases
;;       #~(modify-phases %standard-phases
;;           (add-after 'unpack 'set-environment
;;             (lambda _
;;               (setenv "HOME" "/tmp")
;;               (setenv "CC" "gcc")))
;;           (add-after 'unpack 'bootstrap
;;             (lambda _
;;               (invoke "aclocal" "-I" "m4")
;;               (invoke "autoconf" "-f")))
;;           (add-after 'bootstrap 'make-various-fixes
;;             (lambda* (#:key inputs #:allow-other-keys)
;;               (let ((sh (search-input-file inputs "/bin/sh")))
;;                 (delete-file "src/mod_s2s_bidi.erl")
;;                 ;; Fix shell locations.
;;                 (substitute* "configure" (("/bin/sh") sh))
;;                 (substitute* "rebar.config.script"
;;                   (("sh -c '") (string-append sh " -c '")))
;;                 ;; Do not recompile dependences.
;;                 (substitute* "rebar.config"
;;                   (("\\[\\{\"eimp\", \\[\\]\\},") "[]}.\n{nop, ["))
;;                 ;; Do not include source files into release.
;;                 (substitute* "rebar.config"
;;                   (("\\{include_src, true\\},") "{include_src, false},"))
;;                 ;; Do not install erl wrapper, we will do it ourselves.
;;                 (substitute* "rebar.config"
;;                   (("\\{copy, \"rel/files/erl\",")
;;                    "%{copy, \"rel/files/erl\","))
;;                 ;; It seems ejabberd still needs jiffy due to p1_acme.
;;                 (substitute* "rebar.config"
;;                   (("\\{if_version_below, \"27\",") "{if_version_below, \"30\","))
;;                 ;; Unpin pinned dependences.
;;                 (substitute* "rebar.lock"
;;                   ((",1\\}") ",0}"))
;;                 ;; Set proper paths.
;;                 (substitute* "vars.config.in"
;;                   (("\\{sysconfdir, \".*\"\\}\\.")
;;                    "{sysconfdir, \"/etc\"}."))
;;                 (substitute* "vars.config.in"
;;                   (("\\{localstatedir, \".*\"\\}\\.")
;;                    "{sysconfdir, \"/var\"}."))
;;                 (substitute* "vars.config.in"
;;                   (("\\{config_dir, \".*\"\\}\\.")
;;                    "{config_dir, \"/etc/ejabberd\"}."))
;;                 (substitute* "vars.config.in"
;;                   (("\\{logs_dir, \".*\"\\}\\.")
;;                    "{logs_dir, \"/var/log/ejabberd\"}."))
;;                 (substitute* "vars.config.in"
;;                   (("\\{spool_dir, \".*\"\\}\\.")
;;                    "{spool_dir, \"/var/lib/ejabberd\"}.")))))
;;           (add-after 'make-various-fixes 'configure
;;             (lambda _
;;               (invoke "./configure"
;;                       (string-append "--prefix=" #$output))))
;;           (replace 'build
;;             (lambda _
;;               (invoke "make" "rel")))
;;           (replace 'install
;;             (lambda _
;;               (let ((ejabberd "_build/prod/rel/ejabberd"))
;;                 (copy-recursively
;;                  (string-append ejabberd "/conf")
;;                  (string-append ejabberd "/share/doc/ejabberd-"
;;                                 #$version "/examples"))
;;                 (for-each
;;                  (lambda (rmdir)
;;                    (delete-file-recursively
;;                     (string-append ejabberd "/" rmdir)))
;;                  '("conf" "database" "logs"))
;;                 (delete-file
;;                  (string-append (string-append ejabberd "/ejabberd-"
;;                                                #$version ".tar.gz")))
;;                 (let ((erts (car (find-files ejabberd "erts-.*"
;;                                              #:directories? #t))))
;;                   (delete-file (string-append erts "/bin/erl"))
;;                   (install-file "rel/files/erl"
;;                                 (string-append erts "/bin")))
;;                 (chmod (string-append ejabberd
;;                                       "/bin/install_upgrade.escript") #o755)
;;                 (copy-recursively ejabberd #$output))))
;;           (add-after 'install 'wrap-program
;;             (lambda* (#:key inputs outputs #:allow-other-keys)
;;               (let ((out (assoc-ref outputs "out")))
;;                 (wrap-program (string-append out "/bin/ejabberdctl")
;;                   `("PATH" ":" suffix
;;                     ,(map (lambda (command)
;;                             (dirname
;;                              (search-input-file
;;                               inputs (string-append "bin/" command))))
;;                           (list "date" "dirname" "grep"
;;                                 "id" "pgrep" "sed"))))))))))
;;     (synopsis "Robust, Ubiquitous and Massively Scalable Messaging Platform")
;;     (description "This package provides Ejabberd -- Robust, Ubiquitous and
;; Massively Scalable Messaging Platform.  It supports XMPP, MQTT and SIP
;; protocols.")
;;     (home-page "https://www.ejabberd.im")
;;     (license license:gpl2+)))
