(define-module (beaver packages xorg)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module (gnu packages glib)
  #:use-module (gnu packages xorg))

;; Fixes to the xpra package, to be upstreamed when time permits.
(define-public xpra-fix
  (package
    (inherit xpra)
    (name "xpra-fix")
    (inputs
     (modify-inputs (package-inputs xpra)
       (prepend gobject-introspection))) ; xlib typelib used by GdkX11
    (arguments
     (list
      #:configure-flags
      ;; setuptools forwards these to setup.py via --global-option.
      #~'(("--global-option" . #("--without-Xdummy"
                                "--without-Xdummy_wrapper"
                                "--with-opengl"
                                "--without-debug"
                                "--without-strict"))) ; Ignore compiler warnings.
      ;; Do not run test-cases as they seem to require python2.
      #:tests? #f
      #:phases
      #~(modify-phases %standard-phases
          ;; Patch before building the wheel so these changes are installed.
          (add-before 'build 'fix-paths
            (lambda* (#:key inputs #:allow-other-keys)
              ;; Fix command paths, preserving names used for option parsing
              ;; and executable suffix checks.
              (substitute* "xpra/scripts/config.py"
                (("^([[:blank:]]*)\"Xvfb\"," _ indent)
                 (string-append indent
                                (format #f "~s," (search-input-file inputs "bin/Xvfb"))))
                (("os.path.join\\(x, \"Xorg\"\\)")
                 (format #f "~s" (search-input-file inputs "bin/Xorg"))))
              (substitute* "xpra/x11/vfb_util.py"
                (("\"xauth\"")
                 (format #f "~s" (search-input-file inputs "bin/xauth"))))
              ;; Fix directory of config files.
              (substitute* '("xpra/scripts/config.py"
                             "xpra/platform/posix/paths.py")
                (("\"/etc/xpra/?\"")
                 (string-append "\"" #$output "/etc/xpra/\"")))
              ;; XXX: Stolen from (gnu packages linux)
              (define (append-to-file name body)
                (let ((file (open-file name "a")))
                  (display body file)
                  (close-port file)))
              ;; Add Xorg module paths.
              (append-to-file
               "fs/etc/xpra/xorg.conf"
               (string-append
                "\nSection \"Files\"\nModulePath \""
                #$(this-package-input "xf86-video-dummy") "/lib/xorg/modules,"
                #$(this-package-input "xf86-input-mouse") "/lib/xorg/modules,"
                #$(this-package-input "xorg-server") "/lib/xorg/modules\"\n"
                "EndSection\n\n"))
              (substitute* (filter file-exists? '("xpra/scripts/config.py"
                             "fs/etc/xpra/conf.d/60_server.conf.in"
                             "tests/unittests/unit/server/subsystem/notification_test.py"))
                ;; The trailing -- is intentional, so we only replace it inside
                ;; a command line.
                (("dbus-launch --")
                 (string-append (search-input-file inputs "/bin/dbus-launch")
                                " --")))
              ;; /run/user does not exist on guix system.
              (substitute* "./xpra/scripts/config.py"
                (("socket-dir.*: \"\",")
                 "socket-dir\"        : \"~/.xpra\","))))
          ;; GTK3 will not be found, if GI can’t find its typelibs.
          (add-after 'wrap 'wrap-program
            (lambda* (#:key inputs #:allow-other-keys)
              (wrap-program (string-append #$output "/bin/xpra")
                ;; Xpra also invokes Python when sourcing /etc/profile.
                `("PATH" prefix
                  (,(dirname (search-input-file inputs "bin/python3"))))
                `("GI_TYPELIB_PATH" prefix (,(getenv "GI_TYPELIB_PATH")))))))))))
