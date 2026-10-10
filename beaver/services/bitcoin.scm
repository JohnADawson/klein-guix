;;; Co-located Bitcoin Core and electrs; data migration is deliberately manual.
(define-module (beaver services bitcoin)
  #:use-module (beaver packages finance)
  #:use-module (gnu services)
  #:use-module (gnu services base)
  #:use-module (gnu services shepherd)
  #:use-module (gnu packages python)
  #:use-module (guix gexp)
  #:export (bitcoin-electrs-service-type))

(define %helpers
  (local-file "bitcoin" "bitcoin-electrs-helpers" #:recursive? #t))

(define (bitcoin-electrs-shepherd-services _)
  (list
   (shepherd-service
    (provision '(bitcoind))
    (documentation "Run Bitcoin Core with private storage and a group-readable RPC cookie.")
    (requirement '(user-processes file-systems networking))
    (start
     #~(make-forkexec-constructor
        (list #$(file-append python "/bin/python3")
              #$(file-append %helpers "/start.py") "bitcoind"
              #$(file-append bitcoin-core-headless "/bin/bitcoind")
              "-datadir=/data/blockchains/BTC"
              "-blockfilterindex=1" "-txindex=1" "-coinstatsindex=1"
              "-dbcache=2048" "-server=1" "-rpcbind=127.0.0.1"
              "-rpcallowip=127.0.0.1" "-rpcport=8332"
              "-rpccookiefile=/run/bitcoind/.cookie" "-rpccookieperms=group"
              "-daemon=0" "-daemonwait=0" "-printtoconsole=1" "-nodebuglogfile")
        #:user "bitcoind" #:group "btc"
        #:directory "/data/blockchains/BTC"
        #:log-file "/var/log/bitcoind.log"))
    (stop #~(make-kill-destructor #:grace-period 900))
    (respawn? #t))
   (shepherd-service
    (provision '(electrs))
    (documentation "Serve the imported Bitcoin index over loopback Electrum and HTTP.")
    (requirement '(bitcoind))
    (start
     #~(make-forkexec-constructor
        (list #$(file-append python "/bin/python3")
              #$(file-append %helpers "/start.py") "electrs"
              #$(file-append electrs "/bin/electrs")
              "--network" "mainnet" "--lightmode" "--jsonrpc-import"
              "--db-dir" "/data/blockchains/electrs"
              "--daemon-dir" "/run/bitcoind"
              "--daemon-rpc-addr" "127.0.0.1:8332"
              "--db-block-cache-mb" "16384" "--cache-index-filter-blocks"
              "--db-write-buffer-size-mb" "128" "--db-parallelism" "2"
              "--electrum-checkpoint-merkle-cache-mb" "128"
              "--monitoring-addr" "127.0.0.1:4224"
              "--electrum-rpc-addr" "127.0.0.1:50001"
              "--http-addr" "127.0.0.1:3000" "-v")
        #:user "electrs" #:group "btc"
        #:directory "/data/blockchains/electrs"
        #:environment-variables '("RAYON_NUM_THREADS=4" "PYTHONDONTWRITEBYTECODE=1")
        #:resource-limits '((nofile 100000 100000))
        #:log-file "/var/log/electrs.log"))
    (stop #~(make-kill-destructor #:grace-period 900))
    (respawn? #t))
   (shepherd-service
    (provision '(bitcoin-electrs-health))
    ;; Keep monitoring alive when either daemon is stopped or crashes.
    (requirement '(user-processes file-systems networking))
    (documentation "Report Bitcoin/electrs resource use every five minutes and health transitions.")
    (start
     #~(make-forkexec-constructor
        (list #$(file-append python "/bin/python3")
              #$(file-append %helpers "/health.py"))
        #:environment-variables '("PYTHONDONTWRITEBYTECODE=1")
        #:log-file "/var/log/bitcoin-electrs-health.log"))
    (stop #~(make-kill-destructor))
    (respawn? #t))))

(define (bitcoin-electrs-activation _)
  #~(begin
      (use-modules (guix build utils))
      ;; Never chown database contents during activation.  mapped-xattr guest
      ;; metadata must be migrated once by the operator, with services stopped.
      (mkdir-p "/run/bitcoind")
      (chown "/run/bitcoind" (passwd:uid (getpwnam "bitcoind"))
             (group:gid (getgrnam "btc")))
      (chmod "/run/bitcoind" #o750)
      (mkdir-p "/run/bitcoin-electrs")
      (chmod "/run/bitcoin-electrs" #o755)))

(define bitcoin-electrs-service-type
  (service-type
   (name 'bitcoin-electrs)
   (extensions
    (list (service-extension shepherd-root-service-type bitcoin-electrs-shepherd-services)
          (service-extension activation-service-type bitcoin-electrs-activation)))
   (default-value #f)
   (description "Run Bitcoin Core, electrs and sparse health monitoring in the same VM.
Requires bitcoind and electrs accounts in group btc, and the two private 9p mounts.")))
