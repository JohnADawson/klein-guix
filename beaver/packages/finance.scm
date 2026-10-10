(define-module (beaver packages finance)
  #:use-module (guix build-system cargo)
  #:use-module (guix build-system gnu)
  #:use-module (guix git-download)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (beaver packages electrs-crates)
  #:use-module (gnu packages databases)
  #:use-module (gnu packages jemalloc)
  #:use-module (gnu packages compression)
  #:use-module (gnu packages networking)
  #:use-module (gnu packages llvm)
  #:use-module (gnu packages autotools)
  #:use-module (gnu packages pkg-config)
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

;; The Rust bindings require the exact RocksDB ABI and both on-disk codecs.
(define-public rocksdb-electrs
  (package
    (inherit rocksdb)
    (name "rocksdb-electrs")
    (arguments
     (substitute-keyword-arguments (package-arguments rocksdb)
       ((#:configure-flags flags)
        #~(append '("-DWITH_LZ4=ON" "-DWITH_ZSTD=ON") #$flags))))
    (inputs (modify-inputs (package-inputs rocksdb) (append `(,zstd "lib"))))))

(define-public jemalloc-electrs
  (package
    (inherit jemalloc)
    (name "jemalloc-electrs")
    (version "5.3.0-1-ge13ca993")
    (native-inputs (list autoconf))
    (source rust-tikv-jemalloc-sys-0.6.1+5.3.0-1-ge13ca993e8ccb9ba9847cc330696e02839f328f7)
    (arguments
     (substitute-keyword-arguments (package-arguments jemalloc)
       ((#:configure-flags flags)
        ;; Match tikv-jemalloc-sys: C++ new/delete must remain with libc.
        ;; Otherwise RocksDB's malloc_usable_size sees jemalloc allocations.
        #~(cons* "--with-jemalloc-prefix=_rjem_" "--disable-cxx" "--disable-stats"
                "--with-version=5.3.0-1-ge13ca993e8ccb9ba9847cc330696e02839f328f7" #$flags))
       ((#:phases phases)
        #~(modify-phases #$phases
            (replace 'bootstrap (lambda _ (invoke "autoconf")))
            (add-after 'unpack 'enter-jemalloc
              (lambda _ (chdir "jemalloc")))))))))

;; rust-secp256k1 renames exported symbols and supplies its own callbacks.
;; Build that exact source as an independent native package, not during Cargo.
(define (secp256k1-for-rust version source)
  (package
    (name (string-append "secp256k1-rust-" version))
    (version version)
    (source source)
    (build-system gnu-build-system)
    (arguments
     (list
      #:tests? #f                     ; exercised by electrs' Rust tests
      #:phases
      #~(modify-phases %standard-phases
          (delete 'configure)
          (replace 'build
            (lambda _
              (let ((sources (append
                              '("depend/secp256k1/contrib/lax_der_parsing.c"
                                "depend/secp256k1/src/secp256k1.c")
                              (find-files "depend/secp256k1/src" "^precomputed_.*\\.c$"))))
                (for-each
                 (lambda (file)
                   (apply invoke "gcc" "-c" "-O2" "-fPIC"
                          "-Idepend/secp256k1" "-Idepend/secp256k1/include"
                          "-Idepend/secp256k1/src" "-DSECP256K1_API="
                          "-DENABLE_MODULE_ECDH=1" "-DENABLE_MODULE_SCHNORRSIG=1"
                          "-DENABLE_MODULE_EXTRAKEYS=1" "-DENABLE_MODULE_RECOVERY=1"
                          "-DUSE_EXTERNAL_DEFAULT_CALLBACKS=1"
                          "-DECMULT_GEN_PREC_BITS=4" "-DECMULT_WINDOW_SIZE=15"
                          (append
                           (if (string=? #$version "0.10.1")
                               '("-DENABLE_MODULE_ELLSWIFT=1" "-Dprintf(...)=")
                               '("-DUSE_NUM_NONE=1" "-DUSE_FIELD_INV_BUILTIN=1"
                                 "-DUSE_SCALAR_INV_BUILTIN=1"))
                           (list file)))) sources)
                (apply invoke "ar" "rcs" #$(string-append "libsecp256k1-rust-" version ".a")
                       (find-files "." "\\.o$")))))
          (replace 'install
            (lambda _
              (install-file #$(string-append "libsecp256k1-rust-" version ".a")
                            (string-append #$output "/lib")))))))
    (home-page "https://github.com/rust-bitcoin/rust-secp256k1")
    (synopsis "Namespaced secp256k1 library for Rust bindings")
    (description "This provides the native secp256k1 implementation with the
symbol namespace and callbacks expected by the corresponding Rust crate.")
    (license (list license:cc0 license:expat))))

(define-public secp256k1-rust-0.10
  (secp256k1-for-rust "0.10.1" rust-secp256k1-sys-0.10.1))
(define-public secp256k1-rust-0.4
  (secp256k1-for-rust "0.4.2" rust-secp256k1-sys-0.4.2))

(define-public electrs
  (let ((commit "dd09701e84dc88a2c58a1365f798222b66e13772"))
    (package
      (name "electrs")
      (version (git-version "0.4.1" "0" commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference (url "https://github.com/Blockstream/electrs")
                             (commit commit)))
         (file-name (git-file-name name version))
         (sha256 (base32 "1svl0y21wyf9cfy76j0x6v59x2308jvw69szaiyvfxf915hq8gq0"))))
      (build-system cargo-build-system)
      (arguments
       (list
        #:install-source? #f
        ;; This workspace also contains a proc-macro crate.  Do not let Cargo
        ;; target auto-detection mistake that member for the application.
        #:cargo-install-paths '(list ".")
        #:cargo-test-flags '(list "--release" "--lib")
        #:phases
        #~(modify-phases %standard-phases
            (add-after 'unpack-rust-crates 'use-guix-dependencies
              (lambda* (#:key inputs #:allow-other-keys)
                ;; Resolve upstream git dependencies to the exact Guix inputs.
                (substitute* "Cargo.toml"
                  (("git = \"https://github.com/Blockstream/rust-electrum-client\"")
                   (string-append "path = \"" (assoc-ref inputs "rust-electrum-client-0.8.0.d379235-checkout") "\""))
                  (("git = \"https://github.com/shesek/electrumd\"")
                   (string-append "path = \"" (assoc-ref inputs "rust-electrumd-0.1.0.9897271-checkout") "\""))
                  (("rev = .*\n") ""))
                (substitute* (find-files "guix-vendor" "^Cargo.toml$")
                  (("jsonrpc = \\{ git = .*\\}") "jsonrpc = { version = \"0.12.0\" }"))
                (substitute* "Cargo.toml"
                  (((string-append "path = \"" (assoc-ref inputs "rust-electrumd-0.1.0.9897271-checkout") "\""))
                   (string-append "path = \"guix-vendor/"
                                  (strip-store-file-name (assoc-ref inputs "rust-electrumd-0.1.0.9897271-checkout"))
                                  "\"")))))
            (add-after 'configure 'native-libraries
              (lambda* (#:key inputs #:allow-other-keys)
                (setenv "ROCKSDB_LIB_DIR" (string-append (assoc-ref inputs "rocksdb-electrs") "/lib"))
                (setenv "ROCKSDB_INCLUDE_DIR" (string-append (assoc-ref inputs "rocksdb-electrs") "/include"))
                (setenv "SNAPPY_LIB_DIR" (string-append (assoc-ref inputs "snappy") "/lib"))
                (setenv "JEMALLOC_OVERRIDE" (string-append (assoc-ref inputs "jemalloc-electrs") "/lib/libjemalloc.so"))
                (setenv "RUSTFLAGS"
                        (string-append (or (getenv "RUSTFLAGS") "")
                                       " -L native=" (assoc-ref inputs "secp256k1-rust-0.10.1") "/lib"
                                       " -L native=" (assoc-ref inputs "secp256k1-rust-0.4.2") "/lib"))
                (setenv "BITCOIND_SKIP_DOWNLOAD" "1")
                (setenv "ELEMENTSD_SKIP_DOWNLOAD" "1")
                (setenv "ELECTRUMD_SKIP_DOWNLOAD" "1")
                (setenv "BITCOIND_EXE" (search-input-file inputs "/bin/bitcoind")))))))
      (native-inputs (list pkg-config clang bitcoin-core-headless))
      (inputs
       (append (list rocksdb-electrs jemalloc-electrs secp256k1-rust-0.10
                     secp256k1-rust-0.4 zeromq lz4 `(,zstd "lib") zlib bzip2 snappy)
               (cargo-inputs 'electrs #:module '(beaver packages electrs-crates))))
      (home-page "https://github.com/Blockstream/electrs")
      (synopsis "Electrum and Esplora server for Bitcoin Core")
      (description "Electrs indexes Bitcoin Core's blockchain and serves Electrum
and Esplora HTTP APIs.  This package uses Blockstream's new-index implementation.")
      (license license:expat))))
