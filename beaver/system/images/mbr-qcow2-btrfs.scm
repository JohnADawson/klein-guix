;;; mbr-qcow2-btrfs image type for local channel.

(define-module (beaver system images mbr-qcow2-btrfs)
  #:use-module (gnu bootloader)
  #:use-module (gnu image)
  #:use-module (gnu system)
  #:use-module (gnu system file-systems)
  #:use-module (gnu system image)
  #:use-module (gnu system uuid)
  #:use-module (guix gexp)
  #:use-module (ice-9 format)
  #:use-module ((srfi srfi-1) #:prefix srfi-1:)
  #:export (mbr-qcow2-btrfs-image-type))

(define (root-file-system os)
  (or (srfi-1:find (lambda (fs)
                     (string=? (file-system-mount-point fs) "/"))
                   (operating-system-file-systems os))
      (error "mbr-qcow2-btrfs requires a '/' file-system declaration")))

(define (ensure-mbr-compatible-bootloader os)
  (let* ((bootcfg (operating-system-bootloader os))
         (bootloader (bootloader-configuration-bootloader bootcfg))
         (name (bootloader-name bootloader))
         (disk-image-installer (bootloader-disk-image-installer bootloader)))
    (unless (and (eq? name 'grub) disk-image-installer)
      (error (format #f
                     "bootloader '~a' is not compatible with MBR qcow2 images"
                     name)))))

(define (root-label root-fs)
  (let ((device (file-system-device root-fs)))
    (cond
     ((uuid? device)
      (error (format #f
                     "mbr-qcow2-btrfs does not accept UUID for '/' file-system device (~a); use (file-system-label ...)"
                     (uuid->string device))))
     ((file-system-label? device)
      (file-system-label->string device))
     (else
      (error
       "mbr-qcow2-btrfs requires '/' to use (file-system-label ...)")))))

(define (ensure-btrfs-root root-fs)
  (unless (string=? (file-system-type root-fs) "btrfs")
    (error "mbr-qcow2-btrfs requires '/' file-system type to be \"btrfs\"")))

(define initialize-root-partition/patch-btrfs-size
  ;; Root partition initializer used by this image type.
  ;; It patches (gnu build image)'s make-btrfs-image in the build process so
  ;; explicit partition sizes are honored (no unconditional --shrink).
  #~(lambda* (root
              #:key
              references-graphs
              deduplicate?
              copy-closures?
              system-directory
              bootloader-package
              bootloader-installer
              bootcfg
              bootcfg-location
              owner-uid
              owner-gid
              #:allow-other-keys)
      (let ((build-image-module (resolve-module '(gnu build image))))
        (module-set!
         build-image-module
         'make-btrfs-image
         (eval
          '(lambda* (partition target root)
             (let ((size ((@@ (srfi srfi-9) struct-ref) partition 0))
                   (fs-options ((@@ (srfi srfi-9) struct-ref) partition 3))
                   (label ((@@ (srfi srfi-9) struct-ref) partition 4))
                   (uuid ((@@ (srfi srfi-9) struct-ref) partition 5)))
               (unless (eq? size 'guess)
                 (call-with-output-file target (lambda (_) #t))
                 (truncate-file target size))
               (apply invoke
                      `("unshare" "--map-root-user" "mkfs.btrfs"
                        "-r" ,root
                        "-L" ,label
                        ,@(if uuid
                              `("-U" ,(uuid->string uuid))
                              '())
                        ,@(if (eq? size 'guess) '("--shrink") '())
                        ,@fs-options
                        ,target))))
          build-image-module))
      (initialize-root-partition
       root
       #:references-graphs references-graphs
       #:deduplicate? deduplicate?
       #:copy-closures? copy-closures?
       #:system-directory system-directory
       #:bootloader-package bootloader-package
       #:bootloader-installer bootloader-installer
       #:bootcfg bootcfg
       #:bootcfg-location bootcfg-location
       #:owner-uid owner-uid
       #:owner-gid owner-gid))))

(define install-grub-disk-image-with-btrfs
  ;; Same installer shape as upstream install-grub-disk-image, but with btrfs
  ;; support in the embedded GRUB core image.
  #~(lambda (bootloader root-index image)
      (let ((grub-mkimage
             (string-append bootloader "/bin/grub-mkimage"))
            (modules '("biosdisk" "part_msdos" "fat" "ext2" "btrfs"))
            (grub-bios-setup
             (string-append bootloader "/sbin/grub-bios-setup"))
            (root-device (format #f "hd0,msdos~a" root-index))
            (boot-img (string-append bootloader "/lib/grub/i386-pc/boot.img"))
            (device-map "device.map"))
        (apply invoke grub-mkimage
               "-O" "i386-pc"
               "-o" "core.img"
               "-p" (format #f "(~a)/boot/grub" root-device)
               modules)
        (call-with-output-file device-map
          (lambda (port)
            (format port "(hd0) ~a~%" image)))
        (copy-file boot-img "boot.img")
        (invoke grub-bios-setup
                "-m" device-map
                "-r" root-device
                "-d" "."
                image))))

(define (operating-system-with-grub-btrfs-installer os)
  (let* ((bootcfg (operating-system-bootloader os))
         (base-bootloader (bootloader-configuration-bootloader bootcfg))
         (image-bootloader (bootloader
                            (inherit base-bootloader)
                            (disk-image-installer
                             install-grub-disk-image-with-btrfs))))
    (operating-system
     (inherit os)
     (bootloader
      (bootloader-configuration
       (inherit bootcfg)
       (bootloader image-bootloader))))))

(define (mbr-qcow2-btrfs-image os)
  (let* ((root-fs (root-file-system os))
         (label (root-label root-fs))
         (os* (operating-system-with-grub-btrfs-installer os)))
    (ensure-mbr-compatible-bootloader os)
    (ensure-btrfs-root root-fs)
    (image
     (name 'image.qcow2)
     (format 'compressed-qcow2)
     (partition-table-type 'mbr)
     (operating-system os*)
     (partitions
      (list (partition
             (inherit root-partition)
             (offset root-offset)
             (label label)
             (file-system "btrfs")
             (file-system-options '())
             (initializer initialize-root-partition/patch-btrfs-size)))))))

(define mbr-qcow2-btrfs-image-type
  (image-type
   (name 'mbr-qcow2-btrfs)
   (constructor mbr-qcow2-btrfs-image)))
