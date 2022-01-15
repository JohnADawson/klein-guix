;;; This file is part of Beaver Labs' Guix channel
;;;

(define-module (guix build-system gerbil)
  #:use-module (guix store)
  #:use-module (guix utils)
  #:use-module (guix gexp)
  #:use-module (guix derivations)
  #:use-module (guix search-paths)
  #:use-module (guix build-system)
  #:use-module (guix build-system gnu)
  #:use-module (guix packages)
  #:use-module (ice-9 match)
  #:export (%gerbil-build-system-modules
            gerbil-build
            gerbil-build-system))

(define %gerbil-build-system-modules
  ;; Build-side modules imported by default.
  `((guix build gerbil-build-system)
    ,@%gnu-build-system-modules))

(define (default-gerbil)
  "Return the default Gerbil package."
  ;; Do not use `@' to avoid introducing circular dependencies.
  (let ((module (resolve-interface '(beaver packages gerbil))))
    (module-ref module 'gerbil)))

(define* (lower name
                #:key source inputs native-inputs outputs system target
                (gerbil (default-gerbil))
                #:allow-other-keys
                #:rest arguments)
  "Return a bag for NAME."
  (define private-keywords
    '(#:target #:inputs #:native-inputs))
  (bag
    (name name)
    (system system)
    (target target)
    (host-inputs `(,@(if source
                         `(("source" ,source))
                         '())
                   ,@inputs
                   ;; Keep the standard inputs of 'gnu-build-system'.
                   ,@(standard-packages)))
    (build-inputs `(("gerbil" ,gerbil)
                    ,@native-inputs))
    (outputs outputs)
    (build gerbil-build)
    (arguments (strip-keyword-arguments private-keywords arguments))))

(define* (gerbil-build name inputs
                       #:key
                       source
                       (phases '(@ (guix build gerbil-build-system)
                                   %standard-phases))
                       (outputs '("out"))
                       (search-paths '())
                       (system (%current-system))
                       guile
                       (imported-modules %gerbil-build-system-modules)
                       (modules '((guix build gerbil-build-system)
                                  (guix build utils))))
  "Build SOURCE using GERBIL and with INPUTS."
  (define builder
    (with-imported-modules imported-modules
    #~(begin
        (use-modules #$@modules)

        #$(with-build-variables inputs outputs
            #~(gerbil-build #:name #$name
                            #:source #+source
                            #:system #$system
                            #:phases #$phases
                            #:outputs %outputs
                            #:search-paths '#$(sexp->gexp
                                               (map search-path-specification->sexp
                                                    search-paths))
                            #:inputs %build-inputs)))))

  (gexp->derivation name builder
                    #:system system
                    #:modules imported-modules
                    #:guile-for-build guile))

(define gerbil-build-system
  (build-system
    (name 'gerbil)
    (description "The standard Gerbil build system")
    (lower lower)))

;;; gerbil.scm ends here
