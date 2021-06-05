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

(define* (https-reverse-proxy os #:key
                              from-host
                              (fullchain-path #f)
                              (privkey-path #f)
                              (from-port 443)
                              (to-host "localhost")
                              (to-port 8000)
                              (raw-content ""))
  "Return a copy of OS (an operating-system) edited in such a way that nginx is reverse-proxying the https connections it receives at FROM-HOST:FROM-PORT to TO-HOST:TO-PORT.

Unless specified otherwise, ssl certs and key files are looked for in /etc/ssl/certs/FROM-HOST/fullchain.pem and /etc/ssl/private/FROM-HOST/privkey.pem, respectively."
  (let ((fullchain-path
         (or fullchain-path
             (string-append "/etc/ssl/certs/" from-host "/fullchain.pem")))
        (privkey-path
         (or privkey-path
             (string-append "/etc/ssl/private" from-host "/privkey.pem"))))
    (set-fields
     os
     ((operating-system-user-services)
      (cons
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
                 (raw-content raw-content)
                 (ssl-certificate fullchain-path)
                 (ssl-certificate-key privkey-path))))))
       (operating-system-user-services os))))))
