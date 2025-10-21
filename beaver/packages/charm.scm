(define-module (beaver packages charm)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (guix utils)
  #:use-module (guix profiles)
  #:use-module (guix gexp)
  #:use-module (guix memoization)
  #:use-module ((guix build utils) #:select (alist-replace))
  #:use-module (guix download)
  #:use-module (guix git-download)
  #:use-module (guix packages)
  #:use-module (guix gexp)
  #:use-module (guix build-system gnu)
  #:use-module (guix build-system go)
  #:use-module (gnu packages)
  #:use-module (gnu packages admin)
  #:use-module (gnu packages base)
  #:use-module ((gnu packages bootstrap) #:select (glibc-dynamic-linker))
  #:use-module (gnu packages check)
  #:use-module (gnu packages fonts)
  #:use-module (gnu packages gcc)
  #:use-module (gnu packages glib)
  #:use-module (gnu packages version-control)
  #:use-module (gnu packages ssh)
  #:use-module (gnu packages gnupg)
  #:use-module (gnu packages golang-build)
  #:use-module (gnu packages golang-check)
  #:use-module (gnu packages golang-vcs)
  #:use-module (gnu packages golang-compression)
  #:use-module (gnu packages golang-crypto)
  #:use-module (gnu packages golang-web)
  #:use-module (gnu packages golang-xyz)
  #:use-module (gnu packages lua)
  #:use-module (gnu packages mail)
  #:use-module (gnu packages mp3)
  #:use-module (gnu packages password-utils)
  #:use-module (gnu packages pcre)
  #:use-module (gnu packages golang)
  #:use-module (gnu packages perl)
  #:use-module (gnu packages pkg-config)
  #:use-module (gnu packages pulseaudio)
  #:use-module (gnu packages ruby)
  #:use-module (gnu packages terminals)
  #:use-module (gnu packages textutils)
  #:use-module (gnu packages tls)
  #:use-module (gnu packages web)
  #:use-module (ice-9 match)
  #:use-module (srfi srfi-1))

(module-remove! (current-module) 'go-github-com-charmbracelet-x-ansi)

(define-public go-github-com-charmbracelet-x-ansi-uptodate
  (let ((revision "1")
        (commit "92fd130481998d7760473ae5b14c1a9bc90b9df3"))
  (package
    (name "go-github-com-charmbracelet-x-ansi")
    (version (git-version "20250416" revision commit))
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/charmbracelet/x")
             (commit commit)))
       (file-name (git-file-name name version))
       (sha256
        (base32
         "13rfamgr8zmdi2vv7fmx5pdcm2hx5h90bq4hrlybg9zzfgh8bl6j"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/charmbracelet/x/ansi"
      #:unpack-path "github.com/charmbracelet/x"))
    (propagated-inputs
     (list go-github-com-lucasb-eyer-go-colorful
           go-github-com-bits-and-blooms-bitset
           go-github-com-mattn-go-runewidth
           go-github-com-rivo-uniseg
           go-github-com-muesli-cancelreader
           go-github-com-xo-terminfo))
    (home-page "https://github.com/charmbracelet/x")
    (synopsis "OSEF")
    (description
     "OSEF")
    (license license:asl2.0))))

(define-public go-github-com-charmbracelet-x-term-uptodate
  (let ((revision "1")
        (commit "92fd130481998d7760473ae5b14c1a9bc90b9df3"))
  (package
    (name "go-github-com-charmbracelet-x-term")
    (version (git-version "20250416" revision commit))
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/charmbracelet/x")
             (commit commit)))
       (file-name (git-file-name name version))
       (sha256
        (base32
         "13rfamgr8zmdi2vv7fmx5pdcm2hx5h90bq4hrlybg9zzfgh8bl6j"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/charmbracelet/x/term"
      #:unpack-path "github.com/charmbracelet/x"))
    (propagated-inputs
     (list go-github-com-lucasb-eyer-go-colorful
           go-github-com-bits-and-blooms-bitset
           go-github-com-mattn-go-runewidth
           go-github-com-rivo-uniseg
           go-github-com-muesli-cancelreader
           go-github-com-xo-terminfo))
    (home-page "https://github.com/charmbracelet/x")
    (synopsis "OSEF")
    (description
     "OSEF")
    (license license:asl2.0))))

(define-public go-github-com-charmbracelet-x-ansi-kitty
  (let ((revision "1")
        (commit "92fd130481998d7760473ae5b14c1a9bc90b9df3"))
  (package
    (name "go-github-com-charmbracelet-x-ansi-kitty")
    (version (git-version "20250218" revision commit))
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/charmbracelet/x")
             (commit commit)))
       (file-name (git-file-name name version))
       (sha256
        (base32
         "13rfamgr8zmdi2vv7fmx5pdcm2hx5h90bq4hrlybg9zzfgh8bl6j"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/charmbracelet/x/ansi/kitty"
      #:unpack-path "github.com/charmbracelet/x"))
    (propagated-inputs
     (list go-github-com-lucasb-eyer-go-colorful
           ;;go-github-com-charmbracelet-x-ansi
           go-github-com-mattn-go-runewidth
           go-github-com-rivo-uniseg
           go-github-com-muesli-cancelreader
           go-github-com-xo-terminfo))
    (home-page "https://github.com/charmbracelet/x")
    (synopsis "OSEF")
    (description
     "OSEF")
    (license license:asl2.0))))

(define-public go-github-com-charmbracelet-x-input
  (let ((revision "1")
        (commit "92fd130481998d7760473ae5b14c1a9bc90b9df3"))
  (package
    (name "go-github-com-charmbracelet-x-input")
    (version (git-version "20250218" revision commit))
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/charmbracelet/x")
             (commit commit)))
       (file-name (git-file-name name version))
       (sha256
        (base32
         "13rfamgr8zmdi2vv7fmx5pdcm2hx5h90bq4hrlybg9zzfgh8bl6j"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/charmbracelet/x/input"
      #:unpack-path "github.com/charmbracelet/x"))
    (propagated-inputs
     (list go-github-com-lucasb-eyer-go-colorful
           ;;go-github-com-charmbracelet-x-ansi
           go-github-com-mattn-go-runewidth
           go-github-com-rivo-uniseg
           go-github-com-muesli-cancelreader
           go-github-com-xo-terminfo))
    (home-page "https://github.com/charmbracelet/x")
    (synopsis "OSEF")
    (description
     "OSEF")
    (license license:asl2.0))))

(define-public go-github-com-charmbracelet-x-termios
  (let ((revision "1")
        (commit "92fd130481998d7760473ae5b14c1a9bc90b9df3"))
  (package
    (name "go-github-com-charmbracelet-x-termios")
    (version (git-version "20250218" revision commit))
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/charmbracelet/x")
             (commit commit)))
       (file-name (git-file-name name version))
       (sha256
        (base32
         "13rfamgr8zmdi2vv7fmx5pdcm2hx5h90bq4hrlybg9zzfgh8bl6j"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/charmbracelet/x/termios"
      #:unpack-path "github.com/charmbracelet/x"))
    (propagated-inputs
     (list go-golang-org-x-sys))
    (home-page "https://github.com/charmbracelet/x")
    (synopsis "OSEF")
    (description
     "OSEF")
    (license license:asl2.0))))

(define-public go-github-com-charmbracelet-x-editor
  (let ((revision "1")
        (commit "bea22a7f0a0773c42d4fabd1321e7ebb123d1670"))
  (package
    (name "go-github-com-charmbracelet-x-editor")
    (version (git-version "20250218" revision commit))
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/charmbracelet/x")
             (commit commit)))
       (file-name (git-file-name name version))
       (sha256
        (base32
         "0hqxd90q1n3c2z3x8xgfd955r80albm61rkn4jy6lps1qvlk1aiq"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/charmbracelet/x/editor"
      #:unpack-path "github.com/charmbracelet/x"))
    (propagated-inputs
     (list go-golang-org-x-sys
           go-github-com-creack-pty))
    (home-page "https://github.com/charmbracelet/x")
    (synopsis "OSEF")
    (description
     "OSEF")
    (license license:asl2.0))))

(define-public go-github-com-charmbracelet-x-cellbuf
  (let ((revision "1")
        (commit "92fd130481998d7760473ae5b14c1a9bc90b9df3"))
  (package
    (name "go-github-com-charmbracelet-x-cellbuf")
    (version (git-version "20250218" revision commit))
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/charmbracelet/x")
             (commit commit)))
       (file-name (git-file-name name version))
       (sha256
        (base32
         "13rfamgr8zmdi2vv7fmx5pdcm2hx5h90bq4hrlybg9zzfgh8bl6j"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/charmbracelet/x/cellbuf"
      #:unpack-path "github.com/charmbracelet/x/"
      #:phases
      #~(modify-phases %standard-phases
          (add-before 'unpack 'override-tools
            (lambda _
              ;; XXX: Write a procedure deleting all but current module source
              ;; to cover case with monorepo.
              (delete-file-recursively "src/github.com/charmbracelet/x//term")
              (delete-file-recursively "src/github.com/charmbracelet/x//ansi")
              )))))
    (propagated-inputs
     (list go-golang-org-x-sys
           go-github-com-charmbracelet-colorprofile
           go-github-com-charmbracelet-x-term
           ))
    (home-page "https://github.com/charmbracelet/x")
    (synopsis "OSEF")
    (description
     "OSEF")
    (license license:asl2.0))))

(define-public go-github-com-charmbracelet-colorprofile-uptodate
  (let ((revision "1")
        (commit "ae3a0aa38a50215b7942dab2943e70c9f4bb4cd8"))
  (package
    (name "go-github-com-charmbracelet-colorprofile")
    (version (git-version "20250218" revision commit))
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/charmbracelet/colorprofile")
             (commit commit)))
       (file-name (git-file-name name version))
       (sha256
        (base32
         "0snzkq2nkl8lhffyg2v816bq2740x4qw5661j32xjcr7hyzwkr4p"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/charmbracelet/colorprofile"
      #:unpack-path "github.com/charmbracelet/colorprofile"))
    (propagated-inputs
     (list go-golang-org-x-sys
           go-github-com-charmbracelet-x-ansi-uptodate
           go-github-com-charmbracelet-x-term
           ))
    (home-page "https://github.com/charmbracelet/coloprofile")
    (synopsis "OSEF")
    (description
     "OSEF")
    (license license:asl2.0))))

(define-public go-github-com-charmbracelet-x-conpty
  (let ((revision "1")
        (commit "92fd130481998d7760473ae5b14c1a9bc90b9df3"))
  (package
    (name "go-github-com-charmbracelet-x-conpty")
    (version (git-version "20250218" revision commit))
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/charmbracelet/x")
             (commit commit)))
       (file-name (git-file-name name version))
       (sha256
        (base32
         "13rfamgr8zmdi2vv7fmx5pdcm2hx5h90bq4hrlybg9zzfgh8bl6j"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/charmbracelet/x/conpty"
      #:unpack-path "github.com/charmbracelet/x"))
    (propagated-inputs
     (list go-golang-org-x-sys
           go-github-com-creack-pty))
    (home-page "https://github.com/charmbracelet/x")
    (synopsis "OSEF")
    (description
     "OSEF")
    (license license:asl2.0))))

(define-public go-github-com-charmbracelet-x-xpty
  (let ((revision "1")
        (commit "92fd130481998d7760473ae5b14c1a9bc90b9df3"))
  (package
    (name "go-github-com-charmbracelet-x-xpty")
    (version (git-version "20250218" revision commit))
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/charmbracelet/x")
             (commit commit)))
       (file-name (git-file-name name version))
       (sha256
        (base32
         "13rfamgr8zmdi2vv7fmx5pdcm2hx5h90bq4hrlybg9zzfgh8bl6j"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/charmbracelet/x/xpty"
      #:unpack-path "github.com/charmbracelet/x"))
    (propagated-inputs
     (list go-golang-org-x-sys
           go-github-com-creack-pty))
    (home-page "https://github.com/charmbracelet/x")
    (synopsis "OSEF")
    (description
     "OSEF")
    (license license:asl2.0))))

(define-public go-github-com-anmitsu-go-shlex
  (let ((revision "0")
        (commit "38f4b401e2be5955e3e00b843d96e3c406f5094d"))
  (package
    (name "go-github-com-anmitsu-go-shlex")
    (version (git-version "20250218" revision commit))
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/anmitsu/go-shlex")
             (commit commit)))
       (file-name (git-file-name name version))
       (sha256
        (base32
         "17iz68yzbnr7y4s493asbagbv79qq8hvl2pkxvm6bvdkgphj8w1g"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/anmitsu/go-shlex"))
    (home-page "https://github.com/anmitsu/go-shlex")
    (synopsis "OSEF")
    (description
     "OSEF")
    (license license:asl2.0))))

(define-public go-github-com-charmbracelet-ssh
  (let ((revision "0")
        (commit "8712ec3ff3effa79f437fb30e404b5b115910d5a"))
  (package
    (name "go-github-com-charmbracelet-ssh")
    (version (git-version "20250218" revision commit))
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/charmbracelet/ssh")
             (commit commit)))
       (file-name (git-file-name name version))
       (sha256
        (base32
         "0jkm3341zl8rbxjqnbyzpy744fa9ys40q5g2cdqzyss1wwxi96gb"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/charmbracelet/ssh"))
    (propagated-inputs
     (list
      go-github-com-charmbracelet-x-termios
      go-github-com-anmitsu-go-shlex
      go-github-com-creack-pty
      go-golang-org-x-crypto
      go-golang-org-x-sys))
    (home-page "https://github.com/charmbracelet/ssh")
    (synopsis "OSEF")
    (description
     "OSEF")
    (license license:asl2.0))))

(define-public go-github-com-muesli-termenv
  (let ((revision "0")
        (commit "8c990cd6cf4b22bbbb3f94dc189f11d21b2ab028"))
    (package
      (name "go-github-com-muesli-termenv")
      (version (git-version "20250218" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "https://github.com/muesli/termenv")
               (commit commit)))
         (file-name (git-file-name name version))
         (sha256
          (base32
           "05rklacnb9drvra13md21n617r462p59l20vgcbcsy6zpsr9r577"))))
      (build-system go-build-system)
      (arguments
       (list
        #:import-path "github.com/muesli/termenv"
        #:phases
        #~(modify-phases %standard-phases
            (add-after 'unpack 'remove-examples
              (lambda* (#:key import-path #:allow-other-keys)
                (with-directory-excursion (string-append "src/" import-path)
                  (for-each delete-file-recursively
                            '("examples"))))))))
      (propagated-inputs
       (list go-github-com-aymanbagabas-go-osc52-v2
             go-github-com-lucasb-eyer-go-colorful
             go-github-com-mattn-go-isatty
             go-github-com-mattn-go-runewidth
             go-golang-org-x-sys))
      (home-page "https://github.com/muesli/termenv/")
      (synopsis "Advanced styling options on the terminal")
      (description
       "termenv lets you safely use advanced styling options on the terminal.
It gathers information about the terminal environment in terms of its ANSI and
color support and offers you convenient methods to colorize and style your
output, without you having to deal with all kinds of weird ANSI escape
sequences and color conversions.")
      (license license:expat))))

(define-public go-github-com-charmbracelet-lipgloss
  (let ((revision "0")
        (commit "28d41860d9dadde0496d0360a6c69869d3d5274a"))
  (package
    (name "go-github-com-charmbracelet-lipgloss")
    (version (git-version "20250416" revision commit))
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/charmbracelet/lipgloss")
             (commit commit)))
       (file-name (git-file-name name version))
       (sha256
        (base32
         "19lwfalndw4s63z9kax23sr61fihvsd3lpq24b7ys0ji34khjch1"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/charmbracelet/lipgloss"
        #:phases
        #~(modify-phases %standard-phases
            (add-after 'unpack 'remove-examples
              (lambda* (#:key import-path #:allow-other-keys)
                (with-directory-excursion (string-append "src/" import-path)
                  (for-each delete-file-recursively
                            '("examples"))))))))
    (propagated-inputs
     (list go-github-com-aymanbagabas-go-udiff
           go-github-com-charmbracelet-x-ansi-uptodate
           go-github-com-charmbracelet-x-cellbuf
           go-github-com-charmbracelet-x-exp-golden
           go-github-com-muesli-termenv
           go-github-com-rivo-uniseg))
    (home-page "https://github.com/charmbracelet/lipgloss")
    (synopsis "Style definitions for nice terminal layouts")
    (description
     "Style definitions for nice terminal layouts.  Built with TUIs in mind.")
    (license license:expat))))

(define-public go-github-com-charmbracelet-log
  (package
    (name "go-github-com-charmbracelet-log")
    (version "0.4.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/charmbracelet/log")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32
         "1dljsz5h6pw9w396sy9na99c2pvi542b3r138lka7l0ifmzpxjw9"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/charmbracelet/log"
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'unpack 'remove-examples
            (lambda* (#:key import-path #:allow-other-keys)
              (with-directory-excursion (string-append "src/" import-path)
                (for-each delete-file-recursively
                          '("examples"))))))))
    (native-inputs
     (list go-github-com-stretchr-testify))
    (propagated-inputs
     (list
      go-github-com-muesli-termenv
      go-github-com-go-logfmt-logfmt
      go-github-com-charmbracelet-lipgloss))
    (home-page "https://github.com/charmbracelet/log")
    (synopsis "OSEF")
    (description
     "OSEF")
    (license license:asl2.0)))


(define-public go-github-com-charmbracelet-keygen
  (package
    (name "go-github-com-charmbracelet-keygen")
    (version "0.5.1")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/charmbracelet/keygen")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32
         "159mmcsjyr757cchfbzcsj2rl2my1mzp2hm8i10fxk4fszhf7v9b"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/charmbracelet/keygen"))
    (propagated-inputs
     (list
      go-golang-org-x-crypto))
    (home-page "https://github.com/charmbracelet/keygen")
    (synopsis "OSEF")
    (description
     "OSEF")
    (license license:asl2.0)))

(define-public go-github-com-charmbracelet-bubbletea
  (package
    (name "go-github-com-charmbracelet-bubbletea")
    (version "1.3.3")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/charmbracelet/bubbletea")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32
         "055r9a5562ldvql1n65sa9p2f6qjj5hram27gc8k9mp9fsw6lkmr"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/charmbracelet/bubbletea"
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'unpack 'remove-examples
            (lambda* (#:key import-path #:allow-other-keys)
              (with-directory-excursion (string-append "src/" import-path)
                (for-each delete-file-recursively
                          '("examples" "tutorials")))))
          (add-before 'check 'fix-tests
            (lambda _
              ;; XXX: The package requires
              ;; "go-github-com-charmbracelet-x-ansi" version 0.4.5; with the
              ;; newer version of "ansi", some "bubbletea" screen tests fail
              ;; as "ansi" 0.5.2 handles escape sequences a little bit
              ;; differently.
              (substitute* "src/github.com/charmbracelet/bubbletea/screen_test.go"
                (("x1b\\[0K")
                 "x1b[K")
                (("x1b\\[2;0H")
                 "x1b[2;H")))))))
    (propagated-inputs
     (list go-github-com-charmbracelet-lipgloss
           go-github-com-charmbracelet-x-input  ;; Hidden dep of bublletea, to add to upstream
           go-github-com-charmbracelet-x-ansi-uptodate
           go-github-com-charmbracelet-x-ansi-kitty ;; Dep of x-input, not puttable in x-input bicoz strange error
           go-github-com-charmbracelet-x-term
           go-github-com-containerd-console
           go-github-com-lucasb-eyer-go-colorful
           go-github-com-mattn-go-isatty
           go-github-com-mattn-go-isatty
           go-github-com-mattn-go-runewidth
           go-github-com-muesli-ansi
           go-github-com-muesli-cancelreader
           go-github-com-muesli-reflow
           go-github-com-muesli-termenv
           go-golang-org-x-crypto
           go-golang-org-x-sync
           go-golang-org-x-sys
           go-golang-org-x-term))
    (home-page "https://github.com/charmbracelet/bubbletea")
    (synopsis "Powerful little TUI framework")
    (description
     "Bubble Tea is a Go framework based on The Elm Architecture.  It is
well-suited for simple and complex terminal applications, either inline,
full-window, or a mix of both.")
    (license license:asl2.0)))

(define-public go-github-com-charmbracelet-bubbles
  (package
    (name "go-github-com-charmbracelet-bubbles")
    (version "0.20.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/charmbracelet/bubbles")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1qdcln01bq9lk6r33b8p5d5x850wgd8ddq57n4bg3xn76z2fd657"))))
    (build-system go-build-system)
    (arguments
     (list #:import-path "github.com/charmbracelet/bubbles"))
    (propagated-inputs
     (list go-github-com-atotto-clipboard
           go-github-com-charmbracelet-bubbletea
           go-github-com-charmbracelet-harmonica
           go-github-com-charmbracelet-lipgloss
           go-github-com-charmbracelet-x-ansi-uptodate
           go-github-com-charmbracelet-x-exp-golden
           go-github-com-dustin-go-humanize
           go-github-com-lucasb-eyer-go-colorful
           go-github-com-makenowjust-heredoc
           go-github-com-mattn-go-runewidth
           go-github-com-muesli-termenv
           go-github-com-rivo-uniseg
           go-github-com-sahilm-fuzzy))
    (home-page "https://github.com/charmbracelet/bubbles")
    (synopsis "TUI components for Bubble Tea library")
    (description
     "@code{bubbles} is a library that provide components for
@@url{https://github.com/charmbracelet/bubbletea, Bubble Tea} applications.")
    (license license:expat)))

(define-public go-github-com-charmbracelet-wish
  (package
    (name "go-github-com-charmbracelet-wish")
    (version "1.4.6")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/charmbracelet/wish")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32
         "1br79giknn1lkck6zyriyapf4mml98rg6z9crrnazvz5hzm2a9q3"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/charmbracelet/wish"
      #:tests? #f
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'unpack 'remove-examples
            (lambda* (#:key import-path #:allow-other-keys)
              (with-directory-excursion (string-append "src/" import-path)
                (for-each delete-file-recursively
                          '("examples"))))))))
    (propagated-inputs
     (list
      go-github-com-charmbracelet-bubbletea
      go-github-com-charmbracelet-keygen
      go-github-com-charmbracelet-log
      go-github-com-charmbracelet-ssh
      go-golang-org-x-crypto
      ;; Uncomment when you want the tests to run
      ;; go-github-com-go-git-go-git-v5
      ;; go-github-com-hashicorp-golang-lru-v2
      ;; go-golang-org-x-time
      ;; go-github-com-matryer-is
      ;; git
      ;; openssh
      ))
    (home-page "https://github.com/charmbracelet/wish")
    (synopsis "OSEF")
    (description
     "OSEF")
    (license license:asl2.0)))

(define-public go-github-com-muesli-roff
  (package
    (name "go-github-com-muesli-roff")
    (version "0.1.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/muesli/roff")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "0l263rqwq2ccr1lpamsvs48dddsr70xim8mv6rsj2x9y3prcq3yh"))))
      (build-system go-build-system)
      (arguments
       (list
        #:import-path "github.com/muesli/roff"
        #:tests? #f))
      (propagated-inputs
       (list go-github-com-aymanbagabas-go-osc52-v2
             go-github-com-lucasb-eyer-go-colorful
             go-github-com-mattn-go-isatty
             go-github-com-mattn-go-runewidth
             go-golang-org-x-sys))
      (home-page "https://github.com/muesli/roff/")
      (synopsis "OSEF")
      (description
       "OSEF")
      (license license:expat)))

(define-public go-github-com-muesli-mango
  (package
    (name "go-github-com-muesli-mango")
    (version "0.2.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/muesli/mango")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "16d0sga6cbdxzlqkibcgw0civkw11fpkcjpgv21i0q5j9mjbsjw4"))))
      (build-system go-build-system)
      (arguments
       (list
        #:import-path "github.com/muesli/mango"
        ;;#:tests? #f))
        ))
      (propagated-inputs
       (list go-github-com-aymanbagabas-go-osc52-v2
             go-github-com-lucasb-eyer-go-colorful
             go-github-com-muesli-roff
             go-github-com-mattn-go-isatty
             go-github-com-mattn-go-runewidth
             go-golang-org-x-sys))
      (home-page "https://github.com/muesli/mango/")
      (synopsis "OSEF")
      (description
       "OSEF")
      (license license:expat)))

(define-public go-github-com-alecthomas-mango-kong
  (package
    (name "go-github-com-alecthomas-mango-kong")
    (version "0.1.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/alecthomas/mango-kong")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "10vw7amm1phpajl2ny5c7vc8zlizhbsrdsdq1vb30j4vv3vrz4s9"))))
    (build-system go-build-system)
    (arguments
     (list
      ;; One test failed when set to go-1.18 o lower, see
      ;; <https://github.com/alecthomas/kong/issues/437>
      #:import-path "github.com/alecthomas/mango-kong"))
    (native-inputs
     (list go-github-com-alecthomas-assert-v2))
    (propagated-inputs
     (list go-github-com-alecthomas-kong
           go-github-com-muesli-mango))
    (home-page "https://github.com/alecthomas/mango-kong")
    (synopsis "OSEF")
    (description
     "OSEF")
    (license license:expat)))

(define charmbracelet-update
  (package-input-rewriting `(
                             (,go-github-com-charmbracelet-x-ansi .
                              ,go-github-com-charmbracelet-x-ansi-uptodate)
                             (,go-github-com-charmbracelet-x-term .
                              ,go-github-com-charmbracelet-x-term-uptodate)
                             (,go-github-com-charmbracelet-colorprofile .
                              ,go-github-com-charmbracelet-colorprofile-uptodate)
                             )))


(define-public go-github-com-charmbracelet-gum
  ;; (package
  ;;   (name "go-github-com-charmbracelet-gum")
    ;; (version "0.16.0")
    ;; (source
    ;;  (origin
    ;;    (method git-fetch)
    ;;    (uri (git-reference
    ;;          (url "https://github.com/charmbracelet/gum")
    ;;          (commit (string-append "v" version))))
    ;;    (file-name (git-file-name name version))
    ;;    (sha256
    ;;     (base32
    ;;      "0ba4nsfsyrj7s82skr9lidi8klgz01dpm1hl7klnff79ivc79ggg"))))

  (let ((revision "0")
        (commit "b7df657549cf2b045fb84873ddcf8c4a5a407b4b"))
    (charmbracelet-update
  (package
    (name "go-github-com-charmbracelet-gum")
    (version (git-version "20250416" revision commit))
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/charmbracelet/gum")
             (commit commit)))
       (file-name (git-file-name name version))
       (sha256
        (base32
         "1xn3d9d52n5vij715ynrgfjsvnwzklmx7vgb6gqndhpdhhf3xiz3"))))
    (build-system go-build-system)
    (arguments
     (list
      #:go go-1.22
      #:import-path "github.com/charmbracelet/gum"
      #:phases
      #~( begin ( use-modules ( oop goops) ( ice-9 ftw) ( guix build utils)) ( modify-phases %standard-phases
          (add-after 'setup-go-environment 'realIseLinkS
            (lambda _
              (define (readBaseLink file)
                (if (equal? (stat:type (lstat file)) 'symlink)
                    (readBaseLink
                     (let ((linkResult (readlink file)))
                       (if (and (not (eqv? (string-length linkResult) 0))
                                (equal? (string-ref linkResult 0) #\/))
                           linkResult
                           (string-append (dirname file) "/" linkResult))))
                    file))
              (define (realise dir)
                (for-each (lambda (fileName)
                            (let* ((path (string-append dir "/" fileName))
                                   (pathType (stat:type (lstat path))))
                              (if (equal? pathType 'symlink)
                                  (let* ((base (readBaseLink path))
                                         (baseType (stat:type (stat base))))
                                    (display "SYMLINK ")
                                    (display path)
                                    (display " -> ")
                                    (display base)
                                    (display baseType)
                                    (newline)
                                    (if (equal? baseType 'regular)
                                        (begin (delete-file path) (copy-file base path))
                                        (when (equal? baseType 'directory)
                                          (begin (delete-file path)
                                                 (copy-recursively base path)
                                                 (realise path)))))
                                  (when (equal? pathType 'directory)
                                    (realise path)))))
                          (filter (lambda (name) (not (member name (list "." ".."))))
                                  (scandir dir))))
              (realise (string-append (getcwd) "/src/github.com/alecthomas/chroma/v2"))))
          (add-after 'unpack 'remove-examples
            (lambda* (#:key import-path #:allow-other-keys)
              (with-directory-excursion (string-append "src/" import-path)
                (for-each delete-file-recursively
                          '("examples")))))))))
    (propagated-inputs
     (list
      go-github-com-alecthomas-kong
      go-github-com-charmbracelet-bubbletea
      go-github-com-charmbracelet-bubbles
      go-github-com-charmbracelet-glamour
      go-github-com-alecthomas-mango-kong
      go-github-com-rivo-uniseg
      go-github-com-charmbracelet-x-xpty
      go-github-com-charmbracelet-x-conpty
      go-github-com-charmbracelet-x-editor
      go-github-com-sahilm-fuzzy
      go-github-com-masterminds-semver-v3
      ;; go-github-com-charmbracelet-keygen
      ;; go-github-com-charmbracelet-log
      go-github-com-charmbracelet-ssh
      go-github-com-charmbracelet-wish
      ;; go-golang-org-x-crypto
      ))
    (home-page "https://github.com/charmbracelet/gum")
    (synopsis "OSEF")
    (description
     "OSEF")
    (license license:asl2.0))))
)
