#!/usr/bin/env bash
# markdown.sh --- run the markdown function without carrying it in the environment
#
# Sources markdown.fn.bash from beside this file (the package directory) or
# from ../share/markdown/ (an install of this file under $PREFIX/sub), then
# runs markdown with the arguments given and exits with its status. For
# callers with no login environment (an editor hook on write, cron, make),
# and for users who would rather not export a large function into every
# child environment. Usage and options are those of the function: markdown.sh -h.
#
# (c) 2026 George Georgalis <george@iuxta.com> Unlimited use with attribution.
# rev 6b0704f0 20261125 075528 PST Wed --- wrapper for the markdown function, installed in $PREFIX/sub

set -euo pipefail

self="$(realpath "$0")"
here="${self%/*}"
for fn in "$here/markdown.fn.bash" "$here/../share/markdown/markdown.fn.bash"; do
	[ -f "$fn" ] && { . "$fn"; markdown "$@"; exit $? ;} || :
done
printf 'error: markdown.fn.bash not found beside %s or in %s\n' "$self" "${here%/*}/share/markdown" >&2
exit 1
