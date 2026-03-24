;;; GNU Guix --- Functional package management for GNU
;;; Copyright © 2026 Edouard Klein <edk@beaver-labs.com>
;;;
;;; This file is part of GNU Guix.
;;;
;;; GNU Guix is free software; you can redistribute it and/or modify it
;;; under the terms of the GNU General Public License as published by
;;; the Free Software Foundation; either version 3 of the License, or (at
;;; your option) any later version.
;;;
;;; GNU Guix is distributed in the hope that it will be useful, but
;;; WITHOUT ANY WARRANTY; without even the implied warranty of
;;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;;; GNU General Public License for more details.
;;;
;;; You should have received a copy of the GNU General Public License
;;; along with GNU Guix.  If not, see <http://www.gnu.org/licenses/>.

(define-module (beaver services ndppd)
  #:use-module (gnu packages admin)
  #:use-module (gnu packages linux)
  #:use-module (gnu services)
  #:use-module (gnu services shepherd)
  #:use-module (guix gexp)
  #:use-module (guix records)
  #:use-module (ice-9 format)
  #:use-module (ice-9 match)
  #:use-module (srfi srfi-1)
  #:export (ndppd-rule-configuration
            ndppd-rule-configuration?
            ndppd-rule-configuration-address
            ndppd-rule-configuration-method
            ndppd-rule-configuration-interface
            ndppd-rule-configuration-autovia?
            ndppd-proxy-configuration
            ndppd-proxy-configuration?
            ndppd-proxy-configuration-interface
            ndppd-proxy-configuration-router?
            ndppd-proxy-configuration-timeout
            ndppd-proxy-configuration-autowire?
            ndppd-proxy-configuration-keepalive?
            ndppd-proxy-configuration-retries
            ndppd-proxy-configuration-promiscuous?
            ndppd-proxy-configuration-ttl
            ndppd-proxy-configuration-deadtime
            ndppd-proxy-configuration-rules
            ndppd-configuration
            ndppd-configuration?
            ndppd-configuration-ndppd
            ndppd-configuration-requirement
            ndppd-configuration-verbosity
            ndppd-configuration-log-file
            ndppd-configuration-route-ttl
            ndppd-configuration-address-ttl
            ndppd-configuration-proxies
            ndppd-vbridge-configuration
            ndppd-vbridge-configuration?
            ndppd-vbridge-configuration-provision
            ndppd-vbridge-configuration-requirement
            ndppd-vbridge-configuration-bridge-name
            ndppd-vbridge-configuration-mac-address
            ndppd-vbridge-configuration-link-local-address
            ndppd-vbridge-configuration-ipv6-range
            ndppd-vbridge-service-type
            ndppd-service-type))


;;;
;;; NDPPD service.
;;;

(define-record-type* <ndppd-rule-configuration>
  ndppd-rule-configuration make-ndppd-rule-configuration
  ndppd-rule-configuration?
  (address   ndppd-rule-configuration-address)
  (method    ndppd-rule-configuration-method       ; 'auto | 'static | 'iface
             (default 'auto))
  (interface ndppd-rule-configuration-interface    ; used when method = 'iface
             (default #f))
  (autovia?  ndppd-rule-configuration-autovia?
             (default #f)))

(define-record-type* <ndppd-proxy-configuration>
  ndppd-proxy-configuration make-ndppd-proxy-configuration
  ndppd-proxy-configuration?
  (interface    ndppd-proxy-configuration-interface)
  (router?      ndppd-proxy-configuration-router?
                (default #t))
  (timeout      ndppd-proxy-configuration-timeout
                (default 500))
  (autowire?    ndppd-proxy-configuration-autowire?
                (default #f))
  (keepalive?   ndppd-proxy-configuration-keepalive?
                (default #t))
  (retries      ndppd-proxy-configuration-retries
                (default 3))
  (promiscuous? ndppd-proxy-configuration-promiscuous?
                (default #f))
  (ttl          ndppd-proxy-configuration-ttl
                (default 30000))
  (deadtime     ndppd-proxy-configuration-deadtime
                (default #f))
  (rules        ndppd-proxy-configuration-rules
                (default '())))

(define-record-type* <ndppd-configuration>
  ndppd-configuration make-ndppd-configuration
  ndppd-configuration?
  (ndppd       ndppd-configuration-ndppd
               (default ndppd))
  (requirement ndppd-configuration-requirement
               (default '(user-processes networking)))
  (verbosity   ndppd-configuration-verbosity
               (default 0))
  (log-file    ndppd-configuration-log-file
               (default #f))
  (route-ttl   ndppd-configuration-route-ttl
               (default 30000))
  (address-ttl ndppd-configuration-address-ttl
               (default 30000))
  (proxies     ndppd-configuration-proxies
               (default '())))

(define-record-type* <ndppd-vbridge-configuration>
  ndppd-vbridge-configuration make-ndppd-vbridge-configuration
  ndppd-vbridge-configuration?
  (provision          ndppd-vbridge-configuration-provision)
  (requirement        ndppd-vbridge-configuration-requirement
                      (default '(udev)))
  (bridge-name        ndppd-vbridge-configuration-bridge-name)
  (mac-address        ndppd-vbridge-configuration-mac-address)
  (link-local-address ndppd-vbridge-configuration-link-local-address
                      (default "fe80::1/64"))
  (ipv6-range         ndppd-vbridge-configuration-ipv6-range))

(define (bool->yes/no value)
  (if value "yes" "no"))

(define (rule-method->string rule)
  (match (ndppd-rule-configuration-method rule)
    ('auto "auto")
    ('static "static")
    ('iface
     (let ((iface (ndppd-rule-configuration-interface rule)))
       (unless iface
         (error "ndppd rule method 'iface' requires an interface name"))
       (string-append "iface " iface)))
    (other
     (error "invalid ndppd rule method (expected 'auto, 'static, or 'iface)"
            other))))

(define (ndppd-rule->string rule)
  (string-append
   "  rule " (ndppd-rule-configuration-address rule) " {\n"
   "    " (rule-method->string rule) "\n"
   "    autovia " (bool->yes/no (ndppd-rule-configuration-autovia? rule)) "\n"
   "  }\n"))

(define (ndppd-proxy->string proxy)
  (string-append
   "proxy " (ndppd-proxy-configuration-interface proxy) " {\n"
   "  router " (bool->yes/no (ndppd-proxy-configuration-router? proxy)) "\n"
   "  timeout " (number->string (ndppd-proxy-configuration-timeout proxy)) "\n"
   "  autowire " (bool->yes/no (ndppd-proxy-configuration-autowire? proxy)) "\n"
   "  keepalive " (bool->yes/no (ndppd-proxy-configuration-keepalive? proxy)) "\n"
   "  retries " (number->string (ndppd-proxy-configuration-retries proxy)) "\n"
   "  promiscuous "
   (bool->yes/no (ndppd-proxy-configuration-promiscuous? proxy)) "\n"
   "  ttl " (number->string (ndppd-proxy-configuration-ttl proxy)) "\n"
   (if (ndppd-proxy-configuration-deadtime proxy)
       (string-append
        "  deadtime "
        (number->string (ndppd-proxy-configuration-deadtime proxy))
        "\n")
       "")
   (string-concatenate (map ndppd-rule->string
                            (ndppd-proxy-configuration-rules proxy)))
   "}\n"))

(define (merge-two-proxies first second)
  "Merge FIRST and SECOND, two proxy records for the same interface.
Scalar proxy options must match exactly; rules from SECOND are appended."
  (define interface
    (ndppd-proxy-configuration-interface first))

  (define (assert-same-option field-name accessor)
    (let ((first-value (accessor first))
          (second-value (accessor second)))
      (unless (equal? first-value second-value)
        (error "conflicting ndppd proxy option for interface"
               interface
               field-name
               first-value
               second-value))))

  (assert-same-option 'router?
                      ndppd-proxy-configuration-router?)
  (assert-same-option 'timeout
                      ndppd-proxy-configuration-timeout)
  (assert-same-option 'autowire?
                      ndppd-proxy-configuration-autowire?)
  (assert-same-option 'keepalive?
                      ndppd-proxy-configuration-keepalive?)
  (assert-same-option 'retries
                      ndppd-proxy-configuration-retries)
  (assert-same-option 'promiscuous?
                      ndppd-proxy-configuration-promiscuous?)
  (assert-same-option 'ttl
                      ndppd-proxy-configuration-ttl)
  (assert-same-option 'deadtime
                      ndppd-proxy-configuration-deadtime)

  (ndppd-proxy-configuration
   (inherit first)
   (rules (append (ndppd-proxy-configuration-rules first)
                  (ndppd-proxy-configuration-rules second)))))

(define (merge-proxies proxies)
  "Return PROXIES with at most one proxy per interface.
The first proxy for an interface keeps scalar settings; subsequent proxies for
that interface contribute additional rules."
  (define (insert-proxy proxy merged)
    (let ((ifname (ndppd-proxy-configuration-interface proxy)))
      (let loop ((remaining merged)
                 (prefix '()))
        (match remaining
          (()
           (reverse (cons proxy prefix)))
          ((head . tail)
           (if (string=? ifname (ndppd-proxy-configuration-interface head))
               (append (reverse prefix)
                       (cons (merge-two-proxies head proxy) tail))
               (loop tail (cons head prefix))))))))
  (fold insert-proxy '() proxies))

(define (ndppd-configuration-file config)
  (match-record config <ndppd-configuration>
    (route-ttl address-ttl proxies)
    (plain-file "ndppd.conf"
                (string-append
                 "route-ttl " (number->string route-ttl) "\n"
                 "address-ttl " (number->string address-ttl) "\n\n"
                 (string-concatenate
                  (map ndppd-proxy->string (merge-proxies proxies)))))))

(define (ndppd-etc-files config)
  `(("ndppd.conf" ,(ndppd-configuration-file config))))

(define (ndppd-shepherd-service config)
  (match-record config <ndppd-configuration>
    (ndppd requirement verbosity log-file)
    (unless (and (integer? verbosity) (>= verbosity 0))
      (error "ndppd verbosity must be a non-negative integer" verbosity))
    (unless (or (not log-file) (string? log-file))
      (error "ndppd log-file must be #f or a string" log-file))
    (let ((verbosity-flags (make-list verbosity "-v")))
      (list
       (shepherd-service
        (documentation "Run the ndppd NDP proxy daemon.")
        (provision '(ndppd))
        (requirement requirement)
        (start
         (if log-file
             #~(make-forkexec-constructor
                (list (string-append #$ndppd "/sbin/ndppd")
                      "-c" "/etc/ndppd.conf"
                      "-p" "/var/run/ndppd.pid"
                      #$@verbosity-flags)
                #:pid-file "/var/run/ndppd.pid"
                #:log-file #$log-file)
             #~(make-forkexec-constructor
                (list (string-append #$ndppd "/sbin/ndppd")
                      "-c" "/etc/ndppd.conf"
                      "-p" "/var/run/ndppd.pid"
                      #$@verbosity-flags)
                #:pid-file "/var/run/ndppd.pid")))
        (stop #~(make-kill-destructor)))))))

(define (ndppd-vbridge-shepherd-service config)
  (match-record config <ndppd-vbridge-configuration>
    (provision requirement bridge-name mac-address link-local-address ipv6-range)
    (let ((ip-command (file-append iproute "/sbin/ip")))
      (list
       (shepherd-service
        (documentation
         (format #f "Reconcile the tenant bridge ~a and its IPv6 route."
                 bridge-name))
        (provision (list provision))
        (requirement requirement)
        (modules
         '((shepherd service)
           ((guix build utils) #:hide (delete))
           (guix build syscalls)
           (ice-9 popen)
           (ice-9 regex)
           (ice-9 textual-ports)))
        (start
         #~(lambda _
             (define ip #$ip-command)

             (define (command-success? . args)
               (zero? (apply system* ip args)))

             (define (command-output . args)
               (let* ((port (apply open-pipe* OPEN_READ ip args))
                      (output (get-string-all port))
                      (status (close-pipe port)))
                 (unless (zero? status)
                   (error "command failed" (cons ip args) status))
                 output))

             (define (link-exists?)
               (command-success? "link" "show" "dev" #$bridge-name))

             (define (link-description)
               (and (link-exists?)
                    (command-output "-o" "link" "show" "dev" #$bridge-name)))

             (define (attached-port-description)
               (command-output "-o" "link" "show" "master" #$bridge-name))

             (define (bridge-mac-address)
               (let ((description (link-description)))
                 (and description
                      (let ((match (string-match "link/ether ([0-9a-f:]{17})"
                                                 description)))
                        (and match
                             (match:substring match 1))))))

             (define (bridge-up?)
               (let ((description (link-description)))
                 (and description
                      (string-contains description "UP"))))

             (define (ensure-bridge-exists)
               (unless (link-exists?)
                 (invoke ip "link" "add" "name" #$bridge-name "type" "bridge"))
               (unless (link-exists?)
                 (error "bridge was not created" #$bridge-name)))

             (define (ensure-bridge-mac)
               (let ((current (bridge-mac-address)))
                 (unless (and current
                              (string-ci=? current #$mac-address))
                   (let ((ports (attached-port-description)))
                     (unless (string-null? ports)
                       (error "refusing to change bridge MAC while ports are attached"
                              #$bridge-name
                              ports)))
                   (invoke ip "link" "set" "dev" #$bridge-name "down")
                   (invoke ip "link" "set" "dev" #$bridge-name
                           "address" #$mac-address)
                   (let ((after (bridge-mac-address)))
                     (unless (and after (string-ci=? after #$mac-address))
                       (error "bridge MAC mismatch after reconfiguration"
                              #$bridge-name
                              after
                              #$mac-address))))))

             (define (ensure-link-local-address)
               (invoke ip "-6" "addr" "replace" #$link-local-address
                       "dev" #$bridge-name)
               (let ((addresses
                      (command-output "-6" "-o" "addr" "show"
                                      "dev" #$bridge-name
                                      "scope" "link")))
                 (unless (string-contains addresses #$link-local-address)
                   (error "bridge is missing its link-local address"
                          #$bridge-name
                          #$link-local-address
                          addresses))))

             (define (ensure-route)
               (invoke ip "-6" "route" "replace" #$ipv6-range
                       "dev" #$bridge-name
                       "scope" "link")
               (let ((routes
                      (command-output "-6" "route" "show"
                                      #$ipv6-range
                                      "dev" #$bridge-name)))
                 (unless (string-contains routes #$ipv6-range)
                   (error "bridge is missing its routed IPv6 prefix"
                          #$bridge-name
                          #$ipv6-range
                          routes))))

             (define (ensure-bridge-up)
               (invoke ip "link" "set" "dev" #$bridge-name "up")
               (unless (bridge-up?)
                 (error "bridge failed to reach the UP state" #$bridge-name)))

             (ensure-bridge-exists)
             (ensure-bridge-mac)
             (ensure-bridge-up)
             (ensure-link-local-address)
             (ensure-route)
             #t))
        (stop
         #~(lambda _
             (define ip #$ip-command)

             (define (command-success? . args)
               (zero? (apply system* ip args)))

             (when (command-success? "link" "show" "dev" #$bridge-name)
               (command-success? "-6" "route" "del" #$ipv6-range
                                 "dev" #$bridge-name
                                 "scope" "link")
               (command-success? "-6" "addr" "del" #$link-local-address
                                 "dev" #$bridge-name)
               (command-success? "link" "set" "dev" #$bridge-name "down")
               (invoke ip "link" "delete" "dev" #$bridge-name "type" "bridge"))
             #f))
        (respawn? #f))))))

(define (ndppd-vbridge-shepherd-services configs)
  (append-map ndppd-vbridge-shepherd-service configs))

(define ndppd-service-type
  (service-type
   (name 'ndppd)
   (extensions
    (list (service-extension etc-service-type
                             ndppd-etc-files)
          (service-extension shepherd-root-service-type
                             ndppd-shepherd-service)))
   (compose concatenate)
   (extend (lambda (config proxies)
             (ndppd-configuration
              (inherit config)
              (proxies
               (merge-proxies
                (append (ndppd-configuration-proxies config)
                        proxies))))))
   (default-value (ndppd-configuration))
   (description "Run ndppd, an IPv6 Neighbor Discovery Protocol proxy daemon.")))

(define ndppd-vbridge-service-type
  (service-type
   (name 'ndppd-vbridge)
   (extensions
    (list (service-extension shepherd-root-service-type
                             ndppd-vbridge-shepherd-services)))
   (compose concatenate)
   (extend append)
   (default-value '())
   (description "Create and manage tenant bridge devices for ndppd-routed
IPv6 virtual machine networks.")))
