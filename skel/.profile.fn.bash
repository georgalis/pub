#!/usr/bin/env bash

# (c) 2004-2025 George Georgalis <george@galis.org> unlimited use with this notice
#
# Sundry functions, and commensurate alias, env.
#
# For bash compatible shells
#
# https://github.com/georgalis/pub/blob/main/sub/fn.bash

cmdloc () { # report fn definition line/file and/or which -a matches
  # rev 6aa5b01c 20260912 130340 PDT Sat 01:03 PM 12 Sep 2026
  # org 6aa5839c 20260912 095348 PDT Sat 09:53 AM 12 Sep 2026
  # locate a function definition, shell resolution, and every script match for a name
  local prev first path found=0
  read -r prev < <(shopt -p extdebug)
  shopt -s extdebug
  declare -F "$1" && found=1
  eval "$prev"
  read -r first < <(command -v "$1" 2>/dev/null)
  [ -n "$first" ] && { printf 'command: %s\n' "$first" ; found=1 ;}
  while read -r path; do
    [ "$path" = "$first" ] && continue
    printf 'script: %s\n' "$path"
    found=1
    done < <(type -P -a "$1" 2>/dev/null)
  [ "$found" -eq 1 ] || { printf 'cmdloc: %s: not found\n' "$1" >&2; return 1 ;}
  } # 6aa5b01c

_help_skel() {
  cat 1>&2 <<'eof'
>>>---
  eval "$(curl -fsSL --insecure \
    https://raw.githubusercontent.com/georgalis/pub/main/skel/.profile)"
  export -f devnul stderr chkstd chkwrn logwrn chkerr logerr chktrue sfx
---<<<
eof
  }

# one confusion at a time,
# ~/.profile.local  from ~/.profile
# ~/sub/sub/fn.bash from ~/.profile.local
# sfx "$HOME/sub/fn.bash" "(678007bd)" || { return 2 ; exit 3 ;}
declare -f chktrue >/dev/null 2>&1 || { _help_skel ; return 2 ; exit 3 ;}

[ "${SHELL##*/}" = "bash" ] && { # rev 67800555-20250109_092011
  # the "_env" alias (and variations) initializes the shell environment
  # to a login state, expediting configuration development by purging
  # all runtime alias, functions, and env variables (which may be in a
  # development state), and initializing the default environment, without
  # the need to open a new terminal. a test for background processes
  # blocks the initialization, so they don't become orphaned. the default
  # alias retains verbose settings and ssh-agent initialization through
  # the exec, it is trivial to adjust preservation of additional parameters.
  alias _env='tput sgr0 ; chkerr "$(jobs -l)" \
    && exec env -i TERM="$TERM" COLORTERM="$COLORTERM" \
      SHELL="$SHELL" HOME="$HOME" LOGNAME="$LOGNAME" USER="$USER" \
      SSH_AGENT_PID="$SSH_AGENT_PID" SSH_AUTH_SOCK="$SSH_AUTH_SOCK" \
      SSH_AGENT_ENV="$SSH_AGENT_ENV" \
      verb="$verb" verb1="$verb1" verb2="$verb2" \
      '"${SHELL} -l"
  alias _env_verb='tput sgr0 ; chkerr "$(jobs -l)" \
    && exec env -i TERM="$TERM" COLORTERM="$COLORTERM" \
      SHELL="$SHELL" HOME="$HOME" LOGNAME="$LOGNAME" USER="$USER" \
      SSH_AGENT_PID="$SSH_AGENT_PID" SSH_AUTH_SOCK="$SSH_AUTH_SOCK" \
      SSH_AGENT_ENV="$SSH_AGENT_ENV" \
      verb="chkwrn" verb1="chkwrn" verb2="chkwrn" \
      '"${SHELL} -l"
  alias _env_noverb='tput sgr0 ; chkerr "$(jobs -l)" \
    && exec env -i TERM="$TERM" COLORTERM="$COLORTERM" \
      SHELL="$SHELL" HOME="$HOME" LOGNAME="$LOGNAME" USER="$USER" \
      SSH_AGENT_PID="$SSH_AGENT_PID" SSH_AUTH_SOCK="$SSH_AUTH_SOCK" \
      SSH_AGENT_ENV="$SSH_AGENT_ENV" \
      '"${SHELL} -l"
    } # _env Apr 3, 2023 sub/fn.bash

#x first_bash () { # identify the first bash in PATH and switch if different
#x   # rev 6780052b-20250109_091929
#x   # in addition to exec bash as needed, first_bash manages some env as well
#x   read -r bash_path < <(command -v bash) ; export bash_path
#x   # if running bash, and bash_path is different, switch, iff no active jobs.
#x   ps | grep "^[ ]*$$ " | grep bash >/dev/null 2>&1 \
#x     && { test -x $bash_path \
#x       && { expr "$("$bash_path" --version)" \
#x         : "GNU bash, version ${BASH_VERSINFO[0]}\.${BASH_VERSINFO[1]}\.${BASH_VERSINFO[2]}(${BASH_VERSINFO[3]})-${BASH_VERSINFO[4]} (${BASH_VERSINFO[5]})" >/dev/null \
#x         || { tput sgr0 ; chkerr "$(jobs -l)" \
#x           && exec env -i TERM="$TERM" COLORTERM="$COLORTERM" \
#x             SHELL="${bash_path}" HOME="$HOME" LOGNAME="$LOGNAME" USER="$USER" \
#x             SSH_AGENT_PID="$SSH_AGENT_PID" SSH_AUTH_SOCK="$SSH_AUTH_SOCK" \
#x             SSH_AGENT_ENV="$SSH_AGENT_ENV" \
#x             verb="$verb" verb2="$verb2" verb3="$verb3" \
#x             "$bash_path" -l ;} # exec replace shell, if BASH_VERSINFO doesn't match
#x         } && { echo "<>< $bash_path ${BASH_VERSINFO[0]}.${BASH_VERSINFO[1]}.${BASH_VERSINFO[2]}(${BASH_VERSINFO[3]})-${BASH_VERSINFO[4]}" ;} \
#x       || return 1 # exec failed...
#x       } || true # not bash, OR bash_path unavailable OR same version
#x   } # first_bash Apr 3, 2023 sub/fn.bash
#x # this is only invoked when sourced from profile, but as a function
#x # it is more easily referenced
#x first_bash

[ "$BASH_VERSION" = '3.2.57(1)-release' ] && { chkerr "Darwin bash fails validation, cannot load functions, install newer bash" ; return 1 ;}

fnhash () { # gen vfn data from env and fn names in file (arg1), for repo commit comments
    # search for expected hash from repo log and find matching function revision
    local f="$1" a=''
    test -e "$f" || { chkwrn "${FUNCNAME}: no file '$f' (6542c8b8)" && return 0 || return $? ;}
    # no fn match no fail...
    # helpful for 'git commit -m "bugfix $(fnhash file)" file'
    printf "\n\n%s\n" "# $(git rev-parse --show-prefix "$f" | tr -d '\n' ; echo)"
    grep '^[_[:alpha:]][_[:alnum:]]*[ ]*() ' "$f" | sed 's/() .*//' \
        | sort -u | while read a ; do vfn "$a" ; done
    } #:> source arg1 if exists , on err recall args for backtrace

validex () { #:> validate executable, compare unit hash vs operation env hash
    [ "$1" ] || {
      cat 1>&2 <<-EOF
		#:: $FUNCNAME {executable}        ; returns {executable} {hash}
		#:: $FUNCNAME {executable} {hash} ; return no error, if hash match
		#:: the former is intended to provide data for the latter
		#:: env hashex= to set the hashing function, other than the cksum default
		EOF
      return 1 ;}
    ps | grep "^[ ]*$$ " | grep bash >/dev/null 2>&1 || { echo ">>> $0 : Not bash shell (62af847c) <<<" >&2 ; return 1 ;}
    local exin="$(sed  -e 's/#.*//' -e 's/^[ ]*//' -e 's/[ ]*$//' -e '/^$/d' <<<"$1")"
    [ "$exin" ] || return 0 # drop comments
    which "$exin" >/dev/null || { chkwrn "$FUNCNAME : executable not in PATH, '$exin' (643d9a87)" ; return 1 ;}
    local _hashfn=''
    [ "$hashex" ] || { _hashex () { cat $(which "$1") | printf "%s %08x %08x\n" "$1" $(cksum) ;} && _hashex="_hashex" ;}
    [ "$_hashex" ] || _hashex="$hashex" # for env sanity... use crypto hash for security...
    shift || true
    local sum="$exin $*"
    local check="$( "$_hashex" "$exin" )"
    [ "$*" ] || { echo "$check" ; return 0 ;} # provide hash data if none given to check
    [ "$sum" = "$check" ] || { # report hash data discrepancies on failed check
    cat 1>&2 <<-EOF
		>>>---
		$FUNCNAME error :
		 unit:'$sum'
		  env:'$check'
		<<<---
		EOF
    return 1 ;}
    } # validex 64399fcb 20230414 1147 Fri 14 Apr PDT

#0 validfn () { #:> validate function, compare unit hash vs operation env hash
#0     # DEPRECATED, use vfn below instead
#0     [ "$1" ] || {
#0       cat 1>&2 <<-EOF
#0 		#:: $FUNCNAME {function}        ; returns {function-name} {hash}
#0 		#:: $FUNCNAME {function} {hash} ; return no error, if hash match
#0 		#:: the former is intended to provide data for the latter
#0 		#:: env hashfn= to set the hashing function, "%08x %8x %s\n" cksum program
#0 		EOF
#0       return 1 ;}
#0     ps | grep "^[ ]*$$ " | grep bash >/dev/null 2>&1 || { echo ">>> $0 : Not bash shell (62af847c) <<<" >&2 ; return 1 ;}
#0     local _hashfn=''
#0     [ "$hashfn" ] || { _hashfn () { declare -f "$1" | printf "%s %08x %08x\n" "$1" $(cksum) ;} && _hashfn="_hashfn" ;}
#0     [ "$_hashfn" ] || _hashfn="$hashfn" # for env sanity... use crypto hash for security...
#0     local fn="$(sed  -e 's/#.*//' -e 's/^[ ]*//' -e 's/[ ]*$//' -e '/^$/d' <<<"$1")"
#0     [ "$fn" ] || return 0 # drop comments
#0     shift || true
#0     local sum="$fn $*"
#0     local check="$( "$_hashfn" "$fn" )"
#0     [ "$*" ] || { echo "$check" ; return 0 ;} # provide hash data if none given to check
#0     [ "$sum" = "$check" ] || { # report hash data discrepancies on failed check
#0     cat 1>&2 <<-EOF
#0 		>>>---
#0 		$FUNCNAME error :
#0 		 unit:'$sum'
#0 		  env:'$check'
#0 		<<<---
#0 		EOF
#0     return 1 ;}
#0     } # validfn
    
# only use vfn the openssl based validfn replacement
# #
# # Now that validfn is defined, run the framework on expected functions...
# #
# # eg first, generate hashes of known functions...
# #   for f in devnul stderr chkstd chkwrn logwrn chkerr logerr chktrue chkexit logexit sfx validfn ; do validfn $f ; done
# #
# # then run validfn on that data to report if the functions have ever change
# # print help if hash unit does not match hash from env --insecure
# test "$(declare -f validfn 2>/dev/null)" || { echo "$0 : validfn not defined (6542c8ca)" 1>&2 ; _help_sub ; return 1 ;}
# while IFS= read a ; do
#         validfn $a && true || { echo "validfn error : $a (6542c8d6)" 1>&2 ; _help_skel ; break 1 ;}
#         done <<EOF
# devnul 216e1370 0000001d
# stderr 7ccc5704 00000037
# chkstd ee4aa465 00000032
# chkwrn 2683d3d3 0000005c
# logwrn f279f00e 0000005f
# chkerr 4f18299d 0000005b
# logerr 2db98372 0000005e
# chktrue 1f11f91d 0000005c
# sfx c20a9040 000002f7
# validfn 6fcde5cc 0000046d
# EOF

vfn () { #:> verify function against shake256 xoflen hash, or generate hash
  # rev 677ab05a-20250108_132329 ./sub/fn.bash
  # this bash function uses "declare -f {funcname}" to normalize openssl
  # hash inputs. the bash interpreter version (shell) provided by apple
  # is circa 2006, and not compatible with the current bash versions.
  # for cross-platform compatibility, and bug fixes, install a current
  # stable version of bash, on macos; and openssl which supports shake265 xoflen
  # if arg1 ${*:-} ; help
  [ -z "$1" -o "$1" = '-h' -o "$1" = '--help' ] && {
    cat 1>&2 <<-EOF
	  $FUNCNAME {function}        ; returns {function-name} {hash}
	  $FUNCNAME {function} {hash} ; return no error, if hash matches function
	: the former is intended to provide hash data for the latter,
	: env xoflen sets the shake256 hash length, or it is determined from input
	: xoflen=5 sets a 40-bit hash (8x), vs a default 256-bit hash (xoflen=32)
	: a short bit test may be used on a long hash, max hash 512-bit (xoflen=64)
	EOF
    return 0 ;} || true
  local fn= hash= _xoflen= fndef= check=
  # substitute non-alphanumeric/underscore chars with underscore on read args
  read -r fn hash <<<"${*//[^[:alnum:]_]/_}"
  # if xoflen; check xoflen digit and range && _xoflen=xoflen || "xoflen not null, and out of range 3 <= digit <= 64"
  [ -n "${xoflen:-}" ] && { { [[ "${xoflen:-}" =~ [[:digit:]]+ ]] && [ "$xoflen" -ge 3 -a "$xoflen" -le 64 ] && _xoflen="$xoflen" ;} \
    || { echo ">>> $0 : xoflen out of range; 3 <= '$xoflen' <= 64 (677d8f59) <<<" >&2 ; return 1 ;} ;}
  # if xoflen and hash; check 2*xoflen <= hash-len || "xoflen exceeds available hash"
  [ "$xoflen" -a "$hash" ] && { [ $((2*${xoflen})) -le ${#hash} ] \
    || { echo ">>> $0 : 'xoflen=$xoflen' exceeds available hash bits '$((${#hash}*8))' xoflen=$((${#hash}/2)) (677d93ab) <<<" >&2 ; return 1 ;} ;}
  # if xoflen and no-hash; generate a hash and return, later, first prioritize check performance
  # read fndef; define hashfn, with default if no _xoflen; read check
  read -rd '' fndef < <(declare -f "$fn" || { echo ">>> $0 : function not found '$fn' (677df620) <<<" >&2 ; return 1 ;}) || true
  read check < <(awk '{print $2}' < <(openssl shake256 -hex -xoflen "${_xoflen:-32}" <<<"$fndef"))
  [ "${hash:0:${#check}}" = "$check" ] && return 0 # truncate hash to check length, exit success on match
  [ "$hash" -a "$check" ] && { printf '>>>---\n%s check error: %s\n unit: %s\n  env: %s\n<<<---\n' "$FUNCNAME" "$fn" "$hash" "$check" 1>&2 ; return 1 ;}
  [ "$hash" ] || { echo "$fn $check" ; return 0 ;}
  echo ">>> $0 : internal error (677da024) <<<" >&2
  return 1
  } # vfn 677da1f9 20250107_135153; fnhash Jul 28, 2023; validfn Feb 8, 2020 sub/func.bash
# Now that vfn is defined, qualify .profile baseline functions
# against 384-bit reference hash (xoflen=48); raise help on error.
# Gather reference hash data:
#   for f in devnul stderr chkstd chkwrn logwrn chkerr logerr chktrue sfx validfn vfn ; do xoflen=48 vfn $f ; done
# then run vfn with xoflen=3 with against reference hash data, for a
# lightweight 24-bit qualification of the functions, from the reference
# hash data, ---for more frequent integrity checks, based on stronger
# reference hashes
declare -f vfn >/dev/null 2>&1 || { echo "$0 : vfn not defined (677e40bc)" 1>&2 ; _help_skel ; return 1 ;}
while IFS= read fn hash ; do xoflen=3 vfn $fn $hash || { echo "env qualify error (677e4110)" 1>&2 ; _help_skel ; break 1 ;} ; done <<EOF
devnul   0eb7cdd2bfb59cd4e2743c0c8d22db1b6b711dc5f70eafc51d841d67aeb850adb5f24f6561829a1c55d3fe9a62a89ceb
stderr   16a59abff0fb509fbc39ee763a51bd1c4aac1acbb91223f2253cb29056ba4979dc657083408c703f707065a001b8a882
chkstd   67632d96456166a36f5604c2fba3031cdbea044cdeb68ad90f3b6546c29b1e34d5349bbd3ea063b6b268cd67bc9c313f
chkwrn   3acc570671ddfd9b5c0eeca64a2c7541b4559d9c3e1edae841c2317bba84a9a55c90455b86deafaf32d592a8f48c5726
chkerr   50195549cedb329654b8cd279d5e471a536488ebfd3045b4589d05e20c0072faecf4b89566df11144369f437821a27d5
logwrn   1775beeee82daa381b314944b9a1963381c9291bbc9884ef27ce99cb762a80a7bb8f5c0d5e1c9586b6a12f15a919b150
logerr   8420e3638ccde6b2c86820d4460e059edcfcb00e2f3ba065e5270bf57e66abce058c88ea95168f3345539ea536abad79
chktrue  e21b7d3bc5b6f54282e5382999ac53cf4786ff2c77c59d70a11576abd4876b2da9bc548133c59743bcd0a4bd3db56784
vfn      1fb48802cdc5f8b8965a549bc7b893bcbeb36e609f4807aa444a94494b281b468b95d55a359333db0800f1b37ab815cc
sfx      e331cc846a809747930c117bcb20457169f181a4d09a07b0e3ebdf526ae8e2e15ad6a22f9f470152fd31b8db7bc59d6d
EOF

# fortify the shell with git alias
alias   gstatus='git status --short'
alias   gls='git ls-files'
alias   gdf='git diff --name-only'
alias gdiff='git diff --minimal -U0'
alias  gadd='git add'
alias  gcom='git commit'
alias gamend='git commit --amend --force-with-lease' # --no-edit may be prefered
alias gpush='git push'
alias gpull='git pull'
alias   gbr='git branch'
alias   gco='git checkout'
#alias  gmv='git mv' # it can get messy, do it manually
alias  glog='git log'
alias  gref='git reflog'
alias  grst='git reset HEAD'
# RESTORE FILES  #  git checkout -- {opt-file-spec}
# UNDO ADD       #  git reset       {opt-file-spec}
# SEARCH COMMITS #  git log -G'{regex}' --full-history --all
#=======================================================
# https://git-scm.com/book/en/v2/Git-Tools-Reset-Demystified
# Commit hash, at least four characters and unambiguous beginning
#
# Three Trees
#  HEAD    : Last repo commit, next parent
#  Index   : Local proposed, next repo commit
#  Working : Sandbox
#                           HEAD  Index Workdir  Safe?
#==== Repo Commit ===========================================
#  reset --soft [commit]     REF    -      -      YES
#  reset        [commit]     REF   YES     -      YES
#  reset --hard [commit]     REF   YES    YES      -
#  checkout     <commit>     HEAD  YES    YES     YES
#==== File =============================================
#  reset    [commit] <paths>  -    YES     -      YES
#  checkout [commit] <paths>  -    YES    YES      -
#=======================================================
# https://git-scm.com/docs/git-reset#_discussion
# https://git-scm.com/docs/giteveryday
# https://git-scm.com/book/en/v2/Git-Basics-Undoing-Things
#
# git status # generic command
# gstatus    # alias for git short form status of $@
gst () { # short form status of $@ (or pwd repo), sorted
  git status --short $@ | sed -e 's/^ /_/' -e 's/^\(.\) /\1_/' | sort ;}
 #git status --short $@ | awk '{s=$1; $1=""; sub(/[ ]* /,//,$2); printf "%-2s%s\n",s,$0}' | sort ;}
gsta () { # git short form status of all repos below $@ (or pwd repo), sorted
  local start=$@
  [ "$start" ] || start='.'
  find $start -name .git -type d | while IFS= read a ; do
   ( cd "${a%/*}" ; gst ) | awk  -v a="${a%/*}/./" '{printf "%-2s",$1; $1=""; $2=a$2; printf "%s\n",$0}'
   done | sort ;}
gstat () { # find uncommitted changes to all repos below $@ (or current repo), sorted by time
  # reports files with <space> in name as irregular... ("read a" doesn't evaluate quotes inserted by git)
  gsta $@ | sed 's/^...//' | while IFS= read a ; do cksh -x "$a" ; done \
    | sort -k5 | awk '{print substr($0, index($0,$6))}' ;}
gcfg () { # report all the git config and where it comes from, repo dir may be specified as arg1
  local a= b= d="$1" e="$OLDPWD" p=
  [ "$d" ] || d='.'
  [ -d "$d" ] || { chkerr "$FUNCNAME : '$d' not a dir" ; return 1 ;}
  read p < <(pwd -P)
  cd "$d" || { chkerr "$FUNCNAME : cannot cd to '$d'" ; return 1 ;}
  read b < <(git rev-parse --show-toplevel)
  git config --list | sed -e 's/=.*//' | sort -u \
    | while read a; do git config --show-origin --get $a \
      | awk -va="$a" -vb="$b" '{sub(/file:.git/,b"/.git");sub(/^file:/,"");print $1" "a"="$2}'
      done | sort
  cd "$e" ; cd "$p" # restore the working dir and the old working dir
  } # 665104f8-20240524_142150

## shell script fragments
# local infile inpath infilep
# infile="${f##*/}"                                              # infile  == basename f
# expr "$f" : ".*/" >/dev/null && inpath="${f%/*}" || inpath="." # inpath  ==  dirname f
# [[ "$f" =~ ".*/" ]] && inpath="${f%/*}" || inpath="."          # inpath  ==  dirname f
# infilep="$(cd "${inpath}" ; pwd -P)/${infile}"                 # infilep == realpath f
# name="$(sed 's/.[^.]*$//' <<<"$infile")"                       # name    == infile w/o extension
# expr "$0" : ".*/" >/dev/null && cd "${0%/*}"                   # cd dirname $0
# find -E /mnt \( -regex '/mnt(/local|/%|/bak)' -prune         \) -o -type d
# find -E /mnt \( -regex '/mnt(/local|/%|/bak)' -prune -type f \) -o -type f

# realpath "$outfile"
# printf '%s\n' "$(cd -- "$(dirname -- "$outfile")" && pwd -P)/$(basename -- "$outfile")"


# ----- timestamp primitives ----------------------------------------------

ts () { # timestamp, low resolution, human (tai vs unix seconds err)
  # ts: emit one-line timestamp summary anchored on xs (8-char hex epoch)
  # usage: ts [-t <hex> | -f <path> | <hex>]
  #   -t <hex>    explicit xs; -t prefix optional with bare hex
  #   -f <path>   xs from file mtime via stat
  # output: xs YYYYMMDD HHMMSS TZ DOW HH:MM AM/PM D MMM YYYY
  # rev: 69ffc38e 20260509 163022 PDT Sat 04:30 PM 9 May 2026
  # rev: 69df04f4 20260414 202436 PDT Tue 08:24 PM 14 Apr 2026 --- -f path arg, @date linux fix
  # rev: 698925da 20260208 161002 PST Sun 04:10 PM 8 Feb 2026
  # org: 695c0404 20260105 103340 PST Mon 10:33 AM 5 Jan 2026
  local sec= xs= dfmt= at= stfmt=
  date --version &> /dev/null && { dfmt='date -d' ;at='@' ;} \
                              || { dfmt='date -r' ;at='' ;} # gnu or bsd/darwin
  stat --version &> /dev/null && stfmt='stat -L -c %Y' \
                              || stfmt='stat -L -f %m'      # gnu or bsd/darwin
  [ "${1:-}" = -t ] && shift  # optional explicit prefix
  [ -z "${1:-}" ] && { command -v tai64n &> /dev/null && { # use tai64n
      local txr=
      read -r txr < <(tai64n <<< '')
      read -r xs  < <(awk '{gsub(/^@4[0]*/,"") ;print substr($0,1,8)}' <<< "$txr")
      read -r sec < <(printf '%d\n' "0x${xs}")
      } || { # no tai64n
      read -r sec < <(date +%s)
      printf -v xs '%08x' "$sec" ;}
    } || { [ "$1" = -f ] && { # get the mtime of a file
      [ -n "${2:-}" ] || { chkerr              "$FUNCNAME: -f requires path argument" ;return 1 ;}
      [ -L "$2" ] && [ ! -e "$2" ] && { chkerr "$FUNCNAME: dangling symlink: $2"      ;return 1 ;}
      [ -f "$2" ] || [ -d "$2" ] || { chkerr   "$FUNCNAME: not file or directory: $2" ;return 1 ;}
      read -r sec < <($stfmt "$2")
      printf -v xs '%08x' "$sec"
      } || { [[ "$1" =~ ^[0-9a-fA-F]{1,8}$ ]] || { chkerr "$FUNCNAME: expected -t <hex>, -f <path>, or 1-8 char hex" ; return 1 ;}
        read -r xs < <(tr 'A-F' 'a-f' <<< "$1")
        while [ "${#xs}" -lt 8 ] ;do xs="${xs}0" ;done
        read -r sec < <(printf '%d\n' "0x${xs}") ;} ;}
  xargs < <($dfmt "${at}${sec}" +"$xs %Y%m%d %H%M%S %Z %a %I:%M %p %e %b %Y")
  } # ts 69ffc38e

tss () { # timestamp high resolution
  # emit two-field timestamp with sub-second precision
  # usage: tss [-t <hex>] [-s <hex>] [-f <path>]
  #   -t <hex>    explicit xs (1-8 char hex, right-padded)
  #   -s <hex>    explicit ss (1-8 char hex, right-padded)
  #   -f <path>   xs from file mtime; ss = 00000000 unless -s also given
  # Options compose in any order. No args: current time via tai64n or
  # date (+%s, +%N). The canonical xs/ss source.
  # output: xs ss YYYY-MM-DD HH:MM:SS.NS DOW TZ
  # rev: 69ffc38e 12176a94 2026-05-09 16:30:12.303524500 Sat PDT
  # rev: 69891681 117f2234 PST 2026-02-08 15:04:23.293544500
  # org: 695c05da 04fa19ec 2026-01-05 10:41:20.083499500
  local xs= ss= sec= dfmt= at= stfmt=
  date --version &> /dev/null && { dfmt='date -d' ;at='@' ;} \
                              || { dfmt='date -r' ;at='' ;} # gnu or bsd/darwin
  stat --version &> /dev/null && stfmt='stat -L -c %Y' \
                              || stfmt='stat -L -f %m'      # gnu or bsd/darwin
  while [ $# -gt 0 ] ;do
    [ "$1" = -t ] && { [[ "${2:-}" =~ ^[0-9a-fA-F]{1,8}$ ]] || { chkerr "$FUNCNAME: -t expects 1-8 char hex" ;return 1 ;}
        read -r xs < <(tr 'A-F' 'a-f' <<< "$2")
        shift 2 ;continue ;}
    [ "$1" = -s ] && { [[ "${2:-}" =~ ^[0-9a-fA-F]{1,8}$ ]] || { chkerr "$FUNCNAME: -s expects 1-8 char hex" ;return 1 ;}
        read -r ss < <(tr 'A-F' 'a-f' <<< "$2")
        shift 2 ;continue ;}
    [ "$1" = -f ] && {
        [ -n "${2:-}" ] || { chkerr "$FUNCNAME: -f requires path argument"   ;return 1 ;}
        [ -L "$2" ] && [ ! -e "$2" ] && { chkerr "$FUNCNAME: dangling symlink: $2" ;return 1 ;}
        [ -f "$2" ] || [ -d "$2" ] || { chkerr "$FUNCNAME: not file or directory: $2" ;return 1 ;}
        read -r sec < <($stfmt "$2")
        printf -v xs '%08x' "$sec"
        shift 2 ;continue ;}
    chkerr "$FUNCNAME: unknown option: $1" ;return 1
    done
    # current-time fallback when neither -t nor -f set xs; preserve any -s
    [ -z "$xs" ] && { command -v tai64n &> /dev/null && { # use tai64n
        local txr= xs_now= ss_now=
        read -r txr < <(tai64n <<< '')
        read -r xs_now ss_now < <(awk '{gsub(/^@4[0]*/,"") ;print substr($0,1,8), substr($0,9,8)}' <<< "$txr")
        xs="$xs_now"
        [ -z "$ss" ] && ss="$ss_now"
      } || { # no tai64n
        local nsec=
        read -r sec nsec < <(date "+%s %N")
        printf -v xs '%08x' "$sec"
        [ -z "$ss" ] && printf -v ss '%08x' "$nsec" ;} ;}
    # right-pad xs and ss to 8 chars (eph promotion, ss resolution, mtime)
    while [ "${#xs}" -lt 8 ] ;do xs="${xs}0" ;done
    : "${ss:=00000000}"
    while [ "${#ss}" -lt 8 ] ;do ss="${ss}0" ;done
    # compose date suffix; date receives integer seconds only
    local datepart= dow= tz= nsdec=
    printf -v nsdec '%09d' "$((0x$ss))"
    read -r datepart < <($dfmt "${at}$((0x$xs))" "+%Y-%m-%d %H:%M:%S")
    read -r dow tz   < <($dfmt "${at}$((0x$xs))" "+%a %Z")
    echo "$xs $ss $datepart.$nsdec $dow $tz"
  } # tss 69ffc38e

which tmux >/dev/null 2>&1 && \
tmu () { # tmux intuitive wrapper
    [ "$1" = "-h" -o "$1" = "--help" ] && {
    echo 'List sessions, attach last, or create session 0,
  exit with signal and list remaining sessions.
  * Use "-s" or "--sessions" as arg for report of running sessions
  * Use "-a" or "--attach" to attach to most recent active session
  * Use "{name}" to create and/or attach to named session
  * Default session (no args) is "0"'
  return 0 ;}
    _active_tmu() { local a=
        tmux list-sessions -F '#{session_name} #{session_activity}' 2>/dev/null \
            | column -t | sort -k2n \
            | while IFS= read -r a ; do set $a ; echo -n "$1 " ; date -r $2 ; done \
            | awk '{printf "%8s : %s %s %s %s %s %s\n",$1,$2,$3,$4,$5,$6,$7}' ;}
    local sig= args=
    [ "$@" ] && local args=$@
    [ "$1" = "-a" -o "$1" = "--attach" -o -z "$args" ] \
        && args="$( _active_tmu | awk 'END {print $1}')"
    [ "$1" = "-s" -o "$1" = "--sessions" ] \
        && { _active_tmu ; return $? ;}
    [ "$args" ] || args=0
    tmux new -A -s $args ; sig=$?
    _active_tmu
    return $sig
    } || true # 6429e6a6 20230402 1333 Sun 2 Apr PDT

revargs () {
    local a out
    out="$1" ; shift || true
    while test $# -gt 0 ; do out="$1 $out" ; shift || true ; done
    echo "$out"
    }

kwds () { # convert stdin to unique words (at least arg1 chars) sorted on length, to stdout
  local c="$1"
  [ "$c" ] || c=1
  [ "$c" -ge 0 ] || c=0
  tr -c '[:alpha:]' ' ' \
  | tr '\ ' '\n' \
  | tr '[:upper:]' '[:lower:]' \
  | sort -ru \
  | while read w; do [ "${#w}" -ge "$c" ] && echo "${#w} ${w}" ; done \
  | sort -rn \
  | awk '{print $2}' \
  | tr '\n' '\ '
  echo
 } # kwds

cf () { #:> "cat fold" on terminal output, fold long lines on words
    [ -t 1 ] && { local c=; read c < <(tput cols); fold -s -w $c ;} || cat ;}
ct () { #:> "cat truncate" on terminal output, truncate lines to width
    [ -t 1 ] && { local c=; read c < <(tput cols);
        awk -v c="$c" 'length > c{$0=substr($0,0,c)""}1'
        } || cat;}
ctt () { #:> always truncate lines to width
        local c=; read c < <(tput cols);
        awk -v c="$c" 'length > c{$0=substr($0,0,c)""}1'
    } # ct formally cattrunc

_mksymdir () { # symlink directories named _* into {arg1}/_
  # rev 68ec2900 20251012 151736 PDT Sun 03:17 PM 12 Oct 2025
  # org 68bc9211 20250906 125705 PDT Sat 12:57 PM 6 Sep 2025
  local a= base=
  [ "$1" ] || { cat <<eof
  $FUNCNAME : symlink directories named _* into "{arg1}/_/"
  sans their leading '_' while pruning the search on them;
  previous symlinks are removed, duplicates are not symlinked
  and recorded in {arg1}/_/duplicate.err
  68ec254f 20251012 150141
eof
  return 1 ;}
  ( cdphy "$1" || { chkerr "not a directory: '$1' (687c45fe)" ; return 1 ;}
    rm -rf "_/%%" && mkdir -p "_/%%" # reset tmp directory
    cd _
    uniq -d < <(sort < <(sed -e 's|.*/|/|' -e 's|$|$|' < <(find -L .. -type d -name _\* -prune ))) \
      >./duplicate.err # record duplicates as regex for exclusion
    while IFS= read a ; do
      base=${a##*/} ; base=${base#_}
      ln -s "$a" "./%%/$base"
      touch -hr "$a" "./%%/$base"
      # filter the duplicates, and also the target directory from the find
      done < <(sed -e '/^\.\.\/_/d' < <(grep -vf ./duplicate.err < <(find -L .. -type d -name _\* -prune)))
    find ./duplicate.err -empty -exec rm {} \; # delete the error file if empty
    cd ..
    find ./_ -mindepth 1 -maxdepth 1 -type l -exec rm {} \; # remove prior symlinks
    find ./_/%% -type l -exec mv {} ./_ \;
    rm -rf ./_/%%
    find ./_ -maxdepth 1 -type l -exec readlink {} \; >>_/link.log \
      && sort -u ./_/link.log >./_/link.log~ && mv -f ./_/link.log~ ./_/link.log
  ) ;} # rev 68ec2900

_mksymdir () { # symlink directories named _* into {arg1}/_
  # rev 6aa58da0 20260912 103622 PDT Sat 10:36 AM 12 Sep 2025
  # rev 68ec2900 20251012 151736 PDT Sun 03:17 PM 12 Oct 2025
  # org 68bc9211 20250906 125705 PDT Sat 12:57 PM 6 Sep 2025
  local a= base=
  [ "$1" ] || { cat <<eof
  $FUNCNAME : symlink directories named _* into "{arg1}/_/"
  sans their leading '_' while pruning the search on them;
  previous symlinks are removed, duplicates are not symlinked
  and recorded in {arg1}/_/duplicate.err
  68ec254f 20251012 150141
eof
  return 1 ;}
  ( cdphy "$1" || { chkerr "not a directory: '$1' (687c45fe)" ; return 1 ;}
    rm -rf "_/%%" && mkdir -p "_/%%" # reset tmp directory
    cd _
    uniq -d < <(sort < <(sed -e 's|.*/|/|' -e 's|$|$|' < <(
      # First branch prunes silently, must precede the -name '_*' print branch.
      # silent prune order: path ../v, path ../0, path ../pool, dir named "_", dir named "_darcs"
      find -L .. \( -path '../v' -o -path '../0' -o -path '../pool' -o \( -type d \( -name '_' -o -name '_darcs' \) \) \) -prune \
        -o \( -type d -name '_*' -prune -print \) ))) >./duplicate.err # record duplicates as regex for exclusion
    while IFS= read a ; do
      base=${a##*/} ; base=${base#_}
      ln -s "$a" "./%%/$base"
      touch -hr "$a" "./%%/$base"
      # filter the duplicates, and also the target directory from the find
      done < <(sed -e '/^\.\.\/_/d' < <(grep -vf ./duplicate.err < <(
        find -L .. \( -path '../v' -o -path '../0' -o -path '../pool' -o \( -type d \( -name '_' -o -name '_darcs' \) \) \) -prune \
          -o \( -type d -name '_*' -prune -print \) )))
    find ./duplicate.err -empty -exec rm {} \; # delete the error file if empty
    [ -e ./duplicate.err ] && { chkwrn "Excluded duplicates:" ; local p="$(cd .. ; pwd -P)"
      sed "s=^/=  find '$p' -name =;s/\\$//" <./duplicate.err >&2 ;} ||: # help find dups...
    cd ..
    find ./_ -mindepth 1 -maxdepth 1 -type l -exec rm {} \; # remove prior symlinks
    find ./_/%% -type l -exec mv {} ./_ \;
    rm -rf ./_/%%
    find ./_ -maxdepth 1 -type l -exec readlink {} \; >>_/link.log \
      && sort -u ./_/link.log >./_/link.log~ && mv -f ./_/link.log~ ./_/link.log
  ) ;} # rev 6aa58da0

_youtube_comment_unflatten () { # convert comment text from _youtube_json2txt to ascii formatted
    # echo -e "$( yq -r . )" ... subshell, no \" and no utf
    awk '
    BEGIN {
        FS = OFS = ""
        escape["\\"] = "\\"
        escape["a"] = "\a"
        escape["b"] = "\b"
        escape["f"] = "\f"
        escape["n"] = "\n"
        escape["r"] = "\r"
        escape["t"] = "\t"
        escape["v"] = "\v"
        escape["\""] = "\""
    }
    {
        line = $0
        result = ""
        for (i = 1; i <= length(line); i++) {
            if (substr(line, i, 1) == "\\") {
                i++
                char = substr(line, i, 1)
                if (char in escape) {
                    result = result escape[char]
                } else if (char == "x") {
                    hex = substr(line, i+1, 2)
                    result = result sprintf("%c", strtonum("0x" hex))
                    i += 2
                } else if (char == "0") {
                    oct = substr(line, i, 3)
                    result = result sprintf("%c", strtonum("0" oct))
                    i += 2
                } else {
                    result = result char
                }
            } else {
                result = result substr(line, i, 1)
            }
        }
        print result
    }
    '
    } # _youtube_comment_unflatten 20230323
_youtube_comment_unflatten () { # convert comment text from _youtube_json2txt to ascii formatted
    # echo -e "$( yq -r . )" ... subshell, no \" and no utf
    yq -r 'to_entries[] | .value'
    } # _youtube_comment_unflatten 20230323




# 20201216
formfile () { # create a f2rb2mp3 command to render the file, given the input filename
    # use case:
    #
    # for a given rendered file
    #     001-Leclair_Op9-2_Flute_Sonata-E-Min^fJwnsyEtkK0.opus-t0.87-p1-c3-F-ss4795-to5790-v1db.mp3
    #
    # decompose into rendering command line for parameters
    #
    #   p=2 formfile 001-Leclair_Op9-2_Flute_Sonata-E-Min_^fJwnsyEtkK0.opus-t0.87-p1-c3-F-ss4795-to5790-v1db.mp3
    #
    #   ss=4795 to=5790 t=0.87 p=1 c=3 F=y v=1db '' p=2 c=r3 cmp=parc v=4db f2rb2mp3 '@/_^fJwnsyEtkK0.opus' 001-Leclair_Op9-2_Flute_Sonata-E-Min
    #
    # first group of parameters are taken from the filename
    # the parameters between '' and f2rb2mp3 are from the shell env
    # duplicate param settings, the last parameter provided to f2rb2mp3 wins
    # if a source file is not found, the expected path is provided
    #
    [ "$1" = "-h" -o "$1" = "--help" ] && {
        chkwrn "Usage, for args (or per line stdin) decompose"
        chkwrn "each filename into a rendering command."
        return 0 ;} || true
    local fs="$1" ; shift || true
    local verb="${verb:-devnul}"
    while [ $# -gt 0 ] ; do fs="$(printf "%s\n%s\n" "$fs" "$1")" ; shift || true ; done
    [ "$fs" ] || fs="$(cat)"
    local orig='' sortargs='' parm='' origfiles=''
    echo "$fs" | while IFS= read _fpath ; do # filepath list
        local _fname="${_fpath##*/}" # basename
        $verb2 "${_fname}"
        local ext='' id='' orig=''
        local title="${_fname%%_^*}"
        local ext="$(sed -e 's/_^[^.]*.//' -e 's/\..*//' -e 's/-.*//' <<<"_^${_fname##*_^}")" # expect _^ to proceed id, followed by dot orig ext,
            # parm and transcoded extension, do the right thing on no parm or no transcoded extension (_^id.ext[-parm][.ext]$)
        local id="$(sed "s/\.${ext}.*//" <<<"${_fname##*_^}")"                  # id between "_^" and ".{ext}"
        local path ; expr "$_fpath" : ".*/" >/dev/null && path="${_fpath%/*}" || path="." # dirname input file
                            origfiles="$(find $(find "$path"    -name \@) -maxdepth 1 -type f -name \*${id}\* 2>/dev/null | head -n1 )" # search @ directories
      # [ "$origfiles" ] || origfiles="$(find $(find "$path/.." -name \@) -maxdepth 1 -type f -name \*${id}\* 2>/dev/null | head -n1 )" # search more @ directories
      # local origfiles="$(find $(find "$path" "$path/.." -name \@) -maxdepth 1 -type f -name \*${id}\* 2>/dev/null )" # search nearby @ directories
        # first inode found is usually the best choice OR set expected path in quote, as reference
        [ "$origfiles" ] && orig="$(awk 'NR==1' <<<"${origfiles}")" || orig="'@/_^${id}.${ext}'"
        # decode f2rb2mp3 arguments
        local args="$(sed -E -e "
            s/.*\.${ext}//
            s/.mp3$//
            s/-(ckb|hrn|cps|par)/ cmp=\1/
            s/-(bhz|chz)/ f=\1/
            s/-rev/ rev=y/
            s/-ss/ ss=/
            s/-to/ to=/
            s/-r3/ c=r3/
            s/-t/ t=/
            s/-p/ p=/
            s/-f/ f=/
            s/-F/ F=y/
            s/-cf/ cf=y/
            s/-c/ c=/
            s/-v/ v=/
            s/-ln//
            s/-off/ off=/
            s/-tp/ tp=/
            s/-lra/ lra=/
            s/-i/ i=/
            " <<<"_^${_fname##*_^}" | tr ' ' '\n')"
        local sortargs=''
        for parm in ss= to= t= p= f= c= F= CF= off= tp= lra= i= cmp= v= ; do
            sortargs="$sortargs $(grep "^$parm" <<<"$args")"
            done
        sortargs="$(tr ' ' '\n' <<<"$sortargs" | sed '/^$/d')" # one arg per line
        # filename parsing phase complete
        # for output
        # print parm from filename
        # also print known parm from env if it is different than filename parm
        # result parsed and env parameters printed if different, last (env) parm wins
        args=' '
        [ "$ss"  ] && { grep "ss=$ss"   >/dev/null <<<"$sortargs" || args="$args ss=$ss"    ;}
        [ "$to"  ] && { grep "to=$to"   >/dev/null <<<"$sortargs" || args="$args to=$to "   ;}
        [ "$t"   ] && { grep "t=$t"     >/dev/null <<<"$sortargs" || args="$args t=$t "     ;}
        [ "$p"   ] && { grep "p=$p"     >/dev/null <<<"$sortargs" || args="$args p=$p "     ;}
        [ "$f"   ] && { grep "f=$f"     >/dev/null <<<"$sortargs" || args="$args f=$f "     ;}
        [ "$c"   ] && { grep "c=$c"     >/dev/null <<<"$sortargs" || args="$args c=$c "     ;}
        [ "$F"   ] && { grep "F=$F"     >/dev/null <<<"$sortargs" || args="$args F=$F "     ;}
        [ "$CF"  ] && { grep "CF=$CF"   >/dev/null <<<"$sortargs" || args="$args CF=$CF "   ;}
        [ "$off" ] && { grep "off=$off" >/dev/null <<<"$sortargs" || args="$args off=$off " ;}
        [ "$tp"  ] && { grep "tp=$tp"   >/dev/null <<<"$sortargs" || args="$args tp=$tp "   ;}
        [ "$lra" ] && { grep "lra=$lra" >/dev/null <<<"$sortargs" || args="$args lra=$lra " ;}
        [ "$i"   ] && { grep "i=$i"     >/dev/null <<<"$sortargs" || args="$args i=$i "     ;}
        [ "$cmp" ] && { grep "cmp=$cmp" >/dev/null <<<"$sortargs" || args="$args cmp=$cmp " ;}
        [ "$v"   ] && { grep "v=$v"     >/dev/null <<<"$sortargs" || args="$args v=$v "     ;}
        # expr "$v" : ".* v=$v " >/dev/null # ...
        args="$(tr ' ' '\n' <<<"$args" | sed '/^$/d' )"
        for parm in ss= to= t= p= f= c= F= CF= off= tp= lra= i= cmp= v= ; do
            sortargs="$sortargs $(grep "^$parm" <<<"$args")"
            done
        grep 'ss=' <<<"$sortargs" >/dev/null || sortargs="ss=0 $sortargs"
        sortargs=$(tr '\n' ' ' <<<${sortargs} \
            | sed -e '
                s/^ [ ]*//
                s/ [ ]*/ /g
                s/ [ ]*$//
                ' ) # <<< with no quotes removes the \n
        echo "$sortargs f2rb2mp3 $orig $title"
        done # a (filelist)
    } # formfile 64d36229 20230809

formfilestats () { # accept dir(s) as args, report unique formfile time and pitch stats from @ dir/*mp3
  find $@ -maxdepth 1 -type f -name \*mp3 -not -name 0\* -not -name \*y \
    | sed -E -e "
      # for now delete volumes with old filename formats
      /5d50-kindle-class/d
      /5fb3-deja-muse/d
      # flatten to time and pitch parameters
      s/.*_\^[^.]*[^-]*-/-/
      s/.mp3$//
      s/-(ckb|hrn|cps|par)/ cmp=\1/
      s/-(bhz|chz)/ f=\1/
      s/-rev/ rev=y/
      s/-ss/ ss=/
      s/-to/ to=/
      s/-t/ t=/
      s/-p/ p=/
      s/-f/ f=/
      s/-F/ F=y/
      s/-cf/ cf=y/
      s/-r3/ c=r3/
      s/-c/ c=/
      s/-v/ v=/
      s/-ln//
      s/-off/ off=/
      s/-tp/ tp=/
      s/-lra/ lra=/
      s/-i/ i=/
      # squash to tempo and pitch parameters
      s/[ ](cmp|rev|ss|to|F|cf|c|v|off|tp|lra|i)=[^ ]*/ /g
      /^$/d
      # fixup odd case
      /t=/!s/^/t=1 /
      /p=/!s/ f/ p=0 f/
      /p=/!s/$/ p=0/
    " \
    | column -t \
    | sort -n -t '=' -k 2 | uniq -c # sort result and count uniq
  } # formfilestats 61ef60e8-20220124_183054

# export c=100 ; rm -rf png/* ; for a in *Couperin-kbd*mp3 ; do b=$(sed -e 's/.*,//' <<<$a) ; echo $b ; done | sort | while read b ; do a=$(ls *$b) ; c=$(( ++c )) ; sox $a -n remix - trim 0 =3 -3 spectrogram -o png/${c},${a}.png ; echo -n .  ; done

  # cd $link ;
 # rm -rf tmp/png && mkdir -p tmp/png
 # { export c=100 ; while read a ; do c=$(( ++c )) ; sox $a -n spectrogram -d 5 --o tmp/png/${c},${a}.png ; tmp/png/${c},${a}.png ; done }

# export x=$(xs) ; find . -maxdepth 1 -name \*y4DCSsWXAog\*mp3 | sort -k2 -t'^' -V | { export b=100 ; while read a ; do b=$(( ++b )) ; sox $a -n spectrogram -d 5 -o tmp/png/${x}-${b},${a#./}.png ; echo "tmp/png/${x}-${b},${a#./}.png" ; done } | while read a ; do echo $a ; qffplay -hide_banner -loglevel error -top 52 $a || break 1 ; done
# read xs < <(printf '%x\n' $EPOCHSECONDS) ; find . -maxdepth 1 -name \*y4DCSsWXAog\*mp3 | sort -k2 -t'^' -V | { while read a ; do sox $a -n spectrogram -d 5 -o tmp/png/${x},${a#./}.png ; echo "tmp/png/${x},${a#./}.png" ; done } | while read a ; do b=${a%.png} ; echo ${b#*,} ; ffplay -hide_banner -loglevel error -top 52 $a || break 1 ; done

formfilespec () { # visual review of {link} audio heads/tails
 cd $link
  # | awk '{a[i++]=$0} END {for (j=i-1; j>=0;) print a[j--] }' \
 # rev: 68f662cd 20251020 092643 PDT
 local count= last= id= track=0
 [[ "$1" =~ ^[0-9]+$ ]] && count=$1 || count=10
 export verb=chkwrn count track
 sed 's/.*_^//;s/\..*//' < <(ls *mp3) | sort -u | head -n $count | tail \
  | { while read a ; do
    find . -maxdepth 1 -name "*${a}*mp3" | sort -t'^' -k2 -V ; done ;} \
  | while read a ; do
    read id < <(sed 's/.*_^//;s/\..*//' <<<"$a")
    [ "$last" ] || last="$id"
    [ "$id" = "$last" ] && track=$((++track)) || { count=$((++count)) track=1 last="$id";}
    sox $a -n spectrogram -d 160000s -o tmp/png/${a#./}.png &
    sox $a -n spectrogram -S -7.5 -o tmp/png/${a#./}-.png
    find . -maxdepth 1 -name "*${id}*mp3" | sort -t"^" -k2 -V | cat -n
    echo "$track/$count ($id)"
    formfile $a
    ffplay -hide_banner -loglevel error -top 52 tmp/png/${a#./}.png || break 1
    ffplay -hide_banner -loglevel error -top 52 tmp/png/${a#./}-.png || break 1
    done
  }

formfile_spec_select () { # arg1=dir, arg2=id_offset (how many to skip)
 local dir="${1:-.}" offset="${2:-0}" count=10
 cd "$dir" || return 1
 sed 's/.*_^//;s/\..*//' < <(ls *mp3 2>/dev/null) | sort -u \
  | tail -n +$((offset + 1)) | head -n $count \
  | { while read id ; do
      find . -maxdepth 1 -name "*${id}*mp3" | sort -t'^' -k2 -V
    done ; }
}

formfile_render () { # stdin or args: file paths for spectrogram rendering
 local files=() d= id= last= track=0 count=0
 # accept stdin or args
 [ $# -gt 0 ] && { files=("$@") ;} || mapfile -t files
 export verb=chkwrn pc="$HOME/%/png-cues" count track
 mkdir -p "$pc"
 for a in "${files[@]}" ; do
   read id < <(sed 's/.*_^//;s/\..*//' <<<"$a")
   [ "$last" ] || last="$id"
   [ "$id" = "$last" ] && track=$((++track)) || { count=$((++count)) ; track=1 ; last="$id" ;}
   sox "$a" -n spectrogram -d 160000s -o "$pc/${a##*/}-a.png" &
   sox "$a" -n spectrogram -S -7.5    -o "$pc/${a##*/}-b.png"
   [[ "$a" =~ ".*/" ]] && d="${a%/*}" || d="." # dirname a
   find "$d" -maxdepth 1 -name "*${id}*mp3" || break 1 | sort -t"^" -k2 -V || break 1 | cat -n
   echo "$track/$count ($id)"
   formfile "$a"
   ffplay -hide_banner -loglevel error -top 52 "$pc/${a##*/}-a.png" || break 1
   ffplay -hide_banner -loglevel error -top 52 "$pc/${a##*/}-b.png" || break 1
 done
}

# find -E ../640e-bside70/ -type f -regex '.*\.(m4a$|mp3$|opus$)' | awk 'BEGIN{srand()} {a[NR]=$0} END{for(i=NR;i>1;i--){j=int(rand()*(i))+1; t=a[j]; a[j]=a[i]; a[i]=t} for(i=1;i<=NR;i++) print a[i]}' | playff



numlist() { # comma sequence aware file renaming utility with base 32 index and major character retention
  # so that when combined with another list, the result is interlaced with major sequence retained.
  # rev 6769b365-20241223_110043
  # Accept files as args OR stdin (one file per line), only act on regular files, squash leading "./";
  # Expect filenames to start with sequence characters (base 32 chars, followed by ",");
  # Retain the sequence and major sequence character, regenerate filenames with base 32 sequence index;
  # Bump up the sequence major value by "$numlistbump" if set (integer);
  # Prepend output filenames with "$numlist" string, if set;
  # Initialize base 32 comma sequence, with 0 major, for input files that have no comma sequence;
  # For name changes, without collisions, generate mv commands for review or "| sh"
  local fs='' f='' major_char='' new_major='' seq_num=0 B32_CHARS
  read B32_CHARS < <(tr -d '\n' < <(for a in {0..31} ; do base 32 $a ; done)) # 0123456789abcdefghjkmnpqrstuvxyz
  [ "$B32_CHARS" ] || chkerr "$FUNCNAME : empty B32_CHARS, base issue (6768d182)"
  [[ -z "$numlistbump" || "$numlistbump" =~ ^-?[[:digit:]]+$ ]] || {
    chkerr "$FUNCNAME : env numlistbump must be null or an integer (6768d4f4)" ; return 1 ;}
  bump_table() { # translate major_car from $B32_CHARS with $numlistbump
    local input_char="$1" offset="$2"
    [[ "$offset" =~ ^-?[[:digit:]]+$ ]] || return 1
    local i=0 ; while ((i < ${#B32_CHARS})); do [[ "${B32_CHARS:$i:1}" == "$input_char" ]] && break ; ((i++)) ; done
    local new_pos=$(( (i + offset) % 32 )) ; ((new_pos < 0)) && new_pos=$((new_pos + 32)) || true
    printf "%s" "${B32_CHARS:$new_pos:1}" ;}
  while [ $# -gt 0 ]; do fs+="$1"$'\n' ; shift ; done ; [ -z "$fs" ] && read -d '' fs || true
  while read -r f; do
    [ -f "$f" ] || continue
    [[ "$f" =~ ^[$B32_CHARS]+, ]] && { major_char="${f:0:1}"
    [ -n "$numlistbump" ] && { new_major=$(bump_table "$major_char" "$numlistbump")
      } || new_major="$major_char"
    seq_num=$((seq_num + 1))
    read seq_num32 < <(awk '{printf "%02s",$0}' < <(base 32 $seq_num))
    new_name="${numlist:-}${new_major}${seq_num32},${f#*,}"
    [ "$f" = "$new_name" ] || [ -e "$new_name" ] || echo "mv '$f' '$new_name'" ;}
    done <<< "$fs"
  seq_num=0
  while read -r f; do
    [[ $f =~ ^[$B32_CHARS]+, ]] && continue
    [ -f "${f#./}" ] || continue
    seq_num=$((seq_num + 1))
    read seq_num32 < <(awk '{printf "%02s",$0}' < <(base 32 $seq_num))
    new_name="${numlist:-}0${seq_num32},${f}"
    [ "$f" = "$new_name" ] || [ -e "$new_name" ] || echo "mv '$f' '$new_name'"
    done <<< "$fs"
  } # numlist 632ca5d3-20220922_111329 # 07/10/21


numlistdst () { # distribute filenames across base 32 major (alnum lower sans 'ilow')
    # in the future accept distribution major range (start/stop for the distribution)
    local f fs fss
    while [ $# -gt 0 ] ; do fs="$(printf "%s\n%s\n" "$fs" "$1")" ; shift ; done
    [ "$fs" ] || fs="$(cat)"
    fs="$(sed 's/^\.\///' <<<"$fs" | while IFS= read f ; do [ -f "${f%%/*}" ] && echo "${f%%/*}" || true ; done)"
    m=$(dc -e "8 k 31 $(awk 'END{print NR}' <<<"$fs") / p") # 0-31 * NR, for major, does not overflow major
    awk '{printf "%s %s\n",$0,NR}' <<<"$fs" \
        | while IFS= read a ; do set $a
            b=$(sed 's/^[0123456789abcdefghjkmnpqrstuvxyz]*,//' <<<"$1") # remove any sequence from the destination base
            # then make sequence in base 32, with distributed major
            printf "%s %s%02s,%s\n" "$1" "$(base 32 $(dc -e "$2 $m * p" | awk '{printf "%.0f\n",$1}') )" "$(base 32 $2)" "$b"
            done \
        | while IFS= read a ; do set $a # {orig} {dist-major}{seq},{name}
            local src="$1" dst="$2"
            [ "$src" = "$dst" ] || [ -e "$dst" ] && chkwrn "$FUNCNAME collision : $dst (6542c540)" || echo "mv \"$src\" \"$dst\"";
            done
    } # numlistdst 60fe5d7a-20210726_000000

mp3range () { # mp3 listing limiter
    # of regex arg1 start pass through,
    # to regex arg2 stop (or null) end
    # from within each remaining args
    # or current dir if no remaining args.
    #
    # file fullpath of two directories, sorted by filepath...
    # mp3range 2 3  ../ . | ckstat | sort -k6 | awk '{print $6}'
    #
    local start="$1" stop="$2" dirs= a= opwd="$PWD" prefix=
    local verb="${verb:=devnul}"
    $verb for expr "${stop}" : "${start}"
    [ "$stop" ] && { expr "${stop}" : "${start}" >/dev/null \
            && chkwrn "$FUNCNAME : unintended consequences : $start $stop"
        stop="/^${stop}/" ;} \
        || stop="0"
    start="/^${start}/"
    #chkwrn for awk \"${start},${stop}\"
    shift 2 || shift || true # shift 2 fails if $# = 1, so "shift 2 without err signal" in all cases...
    #chkwrn "#$# @=$@"
    [ $# -gt 0 ] && { dirs="$1" ; shift || true ;}
    while [ $# -gt 0 ] ; do dirs="$(printf "%s\n%s\n" "$dirs" "$1")" ; shift ; done
    [ "$dirs" ] || dirs="$PWD"
    #$verb pwd=$PWD dirs=$dirs
    #echo "$dirs"     | sed '/^$/d' | while IFS= read a; do ${verb} "ead $a" ; done
    echo "$dirs" | sed -e '/^$/d' | while IFS= read a; do
        # subshell to preserve $OLDPWD on break
        ( [ -d "$a" ] && {
            cd "$a"
            [ "$a" = "$opwd" ] && prefix="" || prefix="$PWD/"
            # drop and warn about filenames with '%' in them??
            ls | awk ${start},${stop} | sed -e '/.mp3$/!d' -e "s%^%$prefix%"
            } || chkwrn "not a dir with mp3 files : '$a'" ) # subshell for $OLDPWD
        done
    } # mp3range 20220803

mp3range () { # mp3 listing limiter
    # of regex arg1 start pass through,
    # to regex arg2 stop (or null) end
    # from within each remaining args
    # or current dir if no remaining args.
    #
    # file fullpath of two directories, sorted by filepath...
    # mp3range 2 3 ../ . | cksh -x | sort -k6 | awk '{print $6}'
    #
    local start="$1" stop="$2" dirs= a= opwd="$PWD" prefix= mp3range_file="$HOME/0/v/mp3range"
    mkdir -p "${mp3range_file%/*}";
    local verb="${verb:=devnul}"
    $verb2 for expr "${stop}" : "${start}"
    [ "$stop" ] && { expr "${stop}" : "${start}" >/dev/null \
            && chkwrn "$FUNCNAME : unintended consequences : $start $stop (6542c510)"
        stop="/^${stop}/" ;} \
        || stop="0"
    start="/^${start}/"
    #chkwrn for awk \"${start},${stop}\"
    shift 2 || shift || true # shift 2 fails if $# = 1, so "shift 2 without err signal" in all cases...
    #chkwrn "#$# @=$@"
    [ $# -gt 0 ] && { dirs="$1" ; shift || true ;}
    while [ $# -gt 0 ] ; do dirs="$(printf "%s\n%s\n" "$dirs" "$1")" ; shift ; done
    [ "$dirs" ] || dirs="$PWD"
    #$verb pwd=$PWD dirs=$dirs
    #echo "$dirs"     | sed '/^$/d' | while IFS= read a; do ${verb} "ead $a" ; done
    echo "$dirs" | sed -e '/^$/d' | while IFS= read a; do
        # subshell to preserve $OLDPWD on break
        ( [ -d "$a" ] && {
            cd "$a"
            [ "$a" = "$opwd" ] && prefix="" || prefix="$PWD/"
            # drop and warn about filenames with '%' in them??
            ls | awk ${start},${stop} | sed -e '/.mp3$/!d' -e "s%^%$prefix%" | tee "$mp3range_file"
            } || chkwrn "not a dir with mp3 files : '$a' (6542c455)" ) # subshell for $OLDPWD
        done
    } # mp3range 62ea1cfa-20220803_000000

aplayff () { playff < <(mp3atime "$1") ;} # 658238f5
aplayffr () { playffr < <(mp3atime "$1") ;} # 658238ef
mp3atime () { # list mp3 in dir (arg1) by atime, sans 0*mp3 and y*mp3
    local a="$1" mp3atime_file="$HOME/0/v/mp3atime"
    mkdir -p "${mp3atime_file%/*}";
    [ -d "$a" ] || { devnul "$FUNCNAME : arg1 not a dir '$a' using '$link' (6581e36c)" ; a="$link" ;}
    [ -d "$a" ] || { chkerr "$FUNCNAME : not a dir '$a' (6581e360)" ; return 1 ;}
    ls -rtu $(find "$a" -maxdepth 1 -type f -name \*mp3 \! -name 0\* \! -name y\* ) | tee "$mp3atime_file"
    } # mp3atime 6581e2a0-20231219_103606

alexplayff () { playff < <(mp3atimelex "$1") ;} # 658238e3
alexplayffr () { playffr < <(mp3atimelex "$1") ;} # 658238d7
mp3atimelex () { # list mp3 in dir (arg1) by lex, starting from oldest atime, sans 0* and y*
    local aoldest= mark= dir= mp3atimelex_file="$HOME/0/v/mp3atimelex"
    mkdir -p "${mp3atimelex_file%/*}"
    read aoldest < <(head -n1 < <(mp3atime "$1"))
    dir="${aoldest%/*}"
    mark="${aoldest##*/}" ; mark="${mark%,*}" # always reduce mark to seq data (least mark data contain regex data)
    # put a mark in the file list, sort, check for and skip the mark (next),
    # buffer the lines before the mark (!p), #print lines after (p),
    # print buffer (END); fixup so the list is fullpath sans (0|y) files
    ( cd "$dir"; echo "./$mark"; find . -mindepth 1 -maxdepth 1 -name \*mp3 ) \
        | sort | awk -v mark="$mark" '
            $0 ~ "./"mark && !p {p=1;next}
                              p {print}
                             !p {b=b $0 ORS}
                            END {print b}' \
        | sed -e '/^$/d' -e 's=./==' -e '/^0/d' -e '/^y/d' -e "s:^:${dir}/:" \
        | tee "$mp3atimelex_file"
    } # mp3atimeplayff 6581ff2d-20231219_123755

playffr () { # for files (args or stdin), continuously repeat invocations of ffplay, without display
    local playff_file="$HOME/0/v/playff"
    local playff_vol_file="${playff_file}_vol" vol='' f='' fs=''
    [ "$1" = '-v' -a $# -ge 2 ] && { vol="$2"; shift 2 ;}
    [ "$vol" ] || vol="$(< "$playff_vol_file")"
    [ "$vol" -a "$vol" -eq "$vol" ] || { chkwrn "$FUNCNAME : invalid volume '$vol' using '88' (6546998d)"; vol=88 ;}
    mkdir -p "${playff_file%/*}"
    cat >"$playff_vol_file" <<<"$vol"
    [ $# -gt 0 ] && { fs="$1" ; shift ;}
    while [ $# -gt 0 ] ; do fs="$(printf "%s\n%s\n" "$fs" "$1")" ; shift ; done
    [ "$fs" ] || fs="$(cat)"
    # while :; do ...TODO identify/resolve inability to ctrl-c when nput has no valid file
    while IFS= read f; do
      [ -f "$f" ] && { tput bold ; chktrue "$f" ; tput sgr0
        echo "$f $PWD" >"$playff_file" # store PWD, least $f is relative
        vol="$(< "$playff_vol_file")" # read per song...
        echo " "$(hms2sec $(ffprobe -hide_banner  -loglevel info "$f" 2>&1 | sed -e '/Duration/!d' -e 's/,.*//' -e 's/.* //')) sec, vol $vol
        touch -a "$f" # since mac does not update atime, cf APFS_FEATURE_STRICTATIME
        ffplay -hide_banner -stats -autoexit -loglevel error -nodisp -volume $vol "$f" || return 1
        } || { chkwrn "$FUNCNAME : not a file : '$f' (6542c3b8)" ; sleep 2 ;}
      done <<<"$fs"
    } # playffr 6542c3b7-20231101_143125

playff () { # for files (args or stdin), invoke ffplay with display
    local playff_file="$HOME/0/v/playff"
    local playff_vol_file="${playff_file}_vol" vol='' f='' fs=''
    [ "$1" = '-v' -a $# -ge 2 ] && { vol="$2"; shift 2 ;}
    [ "$vol" ] || vol="$(< "$playff_vol_file")"
    [ "$vol" -a "$vol" -eq "$vol" ] || { chkwrn "$FUNCNAME : invalid volume '$vol' using '88' (65468ec9)"; vol=88 ;}
    mkdir -p "${playff_file%/*}"
    cat >"$playff_vol_file" <<<"$vol"
    [ $# -gt 0 ] && { fs="$1" ; shift ;}
    while [ $# -gt 0 ] ; do fs="$(printf "%s\n%s\n" "$fs" "$1")" ; shift ; done
    [ "$fs" ] || fs="$(cat)"
    while IFS= read f; do
      [ -f "$f" ] && { tput bold ; chktrue "$f" ; tput sgr0
        echo "$f $PWD" >"$playff_file" # store PWD, least $f is relative
        vol="$(< "$playff_vol_file")" # read per song...
        echo " "$(hms2sec $(ffprobe -hide_banner  -loglevel info "$f" 2>&1 | sed -e '/Duration/!d' -e 's/,.*//' -e 's/.* //')) sec, vol $vol
        touch -a "$f" # since mac does not update atime, cf APFS_FEATURE_STRICTATIME
        ffplay -hide_banner -stats -autoexit -loglevel error -top 52 -x 1088 -y 280 -volume $vol "$f" || return 1
        } || { chkwrn "$FUNCNAME : not a file : '$f' (6542c3b6)" ; sleep 2 ;}
      done <<<"$fs"
    } # playff 6542c3b5-20231101_143123

playffrends () { # review mp3 and prepare to re-transcode
    # accept stdin mp3 filenames
    # read cmd (prompt current file)
    # on cmd
    #   space) play current beg and end
    #   b) play current beg
    #   B) read bc expression, edit 'ss=' value, f, transcode beg, play beg
    #   E) read bc expression, edit 'to=' value, invoke b
    #   e) play current end
    #   n) advance next file
    #   t) transcode beg and end (sans time/pitch)
    #   f) formfile orig, and formfile with edits
    #   number) set v*4 seconds
    #   # presence, compression, delay,
    # universal quality of quality, regardless of genera is an
    # indication by time/pitch of fourthcoming time/pitch.
    # this quality can be masked and unmasked by normalizing,
    # compression and time/pitch shifting.
    true
    }
playffend () { # Play the ending of files (args or stdin), always "no display"
    # -v or -volume to set volume, default is 100
    # and touch since mac does not update atime, cf APFS_FEATURE_STRICTATIME
    # https://developer.apple.com/support/downloads/Apple-File-System-Reference.pdf#page=67&zoom=auto,-62,145
    # typical invoke for review of recent file endings
    # find . -maxdepth 1 -name \*mp3 -mtime +1 -mtime -40 -atime +1 | sort | playffend
    local playff_file="$HOME/0/v/playff"
    local playff_vol_file="${playff_file}_vol" vol='' f='' fs='' end=''
    [ "$1" = '-v' -a $# -ge 2 ] && { vol="$2"; shift 2 ;}
    [ "$vol" ] || vol="$(< "$playff_vol_file")"
    [ "$vol" -a "$vol" -eq "$vol" ] || { chkwrn "$FUNCNAME : invalid volume '$vol' using '88' (65468ec9)"; vol=88 ;}
    mkdir -p "${playff_file%/*}"
    cat >"$playff_vol_file" <<<"$vol"
    [ $# -gt 0 ] && { fs="$1" ; shift ;}
    while [ $# -gt 0 ] ; do fs="$(printf "%s\n%s\n" "$fs" "$1")" ; shift ; done
    [ "$fs" ] || fs="$(cat)"
    echo "$fs" | while IFS= read f; do
        [ -f "$f" ] && { tput bold ; chktrue "$f" ; tput sgr0
            vol="$(< "$playff_vol_file")" # read per song...
            end=$( dc -e "$(hms2sec $(ffprobe -hide_banner -loglevel info "$f" 2>&1 | sed -e '/Duration/!d' -e 's/,.*//' -e 's/.* //')) 25 - p" )
            chktrue probsec $(hms2sec $(ffprobe -hide_banner -loglevel info "$f" 2>&1 | sed -e '/Duration/!d' -e 's/,.*//' -e 's/.* //')) vol: $vol;
            echo "$f $PWD" >"$playff_file" & # store PWD, least $f is relative
            touch -a "$f"
            chkwrn formfile "$f"
            chktrue "ffplay -t  10    -hide_banner -stats -autoexit -loglevel error -top 52 -x 1088 -y 280 -volume $vol '$f'";
            chktrue "ffplay -ss $end  -hide_banner -stats -autoexit -loglevel error -top 52 -x 1088 -y 280 -volume $vol '$f'";
                     ffplay -t  10    -hide_banner -stats -autoexit -loglevel error -top 52 -x 1088 -y 280 -volume $vol "$f" || return 1
                     ffplay -ss $end  -hide_banner -stats -autoexit -loglevel error -top 52 -x 1088 -y 280 -volume $vol "$f" || return 1
#                    ffplay -ss $end  -hide_banner -stats -autoexit -loglevel error -nodisp                -volume $vol "$f" || return 1
        } || chkwrn "$0 : not a file : '$_file' (6542c40a)";
    done
} # playffend 64d51e6d-20230810_102907

probeff () { # use ffprobe to extract duration of files (args OR stdin filename per line)
    local f fs
    [ $# -gt 0 ] && { fs="$1" ; shift ; while [ $# -gt 0 ] ; do read -d '' fs < <(printf "%s\n%s\n" "$fs" "$1") || true ; shift ; done ;}
    [ "$fs" ] || { read -d '' fs < <(cat) || true ;}
    echo "$fs" | while IFS= read f; do
        local inpath infile="${f##*/}" # basename
        expr "$f" : ".*/" >/dev/null && inpath="${f%/*}" || inpath="." # input dirname
        local infilep ; read infilep < <(tr -d '\n' <( cd "${inpath}" ; pwd -P ; echo "/${infile}" )) || true # full filepath
        [ -f "$infilep" ] && {
            read -d '' d < <(
                sed -e '/Duration: N\/A, /d' -e '/Duration/!d' -e 's/,.*//' -e 's/.* //' < <(
                ffprobe -hide_banner -loglevel info "$infilep" 2>&1 )) || true
            [ "$d" ] && echo "$d $infilep" || true
        } || { chkwrn "$FUNCNAME : not a file '$infilep' (666f48ec)" ;}
        done
    } # probeff 628322e1-20220516_212143

rotatefile () { #P> keep at least n backups, and delete files older than m seconds
    local a= use="$FUNCNAME {file}"'
        Keep at least {rotatefile_keep} files
        remove backups older than {rotatefile_secs}
        and move file {arg1} to {arg1}-{0x mtime}
        default 18 days = 60 seconds per minute * 60 per hour * 24
        rotatefile_secs="$((18 * 60 * 60 * 24 ))" rotatefile_keep="7"'
    declare -f chkerr >/dev/null 2>&1  || { echo "$FUNCNAME : chkerr unavailable (630bacd0)" 1>&2 ; return 1 ;}
    declare -f validfn >/dev/null 2>&1 || { echo "$FUNCNAME : validfn unavailable (630c4002)" 1>&2 ; return 1 ;}
    declare -f vfn >/dev/null 2>&1     || { echo "$FUNCNAME : vfn unavailable (693f5dcf)" 1>&2 ; return 1 ;}
    vfn cksh 41b8f3f40c3f54424276e8611c6b4fce634d3a064c0e9dbb4b96d48eccb8f976 || { chkerr "$FUNCNAME : unexpected vfn cksh (693f5e2a)" ; return 1 ;}
    which tai64n >/dev/null            || { chkerr "$FUNCNAME : tai64n not in path (630bb522)" ; return 1 ;}
    xs () { sed -e 's/^@4[0]*//' -e 's/.\{9\}$//' < <(tai64n <<<'') ;}
    term_pleft () { local str= char='-'
        { [ $# -gt 0 ] && echo "$*" || cat ;} \
          | while IFS= read str; do [ -t 1 ] && {
                local cols="$(( $(tput cols) - ${#str} - 4 ))";
                printf "%s" "$char$char $str "
                printf "%*s\n" "$cols" '' | tr ' ' "$char";
                } || true
            done ;}
    local f="$1"
    test "$f" || { chkerr "$FUNCNAME : no file (arg1) (630c469e)" ; $FUNCNAME --help ; return 1 ;}
    test "$f" = "-?" -o "$f" = "-h" -o "$f" = "--help" && { sed 's/^[    ]*//' <<<"$use" | term_pleft ; return 0 ;}
    test -f "$f" || { chkerr "$FUNCNAME : not a file '$f' (630b96a3)" ; $FUNCNAME --help ; return 1 ;}
    test "$rotatefile_secs" || local rotatefile_secs="$((18 * 60 * 60 * 24 ))"
    test "$rotatefile_keep" || local rotatefile_keep="7"
    test "$rotatefile_secs" -ge 0 || { chkerr "$FUNCNAME : {rotatefile_secs} not an integer '$rotatefile_secs' (630b9a9f)" ; return 1 ;}
    test "$rotatefile_keep" -ge 0 || { chkerr "$FUNCNAME : {rotatefile_keep} not an integer '$rotatefile_keep' (630b9ac3)" ; return 1 ;}
    local infile inpath infilep
    infile="${f##*/}"                                              # infile  == basename f
    expr "$f" : ".*/" >/dev/null && inpath="${f%/*}" || inpath="." # inpath  ==  dirname f
    infilep="$(cd "${inpath}" ; pwd -P)/${infile}"                 # infilep == realpath f
    local xs="$(xs)"
    find "$inpath" -mindepth 1 -maxdepth 1 -type f -name "${infile}-*" -regex ".*/${infile}-[[:xdigit:]]\{8\}$" \
        | sort | sed -n -e :a -e "\$q;N;2,${rotatefile_keep}ba" -e 'P;D' \
        | while IFS= read f ; do
            expr "$(( 0x$xs - 0x$(ckstat "$f" | awk '{print $5}') ))" '>' "$rotatefile_secs" >/dev/null && rm -f "$f" || true
            done
    mv "$f" "${f}-$(cksh -x "$f" | awk '{print $5}')"
    }

spin1 () { # '.oO@Oo+~:"`   '
    [ "$1" = "0" ] && printf "\010" && return 0
    [ "$1" ]     && local _spin1="$1"              && local _spin1_len="${#_spin1}"
    [ "$_spin1" ] || local _spin1='_./-|-\+/-|-\ ' && local _spin1_len="${#_spin1}"
    [ "$_spin1_n" ] || _spin1_n=1
    local _spin1_p=$(( _spin1_n % _spin1_len ))
    printf "\010%s" "${_spin1:_spin1_p:1}"
    _spin1_n=$((++_spin1_n))
    }

spin2 () { # '.oO@Oo+~:"`   '
    [ "$1" = "0" ] && printf "\010" 1>&2 && return 0
    [ "$1" ]     && local _spin2="$1"              && local _spin2_len="${#_spin2}"
    [ "$_spin2" ] || local _spin2='_./-|-\+/-|-\ ' && local _spin2_len="${#_spin2}"
    [ "$_spin2_n" ] || _spin2_n=1
    local _spin2_p=$(( _spin2_n % _spin2_len ))
    printf "\010%s" "${_spin2:_spin2_p:1}" 1>&2
    _spin2_n=$((++_spin2_n))
    }

# 20221013 6348728e
base () { # convert {decimal} arg2 to {base} arg1
    # digs = string.digits + string.ascii_letters
    # digs = "0123456789abcdefghijklmnpqrstuvwxyz"
    # shift out characters "ilow" for visual acuity
    #        "0123456789abcdefghjkmnpqrstuvxyz"
  # local digs=$(echo {0..9} {a..z} | tr -d ' ilow\n')
    expr "$1" : "-[-]*h" >/dev/null && { # support --help and -h
        chktrue "$FUNCNAME : convert {decimal} arg2 to {base} arg1"
        chktrue "base and input are integers, base <= 32   "
        chktrue 'base32 = "0123456789abcdefghjkmnpqrstuvxyz"'
        chktrue '(sans "ilow")'
        return 2 ;}
    local digs="0123456789abcdefghjkmnpqrstuvxyz" sans="ilow"
    local sign='' out='' p='' base="$1" x="$2"
    [ "$#" -gt 2 ] && { $FUNCNAME --help ; return 1 ;}
    [ "$base" -a "$x" ] || {
        $FUNCNAME --help
        chkerr "$FUNCNAME : must provide output {base} arg1, and input {decimal} arg2 : arg1='$1' arg2='$2' (6542c792)" ; return 1 ;}
    [[ "$base" =~ ^-?[0-9]+$ ]] || { chkerr "$FUNCNAME : arg1 (output base) must be an integer : arg1='$1' (6542c768)" ; return 1 ;}
    [[ "$x"    =~ ^-?[0-9]+$ ]] || { chkerr "$FUNCNAME : arg2 (decimal input) must be an integer : arg2='$2' (6542c774)" ; return 1 ;}
    [ $x -lt 0 ] && sign='-' || { [ $x = 0 ] && { echo 0 ; return 0 ;} ;}
    x=$(( x * "${sign}1" ))
    while [ $x -gt 0 ] ; do
        p=$((x % base))
        out="${digs:p:1}$out"
        x=$((x / base))
        done
    echo "${sign}${out}"
    } # base 20221013 6348728e

base10from () { # convert to decimal the value (arg2), in base (arg1, b32 max, and sans 'ilow')
    # digs = string.digits + string.ascii_letters
    # digs = "0123456789abcdefghijklmnpqrstuvwxyz"
    # shift out characters "ilow" for visual acuity
    #        "0123456789abcdefghjknpqrstuvxyz"
  # local digs=$(echo {0..9} {a..z} | tr -d ' ilow\n')
  expr "$1" : "-[-]*h" >/dev/null && { # support --help and -h
        chktrue "$FUNCNAME : convert value (arg2) to decimal, from base (arg1)"
        chktrue "base and output are integers, base <= 32   "
        chktrue 'base32 = "0123456789abcdefghjkmnpqrstuvxyz"'
        chktrue '(sans "ilow")'
        return 2 ;}
  local base="$1" x="$2"
  [ "$base" -a "$x" ] || { $FUNCNAME --help
    chkerr "$FUNCNAME : requires input base (arg1), and input value (arg2) : arg1='$1' arg2='$2' (65615a6c)" ; return 1 ;}
  [[ "$x" =~ ^-?[0123456789abcdefghjkmnpqrstuvxyz]+$ ]] || { chkerr "$FUNCNAME : arg2 (input value) must be [[:alnum:]]+ sans 'ilow' : arg2='$2' (65615a78)" ; return 1 ;}
  [[ "$base" =~ ^[0-9]+$ && "$base" -ge 2 && "$base" -le 32 ]] \
    || { chkerr "$FUNCNAME : arg1 must a positive integer 2=<{base}<=32 : arg1='$1' (65615a72)" ; return 1 ;}
  awk -v b="$base" '{
    while (length($1)>0) {
      c = substr($1,length($1),1)
      digit = index("0123456789abcdefghjkmnpqrstuvxyz",c)-1
      n += digit*(b^i)
      i++
      $1 = substr($1,1,length($1)-1)
    } print n }' <<<"$x"
    } # 656121d3-20231124_142057

diffenv () { # create an env file, report diff iff file exists
    local d_file="$HOME/0/v/diffenv" d_env="$(declare -p | sort)"
    mkdir -p "${d_file%/*}"
    [ -e "$d_file" ] && diff -U 0 "$d_file" - <<<"$d_env"
    cat >"$d_file" <<<"$d_env"
    }

auto_dgst () { #0> auto create digest (_/dgst), _/dgst-sha3-384, _/dgst-ckstatsum, and rcs in ./_ (or [arg1]/_)
    local a='' d='' h='sha3-384'
    [ "$1" ] && { [ -d "$1" ] && d="$1" || { chkerr "$FUNCNAME : arg1 not a dir '$1' (6513cb4c)" ; return 1 ;} ;}
    [ "$d" ] || d="."
    which openssl >/dev/null 2>&1 || { chkerr "$FUNCNAME : openssl not available (65136036)" ; return 1 ;}
    which rcs     >/dev/null 2>&1 || { chkerr "$FUNCNAME : rcs not available (65136072)" ; return 1 ;}
    mkdir -p "$d/_"
    ( cd "$d" # root relative digest and preserve OLDPWD, maybe exclude ',v$' and ',$' files later...
      find -E . -regex ".*(/%$|/0$|,$|~$)" -prune -type f -o -type f \
          | grep -Ev '(/\.DS_Store|/tmp/|/.git/|,v$|~$)' | sort >"./_/dgst"
      while read a; do openssl dgst -${h} "$a" ; done >"./_/dgst-${h},"      <"./_/dgst"
      while read a; do cksh      "$a"          ; done >"./_/dgst-cksh," <"./_/dgst"
      ci -m"($FUNCNAME)" -l -t-"auto digest" -q "./_/dgst"
      ci -m"($FUNCNAME)" -l -t-"auto digest ${h}" -q "./_/dgst-${h},"
      ci -m"($FUNCNAME)" -l -t-"auto digest cksh" -q "./_/dgst-cksh,"
    ) ;}

which stemwords >/dev/null 2>&1 && { # create stemwords wrappers, stemray and stempar
 stemray() { # take args or stdin, return brackeded sorted comma separated words, and novel unstemmed in comments
    local w= wi="$*" wu=() ws=() # w{word} wi{input words} wu{arr uniq words input} ws{arr stemmed wu}
    # read stdin if null args
    [ "$wi" ] || read -d '' wi < <(cat) || true
    # load wu() with unique wi
    while read w ; do wu+=($w) ; done < <(sort -u < <(sed '/^$/d' < <(tr -c '[:alnum:]' '\n' < <(echo "$wi"))))
    while read w ; do ws+=($w) ; done < <(sort -u < <(stemwords < <(for w in ${wu[@]};do echo "$w" ; done)))
    awk 'BEGIN { ORS = ""; print "[ " }           # wrap list in brackets, purge \n
         NF { if (NR > 1) print ", " ; print $1 } # ignore blanks, comma not before first
         END { print " ]" }                       # close bracket
         ' < <(tr ' ' '\n' <<<"${ws[@]}")
    for w in "${wu[@]}"; do grep -i " $w " <<<" ${ws[*]} " >/dev/null || echo -n " $w" ; done | sed -e '/^$/d' -e 's/^/ #/'
    echo
    # while read a ; do echo ; echo -n ": " ; stemray "$a" ; a= ;  done
    } # stemray 670d57e8-20241014_104150
# process stemwords on input text returning same paragraph/puncuation but loosing capitalization
# Requirements:
#   BSD/Darwin compatibility:
#   Input processing:
#     - Handle UTF-8 input.
#     - Convert input newlines (\n) to a special character (ASCII 128) before processing.
#   Disassembly (intermediate format):
#     - Output one [:alpha:]* word per line.
#     - Preserve all non-alphabetic characters (including spaces and punctuation) on their own lines.
#     - Preserve special characters (ASCII 128) which represent original newlines.
#   Processing:
#     - pipe the data to stemwords, git@github.com:snowballstem/snowball.git
#   Reassembly:
#      - Remove all newlines from the intermediate format.
#      - Convert special characters (ASCII 128) back to newlines (\n).
 stempar() { # take args or stdin, return stemwords text
  _dsy() { # disassemble text
    iconv -f utf-8 -t ascii//TRANSLIT -c | tr '\n' '\200' | LC_ALL=C awk '
      { for (i = 1; i <= length; i++)
        { c = substr($0, i, 1)
          if (c ~ /[[:alpha:]]/)
            { word = word c }
          else { if (word != "")
            { print word ; word = "" }
            printf "%c\n", c }
        }
      }
      END { if (word != "") print word }'
    }
  _asy() { # reassemble text
    tr -d '\n' | tr '\200' '\n'
    }
  # load words input (wi) from args or stdin
  local wi="$*"
  [ "$wi" ] || read -d '' wi < <(cat) || true
  echo "$wi" | _dsy | stemwords | _asy
  } # stempar 670d7aa1-20241014_130959
} || true # no error is stemwords not installed

