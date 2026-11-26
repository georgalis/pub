#!/usr/bin/env bash
# lacks.sh --- run lacktone sets without carrying the functions in the environment
#
# Sources lacktone.fn.bash from beside this file (the package directory) or
# from ../share/lacktone/ (an install of this file under $PREFIX/sub), then
# runs the function named by the first argument when it is a lacktone name
# (lacks, lackstop, lack01 ... lack29, lack_*), or lacks with every argument
# otherwise, and exits with its status. For shells that would rather not
# load a large function file at login, and for callers with no login
# environment. Usage and options are those of the functions: lacks.sh -h.
#   lacks.sh                 the ref chorus at -55 dB
#   lacks.sh -50 1a 2b 5a    voices by index, as lacks
#   lacks.sh lack07 -50      a named set or alias
#   lacks.sh lack07 -f -36   -f (force) for an effective gain of -25 dB or louder
#   lacks.sh lackstop [now]  stop from another shell
#
# (c) 2026 George Georgalis <george@iuxta.com> Unlimited use with attribution.
# rev 6b08a898 20261126 134600 PST Thu --- wrapper for the lacktone functions, installed in $PREFIX/sub

set -euo pipefail

self="$(realpath "$0")"
here="${self%/*}"
for fn in "$here/lacktone.fn.bash" "$here/../share/lacktone/lacktone.fn.bash"; do
	[ -f "$fn" ] || continue
	# the functions are written for an interactive shell: no errexit, nounset or pipefail
	set +euo pipefail
	. "$fn"
	f=lacks
	[[ ${1-} =~ ^lack[a-z0-9_]*$ ]] && declare -F "$1" >/dev/null && { f=$1; shift ;} ||:
	"$f" "$@"; exit $?
done
printf 'error: lacktone.fn.bash not found beside %s or in %s\n' "$self" "${here%/*}/share/lacktone" >&2
exit 1
