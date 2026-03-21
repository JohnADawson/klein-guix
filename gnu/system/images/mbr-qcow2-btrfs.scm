;;; Compatibility shim so Guix can discover the custom image type.

(define-module (gnu system images mbr-qcow2-btrfs)
  #:use-module (beaver system images mbr-qcow2-btrfs)
  #:export (mbr-qcow2-btrfs-image-type))
