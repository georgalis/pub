# ~/.profile

# (c) 2004-2026 George Georgalis <george@iuxta.com> Unlimited use with attribution.
#
# For Bourne-compatible shells (bash,ksh,sh)
#
# https://raw.githubusercontent.com/georgalis/pub/master/skel/.profile

# for interactive sessions only
#/usr/bin/tty -s || return
#test -t 0 && test -t 1 && test -t 2 || return 0
case $- in *i*) ;; *) return 0 ;; esac

export EDITOR="vi"
export PAGER='less --jump-target=3'
export GPG_TTY=$(tty)
export HOSTNAME="$(hostname)"
export OS=$(uname)
# /etc/redhat-release  /etc/centos-release  /etc/os-release

umask 022
ulimit -c 1 # one byte block core files memorialize their creation

# layout: every shell reads POSIX code down to the shell dispatch; capable bash reads it all
# common functions for shell verbose management....
devnul() { return 0 ;}                                                         #:> drop args
stderr() {  [ "$*" ] && printf '%s\n' "$*" 1>&2 || true ;}                     #:> args to stderr, or noop if null
chkstd() {  [ "$*" ] && printf '%s\n' "$*"      || true ;}                     #:> args to stdout, or noop if null
chkwrn() {  [ "$*" ] && { stderr    "^^^ $*" ; return $? ;} || true ;}         #:> wrn stderr args return 0, noop if null
chkerr() {  [ "$*" ] && { stderr    ">>> $*" ; return 1  ;} || true ;}         #:> err stderr args return 1, noop if null
chktrue() { [ "$*" ] && { stderr    "><> $*" ; true      ;} || true ;}         #:> ok stderr args return 0, noop if null
chkexit() { [ "$*" ] && { stderr    ">>> $*" ; exit 1    ;} || true ;}         #:> err stderr args exit 1, noop if null
# logger -s (copy to stderr) is not POSIX; common on Linux and the BSDs
logwrn() {  [ "$*" ] && { logger -s "^^^ $*" ; return $? ;} || true ;}         #:> wrn stderr+log args return 0, noop if null
logerr() {  [ "$*" ] && { logger -s ">>> $*" ; return 1  ;} || true ;}         #:> err stderr+log args return 1, noop if null
logexit() { [ "$*" ] && { logger -s ">>> $*" ; exit 1    ;} || true ;}         #:> err stderr+log args exit 1, noop if null

path_append(){ # append each existing absolute directory arg to PATH, resolved, unless present
  local d= p= r=0
  for d ; do
    case $d in /*) ;; *) chkerr "path_append: not absolute '$d'" ; r=1 ; continue ;; esac
    p=$(cd -P -- "$d" 2>/dev/null && pwd -P) || continue        # resolved; fails unless a searchable directory
    case $p in *:*) chkerr "path_append: colon in '$p'" ; r=1 ; continue ;; esac
    case :$PATH: in *:"$p":*|*:"$p"/:*|*:"$d":*) ;; *) PATH=${PATH:+$PATH:}$p ;; esac
  done ; return $r ;}
path_prepend(){ # put each existing absolute directory arg first in PATH, resolved, in arg order; other copies dropped
  local d= p= v= n= q=:$PATH: r=0
  for d ; do
    case $d in /*) ;; *) chkerr "path_prepend: not absolute '$d'" ; r=1 ; continue ;; esac
    p=$(cd -P -- "$d" 2>/dev/null && pwd -P) || continue
    case $p in *:*) chkerr "path_prepend: colon in '$p'" ; r=1 ; continue ;; esac
    for v in "$p" "$p/" "$d" ; do                               # drop every copy, resolved or as given
      while : ; do case $q in *:"$v":*) q=${q%%:"$v":*}:${q#*:"$v":} ;; *) break ;; esac ; done ; done
    case :$n: in *:"$p":*) ;; *) n=${n:+$n:}$p ;; esac         # first occurrence keeps its place
  done
  q=${q#:} ; q=${q%:} ; PATH=$n${n:+${q:+:}}$q ; return $r ;}

# pivot first: env -i discards whatever was set above first_bash, and the new bash re-reads all of it
[ ! -r "$HOME/.profile.pkgsrc" ] || . "$HOME/.profile.pkgsrc"   # POSIX only: PATH reaches the newest bash

first_bash () { # exec the first bash in PATH iff newer than this bash, no active jobs
  # rev 6b2070b8 20261214 -- version probe runs under env -i, as the exec does: a bash that
  #   cannot start in the stripped environment (eg missing LD_LIBRARY_PATH) is never chosen
  # rev 6b1d94c4 20261212 -- POSIX parse (no process substitution, no (( ))), so it can sit
  #   above the shell dispatch where every shell reads it; called only from bash
  # rev 6b0b5005 20261128 -- improve verbosity
  local v=
  bash_path=$(type -P bash 2>/dev/null) ; export bash_path
  [ -n "${BASH_VERSION-}" ] && [ -x "$bash_path" ] && ! [ "$bash_path" -ef "$BASH" ] \
    && v=$(env -i HOME="$HOME" TERM="$TERM" "$bash_path" -c 'echo $(( (BASH_VERSINFO[0]*1000+BASH_VERSINFO[1])*1000+BASH_VERSINFO[2] ))' 2>/dev/null) \
    && [ "$v" -gt $(( (BASH_VERSINFO[0]*1000+BASH_VERSINFO[1])*1000+BASH_VERSINFO[2] )) ] 2>/dev/null \
    && chkerr "$(jobs -l)" \
    && { echo "<>< $BASH $BASH_VERSION" ; tput sgr0
      exec env -i TERM="$TERM" COLORTERM="$COLORTERM" PS1= \
        SHELL="$bash_path" HOME="$HOME" LOGNAME="$LOGNAME" USER="$USER" \
        SSH_AGENT_PID="$SSH_AGENT_PID" SSH_AUTH_SOCK="$SSH_AUTH_SOCK" \
        SSH_AGENT_ENV="$SSH_AGENT_ENV" \
        verb="$verb" verb2="$verb2" verb3="$verb3" \
        "$bash_path" -l ;} ||:
  echo "><> $bash_path $BASH_VERSION" # kept: not bash, not newer, jobs, or exec failed
} # first_bash Apr 3, 2023 sub/fn.bash
# this is only invoked when sourced from profile, but as a function
# it is more easily referenced; other shells parse it but never call it
[ -z "${BASH_VERSION-}" ] || first_bash

# any earlier, and we would see it twice...
uptime

[ ! -r "$HOME/.profile.sh" ] || . "$HOME/.profile.sh"           # further universal POSIX lines, every shell

#
case "$OS" in
Darwin)
 export LSCOLORS='xefxcxdxbxegedabagacad' # invert directory color
 alias    l='ls -GFr'
 alias   lr='ls -GF'
 alias   ll='ls -AFTGlr  -D %Y%m%d_%H%M%S'
 alias  llr='ls -AFTGl   -D %Y%m%d_%H%M%S'
 alias   lt='ls -AFGTrt  -D %Y%m%d_%H%M%S'
 alias  ltr='ls -AFGTt   -D %Y%m%d_%H%M%S'
 alias  llt='ls -AFGTlrt -D %Y%m%d_%H%M%S'
 alias lltr='ls -AFGTlt  -D %Y%m%d_%H%M%S'
 alias   lS='ls -AFGTlrS -D %Y%m%d_%H%M%S'
 alias  lSr='ls -AFGTlS  -D %Y%m%d_%H%M%S'
 alias   t='tail -F'
 alias top='top -S -n24 -s4 -o cpu'
 alias   p='ps -ax -o uid,pid,command -ww'
 alias xattrc='xattr -c'
;; # Darwin
Linux)
 eval "$(dircolors -b | sed 's/di=01;34/di=00;44/')" # invert directory color; -b: sh syntax whatever SHELL is
 alias    l='ls --color=auto -r'
 alias   lr='ls --color=auto'
 alias   ll='ls --color=auto -Alr   --full-time --time-style=+%Y%m%d_%H%M%S'
 alias  llr='ls --color=auto -Al    --full-time --time-style=+%Y%m%d_%H%M%S'
 alias   lt='ls --color=auto -AFtr  --full-time --time-style=+%Y%m%d_%H%M%S'
 alias  ltr='ls --color=auto -AFt   --full-time --time-style=+%Y%m%d_%H%M%S'
 alias  llt='ls --color=auto -AFlrt --full-time --time-style=+%Y%m%d_%H%M%S'
 alias lltr='ls --color=auto -AFlt  --full-time --time-style=+%Y%m%d_%H%M%S'
 alias   lS='ls --color=auto -AFlrS --full-time --time-style=+%Y%m%d_%H%M%S'
 alias  lSr='ls --color=auto -AFlS  --full-time --time-style=+%Y%m%d_%H%M%S'
 alias  t='tail --follow=name'
 alias  p='ps -e f -o pid,user,cmd --sort=user'
 #export PAGER='less -G --jump-target=2'
 #less -j does not take negative number any more Debian Bug report logs - #498746 http://bugs.debian.org/cgi-bin/bugreport.cgi?bug=498746
;; # Linux
OpenBSD)
 alias t='tail -f'
;; # OpenBSD
NetBSD|FreeBSD|Dragonfly)
 alias    l='ls -Fr'
 alias   lr='ls -F'
 alias   ll='ls -AFTlr'
 alias  llr='ls -AFTl'
 alias   lt='ls -AFTrt'
 alias  ltr='ls -AFTt'
 alias  llt='ls -AFTlrt'
 alias lltr='ls -AFTlt'
 alias   lS='ls -AFTlrS'
 alias  lSr='ls -AFTlS'
 alias t='tail -F'
 alias p >/dev/null 2>&1 || alias p='ps ax'
 alias top='top -S -I -s4 -o cpu'
 [ "$TERM" = "vt220" ] && export TERM=xterm || true # adds color to some apps in console
 # fix colors in screen on amd64 XXX workaround
 #[ "$(uname -m)" = "amd64" -a "$TERM" = "xterm-color" ] && export TERM="xterm"
;; # NetBSD|FreeBSD|Dragonfly
esac # "$OS"

# world setup ls alias: colorls only where it is installed and the OS case set no ls aliases (eg OpenBSD)
alias l >/dev/null 2>&1 || ! command -v colorls >/dev/null 2>&1 || { # setup colorls
 #export LSCOLORS='xefxcxdxbxegedabagacad'
 #export CLICOLORS=$LSCOLORS
 # define reverse for directory color
 #export LSCOLORS='4x5x2x3x1x464301060203' # default, per man
  export LSCOLORS='x45x2x3x1x464301060203' # invert directory color
 alias    l='colorls -FGr'
 alias   lr='colorls -FG'
 alias   ll='colorls -AFGTlr'
 alias  llr='colorls -AFGTl'
 alias   lt='colorls -AFGTrt'
 alias  ltr='colorls -AFGTt'
 alias  llt='colorls -AFGTlrt'
 alias lltr='colorls -AFGTlt'
 alias   lS='colorls -AFGTlrS'
 alias  lSr='colorls -AFGTlS'
 }

alias    g='grep'    # grep the regex
alias    v='grep -v' # grep -v the regex
alias    h='fc -l'   # list commands previously entered in shell.
alias    j='jobs -l' # list background jobs
alias    s='less -R' # less
alias    m='man $man_ops' ; export man_ops='-a'
alias  scp='scp -pr' # never not...
alias   cp='cp -ip'  # always
alias   mv='mv -i'   # why not
alias   rm='rm -i'   # sure
alias    d='diff -U 0'
alias   rp='realpath' # unambigious efficent

b() {    cd - ;} # previous directory, OLDPWD
back() { cd - ;} # previous directory, OLDPWD
cdp(){ cd -P -- "${1:-.}" && pwd -P >/dev/null ;}
# @(#) cdp - change directory, resolving to the physical path, rev 6b1dc5c0-20261212
# use: cdp [dir|-]    no dir: re-resolve the current directory in place
# exit: cd status; nonzero also when the physical cwd cannot be determined (pwd -P)
# cases:
#   dir         cd -P resolves every symlink in dir; PWD is physical; OLDPWD is the prior dir
#   (none) ""   cd -P . replaces a logical PWD with its physical form; OLDPWD records the logical one
#   -           OLDPWD, resolved physically, printed as cd - prints it
#   CDPATH      searched as with cd; the chosen dir is printed
#   failure     cd reports on stderr and returns its status; PWD and OLDPWD unchanged
# limits:
#   one operand; -- ends options, so a dir may begin with -; "-" alone is still OLDPWD
#   POSIX, any shell (rev 6b1d16b1 used bash 4.2 cd -e)


dufiles() { #:> report the number of files along with total disk use of directory arg1
    [ "$1" ] || set .
    { du -sh "$1" ; echo "#" ; find "$1" -type f | wc -l ; echo files ;} \
       | tr '\n' ' ' ; echo ;}

dusum() { # sort $1 (defaults to $PWD) according to disk use, also show cumulative sum.
local d= ; [ -z "$1" ] && d="./" || d="$1"
find "$d" -maxdepth 1 -mindepth 1 -print0 \
  | xargs -0 du -sk | sort -n \
  | awk '{sum += $1; printf "%+11sk %+10sk %s %s %s\n", sum, $1, $2, $3, $4}' ;}

dirper() { # reveal dir permissions of "$*" or "$PWD"
  local d="$*";d="${d#./}";[ -z "$d" -o "$d" = "." -o "$d" = "./" ] && d="$PWD"
  [ "$(dirname "$d")" = '.' ] && d="$PWD/$d";
  case "$(uname)" in Linux) ls -Ldl --full-time "$d" ;; *) ls -LTdl "$d" \
  | awk '{printf "%-10s %+8s:%-8s %+8s %8s %2s %3s %s ", \
    $1, $3, $4, $5, $8, $7, $6, $9}' ; ls -Ld "${d}"
  ;; esac ; [ "$d" = "/" ] && return || dirper "$(dirname "$d")";}

findsym() { # report directories and symlinks below args, or below the names on stdin if $# is 0
    # output: target<TAB>path, target empty for a directory; sorted per arg
    # portable (Darwin, Linux, BSD): find -exec +, test -h, readlink; formerly symview (BSD stat -f)
    # for consistency, please start relative symlinks with a dot,
    # like this: ln -s ./tmp sym
    #  NOT this: ln -s tmp sym
    #
    # typical invocation:
    #   findsym sym
    # or
    #   find . -maxdepth 1 -mindepth 1 | grep -v .git | findsym | sort | awk '{printf "%- 40s %s\n",$1,$2}'
    # or
    #   findsym . | sort | awk '{print $2,$1}'
    #
    local i=
    case $# in 0) cat ;; *) printf '%s\n' "$@" ;; esac | sed -e 's|^\./||' -e '/^$/d' | sort -u \
      | while IFS= read -r i ; do
        find "$i" \( -type d -o -type l \) -exec sh -c 'for f ; do t= ; [ ! -h "$f" ] || t=$(readlink "$f")
          printf "%s\t%s\n" "$t" "$f" ; done' findsym {} + 2>/dev/null | sort -u
        done
    } # findsym

# shell dispatch, as late as possible: name the shell from the variable it sets for itself
#   (later lines win, bash last); every shell but capable bash sources its optional
#   ~/.profile.<id> and returns; capable bash reads on; sfx -n never exports _sx_ names
_sx_sh=posix                                           # dash, FreeBSD sh, ksh88, unknown
[ -z "${BB_ASH_VERSION:-}" ] || _sx_sh=bbash           # busybox ash (recalled, weak)
[ -z "${NETBSD_SHELL:-}" ] ||   _sx_sh=netbsd          # NetBSD sh 8+
[ -z "${POSH_VERSION:-}" ] ||   _sx_sh=posh
[ -z "${YASH_VERSION:-}" ] ||   _sx_sh=yash
[ -z "${KSH_VERSION:-}"  ] || case $KSH_VERSION in     # ksh family by its version string
    *MIRBSD*|*LEGACY\ KSH*)  _sx_sh=mksh  ;;
    *PD\ KSH*)               _sx_sh=pdksh
      export PS1="\${?#0} \${USER}@\${HOSTNAME}:\${PWD} " # last status, blank when 0
      export HISTFILE="${HOME}/.ksh_history" HISTSIZE=4096
      set -o ignoreeof # disable ctrl-d exit
      set -o braceexpand
      bind '^XH'=beginning-of-line
      bind '^XF'=end-of-line
      VISUAL=emacs # don't export, least override EDITOR
      [ -e ~/.ksh_logout ] && trap '. ~/.ksh_logout' EXIT || true
    ;;
    *93*)                    _sx_sh=ksh93 ;;
    esac
[ -z "${ZSH_VERSION:-}" ]  || { _sx_sh=zsh ; export PS1=' %n@%m:%d/ ' ;}
[ -z "${BASH_VERSION:-}" ] ||
  case $BASH_VERSION:${SHELLOPTS:-} in # no newer bash was found
    [0-3].*|4.[0-3]*|4.*posix*|5.0*posix*) _sx_sh=bashold ;;
    *)                                     _sx_sh=bash ;;
    esac
case $_sx_sh in
  bash) ;;
  *) [ ! -r "$HOME/.profile.$_sx_sh" ] || . "$HOME/.profile.$_sx_sh" ; return 0 ;;
  esac

# bash 4.4+ (5.1+ as sh) only below: sfx, then the sfx calls

export PS1="\${?#0} \u@\h:\w " # last status, blank when 0
#PROMPT_COMMAND
export HISTCONTROL=erasedups
export HISTFILE="${HOME}/.bash_history" HISTFILESIZE=9600 HISTSIZE=2600
# Remove @ (/etc/hosts) and = (pwd files) from tab expansion
# completion: @ and = are ordinary filename characters (interactive bash; not exported, bash resets it)
shopt -u hostcomplete                      # no hostname completion; bash drops @ from COMP_WORDBREAKS itself
COMP_WORDBREAKS=${COMP_WORDBREAKS//=}      # = no longer splits a word
# complete -r # remove completion specification
# shopt -u progcomp # disable programable completion feature
set -o ignoreeof # disable ctrl-d exit
# errtrace functrace pipefail: set after the sfx calls below, so sourced files run under sfx's own rules
#set -o autocd   # if interactive, cd directory when executed as a command

import_pubkey() { # take a putty exported ssh key and make an authorized_keys line
local key_in= ; key_in=$(mktemp /tmp/pubkey-XXXXXX) || return 1
[ -e "${1-}" ] || set -- /dev/stdin                              # file arg, else stdin; a failed cat does not fall to stdin
cat "$1" >"$key_in" && printf '%s ' "$(ssh-keygen -if "$key_in")" \
 && sed -e '/Comment/!d' -e 's/^Comment: "//' -e 's/"$//' "$key_in"
rm -f -- "/tmp/pubkey-${key_in##*/pubkey-}" ;}                   # static class literal, never a bare variable

#   # ssh socket key and agent managent
#   printf "${_termrev}"
#   printf "User $USER "
#   ##[ -n "$SSH_AUTH_SOCK" ] || { # already forwarded by agent
#     [ "$(ssh-add -l 2>&1)" = "Could not open a connection to your authentication agent." ] \
#     && { printf "${USER}@$(hostname): "
#       eval $(ssh-agent)
#       export SSH_AGENT_ENV="SSH_AGENT_PID $SSH_AGENT_PID SHELL_PID $$" # ssh-agent env
#       } \
#     || ssh-add -l | cut -d\  -f 3- # show keys in SSH_AUTH_SOCK
#     [ "$(ssh-add -l 2>&1)" = "The agent has no identities." ] && {
#       ssh_ids="id_ed25519 id_rsa"
#       for ssh_id in $ssh_ids ; do # add each identity file
#         [ -e "$HOME/.ssh/$ssh_id" ] && { # try ssh-add
#           ssh-add "$HOME/.ssh/$ssh_id" ;}
#       done ;} # ssh_id
#   ##  } && { #echo "SSH_AUTH_SOCK forwarded by agent."
#   ##   ssh-add -l ;} # show keys in SSH_AUTH_SOCK
#   printf "${_ntermrev}"
#   ## shell logout trap, eg ~/.bash_logout ~/.ksh_logout
#   #[ -n "$SSH_AGENT_ENV" ] && set $SSH_AGENT_ENV && [ "$$" = "$4" ] \
#   #	&& { printf "Logout: " && kill $2 && echo $(hostname) $0 [$4] killed ssh-agent $2 \
#   #		|| { echo $(hostname) ssh-agent already died? 2>/dev/stderr ; exit 1 ;} ;}

# lock to prevent concurrent runs, see ./pub/src/fn/lock.fn.bash
# ascii_filter() { while IFS= read a ; do echo "$a" | strings -e s ; done ;} # see see ./pub/src/fn/asciixlate.fn.bash

# shell logout trap, eg ~/.bash_logout ~/.ksh_logout
#[ -n "$SSH_AGENT_ENV" ] && set $SSH_AGENT_ENV && [ "$$" = "$4" ] \
#	&& { printf "Logout: " && kill $2 && echo $(hostname) $0 [$4] killed ssh-agent $2 \
#		|| { echo $(hostname) ssh-agent already died? 2>/dev/stderr ; exit 1 ;} ;}

# bash dependant sfx... that wasn't intended, it may be ported to POSIX later
sfx () { # source file(s) (unless -n), export the functions each defined and its set column-0 variables
#
# rev 6aeeb8e9 20261106 213641 PST Fri 09:36 PM 06 Nov 2026
#     source signals: an ERR trap returns from the source at the first
#     unguarded nonzero command, at any depth of nested sourcing; what
#     was defined before it still exports; chkerr prints the success line
#     plus "source signal N at file:line" ("eof/return" for a final
#     status), regardless of -q; a caller's errexit is held so reports
#     print first; called as a condition (bash mutes the trap) warns once
#     -l file names from stdin, read whole before any is sourced; each
#     file sourced, trapped, exported and reported in turn, a failed file
#     does not stop the list; a bare name is sourced as ./name, not PATH
#     return policy: -k reports and returns 0, -e returns 1 on failure;
#     default inherits a calling sfx's policy, else -e under set -e, else -k
# rev 6ae622eb 20261031 101835 PDT Sat 10:18 AM 31 Oct 2026
#     -v names fit the terminal: one line when they fit, else a margined
#     block, columns filled downward by awk, wrapped lines end " \" for
#     copying; width unknown or < 24 warns and leaves names unwrapped;
#     success line only on a terminal stderr unless -v
# rev 6ae60940 20261031 082904 PDT Sat 08:29 AM 31 Oct 2026
#     call site derived (BASH_SOURCE/BASH_LINENO); tag optional;
#     chktrue success line by default, -q none, -v adds names, -h usage;
#     variables by pattern, column-0 NAME= in the text and set now,
#     shell-private specials kept unexported; a column-0 NAME= in an
#     unindented function body also matches when NAME is set
# rev 6ae17ace 20261027 213214 PDT Tue 09:32 PM 27 Oct 2026
#     functions chosen by source attribution (extdebug declare -F)
#
# Requires chktrue chkwrn chkerr. See sfx -h.
  local _sx_pi=${_sx_p:-}                                         # a calling sfx's return policy, seen by dynamic scope
  local _sx_o= _sx_p= _sx_q=1 _sx_v=0 _sx_s=1 _sx_m=0 _sx_f= _sx_t= _sx_g= _sx_b= _sx_c= _sx_n= _sx_l= _sx_dbg=0 _sx_u= _sx_w=
  local _sx_r=0 _sx_rc=0 _sx_x= _sx_e=0 _sx_k=0
  local _sx_me=${FUNCNAME[0]}                                     # own frame name: the ERR trap returns only from frames below it
  [ ! -t 2 ] || _sx_q=0                                           # success line by default only on a terminal
  local _sx_cf=${BASH_SOURCE[1]:-$0} _sx_ln=${BASH_LINENO[0]}  # call site: file and line that invoked sfx
  local _sx_h=${HOME%/} ; [ -z "$_sx_h" ] || _sx_cf=${_sx_cf/#"$_sx_h"\//\~/}  # ~ only for a real HOME
  local -a _sx_ls=() _sx_all=() _sx_fn=() _sx_vn=()
  while : ; do case ${1-} in
    -h|--help) { IFS= read -r -d '' _sx_u || : ;} <<'__SFX_USAGE__'
usage: sfx [-q|-v] [-k|-e] [-n] [--] file [tag]
       sfx [-q|-v] [-k|-e] [-n] -l [--] [tag] < list
  source file, then export the functions and variables it defines
  -q  quiet: no success line (default when stderr is not a terminal)
  -v  success line and the exported names, wrapped to the terminal;
      wrapped lines end " \" so a block copies as one shell line
  -n  no source: export what file defines that is already set
  -l  list: file names from stdin, one per line, read whole before any
      is sourced; each file sourced, exported and reported in turn
  -k  keep going: failures are reported, return 0
  -e  errexit-like: return 1 on any failure (stops a trapped caller)
      default: a calling sfx's policy, else -e under set -e, else -k
  -h  this usage
  functions  those bash records as defined in file
  variables  column-0 NAME= in file, set now, shell-private names excluded
  tag        optional call label, eg a revision stamp
  success    ><> caller:line [tag] NN/NN:fn/var sfx file
  signal     the first unguarded nonzero command in file, or in a file it
             sources, ends the source; guard intended signals with ||:
             what was defined before it still exports; chkerr reports
             caller:line [tag] NN/NN:fn/var sfx file source signal N at file:line
             "at eof/return" is the file's final status, eg a trailing
             a && b, or return N; a failed file does not stop a list
  condition  called as a condition (if, ||, &&, !) bash mutes the trap:
             one warning per call, files run through
  return     0 under -k; under -e 1 if any file failed source or export,
             reports first, so a set -e caller exits after them; usage
             errors return 1 under either
  missing file or empty list warns, the rest proceed
__SFX_USAGE__
      printf '%s' "$_sx_u" ; return 0 ;;
    -q|--quiet) _sx_q=1 _sx_v=0 ;; -v|--verbose) _sx_v=1 _sx_q=0 ;; -n|--no-source) _sx_s=0 ;; -l|--list) _sx_m=1 ;;
    -k|--keep) _sx_o=k ;; -e|--errexit) _sx_o=e ;;
    --) shift ; break ;; -?*) chkerr "$_sx_cf:$_sx_ln sfx: unknown option '$1', see sfx -h" ; return 1 ;; *) break ;;
    esac ; shift ; done
  # return policy: option, else a calling sfx's, else the caller's errexit
  _sx_p=$_sx_o ; [ -n "$_sx_p" ] || _sx_p=$_sx_pi
  [ -n "$_sx_p" ] || { [[ $- == *e* ]] && _sx_p=e || _sx_p=k ;}
  # files: one argument then tag, or with -l the lines of stdin, read whole so a sourced file cannot consume them
  [ $_sx_m = 1 ] || { _sx_g=${2:-} ; [ -z "${1:-}" ] || _sx_ls=("$1") ;}
  [ $_sx_m = 0 ] || { _sx_g=${1:-} ; mapfile -t _sx_ls ;}
  _sx_b="$_sx_cf:$_sx_ln${_sx_g:+ $_sx_g} sfx"
  [ ${#_sx_ls[@]} != 0 ] || { [ $_sx_m = 1 ] && { chkwrn "$_sx_b: empty list on stdin" ; return 0 ;}
    chkerr "$_sx_b: no file argument, see sfx -h" ; return 1 ;}
  # once per call: -v width, caller errexit held (restored before return), condition probe
  [ $_sx_v = 0 ] || { _sx_w=${COLUMNS:-} ; [[ $_sx_w =~ ^[0-9]+$ ]] || { read -r _sx_w < <(tput cols 2>/dev/null) || : ;}
    [[ $_sx_w =~ ^[0-9]+$ ]] && [ "$_sx_w" -ge 24 ] \
      || { chkwrn "$_sx_b: terminal width '$_sx_w' unknown or < 24, names not wrapped" ; _sx_w= ;} ;}
  [[ $- != *e* ]] || { _sx_e=1 ; set +e ;}
  [ $_sx_s = 0 ] || { trap '_sx_k=1' ERR ; false ; trap - ERR     # probe: bash mutes ERR when sfx is called as a condition
    _sx_n="${#_sx_ls[@]} listed files" ; [ $_sx_m = 1 ] || { _sx_n=${_sx_ls[0]} ; [ -z "$_sx_h" ] || _sx_n=${_sx_n/#"$_sx_h"\//\~/} ; _sx_n="'$_sx_n'" ;}
    [ $_sx_k = 1 ] || chkwrn "$_sx_b: called as a condition (if, ||, &&, !), signals in $_sx_n not trapped" ;}
  for _sx_f in "${_sx_ls[@]}" ; do
    [ -n "$_sx_f" ] || continue                                   # blank list line
    _sx_t=$_sx_f ; [ -z "$_sx_h" ] || _sx_t=${_sx_f/#"$_sx_h"\//\~/}
    _sx_r=0 _sx_x= _sx_c= ; _sx_all=() _sx_fn=() _sx_vn=()
    [ -e "$_sx_f" ] || { chkwrn "$_sx_b: no file '$_sx_t'" ; continue ;}
    [[ $_sx_f == */* ]] || _sx_f=./$_sx_f                         # a bare name would be searched in PATH first
    # source: an unguarded nonzero command below this frame returns its signal; the first file:line is kept
    [ $_sx_s = 0 ] || { trap '_sx_r=$? ; [ "${FUNCNAME[0]}" = "$_sx_me" ] || { [ -n "$_sx_x" ] || _sx_x=${BASH_SOURCE[0]}:$LINENO ; return $_sx_r ;}' ERR
      . "$_sx_f" ; _sx_r=$? ; trap - ERR ;}                       # not left of ||: that would disable the trap
    # functions: bash records each function's defining file; with extdebug, declare -F name prints "name line file"
    while read -r _ _ _sx_n ; do _sx_all+=("$_sx_n") ; done < <(declare -F)
    shopt -q extdebug && _sx_dbg=1 ; shopt -s extdebug
    [ ${#_sx_all[@]} = 0 ] || while read -r _sx_n _ _sx_l ; do
      [ "$_sx_l" = "$_sx_f" ] && { _sx_fn+=("$_sx_n") ; continue ;}
      [ "${_sx_l##*/}" = "${_sx_f##*/}" ] || continue                   # same name, other spelling: compare canonical paths
      [ -n "$_sx_c" ] || _sx_c=$(cd -P -- "$(dirname -- "$_sx_f")" 2>/dev/null && printf '%s/%s' "$PWD" "${_sx_f##*/}")
      [ "$(cd -P -- "$(dirname -- "$_sx_l")" 2>/dev/null && printf '%s/%s' "$PWD" "${_sx_l##*/}")" = "$_sx_c" ] && _sx_fn+=("$_sx_n")
    done < <(declare -F "${_sx_all[@]}")
    [ $_sx_dbg = 1 ] || shopt -u extdebug
    # variables: column-0 NAME= in the text and set now; shell-private specials stay unexported
    while read -r _sx_n ; do case $_sx_n in
        _|_sx_*|IFS|OPTIND|OPTARG|OPTERR|REPLY|PS[0-9]|PWD|OLDPWD|SHLVL|PPID|RANDOM|SRANDOM|SECONDS|LINENO|BASH*|HIST*|COMP*) continue ;;
      esac ; [ -z "${!_sx_n+x}" ] || _sx_vn+=("$_sx_n") ; done \
      < <(sed -n 's/^\([_[:alpha:]][_[:alnum:]]*\)=.*/\1/p' "$_sx_f" | sort -u)
    { [ ${#_sx_fn[@]} = 0 ] || export -f "${_sx_fn[@]}" ;} && { [ ${#_sx_vn[@]} = 0 ] || export "${_sx_vn[@]}" ;} \
      || { chkerr "$_sx_b: export signal $? in '$_sx_t'" ; _sx_rc=1 ; continue ;}
    # report: one line unless -q, or chkerr with the signal always; -v adds the names
    printf -v _sx_n '%s %02dv%02df sfx %s' "${_sx_b% sfx}" ${#_sx_vn[@]} ${#_sx_fn[@]} "$_sx_t"  # counts padded: targets align
    [ $_sx_r = 0 ] || { _sx_x=${_sx_x:-eof/return} _sx_x=${_sx_x#./} ; [ -z "$_sx_h" ] || _sx_x=${_sx_x/#"$_sx_h"\//\~/}
      chkerr "$_sx_n source signal $_sx_r at $_sx_x" ; _sx_rc=1 ;}
    [ $_sx_r != 0 ] || [ $_sx_q = 1 ] || chktrue "$_sx_n"
    [ $_sx_v = 0 ] && continue
    # -v names: one line when it fits, else count line and a block margined 2, wrapped lines closed " \"
    for _sx_l in fn var ; do
      [ $_sx_l = fn ] && set -- "${_sx_fn[@]}" || set -- "${_sx_vn[@]}"
      _sx_n="$_sx_b $_sx_l: ${*:--}"
      [ -z "$_sx_w" ] || [ $(( ${#_sx_n} + 4 )) -le "$_sx_w" ] && { chktrue "$_sx_n" ; continue ;}   # 4: the "><> " reporter prefix
      chktrue "$_sx_b $_sx_l: $#"
      # columns filled downward (rs -tz order): fewest rows whose column widths plus 2-space gutters fit w
      printf '%s\n' "$@" | awk -v w=$(( _sx_w - 4 )) '{ e[++n] = $0 }
        END { for (r = 1 ; r <= n ; r++) { c = int((n + r - 1) / r) ; t = 2 * (c - 1)
            for (j = 0 ; j < c ; j++) { m = 0
              for (i = 1 ; i <= r ; i++) { k = j * r + i ; if (k <= n && length(e[k]) > m) m = length(e[k]) }
              cw[j] = m ; t += m }
            if (t <= w) break }
          if (r > n) { r = n ; c = 1 }
          for (i = 1 ; i <= r ; i++) { l = ""
            for (j = 0 ; j < c ; j++) { k = j * r + i ; if (k > n) break
              if (j > 0) l = l "  " ; l = l sprintf("%-" cw[j] "s", e[k]) }
            print l } }' \
        | sed -e 's/[[:blank:]]*$//' -e 's/^/  /' -e '$!s/$/ \\/' >&2
    done
  done
  [ $_sx_e = 0 ] || set -e
  [ $_sx_p = e ] || _sx_rc=0 # -k: failures were reported, the caller carries on
  return $_sx_rc ;} #:> source file(s) if they exist, export what each defined; report call site, target, counts


# If you want .profile to stop when .profile.local fails,
# the form that doesn't mute is to read the status on the next statement:
sfx -e "$HOME/.profile.local" # "(63b8877f)"
  _rc=$? ; [ $_rc = 0 ] || return $_rc # indented to avoid export

# use -n to not source (literally) this file,
# just report it has been sourced,
# now that the end is reached
sfx -n "$HOME/.profile" # "(642a7466)"

# interactive shell options, after sourcing: errtrace makes sfx's ERR trap fire inside functions
# a sourced file calls, and pipefail makes a pipeline's left side a signal, either ending the source
set -o errtrace  # any trap on ERR is inherited by shell functions
set -o functrace # traps on DEBUG and RETURN are inherited by shell functions
set -o pipefail  # a pipeline's status is its last nonzero member, else 0

# ssh agent: one per user per host at a fixed socket, reused by every shell (new terminals,
#   spawned logins, tmux panes, and execs from first_bash or _env); nothing kills it at logout.
#   ssh_key_life (exported; default 12h; ssh-agent -t format: 3600, 90m, 12h): how long an added
#   key stays usable; set it in .profile.local; the agent and every ssh-add here use it, so a new
#   value applies at the next add without restarting the agent; after expiry the next shell asks
#   for the passphrase once.
#   ssh_agent_keys: name of a Host block in ~/.ssh/config whose IdentityFile lines are the login
#   keys; ssh -G resolves it as ssh would (Host * and Match blocks included); unset: ssh-add
#   default keys. eg in ~/.ssh/config, then ssh_agent_keys=agent-keys in .profile.local:
#     Host agent-keys                           # a name only, never connected to
#         IdentityFile "~/.ssh/odd key-A"       # quote names with spaces
#         IdentityFile ~/.ssh/k.B@host
#   socket directory ${ssh_agent_dir:-${TMPDIR:-/tmp}/$USER}: local disk (NFS homes may refuse
#   sockets); created mode 700 when absent; an existing one must already be a directory owned
#   by $USER, not a symlink, mode 700 (never changed here), or no agent is started there.
#   ssh_agent_own (default 1): an inherited agent is used only when it is this fixed one, or an
#   OpenSSH socket (*/ssh-*/agent.*: forwarded by ssh -A, or an ssh-agent started by hand), used
#   as is with no keys added; a desktop or system agent (eg a launchd or keyring socket) is set
#   aside for the fixed one; ssh_agent_own=0: use any agent that answers, as is.
#   ssh-add -l status: 0 keys, 1 no keys, 2 no agent; 127 (no ssh-add) does nothing
export ssh_key_life=${ssh_key_life:-12h}
_sx_ad=${ssh_agent_dir:-${TMPDIR:-/tmp}/$USER} ; _sx_ad=${_sx_ad%/} ; _sx_hn=${HOSTNAME%%.*}
_sx_as=$_sx_ad/agent.$_sx_hn.sock _sx_ap= _sx_st=0 _sx_fp= _sx_f= _sx_pf= _sx_p= _sx_cf= ; _sx_k=()
[ "${ssh_agent_own:-1}" = 0 ] || case ${SSH_AUTH_SOCK-} in            # set aside a desktop or system agent
  "$_sx_as"|*/ssh-*/agent.*) ;; *) unset SSH_AUTH_SOCK ;; esac
ssh-add -l >/dev/null 2>&1 ; _sx_st=$?
[ $_sx_st != 2 ] || {                                                  # nothing answers: try the fixed socket
  [ -e "$_sx_ad" ] || mkdir -m 700 "$_sx_ad"
  [ -d "$_sx_ad" ] && [ ! -h "$_sx_ad" ] && [ -O "$_sx_ad" ] && [[ $(ls -ld "$_sx_ad") == drwx------* ]] \
    && { SSH_AUTH_SOCK=$_sx_as ; export SSH_AUTH_SOCK ; ssh-add -l >/dev/null 2>&1 ; _sx_st=$? ;} \
    || chkerr "ssh-agent: '$_sx_ad' is not a private directory of $USER, no agent started"
  }
[ $_sx_st != 2 ] || [ "${SSH_AUTH_SOCK-}" != "$_sx_as" ] || {          # fixed socket dead or absent: (re)start there
  tput dim
  echo $(ps -U "$(id -u)" -o pid= -o comm= | awk 'BEGIN{print "agents:"} $2 ~ /(^|\/)ssh-agent$/ {print $1}')
  # an agent whose socket vanished (eg a tmp cleaner) still runs: stop it so one agent remains
  [ ! -r "$_sx_ad/agent.$_sx_hn.pid" ] || read -r _sx_ap < "$_sx_ad/agent.$_sx_hn.pid" || :
  [[ $_sx_ap =~ ^[0-9]+$ ]] && [[ $(ps -p "$_sx_ap" -o comm= 2>/dev/null) == *ssh-agent ]] \
    && kill "$_sx_ap" 2>/dev/null || :
  rm -f -- "$_sx_ad/agent.$_sx_hn.sock"                                 # socket left by a dead agent
  printf '%s' "User ${USER}@${HOSTNAME}: "
  eval "$(ssh-agent -a "$_sx_as" -t "$ssh_key_life")" \
    && printf '%s\n' "$SSH_AGENT_PID" > "$_sx_ad/agent.$_sx_hn.pid" && _sx_st=1
  tput sgr0
  }
# our agent: add only the keys it lacks (new agent, or a key expired), in one ssh-add, so the
#   passphrase is asked once per key life and never for a key still loaded; loaded keys are
#   matched by fingerprint (ssh-keygen -lf key.pub, else the key file itself)
[ "${SSH_AUTH_SOCK-}" != "$_sx_as" ] || [ -n "${ssh_agent_keys-}" ] || [ $_sx_st != 1 ] \
  || ssh-add -q -t "$ssh_key_life" || :                                 # no key block named: default keys
[ "${SSH_AUTH_SOCK-}" != "$_sx_as" ] || [ -z "${ssh_agent_keys-}" ] || {
  _sx_cf=$(ssh -G "$ssh_agent_keys" 2>&1) || chkerr "ssh_agent_keys: ssh -G '$ssh_agent_keys': $_sx_cf"
  _sx_fp=$(ssh-add -l 2>/dev/null) || :                                # loaded: "bits SHA256:fp comment (type)"
  while read -r _sx_p _sx_f ; do
    [ "$_sx_p" = identityfile ] || continue                             # ssh -G: lowercase keyword, then value
    _sx_f=${_sx_f/#\~\//$HOME/} ; _sx_f=${_sx_f/#%d\//$HOME/} ; _sx_p= ; _sx_pf=$_sx_f.pub
    [ -r "$_sx_pf" ] || _sx_pf=$_sx_f
    [ -r "$_sx_f" ] || { chkwrn "ssh_agent_keys '$ssh_agent_keys': key '$_sx_f' not readable" ; continue ;}
    read -r _ _sx_p _ < <(ssh-keygen -lf "$_sx_pf" 2>/dev/null) || :
    [[ -n $_sx_p && $_sx_fp == *" $_sx_p "* ]] || _sx_k+=("$_sx_f")   # unknown fingerprint: add it
  done <<< "$_sx_cf"
  [ ${#_sx_k[@]} = 0 ] || ssh-add -q -t "$ssh_key_life" -- "${_sx_k[@]}" || : ;}
unset _sx_ad _sx_hn _sx_as _sx_ap _sx_st _sx_fp _sx_f _sx_pf _sx_p _sx_k _sx_cf

# agent maintenance (comments only), from any shell using the login agent:
#   reset a key's clock, or give it a new lifetime: add it again; the agent replaces the loaded
#   copy and its lifetime (passphrase asked)       ssh-add -t 4h ~/.ssh/id_ed25519
#   remove one key / every key                     ssh-add -d ~/.ssh/id_ed25519 / ssh-add -D
#   suspend without removing, then resume          ssh-add -x / ssh-add -X   (lock passphrase)
#   list loaded keys (remaining life is not shown) ssh-add -l
#   a new ssh_key_life applies to the next add here; the agent's own default (for keys added by
#   hand without -t) changes only when it restarts: stop it and the next login starts it again
#     kill "$(cat "${ssh_agent_dir:-${TMPDIR:-/tmp}/$USER}/agent.${HOSTNAME%%.*}.pid")"

# batch agent (recipe, comments only): a long running job that connects to remote hosts gets its
#   own agent, orthogonal to the login agent above and free of its key lifetime; the agent's
#   life is the job's life, so setup and teardown are one command
# identity: a key per batch purpose, with a passphrase, authorized remote-side narrowly
#     ssh-keygen -t ed25519 -f ~/.ssh/batch_NAME -C "batch NAME $USER@$HOSTNAME"
#     remote authorized_keys:  restrict,from="BATCHHOST",command="ALLOWED" ssh-ed25519 AAAA... batch NAME
#   (restrict: no forwarding, no pty; from= and command= confine where and what the key may do)
# setup and teardown: start in a tmux window (outlives logout); passphrase asked once, keys added
#   without -t so they last the whole job; ssh-agent with a command runs it as its child, keeps its
#   socket in a private temp dir, and exits, removing the socket, when the command ends by any means
#     ssh-agent sh -c 'ssh-add ~/.ssh/batch_NAME || exit ; exec ./batch.sh' 2>&1 | tee batch.log
# inside the job: SSH_AUTH_SOCK names only the batch agent; offer only its key, never prompt
#     ssh -o BatchMode=yes -o IdentitiesOnly=yes -i ~/.ssh/batch_NAME.pub HOST ...
# early stop: end the job (or its ssh-agent parent); the agent and its key go with it
# no one present to type a passphrase (cron, boot): an agent adds nothing; use a passphraseless
#   batch key, mode 600, with the same remote-side restrictions, and keep every agent out:
#     ssh -o BatchMode=yes -o IdentitiesOnly=yes -o IdentityAgent=none -i ~/.ssh/batch_NAME HOST ...

# also be verbose about agent status: indented key comments only
tput dim
echo "User ${USER}@${HOSTNAME}: "
tput bold
ssh-add -l 2>/dev/null | awk '/^[0-9]+ / {$1="";$2=""; print}' || true   # key lines; no-agent, no-key messages dropped
tput sgr0
