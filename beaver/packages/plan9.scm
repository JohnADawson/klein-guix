(define-module (beaver packages plan9)
  #:use-module (guix build-system gnu)
  #:use-module (guix build-system go)
  #:use-module (guix build-system copy)
  #:use-module (guix git-download)
  #:use-module (gnu system)
  #:use-module (gnu system setuid)
  #:use-module (gnu services)
  #:use-module (gnu system shadow)
  #:use-module (guix records)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module (ice-9 match)
  #:use-module (guix utils)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages base)
  #:use-module (gnu packages golang)
  #:use-module (gnu packages python-xyz)
  #:use-module (gnu packages readline)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages perl)
  #:use-module (gnu packages xorg))

(define-public suc
  (let ((revision "3")
        (commit "5a5ba1eca7144243090566cd541f6a0fcf4a5083"))
    (package
      (name "suc")
      (version (git-version "20230719" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "https://gitlab.com/edouardklein/suc")
               (commit commit)))
         (file-name (git-file-name name version))
         (sha256
          (base32 "11siw2j7iskqd7wqjvdl8rjzy4j6aphg6c7znblzlbhizki8vqgn"))))
      (build-system gnu-build-system)
      (arguments
       `(#:tests? #f                    ; no tests
         #:phases
         (modify-phases %standard-phases
           (add-after
               'configure
               'fix-path ; replace the hard coded path to suc.sh
               (lambda* (#:key inputs outputs #:allow-other-keys)
                 (let* ((out (assoc-ref outputs "out"))
                        (bin (string-append out "/bin")))
                   (substitute* "suc_wrapper.c"
                     (("/usr/bin/suc.sh")
                      (string-append bin "/suc.sh"))))))
           (replace 'install
             (lambda* (#:key outputs #:allow-other-keys)
               (let* ((out (assoc-ref outputs "out"))
                      (bin (string-append out "/bin")))
                 ;; Those chmod won't be respected in the store anyway
                 ;; (the store is read-only, and you can't setuid a binary in it)
                 ;; but this is the spirit of upstream's makefile target "install"
                 (chmod "suc.sh" #o644)
                 (install-file "suc.sh" bin)
                 (chmod "usuc" #o754)
                 (install-file "usuc" bin)
                 (chmod "suc" #o4754)
                 (install-file "suc" bin)))))))
      (propagated-inputs
       (list rlwrap python-pygments))
      (native-inputs
       (list which))
      (inputs
       (list bash-minimal coreutils))
        ;which perl))
        ;libx11 libxt))
      (synopsis "The Simple Unix Chat")
      (home-page "https://gitlab.com/edouardklein/suc")
      (description
       "SUC is the simplest implementation of a chat system, relying on the kernel for authentication, access control, and synchronization.

The core is basically a few lines of bash.")
      (license license:expat))))

(define-public go-github-com-u-root-uio-ulog
  (package
    (name "go-github-com-u-root-uio-cp")
    (version "0.0.0-20230305220412-3e8cd9d6bf63")
    (source (origin
              (method git-fetch)
              (uri (git-reference
                    (url "https://github.com/u-root/uio")
                    (commit (go-version->git-ref version))))
              (file-name (git-file-name name version))
              (sha256
               (base32
                "1gvv66ixkgwikjx8sjdknvrmd08wv2ia02q8n8y3mnkhrgyyx1yf"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/u-root/uio/ulog"
      #:unpack-path "github.com/u-root/uio"
      #:install-source? #t
      ;; Source-only package
      #:tests? #f
      #:phases
      #~(modify-phases %standard-phases
          ;; Source-only package
          (delete 'build))))
    (home-page "https://github.com/u-root/uio")
    (synopsis "uio")
    (description #f)
    (license license:bsd-3)))

(define-public go-github-com-hugelgupf-p9-cmd-p9ufs
  (package
    (name "go-github-com-hugelgupf-p9-cmd-p9ufs")
    (version "0.3.0")
    (source (origin
              (method git-fetch)
              (uri (git-reference
                    (url "https://github.com/hugelgupf/p9")
                    (commit (string-append "v" version))))
              (file-name (git-file-name name version))
              (sha256
               (base32
                "1ylbqh4in95xbj1pmdnxk3rhz0956gqg1m8sbivl30lyr6cmzphb"))))
    (build-system go-build-system)
    (arguments
     `(#:import-path "github.com/hugelgupf/p9/cmd/p9ufs"
       #:unpack-path "github.com/hugelgupf/p9"
       #:go ,go-1.20))
    (propagated-inputs `(("go-golang-org-x-sys" ,go-golang-org-x-sys)
                         ("go-github-com-u-root-uio-ulog" ,go-github-com-u-root-uio-ulog)))
    (home-page "https://github.com/hugelgupf/p9")
    (synopsis "p9")
    (description
     "p9 is a Golang 9P2000.L client and server originally written for @code{gVisor}.
p9 supports Windows, BSD, and Linux on most Go-available architectures.")
    (license license:asl2.0)))

(define-public 9mount
  (package
    (name "9mount")
    (version "1.3.0")
    (source (origin
              (method git-fetch)
              (uri (git-reference
                    (url "https://github.com/sqweek/9mount/")
                    (commit "8009fdbb8022fb1320e297ee60024362e0df5618")))
              (file-name (git-file-name name version))
              (sha256
               (base32
                "1kd93faadbqh667xs01nx3cm8a3j8qvgh2896s7nijqwim9n63zd"))))
    (build-system gnu-build-system)
    (arguments
     `(#:make-flags (list
                     "CC=gcc"
                     (string-append "prefix=" (assoc-ref %outputs "out")))
       #:phases
       (modify-phases %standard-phases
         ;; No configure is needed, no tests are provided
         ;; but the Makefile tries to chown the binaries
         ;; which can't be done at package definition,
         ;; as suid binaries can't exist in the store, but must
         ;; be done at os-definition.
         (replace 'configure
           (lambda _
             (substitute* "Makefile"
               (("chown root:users") "#chown root:users"))))
         (delete 'check))))
    (propagated-inputs `())
    (home-page "http://sqweek.net/code/9mount/")
    (synopsis "SUID mount tools to mount 9p filesystems.")
    (description
     "9mount is a set of SUID tools for mounting 9p filesystems via v9fs to help
cope with linux's poor mount support (I have to be root? Hostnames are only
resolved for nfs?). It also gives dial string support and defaults to 9p2000.

The tools offer a level of security - 9mount will only let you mount over
non-sticky directories you have write access to (no mounting over /tmp), and
9umount won't let you unmount partitions mounted by someone else, unless the
mount point happens to be in your home directory.")
    (license license:isc)))

(define-public mount.9p
  (let ((revision "1")
        (commit "2f7df72fb4b1a710673b2c9fc41122feb8db2e94"))
    (package
      (name "mount.9p")
      (version (git-version "20231002" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "git://the-dam.org/mount.9p")
               (commit commit)))
         (file-name (git-file-name name version))
         (sha256
          (base32 "12659v27731zm32jldahqlrav1nyvvz0vdc4nzyxzpmz5bx0pgdd"))))
      (build-system gnu-build-system)
      (arguments
       `(#:tests? #f                    ; no tests
         #:phases
         (modify-phases %standard-phases
           (add-after
               'configure
               'fix-path ; replace the hard coded path to suc.sh
               (lambda* (#:key inputs outputs #:allow-other-keys)
                 (let* ((out (assoc-ref outputs "out"))
                        (bin (string-append out "/bin")))
                   (substitute* "mount.9p_wrapper.c"
                     (("/usr/bin/mount.9p.sh")
                      (string-append bin "/mount.9p.sh"))))))
           (replace 'install
             (lambda* (#:key outputs #:allow-other-keys)
               (let* ((out (assoc-ref outputs "out"))
                      (bin (string-append out "/bin")))
                 ;; Those chmod won't be respected in the store anyway
                 ;; (the store is read-only, and you can't setuid a binary in it)
                 ;; but this is the spirit of upstream's makefile target "install"
                 (chmod "mount.9p.sh" #o644)
                 (install-file "mount.9p.sh" bin)
                 (chmod "mount.9p" #o4754)
                 (install-file "mount.9p" bin)))))))
      (native-inputs
       (list which))
      (inputs
       (list bash-minimal coreutils))
      (synopsis "suid mount wrapper for 9p.")
      (home-page "https://the-dam.org/FIXME")
    (description "Mount requires privileges, but mounting 9P filesystems ought to be doable
by unprivileged users.

=mount.9p= is a setuid wrapper that allows unprivileged users to successfully
call mount -t 9p. It works the same way as mount.nfs.")
      (license license:agpl3+))))
