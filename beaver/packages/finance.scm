(define-module (beaver packages finance)
  #:use-module (guix build-system cmake)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module (guix utils)
  #:use-module (gnu packages finance))

(define-public bitcoin-core-headless
  (package
    (inherit bitcoin-core)
    (name "bitcoin-core-headless")
    (build-system cmake-build-system)
    (arguments
     (substitute-keyword-arguments
         (strip-keyword-arguments '(#:qtbase) (package-arguments bitcoin-core))
       ((#:configure-flags _)
        #~(list "-DBUILD_GUI=OFF" "-DBUILD_BENCH=OFF" "-DWITH_ZMQ=ON"))))
    (native-inputs
     (modify-inputs (package-native-inputs bitcoin-core)
       (delete "qttools")))
    (inputs
     (modify-inputs (package-inputs bitcoin-core)
       (delete "qrencode" "qtwayland")))
    (synopsis "Bitcoin Core daemon and command-line tools")
    (description
     "This package provides the Bitcoin Core daemon and command-line tools,
including bitcoin-cli, without the Qt graphical client.")))
