(define-module (beaver home)
  #:use-module (gnu home)
  #:use-module (beaver functional-home-services)
  #:use-module (gnu home services shells)
  #:use-module (gnu packages shells)
  #:use-module (guix gexp)
  #:export (->
            packages
            home/fish
            home/zsh))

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
