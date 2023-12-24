(use-modules
 (beaver system)
 (beaver functional-services)
 (beaver packages plan9)
 (gnu packages version-control)
 (gnu packages package-management)
 (gnu services web)
 (gnu services telephony)
 (gnu services ssh)
 (gnu services base)
 (guix gexp))

;; (-> (minimal-ovh "osef")
;;     (add-service nginx)
;;     (add-service mumble-server
;;                  (welcome-text "coucou")
;;                  (port 64738))
;;     (extend-service openssh `(("alice" ,(local-file "/home/edouard/.ssh/id_rsa.pub"))))
;;     (modify-service openssh
;;                     (password-authentication? #f)
;;                     (allow-empty-passwords? #t))
;;     (remove-service guix))


(-> minimal-container
    (packages guix)
    (ssh-user "alice" #:groups '() #:keys '())
    (join-the-tilde-club #:group "users")
    (os/listen))

;; (parameterize
;;  ([%cert-fullchain (lambda (x) "/home/myass")]
;;   [%cert-privkey (lambda (x) "/home/myballs")])
;;  (-> (minimal-ovh "osef")
;;      (ssh-user "alice" #:groups '() #:keys '())
;;      (ssh-user "bob" #:groups '() #:keys '())
;;      (add-service nginx)
;;      ;; (https-static-content
;;      ;;  #:from-host "rdklein.fr"
;;      ;; ;;#:fullchain-path "/home/edouard/src/guix/fullchain.cer"
;;      ;; ;;#:privkey-path "/home/edouard/src/guix/private.key"
;;      ;;  #:to-dir "/home/edouard/")
;;     ;; (os/listen)
;;      (join-the-tilde-club #:group "users")
;;      )
;;  )

;; (let ((base (minimal-ovh "osef")))
;;   (operating-system
;;     (inherit base)
;;     (services
;;       (cons*
;;        (service nginx-service-type)
;;        (service mumble-server-service-type
;;                 (mumble-server-configuration
;;                  (welcome-text "couocu")
;;                  (port 64738)))
;;        (service openssh-service-type
;;                 (openssh-configuration
;;                  (password-authentication? #f)
;;                  (allow-empty-passwords? #t)
;;                  (authorized-keys `(("alice" ,(local-file "/home/edouard/.ssh/id_rsa.pub"))))))
;;        (operating-system-user-services base)))))
