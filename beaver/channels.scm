(define-module (beaver channels)
  #:use-module (guix channels)
  #:use-module (guix gexp)
  #:export (%beaverlabs
            %latest-compatible-nonguix
            %latest-compatible-guix
            %latest-compatible-hpc
            %channels))

(define %beaverlabs
  ;; Beaver Labs' channel, always at the tip, because one can't reference
  ;; one's own commit hash in the commit content, unless the hash function is
  ;; broken.
  (channel
   (name 'beaverlabs)
   (url "https://gitlab.com/edouardklein/guix")
   (branch "beaverlabs")))

(define %latest-compatible-nonguix
  ;; This is supposed to be the most advanced nonguix commit that's compatible
  ;; with %beaverlabs, and with which all important packages build.
  (channel
   (name 'nonguix)
   (url "https://gitlab.com/nonguix/nonguix")
   (branch "master")
   (commit "c15e19cdbdfdfddacdae865741809af4fa86a665")
   (introduction
    (make-channel-introduction
     "897c1a470da759236cc11798f4e0a5f7d4d59fbc"
     (openpgp-fingerprint
      "2A39 3FFF 68F4 EF7A 3D29  12AF 6F51 20A0 22FB B2D5")))))

(define %latest-compatible-guix
  ;; This is supposed to be the most advanced guix commit that's compatible
  ;; with %beaverlabs, and with which all important packages build.
  (channel
   (name 'guix)
   (url "https://codeberg.org/edouardklein/guix.git") ;; Pointing to my own
                                                      ;; fork, as I have an
                                                      ;; unmerged pull
                                                      ;; request.
   (branch "noctalia")
   (commit "789ed18e332c1df0ec07a26e5736f17a060acee3")
   (introduction
    (make-channel-introduction
     "9edb3f66fd807b096b48283debdcddccfea34bad"
     (openpgp-fingerprint
      "BBB0 2DDF 2CEA F6A8 0D1D  E643 A2A0 6DF2 A33A 54FA")))))

(define %latest-compatible-hpc
  ;; This is supposed to be the most advanced guix-hpc commit that's
  ;; compatible with %beaverlabs, and with which all important packages build.
  (channel
    (name 'guix-hpc)
    (url "https://gitlab.inria.fr/guix-hpc/guix-hpc.git")))

(define-public %hpc-substitute "https://guix.bordeaux.inria.fr")

(define-public %hpc-key
  (plain-file "guix-hpc.pub"
              "(public-key
 (ecc
  (curve Ed25519)
  (q #89FBA276A976A8DE2A69774771A92C8C879E0F24614AAAAE23119608707B3F06#)))"))

(define %channels
  (list %beaverlabs
        %latest-compatible-nonguix
        %latest-compatible-guix
        %latest-compatible-hpc))

;; Make this module usable directly as a channels file as well as importable.
%channels
