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

(define (bootstrap-certbot-shepherd-service domain)
  "Return two shepherd services: one that creates a self signed certificate for
the specified DOMAIN and one that depends on nginx and deletes this certificate
and runs certbot. This is meant to sidestep the chicken-and-egg problem where
nginx can't start because the certificate hasn't been created, and the
certificate can't be created because we need nginx to answer the challenge."
  (let* ((letsencrypt-dir (string-append "/etc/letsencrypt/live/" domain))
         (fullchain-path (string-append letsencrypt-dir "/fullchain.pem"))
         (privkey-path (string-append letsencrypt-dir "/privkey.pem")))
    (list (shepherd-service
           (requirement '(file-systems))
           (provision '(bootstrap-certbot))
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
           (provision '(delete-bootstraped-certbot))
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

;; This service sets itself to be started before nginx (nginx depends on
;; user-processes, and user-processes is made to depend on this service) to that
;; the two shepherd services above will run respectively just before and just
;; after nginx has started.
(define bootstrap-certbot-service-type
  (service-type
   (name 'bootstrap-certbot)
   (extensions
    (list
     (service-extension user-processes-service-type (const '(bootstrap-certbot)))
     (service-extension shepherd-root-service-type bootstrap-certbot-shepherd-service)))))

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
        (service bootstrap-certbot-service-type from-host)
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
