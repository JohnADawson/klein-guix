(define-module (beaver system)
  #:use-module (guix gexp)
  #:use-module (guix modules)
  #:use-module (gnu system)
  #:use-module (gnu services)
  #:use-module (gnu services web)
  #:use-module (gnu services base)
  #:use-module (gnu services certbot)
  #:use-module (gnu services shepherd)
  #:use-module (gnu bootloader)
  #:use-module (gnu bootloader grub)
  #:use-module (gnu system file-systems)
  #:use-module (gnu system shadow)
  #:use-module (gnu packages tls)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-9)
  #:use-module (srfi srfi-9 gnu)
  #:use-module (ice-9 match)
  #:export (minimal-operating-system
            http-reverse-proxy
            https-reverse-proxy))


;; This operating system does nothing, but contains
;; all that is needed to run other services on it.
;; It could (FIXME:should!) probably be made leaner
;; by removing unneeded utilities and the documentations, etc.
(define minimal-operating-system
  (operating-system
    (host-name "Denatting")
    (timezone "Europe/Paris")
    (locale "en_US.utf8")
    (bootloader (bootloader-configuration
                 (bootloader grub-bootloader)))
    (file-systems %base-file-systems)
    (users %base-user-accounts)
    (packages %base-packages)
    (services %base-services)))

(define* (http-reverse-proxy os #:key 
                             (from-host "localhost")
                             (from-port 80)
                             (to-host "localhost")
                             (to-port 8000))
  "Return a copy OS (an operating-system) edited in such a way that nginx is reverse-proxying the connections it receives at FROM-HOST:FROM-PORT to TO-HOST:TO-PORT."
  (set-fields os
              ((operating-system-user-services)
               (cons
                (service
                 nginx-service-type
                 (nginx-configuration
                  (server-blocks
                   (list (nginx-server-configuration
                          (listen `(,(format #f "~a" from-port)))
                          (server-name `(,from-host))
                          (locations
                           (list
                            (nginx-location-configuration
                             (uri "/")
                             (body `(,(format #f "proxy_pass http://~a:~a;"
                                          to-host to-port)))))))))))
                (operating-system-user-services os)))))

;;(define chicken-and-egg-certbot-activation
  ;;#~(begin
  ;;    (display (list #$@(certbot-configuration-certificates conf)))))
  ;; (lambda _ #~(display "toto")))

;;   (match-lambda
;;    (($ <certbot-configuration> package webroot certificates email
;;                                server rsa-key-size default-location)
;;     #~(display "toto"))))
    ;;(let ((names
    ;;       (map
    ;;        (match-lambda
    ;;         (($ <certificate-configuration> custom-name domains challenge
    ;;                                         authentication-hook cleanup-hook
    ;;                                         deploy-hook)
    ;;          (or custom-name (car domains))))
    ;;        certficates)))
 ;;   (with-imported-modules '((guix build utils))
  ;;    #~(begin
    ;;      (use-modules (guix build utils))
      ;;    (display "toto")
 ;;           (for-each
 ;;            (lambda (name)
 ;;             (mkdir-p (string-append "/etc/letsencrypt/live/" name))
 ;;              (with-output-to-file (string-append  "/tmp/" name)
 ;;                (lambda _ (display "FOOBAR"))))
             ;;(list #$@names))))))))
          ;;            '("a" "b" "c"))))))))
   ;;       )))))
;; (define chicken-and-egg-certbot-service-type
;;   (service-type
;;    (name 'chicken-and-egg-certbot)
;;    (extensions
;;     (list
;;      (service-extension nginx-service-type
;;                         (lambda (conf) '()))
;;      (service-extension activation-service-type
                        
;;      ))))
;;     (service-extension activation-service-type
;;                        chicken-and-egg-certbot-activation)))
;;   (description
;;    "Nginx needs its certificates to run and certbot needs nginx to create the certificates, so we're kind of stuck, here, aren't we ? This service installs dummy self-signed certificates in order to let nginx start, so that certbot can do its thing and overwrite them.")))

(define (self-signed-pem domain)
  "Return a G-exp that, when invoked, creates a self-signed certificate for DOMAIN where letsencrypt would have put it."
  (let* ((letsencrypt-dir (string-append "/etc/letsencrypt/live/" domain))
         (fullchain-path (string-append letsencrypt-dir "/fullchain.pem"))
         (privkey-path (string-append letsencrypt-dir "/privkey.pem")))
    #~(let ((openssl-cmd (string-append #$openssl "/bin/openssl")))
        (mkdir-p #$letsencrypt-dir)
        (invoke openssl-cmd "genrsa" "-out" #$privkey-path)
        (invoke openssl-cmd "req" "-new" "-x509" "-key" #$privkey-path "-subj" "/C=US/ST=Denial/L=Springfield/O=Dis/CN=www.example.com"
                "-out"  #$fullchain-path))))
(define certificate-configuration-domains (@@ (gnu services certbot) certificate-configuration-domains))
(define certbot-configuration-certificates (@@ (gnu services certbot) certbot-configuration-certificates))

(define caec-service-type
  (service-type
   (inherit certbot-service-type)
   (extensions
    (cons
     (service-extension
      activation-service-type
      (lambda (conf)
        #~(begin
            #$@(map self-signed-pem
                    (fold append '()
                          (map certificate-configuration-domains (certbot-configuration-certificates conf)))))))
     (service-type-extensions certbot-service-type)))))

(define (self-signed-shepherd-service domain)
  "Return a Shepherd service that creates self signed certificates for the specified DOMAINS."
  (let* ((letsencrypt-dir (string-append "/etc/letsencrypt/live/" domain))
         (fullchain-path (string-append letsencrypt-dir "/fullchain.pem"))
         (privkey-path (string-append letsencrypt-dir "/privkey.pem")))
    (list (shepherd-service
           (requirement '(file-systems))
           (provision '(self-signed))
           (one-shot? #t)
           (modules '((guix build utils)))
           (start (with-imported-modules (source-module-closure
                                        '((guix build utils)))
                    #~(lambda ()
                        (let ((openssl-cmd (string-append #$openssl "/bin/openssl")))
                          (mkdir-p #$letsencrypt-dir)
                          (invoke openssl-cmd "genrsa" "-out" #$privkey-path)
                          (invoke openssl-cmd "req" "-new" "-x509" "-key" #$privkey-path
                                  "-subj" "/C=US/ST=Denial/L=Springfield/O=Dis/CN=www.example.com"
                                  "-out"  #$fullchain-path))
                        #t))))
          (shepherd-service
           (requirement '(nginx))
           (provision '(delete-self-signed))
           (one-shot? #t)
           (modules '((guix build utils)))
           (start (with-imported-modules (source-module-closure
                                        '((guix build utils)))
                    #~(lambda ()
                        (delete-file #$privkey-path)
                        (delete-file #$fullchain-path)
                        (rmdir #$letsencrypt-dir)
                        (invoke "/var/lib/certbot/renew-certificates")
                        #t)))))))

(define self-signed-service-type
  (service-type
   (name 'self-signed)
   (extensions
    (list
     (service-extension user-processes-service-type (const '(self-signed)))
     (service-extension shepherd-root-service-type self-signed-shepherd-service)))))

(define* (https-reverse-proxy os #:key
                              email
                              from-host
                              (from-port 443)
                              (to-host "localhost")
                              (to-port 8000))
  "Return a copy of OS (an operating-system) edited in such a way that nginx is reverse-proxying the https connections it receives at FROM-HOST:FROM-PORT to TO-HOST:TO-PORT, and certbot manages the certificate for FROM-HOST."
  (define %nginx-deploy-hook
    (program-file
     "nginx-deploy-hook"
     #~(let ((pid (call-with-input-file "/var/run/nginx/pid" read)))
         (kill pid SIGHUP))))
  (let* ((letsencrypt-dir (string-append "/etc/letsencrypt/live/" from-host))
         (fullchain-path (string-append letsencrypt-dir "/fullchain.pem"))
         (privkey-path (string-append letsencrypt-dir "/privkey.pem")))
    (set-fields
     os
     ((operating-system-user-services)
      (append
       (list
      ;;  (simple-service
      ;;   'create-temporary-bootstrap-certificates
      ;;   activation-service-type
      ;;   #~(let ((openssl-cmd (string-append #$openssl "/bin/openssl")))
      ;;       (mkdir-p #$letsencrypt-dir)
       ;;      (invoke openssl-cmd "genrsa" "-out" #$privkey-path)
        ;;     (invoke openssl-cmd "req" "-new" "-x509" "-key" #$privkey-path "-subj" "/C=US/ST=Denial/L=Springfield/O=Dis/CN=www.example.com"
        ;;            "-out"  #$fullchain-path)))
        (service self-signed-service-type from-host)
        (service
         certbot-service-type
         (certbot-configuration
          (email email)
          (certificates
           (list
            (certificate-configuration
             (domains `(,from-host))
             (deploy-hook %nginx-deploy-hook))))))
        (service
         nginx-service-type
         (nginx-configuration
          (server-blocks
           (list (nginx-server-configuration
                  (listen `(,(format #f "~a ssl" from-port)))
                  (server-name `(,from-host))
                  (locations
                   (list
                    (nginx-location-configuration
                     (uri "/")
                     (body `(,(format #f "proxy_pass http://~a:~a;"
                                      to-host to-port))))))
                  (ssl-certificate fullchain-path)
                  (ssl-certificate-key privkey-path)))))))
       (operating-system-user-services os))))))
