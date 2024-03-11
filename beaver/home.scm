(define-module (beaver home)
  #:use-module (gnu home)
  #:use-module (gnu services)
  #:use-module (beaver functional-home-services)
  #:use-module (beaver packages plan9)
  #:use-module (gnu home services)
  #:use-module (gnu home services shells)
  #:use-module (gnu home services shepherd)
  #:use-module (gnu packages shells)
  #:use-module (gnu packages bash)
  #:use-module (guix gexp)
  #:export (->
            packages
            home/fish
            home/zsh
            home/mkdir-p
            home/shepherd-service
            home/9p-serve))

;; From https://gist.github.com/emanon-was/ed12f6023e2d6328334a
(define-syntax ->
  (syntax-rules (@)
    ((_ x) x)
    ((_ x (form @ more ...)) (apply form x more ...)) ; list to args, @ chosen for similarity with ,@ in quasiquoted exprs
    ((_ x (form more ...)) (form x more ...))
    ((_ x form) (form x))
    ((_ x form more ...) (-> (-> x form) more ...))))

(define (packages h . packages)
  "Return a copy of h (a home-environment) edited in such a way that the given
are packages available."
  (let ((current-packages (home-environment-packages h)))
    (home-environment
     (inherit h)
     (packages (append current-packages packages)))))

(define (home/fish h)
  "Return a copy of h (a home-environment) edited in such a way that after
login, the user is greeted by a fish shell.

Note that fish is technically not the login shell, as that would require root
intervention."
  (-> h
      (add-service bash
                   (bash-profile (list (plain-file "start_fish"
                                                   "
# From https://wiki.archlinux.org/title/Fish#Setting_fish_as_interactive_shell_only
if [[ $(ps --no-header --pid=$PPID --format=comm) != \"fish\" && -z ${BASH_EXECUTION_STRING} ]]
then
	shopt -q login_shell && LOGIN_OPTION='--login' || LOGIN_OPTION=''
	exec fish $LOGIN_OPTION
fi"))))
      (add-service fish)
      (packages fish)))

(define (home/zsh h)
  "Return a copy of h (a home-environment) edited in such a way that after
login, the user is greeted by a zsh shell.

Note that zsh is technically not the login shell, as that would require root
intervention."
  (-> h
      (add-service bash
                   (bash-profile (list (plain-file "start_zsh"
                                                   "
# From https://wiki.archlinux.org/title/Zsh#Setting_zsh_as_interactive_shell_only
if [[ $(ps --no-header --pid=$PPID --format=comm) != \"zsh\" && -z ${BASH_EXECUTION_STRING} ]]
then
	shopt -q login_shell && LOGIN_OPTION='--login' || LOGIN_OPTION=''
	exec zsh $LOGIN_OPTION
fi"))))
      (add-service zsh)
      (packages zsh)))

(define* (home/mkdir-p h path #:key mode (owner -1) (group -1))
  "Return a copy of H (an home-environment) in which there is a directory at
PATH, optionally chmoded to MODE and/or chowned to OWNER."
    (extend-service
     h
     activation
     (with-imported-modules '((guix build utils))
       #~(begin
           (use-modules (guix build utils))
           (mkdir-p #$path)
         (when #$mode
           (chmod #$path #$mode))
         (chown #$path
                (if (string? #$owner)
                    (vector-ref (getpw #$owner) 2)
                    #$owner)  ;; Assume numeric uid
                (if (string? #$group)
                    (vector-ref (getgr #$group) 2)
                    #$group))))))  ;; Assume numeric gid

(define* (home/shepherd-service h cmd #:key (cwd #f) (name #f))
  "Return a copy of H, adding a shepherd service that launches CMD in CWD.

CMD is a shell line, given to bash -c after sourcing the home profile."
  (let* [(name (or name (car (string-split cmd #\ ))))
         (home-directory (or (getenv "HOME") (passwd:dir passwd)))
         (cwd (or cwd home-directory))]
    (->
     h
     (home/mkdir-p (string-append home-directory "/var/log"))
     ((lambda (x)
        (extend-service
         x
         shepherd
         (list (shepherd-service
                (documentation (string-append "Run the " name " daemon"))
                (requirement '())
                (provision (list (string->symbol name)))
                (start #~(make-forkexec-constructor
                          (list #$(file-append
                                   bash
                                   "/bin/bash") "-c" (string-append
                                                        "cd " #$cwd "; "
                                                        "source ~/.guix-home/profile/etc/profile; "
                                                        #$cmd
                                                        " > " #$home-directory "'/var/log/"
                                                        #$name ".log' 2>&1"))))
                (stop #~(make-kill-destructor))))))))))

(define (home/9p-serve h src dest)
  "Return a copy of H, adding a shepherd service that exports runs a 9P server
announcing itself on dest. Connected clients will be given access to src."
  (let* [(home-directory (or (getenv "HOME") (passwd:dir passwd)))
         (src (if (char=? (string-ref src 0) #\/)
                  src
                  (string-append home-directory "/" src)))]
    (->
     h
     (home/mkdir-p src)
     (home/mkdir-p (dirname dest))
     (packages go-github-com-hugelgupf-p9-cmd-p9ufs)
     (home/shepherd-service
      (string-append
       "p9ufs --root=" src " -v --unix '" dest "'")
      #:name (string-append "9p:" (basename src "/") "TO" (basename dest "/"))))))
