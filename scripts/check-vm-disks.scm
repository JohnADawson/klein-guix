#!/usr/bin/env -S guile -s
!#

(define-module (scripts check-vm-disks)
  #:use-module (ice-9 ftw)
  #:use-module (ice-9 format)
  #:use-module (ice-9 match)
  #:use-module (ice-9 popen)
  #:use-module (ice-9 rdelim)
  #:use-module (ice-9 session)
  #:use-module (srfi srfi-1)
  #:use-module (beaver system)
  #:use-module (beaver services libvirt-vm)
  #:export (main))

(define %default-size "70GiB")
(define %default-mode #o600)

(define (usage port)
  (format port "Usage: ~a <maximus.scm> [--create DOMAIN --template FILE [--size SIZE]]~%"
          (car (command-line)))
  (format port "Check VM disks declared in MAXIMUS.SCM, or create one disk from an explicit operating-system template file.~%"))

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

(define (plist-value plist key)
  (let loop ((rest plist))
    (match rest
      (() #f)
      ((k v tail ...)
       (if (eq? k key) v (loop tail)))
      (_
       (error "invalid plist" plist)))))

(define* (plist-ref plist key #:optional default)
  (let ((value (plist-value plist key)))
    (if value value default)))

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
  (catch 'system-error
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
  (catch 'system-error
    (lambda ()
      (let ((entry (getgrnam name)))
        `((name . ,(group:name entry))
          (gid . ,(group:gid entry)))))
    (lambda _
      #f)))

(define (expected-owner vm)
  (let* ((domain-config (vm-domain-configuration vm))
         (dac-owner (libvirt-vm-domain-configuration-dac-owner domain-config))
         (username (assoc-ref dac-owner 'user))
         (group-name (assoc-ref dac-owner 'group))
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
  (libvirt-vm-domain-configuration-additional-disks
   (vm-domain-configuration vm)))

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

(define (check-vm-disk vm program-name config-path)
  (let ((checks
         (cons (check-disk-file vm
                                (expected-image-path vm)
                                'boot
                                #:program-name program-name
                                #:config-path config-path)
               (map (lambda (path)
                      (check-disk-file vm path 'supplementary))
                    (expected-additional-disks vm)))))
    (every identity checks)))

(define (create-vm-disk! vm template-text size)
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
          (create-vm-disk! vm template-text size))
        (let ((all-ok?
               (every identity
                      (map (lambda (vm)
                             (check-vm-disk vm program-name config-path))
                           vms))))
          (if all-ok?
              (format #t "All VM disks exist with the expected ownership and mode.~%"))))))

(define (invoked-as-script?)
  (let ((argv (command-line)))
    (and (pair? argv)
         (string? (car argv))
         (string=? (basename (car argv))
                   (basename (or (current-filename)
                                 "check-vm-disks.scm"))))))

(when (invoked-as-script?)
  (catch #t
    (lambda ()
      (main (command-line)))
    (lambda (key . args)
      (match args
        ((_ message irritants . _)
         (if (and (string? message) (list? irritants))
             (apply format #t (string-append "Error: " message "~%") irritants)
             (format #t "Error: ~a ~s~%" key args)))
        (_
         (format #t "Error: ~a ~s~%" key args)))
      (exit 1))))
