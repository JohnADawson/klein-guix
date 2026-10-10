;;; Common virtual-machine service helpers.

(define-module (beaver services vm)
  #:use-module (gcrypt hash)
  #:use-module (ice-9 format)
  #:use-module (ice-9 match)
  #:use-module (rnrs bytevectors)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-13)
  #:export (deterministic-mac-address
            vm-name->tap-name
            bridge->service-provision
            mac-address->tap-mac-address
            normalize-virtio9p-shares
            plist-ref
            plist-has-key?))

(define* (normalize-virtio9p-shares name value #:key (reserved-tags '()))
  "Normalize the common VM share syntax to a validated list of (source tag).
Accept #f, (), the legacy single pair, or a list of pairs.  RESERVED-TAGS
belongs to the backend, for example the immutable VM's persistence export."
  (let ((shares (match value
                  (#f '())
                  (((? string?) (? string?)) (list value))
                  ((? list?) value)
                  (_ (error "VM virtio9p must be #f, (source tag), or a list of shares"
                            name value)))))
    (fold (lambda (share tags)
            (match share
              (((? string? source) (? string? tag))
               (unless (string-prefix? "/" source)
                 (error "VM virtio9p source must be absolute" name source))
               (when (string-null? tag)
                 (error "VM virtio9p tag must not be empty" name))
               (when (member tag tags)
                 (error "duplicate or reserved VM virtio9p tag" name tag))
               (cons tag tags))
              (_ (error "VM virtio9p share must be (source tag)" name share))))
          reserved-tags shares)
    shares))

(define %missing-plist-value (list 'missing-plist-value))

(define (plist-value plist key)
  (let loop ((rest plist))
    (match rest
      (() %missing-plist-value)
      ((k v tail ...)
       (if (eq? k key) v (loop tail)))
      (_
       (error "invalid plist" plist)))))

(define* (plist-ref plist key #:optional default)
  (let ((value (plist-value plist key)))
    (if (eq? value %missing-plist-value) default value)))

(define (plist-has-key? plist key)
  (not (eq? (plist-value plist key) %missing-plist-value)))

(define (byte->hex byte)
  (format #f "~2,'0x" byte))

(define (deterministic-mac-address name)
  "Return the stable QEMU guest MAC historically used by Beaver's libvirt VMs."
  (define (mac-byte salt)
    (logand #xff (abs (string-hash (string-append name ":" salt)))))
  (string-append
   "52:54:"
   (byte->hex (mac-byte "1")) ":"
   (byte->hex (mac-byte "2")) ":"
   (byte->hex (mac-byte "3")) ":"
   (byte->hex (mac-byte "4"))))

(define (vm-name->tap-name name)
  "Return a stable Linux TAP name no longer than IFNAMSIZ permits."
  (let* ((digest (bytevector-hash (string->utf8 name)
                                  (hash-algorithm sha256)))
         (hex (string-concatenate
               (map (lambda (index)
                      (format #f "~2,'0x" (bytevector-u8-ref digest index)))
                    (iota 5)))))
    (string-append "ivm-" (substring hex 0 10))))

(define (mac-address->tap-mac-address mac-address)
  "Return a host-side MAC corresponding to guest MAC-ADDRESS.

Using a distinct high first octet prevents a Linux bridge from adopting its
guest's MAC address when the TAP is attached."
  (unless (and (string? mac-address) (= (string-length mac-address) 17))
    (error "invalid MAC address" mac-address))
  (string-append "fe" (substring mac-address 2)))

(define (bridge->service-provision bridge)
  (if (and (string? bridge) (string-prefix? "vbr-" bridge))
      (string->symbol
       (string-append "vbridge-"
                      (substring bridge (string-length "vbr-"))))
      (error "cannot derive bridge service provision from bridge name" bridge)))

;;; vm.scm ends here
