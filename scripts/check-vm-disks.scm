#!/usr/bin/env -S guile -s
!#

(define-module (scripts check-vm-disks)
  #:use-module (ice-9 ftw)
  #:use-module (ice-9 format)
  #:use-module (ice-9 match)
  #:use-module (ice-9 popen)
  #:use-module (ice-9 rdelim)
  #:use-module (ice-9 regex)
  #:use-module (ice-9 session)
  #:use-module (srfi srfi-1)
  #:use-module ((srfi srfi-13) #:select (string-tokenize))
  #:use-module (beaver system)
  #:use-module (beaver services libvirt-vm)
  #:use-module (beaver services immutable-vm)
  #:use-module (beaver services vm)
  #:export (main))

(define %default-size "70GiB")
(define %default-mode #o600)

(define (usage port)
  (format port "Usage: ~a <maximus.scm> [--create DOMAIN --template FILE [--size SIZE]]~%"
          (car (command-line)))
  (format port "Check VM disks and immutable VM persistence declared in MAXIMUS.SCM, or create one mutable disk from an explicit operating-system template file.~%"))

(define (string-prefix? prefix str)
  (let ((prefix-length (string-length prefix))
        (str-length (string-length str)))
    (and (<= prefix-length str-length)
         (string=? prefix (substring str 0 prefix-length)))))

(define (read-file path)
  (call-with-input-file path port->string))

(define (write-file path contents)
  (call-with-output-file path
    (lambda (port)
      (display contents port))))

(define (port->string port)
  (let loop ((chunks '())
             (line (read-line port 'concat)))
    (if (eof-object? line)
        (string-concatenate-reverse chunks)
        (loop (cons line chunks)
              (read-line port 'concat)))))

(define (format-mode mode)
  (format #f "~3,'0o" mode))

(define (load-config path)
  (let ((module (make-fresh-user-module)))
    (save-module-excursion
      (lambda ()
        (set-current-module module)
        (primitive-load path)))
    module))

(define (module-variable-value module name)
  (let ((variable (module-variable module name)))
    (and variable (variable-ref variable))))

(define (read-passwd-entry username)
  (catch #t
    (lambda ()
      (let ((entry (getpwnam username)))
        `((name . ,(passwd:name entry))
          (uid . ,(passwd:uid entry))
          (gid . ,(passwd:gid entry))
          (home . ,(passwd:dir entry))
          (shell . ,(passwd:shell entry)))))
    (lambda _
      #f)))

(define (read-group-entry-by-name name)
  (catch #t
    (lambda ()
      (let ((entry (getgrnam name)))
        `((name . ,(group:name entry))
          (gid . ,(group:gid entry)))))
    (lambda _
      #f)))

(define (expected-owner vm)
  (let* ((username (plist-ref vm #:username))
         (group-name username)
         (passwd-entry (and username (read-passwd-entry username)))
         (group-entry (and group-name (read-group-entry-by-name group-name))))
    (and passwd-entry
         (let ((gid (if group-entry
                        (assoc-ref group-entry 'gid)
                        (assoc-ref passwd-entry 'gid))))
           `((user . ,username)
             (uid . ,(assoc-ref passwd-entry 'uid))
             (group . ,(if group-name
                           group-name
                           (number->string gid)))
             (gid . ,gid))))))

(define (vm-domain-configuration vm)
  (tenant-vm-libvirt-domain vm))

(define (expected-image-path vm)
  (libvirt-vm-domain-configuration-image-path
   (vm-domain-configuration vm)))

(define (expected-disk-format vm)
  (libvirt-vm-domain-configuration-disk-format
   (vm-domain-configuration vm)))

(define (expected-additional-disks vm)
  (plist-ref vm #:disks '()))

(define (display-command-help action command domain detail)
  (format #t "~a~%" detail)
  (format #t "Run~%~a~%to fix ~a ~a.~%~%" command domain action))

(define (run-command/capture . args)
  (let* ((pipe (apply open-pipe* OPEN_READ args))
         (output (port->string pipe))
         (status (close-pipe pipe)))
    (unless (zero? status)
      (error "command failed" args))
    output))

(define (run-command . args)
  (let ((status (apply system* args)))
    (unless (zero? status)
      (error "command failed" args))
    status))

(define (last-non-empty-line text)
  (let ((lines (filter (lambda (line) (not (string-null? line)))
                       (string-split text #\newline))))
    (and (pair? lines)
         (car (last-pair lines)))))

(define (trim-trailing-whitespace str)
  (let loop ((index (- (string-length str) 1)))
    (if (< index 0)
        ""
        (let ((ch (string-ref str index)))
          (if (or (char=? ch #\space)
                  (char=? ch #\tab)
                  (char=? ch #\newline)
                  (char=? ch #\return))
              (loop (- index 1))
              (substring str 0 (+ index 1)))))))

(define (guix-load-path-arguments)
  "Return -L arguments that preserve the operator-provided Guile load path.

The checker itself is commonly run as:

  guix repl -L /path/to/private/channel -- check-vm-disks.scm ...

When --create shells out to \"guix system image\", the tenant template is loaded
in a fresh Guix process.  Without propagating the explicit non-store load paths,
templates that import private channel modules such as (beaver system) fail to
load.  Store paths are intentionally omitted: they belong to the running Guix
process and should not be smuggled into the child command as ad hoc channels."
  (append-map (lambda (path)
                (if (and (string? path)
                         (string-prefix? "/" path)
                         (not (string-prefix? "/gnu/store/" path))
                         (file-exists? path))
                    (list "-L" path)
                    '()))
              %load-path))

(define (make-temp-directory)
  (let ((path (trim-trailing-whitespace
               (run-command/capture "mktemp" "-d" "/tmp/check-vm-disks.XXXXXX"))))
    (unless (and (string? path) (file-exists? path))
      (error "could not create temporary directory" path))
    path))

(define (build-guix-system-image temp-os-path size)
  (let* ((output
          (apply run-command/capture
                 (append (list "guix" "system" "image")
                         (guix-load-path-arguments)
                         (list (string-append "--image-type=mbr-qcow2-btrfs")
                               (string-append "--image-size=" size)
                               temp-os-path))))
         (image-path (last-non-empty-line output)))
    (unless (and image-path (string-prefix? "/gnu/store/" image-path))
      (error "could not determine generated image path" output))
    image-path))

(define (ensure-parent-directory path)
  (let ((directory (dirname path)))
    (unless (file-exists? directory)
      (run-command "mkdir" "-p" directory))))

(define (apply-ownership-and-mode path owner)
  (run-command "chmod" (format-mode %default-mode) path)
  (when owner
    (run-command "chown"
                 (string-append (assoc-ref owner 'user)
                                ":"
                                (assoc-ref owner 'group))
                 path)))

(define* (check-disk-file vm path kind #:key program-name config-path)
  (let* ((domain (vm-domain-name vm))
         (owner (expected-owner vm))
         (expected-mode %default-mode))
    (cond
     ((not (file-exists? path))
      (format #t "~a disk for ~a is missing: ~a~%~%" kind domain path)
      (if (eq? kind 'boot)
          (display-command-help
           "missing disk"
           (format #f "~a ~a --create ~a --template FILE" program-name config-path domain)
           domain
           (format #f "Disk creation is required for ~a." domain))
          (format #t "Supplementary disk ~a must be created manually; --create only creates boot disks.~%~%"
                  path))
      #f)
     (else
      (let* ((st (stat path))
             (actual-uid (stat:uid st))
             (actual-gid (stat:gid st))
             (actual-mode (logand #o777 (stat:mode st)))
             (ownership-ok?
              (and owner
                   (= actual-uid (assoc-ref owner 'uid))
                   (= actual-gid (assoc-ref owner 'gid))))
             (mode-ok? (= actual-mode expected-mode)))
        (unless owner
          (format #t "User ~a does not exist on this system, so ownership for ~a cannot be verified.~%~%"
                  (plist-ref vm #:username)
                  domain))
        (unless ownership-ok?
          (display-command-help
           "ownership"
           (if owner
               (format #f "chown ~a:~a ~a"
                       (assoc-ref owner 'user)
                       (assoc-ref owner 'group)
                       path)
               (format #f "# create user ~a before fixing ~a"
                       (plist-ref vm #:username)
                       path))
           domain
           (if owner
               (format #f "Disk ~a has wrong ownership: expected ~a:~a but found ~a:~a."
                       domain
                       (assoc-ref owner 'user)
                       (assoc-ref owner 'group)
                       actual-uid
                       actual-gid)
               (format #f "Disk ~a cannot be assigned correctly until user ~a exists."
                       domain
                       (plist-ref vm #:username)))))
        (unless mode-ok?
          (display-command-help
           "permissions"
           (format #f "chmod ~a ~a" (format-mode expected-mode) path)
           domain
           (format #f "Disk ~a has wrong mode: expected ~a but found ~a."
                   domain
                   (format-mode expected-mode)
                   (format-mode actual-mode))))
        (and ownership-ok? mode-ok?))))))

(define (shell-quote text)
  (string-append "'" (string-join (string-split text #\') "'\\''") "'"))

(define (command-lines . args)
  (filter (lambda (line) (not (string-null? line)))
          (string-split (apply run-command/capture args) #\newline)))

(define (check-state-path path type mode owner)
  ;; Inspect host metadata, never the guest's user.virtfs.* attributes.
  (let ((st (false-if-exception (lstat path))))
    (cond
     ((not st)
      (format #t "Missing persistent ~a: ~a~%" type path)
      #f)
     ((not (eq? (stat:type st) type))
      (format #t "Expected a persistent ~a, not ~a: ~a~%"
              type (stat:type st) path)
      #f)
     (else
      (let ((ownership-ok?
             (and owner
                  (= (stat:uid st) (assoc-ref owner 'uid))
                  (= (stat:gid st) (assoc-ref owner 'gid))))
            (mode-ok? (= (logand (stat:mode st) #o7777) mode)))
        (unless ownership-ok?
          (if owner
              (format #t "Wrong host owner for ~a. Run: chown ~a ~a~%"
                      path
                      (shell-quote (string-append (assoc-ref owner 'user) ":"
                                                 (assoc-ref owner 'group)))
                      (shell-quote path))
              (format #t "Cannot verify host ownership of ~a: VM owner is absent.~%"
                      path)))
        (unless mode-ok?
          (format #t "Wrong host mode for ~a. Run: chmod ~a ~a~%"
                  path (format-mode mode) (shell-quote path)))
        (and ownership-ok? mode-ok?))))))

(define (check-immutable-state-tree vm)
  (let* ((root (immutable-vm-state-directory (vm-domain-name vm)))
         (owner (expected-owner vm))
         (directories
          (cons ""
                (delete-duplicates
                 (append-map
                  (lambda (path)
                    (let loop ((path path) (parents '()))
                      (if (string=? path "/")
                          parents
                          (loop (dirname path) (cons path parents)))))
                  %immutable-vm-persistent-directories))))
         (checks
          (append
           (map (lambda (path)
                  (check-state-path (string-append root path)
                                    'directory #o700 owner))
                directories)
           (map (lambda (path)
                  (check-state-path (string-append root path)
                                    'regular #o600 owner))
                %immutable-vm-persistent-files)))
         (machine-id (string-append root "/etc/machine-id"))
         (identity-ok?
          (and (file-exists? machine-id)
               (eq? (stat:type (lstat machine-id)) 'regular)
               (let ((id (trim-trailing-whitespace (read-file machine-id))))
                 (and (string-match "^[0-9a-f]{32}$" id)
                      (not (string=? id "00000000000000000000000000000000")))))))
    (unless identity-ok?
      (format #t "Missing or invalid machine identity: ~a. Prepare a unique machine-id before first boot; do not replace an established identity.~%"
              machine-id))
    (and (every identity checks) identity-ok?)))

(define (check-immutable-state vm)
  (catch #t
    (lambda ()
      (let* ((name (vm-domain-name vm))
             (root (immutable-vm-state-directory name))
             (datasets
              (map (lambda (line) (string-split line #\tab))
                   (command-lines "zfs" "list" "-H" "-o" "name,mountpoint"
                                  "-t" "filesystem")))
             (parent
              (find (lambda (row)
                      (equal? (cadr row) %immutable-vm-state-root))
                    datasets)))
        (unless parent
          (error "no ZFS persistence parent at" %immutable-vm-state-root))
        (let* ((dataset (string-append (car parent) "/" name))
               (entry (assoc dataset datasets)))
          (cond
           ((not entry)
            (format #t "Missing ZFS dataset for ~a. Run: zfs create -o ~a ~a~%"
                    name (shell-quote (string-append "mountpoint=" root))
                    (shell-quote dataset))
            #f)
           ((not (string=? (cadr entry) root))
            (format #t "Wrong ZFS mountpoint for ~a. Run: zfs set ~a ~a~%"
                    name (shell-quote (string-append "mountpoint=" root))
                    (shell-quote dataset))
            #f)
           (else
            ;; An unmounted dataset's ordinary mountpoint directory is not
            ;; sufficient.  Do not inspect or suggest populating that tree.
            (let ((mount (string-tokenize
                          (run-command/capture
                           "findmnt" "-rn" "--mountpoint" root
                           "-o" "SOURCE,FSTYPE"))))
              (unless (equal? mount (list dataset "zfs"))
                (error "expected the VM's ZFS dataset mounted at" root dataset)))
            (let* ((quota
                    (string-tokenize
                     (run-command/capture "zfs" "get" "-H" "-p"
                                          "-o" "value,source" "quota" dataset)))
                   (value (and (pair? quota) (string->number (car quota))))
                   (quota-ok? (and value (> value 0)
                                   (equal? (cdr quota) '("local"))))
                   (tree-ok? (check-immutable-state-tree vm)))
              (unless quota-ok?
                (format #t "No direct finite quota on ~a. Run: zfs set quota=SIZE ~a  # replace SIZE with the chosen limit, e.g. 100G~%"
                        dataset (shell-quote dataset)))
              (and quota-ok? tree-ok?)))))))
    (lambda (key . args)
      (format #t "Cannot check immutable persistence for ~a: ~s ~s~%"
              (vm-domain-name vm) key args)
      #f)))

(define (check-vm-disk vm program-name config-path)
  (let ((checks
         (append
          (if (tenant-vm-immutable? vm)
              (list (check-immutable-state vm))
              (list (check-disk-file vm
                                     (expected-image-path vm)
                                     'boot
                                     #:program-name program-name
                                     #:config-path config-path)))
          (map (lambda (path)
                 (check-disk-file vm path 'supplementary))
               (expected-additional-disks vm)))))
    (every identity checks)))

(define (create-vm-disk! vm template-text size)
  (when (tenant-vm-immutable? vm)
    (error "--create is not applicable to immutable VMs" (vm-domain-name vm)))
  (let* ((domain (vm-domain-name vm))
         (path (expected-image-path vm))
         (format-name (expected-disk-format vm))
         (owner (expected-owner vm))
         (temp-dir (make-temp-directory))
         (temp-os-path (string-append temp-dir "/" domain ".scm")))
    (when (file-exists? path)
      (error "disk already exists" domain path))
    (ensure-parent-directory path)
    (write-file temp-os-path template-text)
    (let ((store-image (build-guix-system-image temp-os-path size)))
      (format #t "Generated ~a image in the store: ~a~%" domain store-image)
      (run-command "qemu-img"
                   "dd"
                   (string-append "if=" store-image)
                   "bs=4M"
                   (string-append "of=" path)
                   "-O"
                   format-name)
      (apply-ownership-and-mode path owner)
      (format #t "Created disk for ~a at ~a with mode ~a.~%~%"
              domain
              path
              (format-mode %default-mode)))))

(define (find-vm-by-domain vms domain)
  (find (lambda (candidate)
          (string=? (vm-domain-name candidate) domain))
        vms))

(define (parse-args argv)
  (let loop ((rest (cdr argv))
             (config-path #f)
             (template-path #f)
             (size %default-size)
             (size-provided? #f)
             (create-domain #f))
    (match rest
      (()
       (unless config-path
         (usage (current-error-port))
         (exit 2))
       (when (and template-path (not create-domain))
         (error "--template is only valid with --create"))
       (when (and size-provided? (not create-domain))
         (error "--size is only valid with --create"))
       (when (and create-domain (not template-path))
         (error "--create requires --template FILE"))
       `((config-path . ,config-path)
         (template-path . ,template-path)
         (size . ,size)
         (create-domain . ,create-domain)))
      (("--help" . _)
       (usage (current-output-port))
       (exit 0))
      (("--template" value tail ...)
       (loop tail config-path value size size-provided? create-domain))
      (("--size" value tail ...)
       (loop tail config-path template-path value #t create-domain))
      (("--create" value tail ...)
       (when create-domain
         (error "--create may only be provided once"))
       (loop tail config-path template-path size size-provided? value))
      (("--create")
       (error "--create expects a domain"))
      ((value tail ...)
       (if config-path
           (error "unexpected argument" value)
           (loop tail value template-path size size-provided? create-domain))))))

(define (main argv)
  (let* ((options (parse-args argv))
         (config-path (assoc-ref options 'config-path))
         (template-path (assoc-ref options 'template-path))
         (size (assoc-ref options 'size))
         (create-domain (assoc-ref options 'create-domain))
         (template-text (and template-path (read-file template-path)))
         (module (load-config config-path))
         (customers (or (module-variable-value module '%customers) '()))
         (vms (or (module-variable-value module '%vms) '()))
         (program-name (car argv)))
    (unless (pair? vms)
      (error "no %vms found in configuration" config-path))
    (unless (pair? customers)
      (error "no %customers found in configuration" config-path))
    (if create-domain
        (let ((vm (find-vm-by-domain vms create-domain)))
          (unless vm
            (error "unknown VM domain" create-domain))
          (create-vm-disk! vm template-text size)
          #t)
        (let ((all-ok?
               (every identity
                      (map (lambda (vm)
                             (check-vm-disk vm program-name config-path))
                           vms))))
          (if all-ok?
              (format #t "All VM disks and immutable persistence pass their storage checks.~%"))
          all-ok?))))

(define (invoked-as-script?)
  (let ((argv (command-line)))
    (and (pair? argv)
         (string? (car argv))
         (string=? (basename (car argv))
                   (basename (or (current-filename)
                                 "check-vm-disks.scm"))))))

(when (invoked-as-script?)
  (let ((success?
         (catch #t
           (lambda ()
             (main (command-line)))
           (lambda (key . args)
             ;; --help exits successfully; do not turn that into a check error.
             (when (eq? key 'quit) (apply throw key args))
             (match args
               ((_ message irritants . _)
                (if (and (string? message) (list? irritants))
                    (apply format #t (string-append "Error: " message "~%")
                           irritants)
                    (format #t "Error: ~a ~s~%" key args)))
               (_
                (format #t "Error: ~a ~s~%" key args)))
             #f))))
    (unless success? (exit 1))))
