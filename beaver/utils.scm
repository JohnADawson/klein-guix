(define-module (beaver utils)
  #:use-module (srfi srfi-26)
  #:export (safe-symlink
            nonexisting-target-or-link
            links-to-the-store
            void-broken-or-in-store))

(define (append-to-file fname proc)
  "Why the fuck is this not part of guile's standard library ?"
  (let ((port (open-file fname "a")))
    (proc port)
  (close-port port)))

(define* (safe-symlink target link-name #:key overwrite-if)
  "Symlink LINK-NAME to TARGET, unless (OVERWRITE-IF LINK-NAME) returns false, in which
case nothing is done.

This procedure is to be favored over bare symlink as experience has shown that
symlink is prone to erroring out when e.g. the link already exists (which
file-exists? will fail to detect if the target does not exist), and an error
in an activation script will prevent the entire OS from booting.

SAFE-SYMLINK therefore requires an explicit condition to check for before
replacing the link, and will always try to delete the previous link before
symlinking."
  (append-to-file "/var/log/safe-symlink.log"
      (cut format <> "safe-symlinking ~a -> ~a if ~a\n" link-name target overwrite-if))
  (when (overwrite-if link-name)
    (append-to-file "/var/log/safe-symlink.log"
                    (cut format <> "\t(~a  ~a) is #t\n" overwrite-if link-name))
    (catch #t
      (lambda ()
        (append-to-file "/var/log/safe-symlink.log"
                        (cut format <> "\tDeleting ~a\n" link-name))
        (delete-file link-name))
      (lambda ex
        (append-to-file "/var/log/safe-symlink.log"
                        (cut format <> "\tWARNING: (delete-file ~a) raised an error: ~a\n" link-name ex))))
    (catch #t
      (lambda ()
        (append-to-file "/var/log/safe-symlink.log"
                        (cut format <> "\tsymlinking ~a -> ~a\n\n" link-name target))
        (symlink target link-name))
      (lambda ex
        (append-to-file "/var/log/safe-symlink.log"
                        (cut format <> "\tERROR: (symlink ~a ~a) raised error: ~a\n" target link-name ex))))))

(define (nonexisting-target-or-link link-name)
  "To be used as the overwrite-if argument of safe-symlink. Return true if either
LINK-NAME does not exist, or if LINK-NAME currently points to a file that does not exist."
  ;; file-exists? follow links, and will return #f on an existing links that
  ;; points nowhere.
  (not (file-exists? link-name)))

(define (links-to-the-store link-name)
  "To be used as the overwrite-if argument of safe-symlink. Return true if the
link currently points to an item in the store"
  (string-prefix? "/gnu/store" (canonicalize-path link-name)))

(define (void-broken-or-in-store link-name)
  "To be used as the overwrite-if argument of safe-symlink. This function is made
for symlinks that are supposed to point do a default file in a package, but
that can be overwritten by a host's admin to point to a manually crafted file.

If the current link does not exist, or is stale, it needs to be replaced.

If it points to the store, it may point to an old version of a package, so the
easiest way is to overwrite it.

If it does not point to the store, it means it's been hand-overwritten by the
admin for a site-specific config, and it is then left alone."
  (or (nonexisting-target-or-link link-name)
      (links-to-the-store link-name)))
