(define-module (beaver packages avr-xyz)
  #:use-module (guix build-system go)
  #:use-module (guix gexp)
  #:use-module (guix git-download)
  #:use-module (guix packages)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages golang)
  #:use-module (gnu packages golang-build)
  #:use-module (gnu packages golang-check)
  #:use-module (gnu packages golang-compression)
  #:use-module (gnu packages golang-crypto)
  #:use-module (gnu packages golang-vcs)
  #:use-module (gnu packages golang-web)
  #:use-module (gnu packages golang-xyz)
  #:use-module (gnu packages web))

(define-public go-fortio-org-safecast
  (package
    (name "go-fortio-org-safecast")
    (version "1.2.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/fortio/safecast")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1k9am5nd3z63nciasj7pg1028v76jjna3gvbj02kwn6kzi6scxp1"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "fortio.org/safecast"))
    (home-page "https://fortio.org/safecast")
    (synopsis "Safe numeric casts for Go")
    (description
     "Package safecast safely casts between numeric types in Go and returns errors
when the cast would result in a loss of precision, range or sign.")
    (license license:asl2.0)))

(define-public go-github-com-arduino-go-paths-helper
  (package
    (name "go-github-com-arduino-go-paths-helper")
    (version "1.14.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/arduino/go-paths-helper")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "0mj4w272msnx2rckhryr288bd49cfmch6wrjmly2b6jb3fy1p321"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/arduino/go-paths-helper"
      #:tests? #f
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'unpack 'strip-looping-testdata
            (lambda _
              (with-directory-excursion "src/github.com/arduino/go-paths-helper"
                (when (file-exists? "testdata/loops")
                  (delete-file-recursively "testdata/loops"))
                (when (file-exists? "testdata/broken_symlink")
                  (delete-file-recursively "testdata/broken_symlink")))
              #t)))))
    (propagated-inputs (list go-golang-org-x-sys
                             go-github-com-stretchr-testify))
    (home-page "https://github.com/arduino/go-paths-helper")
    (synopsis "Path helpers for Arduino tooling")
    (description
     "Paths is a library that provides a set of utilities to work with file paths in a
platform-independent way.  It includes functions for creating temporary
directories and files, handling null paths, and more.")
    (license license:gpl3)))

(define-public go-github-com-arduino-go-properties-orderedmap
  (package
    (name "go-github-com-arduino-go-properties-orderedmap")
    (version "1.8.1")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/arduino/go-properties-orderedmap")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "11vrrj9ymkjjcjfaz078np1pa42rl041axxlsrd9iw3jzxx8jkrj"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/arduino/go-properties-orderedmap"))
    (propagated-inputs (list go-github-com-stretchr-testify
                             go-github-com-arduino-go-paths-helper))
    (home-page "https://github.com/arduino/go-properties-orderedmap")
    (synopsis "Ordered properties map")
    (description
     "Package properties is a library for handling maps of hierarchical properties.
This library is mainly used in the Arduino platform software to handle
configurations made of key/value pairs stored in files with an INI like syntax.")
    (license license:gpl2)))

(define-public go-github-com-arduino-go-timeutils
  (package
    (name "go-github-com-arduino-go-timeutils")
    (version "0.0.0-20171220113728-d1dd9e313b1b")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/arduino/go-timeutils")
             (commit (go-version->git-ref version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "03ivqvf9922pxy3hlsywfl2yn2ljyq7dsc7ivgj6v5lpxw1x7r2p"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/arduino/go-timeutils"
      #:tests? #f))
    (home-page "https://github.com/arduino/go-timeutils")
    (synopsis "Time utilities for Arduino tooling")
    (description
     "Package go-timeutils provides time related helpers used in Arduino tooling.")
    (license license:gpl2)))

(define-public go-github-com-arduino-go-win32-utils
  (package
    (name "go-github-com-arduino-go-win32-utils")
    (version "1.0.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/arduino/go-win32-utils")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1bv80y451h2wj4frpyv734s24l2vyqmnsvii8xl2dwb6kzbzkypd"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/arduino/go-win32-utils"
      #:tests? #f))
    (propagated-inputs (list go-golang-org-x-sys))
    (home-page "https://github.com/arduino/go-win32-utils")
    (synopsis "Win32 helpers for Go")
    (description
     "Win32 is a collection of useful bindings to Win32 API that are not available in
the standard golang windows/syscall package.")
    (license license:gpl2+)))

(define-public go-github-com-juju-errors
  (package
    (name "go-github-com-juju-errors")
    (version "1.0.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/juju/errors")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1j8c1kjg6iz6xdisfma024w4sjhm4vmsimyb5rrjkqpqsz079rpn"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/juju/errors"))
    (propagated-inputs (list go-gopkg-in-check-v1))
    (home-page "https://github.com/juju/errors")
    (synopsis "Error annotation helpers")
    (description
     "Package errors provides an easy way to annotate errors without losing the
original error context.")
    (license license:lgpl3)))

(define-public go-github-com-codeclysm-extract
  (package
    (name "go-github-com-codeclysm-extract")
    (version "4.0.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/codeclysm/extract")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1sghhj00j370x7871i1qrnk349mld5ssk2nk74xq77bkf64mxccz"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/codeclysm/extract/v4"
      #:tests? #f))
    (propagated-inputs (list go-golang-org-x-sys
                             go-github-com-ulikunitz-xz
                             go-github-com-stretchr-testify
                             go-github-com-klauspost-compress
                             go-github-com-juju-errors
                             go-github-com-h2non-filetype
                             go-github-com-arduino-go-paths-helper))
    (home-page "https://github.com/codeclysm/extract")
    (synopsis "Archive extraction helpers")
    (description
     "Package extract allows to extract archives in zip, tar.gz or tar.bz2 formats
easily.")
    (license license:expat)))

(define-public go-github-com-djherbis-buffer
  (package
    (name "go-github-com-djherbis-buffer")
    (version "1.2.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/djherbis/buffer")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "17m6la583p9yskcj3bmhnazj8j4v8bmfjjp0kkv8i0zhqmcm0wmq"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/djherbis/buffer"))
    (home-page "https://github.com/djherbis/buffer")
    (synopsis "Composable buffers for Go")
    (description
     "Package buffer implements a series of buffers which can be composed to implement
complicated buffering strategies.")
    (license license:expat)))

(define-public go-github-com-djherbis-nio
  (package
    (name "go-github-com-djherbis-nio")
    (version "3.0.1")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/djherbis/nio")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "06zd92m0p4hd6mkrp3ya043p4f9f1hhqwvcl69hxmdr1an39b699"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/djherbis/nio/v3"
      #:tests? #f))
    (propagated-inputs (list go-github-com-djherbis-buffer))
    (home-page "https://github.com/djherbis/nio")
    (synopsis "Buffered IO primitives")
    (description "Package nio provides a few buffered IO primitives.")
    (license license:expat)))

(define-public go-github-com-creack-goselect
  (package
    (name "go-github-com-creack-goselect")
    (version "0.1.2")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/creack/goselect")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1aymhfvmz8666ng5bmm7c0gkgkfa6rl92dhapillg0kxzi9y53di"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/creack/goselect"))
    (home-page "https://github.com/creack/goselect")
    (synopsis "select(2) implementation in Go")
    (description "Go implementation of select(2).")
    (license license:expat)))

(define-public go-go-bug-st-serial
  (package
    (name "go-go-bug-st-serial")
    (version "1.6.2")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/bugst/go-serial")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1hg19kj0mbvf9jafp09axdhhsry2fmsz0rcgnbhiq14778gcykbj"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "go.bug.st/serial"
      #:tests? #f))
    (propagated-inputs (list go-golang-org-x-sys
                             go-github-com-stretchr-testify
                             go-github-com-creack-goselect))
    (home-page "https://go.bug.st/serial")
    (synopsis "Cross-platform serial library for Go")
    (description
     "Package serial is a cross-platform serial library for the Go language.")
    (license license:bsd-3)))

(define-public go-github-com-arduino-go-serial-utils
  (package
    (name "go-github-com-arduino-go-serial-utils")
    (version "0.1.2")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/arduino/go-serial-utils")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1pbmgzi8z8yd68cf3cj71p06r85a2b929haga7h5swniqx0qrn8g"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/arduino/go-serial-utils"))
    (propagated-inputs (list go-go-bug-st-serial))
    (home-page "https://github.com/arduino/go-serial-utils")
    (synopsis
     "Helpers for handling serial ports on Arduino boards")
    (description "Utility helpers for serial ports on Arduino boards.")
    (license license:gpl3)))

(define-public go-go-bug-st-cleanup
  (package
    (name "go-go-bug-st-cleanup")
    (version "1.0.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/bugst/go-cleanup")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "10wjvcvajpgg2h009n2wsgjmpp3csdc3k1ym9prrqd45dcx166v5"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "go.bug.st/cleanup"))
    (propagated-inputs (list go-github-com-stretchr-testify))
    (home-page "https://go.bug.st/cleanup")
    (synopsis "Cleanup helpers for Go")
    (description "Helpers for running cleanup functions in Go.")
    (license license:bsd-3)))

(define-public go-go-bug-st-downloader
  (package
    (name "go-go-bug-st-downloader")
    (version "2.2.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/bugst/go-downloader")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1dgcas5jq9zik4nq7whjywbzqm21y28ri4183x1ddpmfiz80qy8q"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "go.bug.st/downloader/v2"
      #:tests? #f))
    (propagated-inputs (list go-github-com-stretchr-testify))
    (home-page "https://go.bug.st/downloader")
    (synopsis "HTTP/S downloader for Go")
    (description
     "This package provides a simple HTTP/S file downloader for Go.")
    (license license:bsd-3)))

(define-public go-go-bug-st-f
  (package
    (name "go-go-bug-st-f")
    (version "0.4.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/bugst/go-algorithms")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1bbhgn5m1fffj360szchdcgyxn3k68wh3lxkc30fdkidnms52m5a"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "go.bug.st/f"))
    (propagated-inputs (list go-github-com-stretchr-testify))
    (home-page "https://go.bug.st/f")
    (synopsis "Basic algorithms for Go")
    (description
     "Package f is a golang library implementing some basic algorithms.")
    (license license:bsd-3)))

(define-public go-go-bug-st-relaxed-semver
  (package
    (name "go-go-bug-st-relaxed-semver")
    (version "0.15.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/bugst/relaxed-semver")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1q4fbs57bgfzqisf90dg90kl5m5gb97iqjqg9sng5hpgh81mcbvv"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "go.bug.st/relaxed-semver"))
    (propagated-inputs (list go-gopkg-in-yaml-v3
                             go-github-com-stretchr-testify))
    (home-page "https://go.bug.st/relaxed-semver")
    (synopsis "Relaxed semantic versioning for Go")
    (description
     "This package provides a library for handling a superset of semantic versioning
in Go.")
    (license license:bsd-3)))

(define-public go-go-bug-st-testifyjson
  (package
    (name "go-go-bug-st-testifyjson")
    (version "1.3.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/bugst/go-testifyjson")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "02l6x8d1l7hxnqy1a6gwdhbqvxj91v199rkj8awcqm0zrj6r7c2n"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "go.bug.st/testifyjson"
      #:tests? #f))
    (propagated-inputs (list go-github-com-stretchr-testify
                             go-github-com-itchyny-gojq))
    (home-page "https://go.bug.st/testifyjson")
    (synopsis "JSON helpers for Go tests")
    (description
     "Package testifyjson is a collection of utilities and helper function for unit
testing JSON output in Go.")
    (license license:bsd-3)))

(define-public go-github-com-arduino-pluggable-discovery-protocol-handler
  (package
    (name "go-github-com-arduino-pluggable-discovery-protocol-handler")
    (version "2.2.1")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url
              "https://github.com/arduino/pluggable-discovery-protocol-handler")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1v3wcydi1ccg2mkqv9mpdbcl0926c960q2hpx15yxbs8w7pp6f2s"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path
      "github.com/arduino/pluggable-discovery-protocol-handler/v2"))
    (propagated-inputs (list go-github-com-stretchr-testify
                             go-github-com-arduino-go-properties-orderedmap
                             go-github-com-arduino-go-paths-helper))
    (home-page
     "https://github.com/arduino/pluggable-discovery-protocol-handler")
    (synopsis "Pluggable Discovery Protocol handler")
    (description
     "Package discovery is a library for handling the Arduino Pluggable-Discovery
protocol
(@@url{https://github.com/arduino/tooling-rfcs/blob/main/RFCs/0002-pluggable-discovery.md#pluggable-discovery-api-via-stdinstdout,https://github.com/arduino/tooling-rfcs/blob/main/RFCs/0002-pluggable-discovery.md#pluggable-discovery-api-via-stdinstdout}).")
    (license license:gpl3)))

(define-public go-github-com-arduino-pluggable-monitor-protocol-handler
  (package
    (name "go-github-com-arduino-pluggable-monitor-protocol-handler")
    (version "0.9.2")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url
              "https://github.com/arduino/pluggable-monitor-protocol-handler")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "025pvqx0wmijdfilq8frif01gky5mn83slg8x4gzcdas1rnw5r74"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/arduino/pluggable-monitor-protocol-handler"))
    (propagated-inputs (list go-github-com-hashicorp-go-multierror))
    (home-page "https://github.com/arduino/pluggable-monitor-protocol-handler")
    (synopsis "Pluggable Monitor Protocol handler")
    (description
     "Package monitor is a library for handling the Arduino Pluggable-Monitor protocol
(@@url{https://github.com/arduino/tooling-rfcs/blob/main/RFCs/0004-pluggable-monitor.md#pluggable-monitor-api-via-stdinstdout,https://github.com/arduino/tooling-rfcs/blob/main/RFCs/0004-pluggable-monitor.md#pluggable-monitor-api-via-stdinstdout}).")
    (license license:gpl3)))

(define-public go-github-com-cmaglie-pb
  (package
    (name "go-github-com-cmaglie-pb")
    (version "1.0.27")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/cmaglie/pb")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "0s1aqwlxlfb9z15smr56m0awxai13yns76dplkjlhm4bj53ax1zy"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/cmaglie/pb"
      #:tests? #f))
    (propagated-inputs (list go-github-com-mattn-go-runewidth
                             go-golang-org-x-sys))
    (home-page "https://github.com/cmaglie/pb")
    (synopsis "Terminal progress bar for Go")
    (description "Simple console progress bars.")
    (license license:bsd-3)))

(define-public go-github-com-microsoft-go-winio
  (package
    (name "go-github-com-microsoft-go-winio")
    (version "0.6.2")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/microsoft/go-winio")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "09dxp536m15d3l9aibpfgs9ag55n7gqrgp5app4rcb888c6mclxm"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/Microsoft/go-winio"))
    (propagated-inputs (list go-golang-org-x-tools
                             go-golang-org-x-sys
                             go-github-com-sirupsen-logrus))
    (home-page "https://github.com/Microsoft/go-winio")
    (synopsis "Win32 IO utilities for Go")
    (description
     "This package provides utilities for efficiently performing Win32 IO operations
in Go.")
    (license license:expat)))

(define-public go-github-com-inconshreveable-mousetrap
  (package
    (name "go-github-com-inconshreveable-mousetrap")
    (version "1.1.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/inconshreveable/mousetrap")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "14gjpvwgx3hmbd92jlwafgibiak2jqp25rq4q50cq89w8wgmhsax"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/inconshreveable/mousetrap"))
    (home-page "https://github.com/inconshreveable/mousetrap")
    (synopsis "Detect double-clicked executables on Windows")
    (description
     "Mousetrap is a tiny library that answers a single question: was the process
started by double-clicking on Windows?")
    (license license:asl2.0)))

(define-public go-github-com-sagikazarmark-locafero
  (package
    (name "go-github-com-sagikazarmark-locafero")
    (version "0.11.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/sagikazarmark/locafero")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "0gnpvppmgyvj5v1nzma49dps12lpwy8slkci1lc3z43d69vzqi9x"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/sagikazarmark/locafero"))
    (propagated-inputs (list go-github-com-spf13-afero
                             go-github-com-sourcegraph-conc))
    (home-page "https://github.com/sagikazarmark/locafero")
    (synopsis "Filesystem finder helpers")
    (description
     "Package locafero looks for files and directories in a filesystem.")
    (license license:expat)))

(define-public go-github-com-schollz-closestmatch
  (package
    (name "go-github-com-schollz-closestmatch")
    (version "2.1.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/schollz/closestmatch")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1gpzqrvka1bps790b2px0h9z1j2vjga5xx7204anl83qndiyyrli"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/schollz/closestmatch"
      #:tests? #f))
    (home-page "https://github.com/schollz/closestmatch")
    (synopsis "Find closest string matches")
    (description
     "Closestmatch provides a string similarity matcher using a bag-of-words
approach.")
    (license license:expat)))

(define-public arduino-cli
  (package
    (name "arduino-cli")
    (version "1.4.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/arduino/arduino-cli")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "0xbdkr6vly06xkhgsvyy8q7x3jc3j1g22kyxzwgds9pk21rxrfqz"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/arduino/arduino-cli"
      #:tests? #f))
    (propagated-inputs
     (list go-github-com-mailru-easyjson
           go-gopkg-in-yaml-v3
           go-google-golang-org-protobuf
           go-google-golang-org-grpc
           go-google-golang-org-genproto-googleapis-rpc
           go-golang-org-x-text
           go-golang-org-x-term
           go-golang-org-x-sys
           go-go-bug-st-testifyjson
           go-go-bug-st-relaxed-semver
           go-go-bug-st-f
           go-go-bug-st-downloader
           go-go-bug-st-cleanup
           go-github-com-xeipuuv-gojsonschema
           go-github-com-stretchr-testify
           go-github-com-spf13-viper
           go-github-com-spf13-cobra
           go-github-com-sirupsen-logrus
           go-github-com-schollz-closestmatch
           go-github-com-rogpeppe-go-internal
           go-github-com-rifflock-lfshook
           go-github-com-mattn-go-isatty
           go-github-com-mattn-go-colorable
           go-github-com-marcinbor85-gohex
           go-github-com-leonelquinteros-gotext
           go-github-com-gofrs-uuid-v5
           go-github-com-go-git-go-git-v5
           go-github-com-fatih-color
           go-github-com-djherbis-nio
           go-github-com-djherbis-buffer
           go-github-com-codeclysm-extract
           go-github-com-cmaglie-pb
           go-github-com-arduino-pluggable-monitor-protocol-handler
           go-github-com-arduino-pluggable-discovery-protocol-handler
           go-github-com-arduino-go-win32-utils
           go-github-com-arduino-go-timeutils
           go-github-com-arduino-go-serial-utils
           go-github-com-arduino-go-properties-orderedmap
           go-github-com-arduino-go-paths-helper
           go-github-com-protonmail-go-crypto
           go-fortio-org-safecast))
    (home-page "https://github.com/arduino/arduino-cli")
    (synopsis "Arduino command-line interface")
    (description
     "Arduino CLI is an all-in-one solution that provides Boards/Library Managers,
sketch builder, board detection, uploader, and many other tools needed to use
any Arduino compatible board and platform from command line or machine
interfaces.")
    (license license:gpl3)))
