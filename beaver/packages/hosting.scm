(define-module (beaver packages hosting)
  #:use-module (guix build-system go)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages golang-build)
  #:use-module (gnu packages golang-xyz)
  #:use-module (gnu packages linux)
  #:use-module (gnu packages ssh)
  #:use-module (gnu packages virtualization))

(define-public guix-hosting-tui
  (package
    (name "guix-hosting-tui")
    (version "0.1.0")
    (source
     (local-file "/tmp/vibe/guix-hosting-tui0"
                 "guix-hosting-tui-source"
                 #:recursive? #t
                 #:select?
                 (lambda (file stat)
                   (and (not (string-contains file "/.git/"))
                        (not (string-suffix? "/.git" file))
                        (not (string-suffix? "/toto" file))
                        (not (string-suffix? "/.dir-locals.el" file))))))
    (build-system go-build-system)
    (arguments
     (list
      #:install-source? #f
      #:tests? #f
      #:import-path "github.com/beaver-labs/guix-hosting-tui/cmd/..."
      #:unpack-path "github.com/beaver-labs/guix-hosting-tui"
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'wrap-runtime-tools
            (lambda* (#:key inputs outputs #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (bin (string-append out "/bin/guix-hosting-tui"))
                     (path (string-join
                            (list
                             (string-append out "/bin")
                             (string-append (assoc-ref inputs "iproute") "/bin")
                             (string-append (assoc-ref inputs "iproute") "/sbin")
                             (string-append (assoc-ref inputs "libvirt") "/bin")
                             (string-append (assoc-ref inputs "qemu") "/bin")
                             (string-append (assoc-ref inputs "openssh") "/bin"))
                            ":")))
                (wrap-program bin `("PATH" ":" prefix (,path)))))))))
    (native-inputs
     (list `("go-github-com-charmbracelet-bubbletea" ,go-github-com-charmbracelet-bubbletea)
           `("go-github-com-charmbracelet-bubbles" ,go-github-com-charmbracelet-bubbles)
           `("go-github-com-charmbracelet-lipgloss" ,go-github-com-charmbracelet-lipgloss)
           `("go-golang-org-x-crypto" ,go-golang-org-x-crypto)))
    (inputs
     (list `("iproute" ,iproute)
           `("libvirt" ,libvirt)
           `("openssh" ,openssh)
           `("qemu" ,qemu)))
    (home-page "https://gitlab.com/edouardklein/guix-hosting-tui")
    (synopsis "Tenant libvirt console for Guix hosting")
    (description
     "This package provides a Charmbracelet-based tenant console for libvirt-backed
virtual machines.  It discovers domains and their live metadata from libvirt at
runtime, shows SSH and VNC connection instructions, exposes a constrained set
of lifecycle actions, and performs live SSH key scans for reachable guests.")
    (license license:gpl3+)))
