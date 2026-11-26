#!/usr/bin/env bash
# lacktone.fn.bash --- drone voices to add aesthetic to a noisy environment
# 6b08a931 20261126 134833 PST  -f (force) required for an effective gain of -25 dB or louder
# 6b08a898 20261126 134600 PST  log names lacks when called from a script (lacks.sh)
# 6b08a295 20261126 132021 PST  -h finds installed man page; Makefile install layout
# 6b089a46 20261126 124454 PST  supervisor stays lacks (plays the ref chorus by default); aliases before wrappers; reversed order
# 6b0894fc 20261126 122220 PST  lacks (was lacks) with -h and --help; sets renamed with aliases; new log format
# 6b087e44 20261126 104524 PST  C restated bass G2; labels ref/dense/restated detail; floor A3 Ab3, deep E3, Gb4 restated
# 6b087193 20261126 095115 PST  wrappers relabeled by pedal pitch, gain warning, calibration notes; C restated 3 4 6
# 6b07ed81 20261126 002745 PST  second gain slope below deep long Bb (deep A low +22); deep F low 85..87
# 6b07e7b3 20261126 000259 PST  gain offsets (@dB) against the given gain; deep E low, B low, A low; aligned wrappers
# 6b07dd81 20261125 231929 PST  deep recalibrated (x2.21, -42.5 at deep long Bb); deep G Gb F, A, G low
# 6b07d69b 20261125 225003 PST  extension by pedal frequency on floor and deep; deep long Bb x2.15 at 43..45
# 6b07d239 20261125 223121 PST  bass voices by pitch; floor Eb Db, deep Eb Db C, Bb deep long; graded gain
# 6b07ca82 20261125 215826 PST  sub voices removed; floor -50 and C floor 40..42; deep 43..51 at -45
# 6b07c4c6 20261125 213358 PST  voice 6 removed; bass voices 22..39 (floor, sub) for Bb B D
# 6b07bc49 20261125 205745 PST  voices 7..21: timbre 1 2 5 restated in Bb B Db D Eb; key table reverted
# 6b07a90c 20261125 193412 PST  timeout "--" form probed per host (Darwin requires it, GNU refuses it)
# 6b07a7e2 20261125 192930 PST  timeout guard on every chord (Darwin play hangs); fade stage bounded at 7s
# 6b07a239 20261125 190537 PST  lackstop; voice watchdog; IFS-independent pid lists; 2a/2b restored
# 6b079d17 20261125 184439 PST  dc per iteration restored; helpers scoped inside lacks; ffplay engine dropped
# 6b076322 20261125 143722 PST  process rework: one supervisor, two-stage stop, self-reaping voices
# 6679c49e 20240624            sox voices 1a..5b (chord lines unchanged below)
#
# Defines: lacks, lackstop, 30 named sets (lack_refchorus_c4, lackdeep_*, lackfloor_*, lackreref_*)
#          and their aliases (lacks, lack01 .. lack29); lacks -h lists them with what each plays.
# Run (foreground, bash):
#    lacks                     # the reference chorus in C (lack_refchorus_c4) at -55 dB
#    lack07 -50                # deep Bb2 long given -50; its @12.5 offset plays it at -37.5
#    lacks -55 1a 2b 5a 5a      # any voice mix by index
#    lacks -55 @12.5 43a 43b    # explicit offset: plays at -42.5
#    lacks -h | lacks --help     # set list with aliases | the manual, lacktone(1)
# Gain: dB below full scale, MUST be negative; the -55 default is deliberately quiet. -20 is
#    about 80% of a typical chain, so raise in 2 to 3 dB steps (full warning above the wrappers).
#    An effective gain of -25 dB or louder needs -f (force): lacks -f -24, lack07 -f -36.
# Voice index: 1 2 5 (a/b) are the timbre development stages in C; 3 4 6 the same with chord B's
#    top tone moved to a bass G2; 7.. the restated and bass voices, each set listed by lacks -h.
# Stop:
#    ctrl-c once               # voices finish the chord in flight, then exit (natural fade)
#    ctrl-c twice              # cut immediately
#    lackstop [now]            # from another shell, same two stages
# Voices also wind down within one chord if the supervisor disappears by any route.
# Log: ~/Downloads/tmp/lacktone (or ~/tmp/lacktone), a line per run, trimmed to 200 lines past 1 MiB:
#    {hex seconds}_{YYYYMMDD} {set} {gain}db-t{time factor}-{voice} ...   (gain as magnitude, -55 -> 55db)
# Every chord runs under timeout -k 2 (4.7 x time factor): play can hang at chord end on Darwin;
# the guard reaps it without touching a chord that ends normally. The timeout form is probed at
# start: "timeout -k 2 4.7 -- play" where the host requires the "--", without it where refused.

lacks () ( # play voices until stopped; usage: lacks [-h|--help] [-f] [-gain_db] [@offset_db] [voice ...]; lacks (defaults): the ref chorus
  # subshell body: every helper, trap and _lt_ variable below lives and dies with this process

  # --- -h quick reference (usage, then the named sets from this file); --help the manual
  _lt_usage () { local u=
    { IFS= read -r -d '' u || : ;} <<'__LT_USAGE__'
lacks --- lacktone sine-tone drones
usage: lacks [-f] [-gain_db] [@offset_db] voice ...  play voices by index, e.g. lacks -55 1a 1b 5a 5b
       <set> [-f] [-gain_db]                        play a named set below, e.g. lack_refchorus_c4 -50
       lacks -h | lacks --help                      this list | the manual, lacktone(1)
       lackstop [now]                               stop from another shell (now: cut)
gain   dB below full scale, MUST be negative, default -55 (quiet). -20 is about 80% of a
       typical chain and higher settings can damage speakers; raise in 2 to 3 dB steps.
       bass sets add their @offset to the gain given: judge by the sum.
-f     force: an effective gain of -25 dB or louder is refused without it.
stop   ctrl-c lets each chord finish on its fade; ctrl-c again cuts.

__LT_USAGE__
    printf '%s' "$u" ;}
  _lt_manual () { local d=${_lt_src%/*} m=
    man -w lacktone >/dev/null 2>&1 && { man lacktone ; return ;}
    for m in "$d/lacktone.1" "$d/../man/man1/lacktone.1" "$d/../../man/man1/lacktone.1" ; do
      [ ! -r "$m" ] || { man "$m" ; return ;} ; done
    printf 'lacks: manual lacktone.1 not found\n' >&2 ; return 1 ;}
  case ${1-} in -h|--help)
    _lt_src= ; read -r _ _ _lt_src < <(shopt -s extdebug ; declare -F lacks) ||:
    [ "$1" = --help ] && { _lt_manual ; exit ;}
    _lt_usage
    [ -r "$_lt_src" ] && awk '/^# --- wrappers/ { p = 1 } p' "$_lt_src" ||
      compgen -A function lacks
    exit 0 ;;
  esac
  _lt_name=${FUNCNAME[1]:-lacks} ; [ "$_lt_name" != main ] || _lt_name=lacks   # the calling set, for the log

  # --- voice runtime: each voice owns and reaps its own child
  _lt_init () { # INT ignored (supervisor owns it); USR1: finish chord then exit; TERM/HUP: cut now
    _lt_c= _lt_q= _lt_r= _lt_tf=1 ; trap "" INT
    trap '_lt_q=1 ; [ -z "$_lt_r" ] || [ -z "$_lt_c" ] || kill "$_lt_c" 2>/dev/null ||:' USR1
    trap '[ -z "$_lt_c" ] || kill -TERM "$_lt_c" 2>/dev/null ; exit 143' TERM HUP ;}
  _lt_run () { # run one chord or rest as a tracked child; re-waits after USR1 so the chord completes
    kill -0 "$_lt_sup" 2>/dev/null || _lt_q=1      # watchdog: supervisor gone, wind down
    [ -z "$_lt_q" ] || return 1
    "$@" & _lt_c=$!
    until wait "$_lt_c" ; [ $? -lt 128 ] || ! kill -0 "$_lt_c" 2>/dev/null ; do : ; done
    _lt_c= ;}
  _lt_guard () { # timeout prefix for chords lasting up to $1 s; empty when no timeout
    _lt_tv=() ; [ -n "$_lt_tbin" ] || return 0
    _lt_tv=( "$_lt_tbin" -k 2 "$1" ) ; [ -z "$_lt_tdash" ] || _lt_tv+=( -- ) ;}
  _lt_rest () { _lt_r=1 ; _lt_run sleep "$1" ; _lt_r= ;} # a rest is cut short by USR1
  _lt_log () { printf '%sdb-t%s-%s ' "${g#-}" "$_lt_tf" "$1" >>"$_lt_tmp/lacktone" ;} # g: the voice's gain
  _lt_gk () { awk -v g="$1" -v k="$2" 'BEGIN { print k*g + g }' ;} # offset gain: g + k*g

  # --- voices: chord lines and per-pass dc draws verbatim from 6679c49e
  _lt_v1a () { local g=$1 ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-44 sin %-9 sin %-6 sin %-19.7  fade h 0.09 2.3 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-12 sin %-9 sin %-5 sin %-2     fade h 0.19 2.3 0.78  gain $g
      _lt_rest 0.54 ; _lt_log 1a
    done ;}
  _lt_v1b () { local g=$1 s= ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-44 sin %-9 sin %-6 sin %-19.7  fade h 0.09 2.3 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-12 sin %-9 sin %-5 sin %-2     fade h 0.19 2.3 0.78  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + p")
      _lt_rest "$s" ; _lt_log 1b
    done ;}
  _lt_v2a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-44 sin %-9 sin %-6 sin %-19.7  fade h 0.09 2.52 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-12 sin %-9 sin %-5 sin %-2     fade h 0.19 2.52 0.78  gain $gb
      _lt_rest 1.34 ; _lt_log 2a
    done ;}
  _lt_v2b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-44 sin %-9 sin %-6 sin %-19.7  fade h 0.09 2.52 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-12 sin %-9 sin %-5 sin %-2     fade h 0.19 2.52 0.78  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + p")
      _lt_rest "$s" ; _lt_log 2b
    done ;}
  _lt_v5a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-33 sin %-9 sin %-6 sin %-19.7  fade h 0.09 2.27 01.35 gain $gb
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-12 sin %-9 sin %-5 sin %-2     fade h 0.19 2.33 0.78  gain $g
      _lt_rest 0.54 ; _lt_log 5a
    done ;}
  _lt_v5b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-33 sin %-9 sin %-6 sin %-19.7  fade h 0.09 2.33 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-12 sin %-9 sin %-5 sin %-2     fade h 0.19 2.27 0.78  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + p")
      _lt_rest "$s" ; _lt_log 5b
    done ;}

  # --- restated voices: timbre 1, 2, 5 in C with a bass G2 (3 4 6), transposed to other keys (7..21, 97..99)
  # starting points for sound testing; each line is literal so it can be tuned on its own.
  # A1 = sub micro pedal m3 ; A5 = root micro pedal m3 ; B = b1 pedal b3 b5 (same order as 1a..5b)

  # 3a 3b, 4a 4b, 6a 6b: C restated --- timbres 1, 2, 5 in C with chord B's highest tone,
  # G4, moved to the bass as G2 (Am7/G): the bass under chord B is the fifth below the pedal,
  # where floor C4 puts the root A2. timing and gains as 1a..5b; no extension, no offset.
  #   A1: Db1 34.6, Db3+30c 141.0, C4 261.6, Eb4 311.1 Hz | A5: C2 65.4 in place of Db1
  #   B:  G2 98.0, A3 220.0, C4 261.6, E4 329.6 Hz | clash Eb4/E4 beats 18.5 Hz
  _lt_v3a () { local g=$1 ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-44 sin %-9 sin %-6 sin %-19.7  fade h 0.09 2.3 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-12 sin %-9 sin %-5 sin %-26     fade h 0.19 2.3 0.78  gain $g
      _lt_rest 0.54 ; _lt_log 3a
    done ;}
  _lt_v3b () { local g=$1 s= ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-44 sin %-9 sin %-6 sin %-19.7  fade h 0.09 2.3 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-12 sin %-9 sin %-5 sin %-26     fade h 0.19 2.3 0.78  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + p")
      _lt_rest "$s" ; _lt_log 3b
    done ;}
  _lt_v4a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-44 sin %-9 sin %-6 sin %-19.7  fade h 0.09 2.52 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-12 sin %-9 sin %-5 sin %-26     fade h 0.19 2.52 0.78  gain $gb
      _lt_rest 1.34 ; _lt_log 4a
    done ;}
  _lt_v4b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-44 sin %-9 sin %-6 sin %-19.7  fade h 0.09 2.52 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-12 sin %-9 sin %-5 sin %-26     fade h 0.19 2.52 0.78  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + p")
      _lt_rest "$s" ; _lt_log 4b
    done ;}
  _lt_v6a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-33 sin %-9 sin %-6 sin %-19.7  fade h 0.09 2.27 01.35 gain $gb
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-12 sin %-9 sin %-5 sin %-26     fade h 0.19 2.33 0.78  gain $g
      _lt_rest 0.54 ; _lt_log 6a
    done ;}
  _lt_v6b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-33 sin %-9 sin %-6 sin %-19.7  fade h 0.09 2.33 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-12 sin %-9 sin %-5 sin %-26     fade h 0.19 2.27 0.78  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + p")
      _lt_rest "$s" ; _lt_log 6b
    done ;}

  # 97a 97b, 98a 98b, 99a 99b: Gb4 restated --- timbres 1, 2, 5 transposed up 6 (k=+6);
  # timing and gains as 1a..5b. clash runs grainier than the other restated keys.
  #   A1: G1 49.0, G3+30c 199.4, Gb4 370.0, A4 440.0 Hz | A5: Gb2 92.5 in place of G1
  #   B:  Eb4 311.1, Gb4 370.0, Bb4 466.2, Db5 554.4 Hz | clash A4/Bb4 beats 26.2 Hz
  _lt_v97a () { local g=$1 ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-38 sin %-3 sin %0 sin %-13.7  fade h 0.09 2.3 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-6 sin %-3 sin %1 sin %4     fade h 0.19 2.3 0.78  gain $g
      _lt_rest 0.54 ; _lt_log 97a
    done ;}
  _lt_v97b () { local g=$1 s= ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-38 sin %-3 sin %0 sin %-13.7  fade h 0.09 2.3 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-6 sin %-3 sin %1 sin %4     fade h 0.19 2.3 0.78  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + p")
      _lt_rest "$s" ; _lt_log 97b
    done ;}
  _lt_v98a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-38 sin %-3 sin %0 sin %-13.7  fade h 0.09 2.52 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-6 sin %-3 sin %1 sin %4     fade h 0.19 2.52 0.78  gain $gb
      _lt_rest 1.34 ; _lt_log 98a
    done ;}
  _lt_v98b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-38 sin %-3 sin %0 sin %-13.7  fade h 0.09 2.52 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-6 sin %-3 sin %1 sin %4     fade h 0.19 2.52 0.78  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + p")
      _lt_rest "$s" ; _lt_log 98b
    done ;}
  _lt_v99a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-27 sin %-3 sin %0 sin %-13.7  fade h 0.09 2.27 01.35 gain $gb
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-6 sin %-3 sin %1 sin %4     fade h 0.19 2.33 0.78  gain $g
      _lt_rest 0.54 ; _lt_log 99a
    done ;}
  _lt_v99b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-27 sin %-3 sin %0 sin %-13.7  fade h 0.09 2.33 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-6 sin %-3 sin %1 sin %4     fade h 0.19 2.27 0.78  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + p")
      _lt_rest "$s" ; _lt_log 99b
    done ;}

  # 7a 7b: timbre 1 in Bb (k=-2); timing and gains as 1a 1b
  #   A1: B0 30.87 Hz, B2+30c, Bb3, Db4 | B: Gm7 G3 Bb3 D4 F4 | clash Db4/D4 16.5 Hz
  _lt_v7a () { local g=$1 ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-46 sin %-11 sin %-8 sin %-21.7  fade h 0.09 2.3 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-14 sin %-11 sin %-7 sin %-4    fade h 0.19 2.3 0.78  gain $g
      _lt_rest 0.54 ; _lt_log 7a
    done ;}
  _lt_v7b () { local g=$1 s= ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-46 sin %-11 sin %-8 sin %-21.7  fade h 0.09 2.3 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-14 sin %-11 sin %-7 sin %-4    fade h 0.19 2.3 0.78  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + p")
      _lt_rest "$s" ; _lt_log 7b
    done ;}

  # 8a 8b: timbre 2 in Bb (k=-2); timing and gains as 2a 2b
  #   A1: B0 30.87 Hz, B2+30c, Bb3, Db4 | B: Gm7 G3 Bb3 D4 F4 | clash Db4/D4 16.5 Hz
  _lt_v8a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-46 sin %-11 sin %-8 sin %-21.7  fade h 0.09 2.52 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-14 sin %-11 sin %-7 sin %-4    fade h 0.19 2.52 0.78  gain $gb
      _lt_rest 1.34 ; _lt_log 8a
    done ;}
  _lt_v8b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-46 sin %-11 sin %-8 sin %-21.7  fade h 0.09 2.52 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-14 sin %-11 sin %-7 sin %-4    fade h 0.19 2.52 0.78  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + p")
      _lt_rest "$s" ; _lt_log 8b
    done ;}

  # 9a 9b: timbre 5 in Bb (k=-2); timing and gains as 5a 5b
  #   A5: Bb1 58.27 Hz, B2+30c, Bb3, Db4 | B: Gm7 G3 Bb3 D4 F4 | clash Db4/D4 16.5 Hz
  _lt_v9a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-35 sin %-11 sin %-8 sin %-21.7  fade h 0.09 2.27 01.35 gain $gb
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-14 sin %-11 sin %-7 sin %-4    fade h 0.19 2.33 0.78  gain $g
      _lt_rest 0.54 ; _lt_log 9a
    done ;}
  _lt_v9b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-35 sin %-11 sin %-8 sin %-21.7  fade h 0.09 2.33 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-14 sin %-11 sin %-7 sin %-4    fade h 0.19 2.27 0.78  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + p")
      _lt_rest "$s" ; _lt_log 9b
    done ;}

  # 10a 10b: timbre 1 in B (k=-1); timing and gains as 1a 1b
  #   A1: C1 32.70 Hz, C3+30c, B3, D4 | B: G#m7 G#3 B3 D#4 F#4 | clash D4/D#4 17.5 Hz
  _lt_v10a () { local g=$1 ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-45 sin %-10 sin %-7 sin %-20.7  fade h 0.09 2.3 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-13 sin %-10 sin %-6 sin %-3    fade h 0.19 2.3 0.78  gain $g
      _lt_rest 0.54 ; _lt_log 10a
    done ;}
  _lt_v10b () { local g=$1 s= ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-45 sin %-10 sin %-7 sin %-20.7  fade h 0.09 2.3 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-13 sin %-10 sin %-6 sin %-3    fade h 0.19 2.3 0.78  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + p")
      _lt_rest "$s" ; _lt_log 10b
    done ;}

  # 11a 11b: timbre 2 in B (k=-1); timing and gains as 2a 2b
  #   A1: C1 32.70 Hz, C3+30c, B3, D4 | B: G#m7 G#3 B3 D#4 F#4 | clash D4/D#4 17.5 Hz
  _lt_v11a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-45 sin %-10 sin %-7 sin %-20.7  fade h 0.09 2.52 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-13 sin %-10 sin %-6 sin %-3    fade h 0.19 2.52 0.78  gain $gb
      _lt_rest 1.34 ; _lt_log 11a
    done ;}
  _lt_v11b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-45 sin %-10 sin %-7 sin %-20.7  fade h 0.09 2.52 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-13 sin %-10 sin %-6 sin %-3    fade h 0.19 2.52 0.78  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + p")
      _lt_rest "$s" ; _lt_log 11b
    done ;}

  # 12a 12b: timbre 5 in B (k=-1); timing and gains as 5a 5b
  #   A5: B1 61.74 Hz, C3+30c, B3, D4 | B: G#m7 G#3 B3 D#4 F#4 | clash D4/D#4 17.5 Hz
  _lt_v12a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-34 sin %-10 sin %-7 sin %-20.7  fade h 0.09 2.27 01.35 gain $gb
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-13 sin %-10 sin %-6 sin %-3    fade h 0.19 2.33 0.78  gain $g
      _lt_rest 0.54 ; _lt_log 12a
    done ;}
  _lt_v12b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-34 sin %-10 sin %-7 sin %-20.7  fade h 0.09 2.33 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-13 sin %-10 sin %-6 sin %-3    fade h 0.19 2.27 0.78  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + p")
      _lt_rest "$s" ; _lt_log 12b
    done ;}

  # 13a 13b: timbre 1 in Db (k=+1); timing and gains as 1a 1b
  #   A1: D1 36.71 Hz, D3+30c, Db4, E4 | B: Bbm7 Bb3 Db4 F4 Ab4 | clash E4/F4 19.6 Hz
  _lt_v13a () { local g=$1 ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-43 sin %-8 sin %-5 sin %-18.7  fade h 0.09 2.3 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-11 sin %-8 sin %-4 sin %-1     fade h 0.19 2.3 0.78  gain $g
      _lt_rest 0.54 ; _lt_log 13a
    done ;}
  _lt_v13b () { local g=$1 s= ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-43 sin %-8 sin %-5 sin %-18.7  fade h 0.09 2.3 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-11 sin %-8 sin %-4 sin %-1     fade h 0.19 2.3 0.78  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + p")
      _lt_rest "$s" ; _lt_log 13b
    done ;}

  # 14a 14b: timbre 2 in Db (k=+1); timing and gains as 2a 2b
  #   A1: D1 36.71 Hz, D3+30c, Db4, E4 | B: Bbm7 Bb3 Db4 F4 Ab4 | clash E4/F4 19.6 Hz
  _lt_v14a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-43 sin %-8 sin %-5 sin %-18.7  fade h 0.09 2.52 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-11 sin %-8 sin %-4 sin %-1     fade h 0.19 2.52 0.78  gain $gb
      _lt_rest 1.34 ; _lt_log 14a
    done ;}
  _lt_v14b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-43 sin %-8 sin %-5 sin %-18.7  fade h 0.09 2.52 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-11 sin %-8 sin %-4 sin %-1     fade h 0.19 2.52 0.78  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + p")
      _lt_rest "$s" ; _lt_log 14b
    done ;}

  # 15a 15b: timbre 5 in Db (k=+1); timing and gains as 5a 5b
  #   A5: Db2 69.30 Hz, D3+30c, Db4, E4 | B: Bbm7 Bb3 Db4 F4 Ab4 | clash E4/F4 19.6 Hz
  _lt_v15a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-32 sin %-8 sin %-5 sin %-18.7  fade h 0.09 2.27 01.35 gain $gb
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-11 sin %-8 sin %-4 sin %-1     fade h 0.19 2.33 0.78  gain $g
      _lt_rest 0.54 ; _lt_log 15a
    done ;}
  _lt_v15b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-32 sin %-8 sin %-5 sin %-18.7  fade h 0.09 2.33 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-11 sin %-8 sin %-4 sin %-1     fade h 0.19 2.27 0.78  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + p")
      _lt_rest "$s" ; _lt_log 15b
    done ;}

  # 16a 16b: timbre 1 in D (k=+2); timing and gains as 1a 1b
  #   A1: Eb1 38.89 Hz, Eb3+30c, D4, F4 | B: Bm7 B3 D4 F#4 A4 | clash F4/F#4 20.8 Hz
  _lt_v16a () { local g=$1 ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-42 sin %-7 sin %-4 sin %-17.7  fade h 0.09 2.3 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-10 sin %-7 sin %-3 sin %0      fade h 0.19 2.3 0.78  gain $g
      _lt_rest 0.54 ; _lt_log 16a
    done ;}
  _lt_v16b () { local g=$1 s= ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-42 sin %-7 sin %-4 sin %-17.7  fade h 0.09 2.3 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-10 sin %-7 sin %-3 sin %0      fade h 0.19 2.3 0.78  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + p")
      _lt_rest "$s" ; _lt_log 16b
    done ;}

  # 17a 17b: timbre 2 in D (k=+2); timing and gains as 2a 2b
  #   A1: Eb1 38.89 Hz, Eb3+30c, D4, F4 | B: Bm7 B3 D4 F#4 A4 | clash F4/F#4 20.8 Hz
  _lt_v17a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-42 sin %-7 sin %-4 sin %-17.7  fade h 0.09 2.52 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-10 sin %-7 sin %-3 sin %0      fade h 0.19 2.52 0.78  gain $gb
      _lt_rest 1.34 ; _lt_log 17a
    done ;}
  _lt_v17b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-42 sin %-7 sin %-4 sin %-17.7  fade h 0.09 2.52 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-10 sin %-7 sin %-3 sin %0      fade h 0.19 2.52 0.78  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + p")
      _lt_rest "$s" ; _lt_log 17b
    done ;}

  # 18a 18b: timbre 5 in D (k=+2); timing and gains as 5a 5b
  #   A5: D2 73.42 Hz, Eb3+30c, D4, F4 | B: Bm7 B3 D4 F#4 A4 | clash F4/F#4 20.8 Hz
  _lt_v18a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-31 sin %-7 sin %-4 sin %-17.7  fade h 0.09 2.27 01.35 gain $gb
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-10 sin %-7 sin %-3 sin %0      fade h 0.19 2.33 0.78  gain $g
      _lt_rest 0.54 ; _lt_log 18a
    done ;}
  _lt_v18b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-31 sin %-7 sin %-4 sin %-17.7  fade h 0.09 2.33 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-10 sin %-7 sin %-3 sin %0      fade h 0.19 2.27 0.78  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + p")
      _lt_rest "$s" ; _lt_log 18b
    done ;}

  # 19a 19b: timbre 1 in Eb (k=+3); timing and gains as 1a 1b
  #   A1: E1 41.20 Hz, E3+30c, Eb4, Gb4 | B: Cm7 C4 Eb4 G4 Bb4 | clash Gb4/G4 22.0 Hz
  _lt_v19a () { local g=$1 ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-41 sin %-6 sin %-3 sin %-16.7  fade h 0.09 2.3 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-9 sin %-6 sin %-2 sin %1       fade h 0.19 2.3 0.78  gain $g
      _lt_rest 0.54 ; _lt_log 19a
    done ;}
  _lt_v19b () { local g=$1 s= ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-41 sin %-6 sin %-3 sin %-16.7  fade h 0.09 2.3 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-9 sin %-6 sin %-2 sin %1       fade h 0.19 2.3 0.78  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + p")
      _lt_rest "$s" ; _lt_log 19b
    done ;}

  # 20a 20b: timbre 2 in Eb (k=+3); timing and gains as 2a 2b
  #   A1: E1 41.20 Hz, E3+30c, Eb4, Gb4 | B: Cm7 C4 Eb4 G4 Bb4 | clash Gb4/G4 22.0 Hz
  _lt_v20a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-41 sin %-6 sin %-3 sin %-16.7  fade h 0.09 2.52 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-9 sin %-6 sin %-2 sin %1       fade h 0.19 2.52 0.78  gain $gb
      _lt_rest 1.34 ; _lt_log 20a
    done ;}
  _lt_v20b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-41 sin %-6 sin %-3 sin %-16.7  fade h 0.09 2.52 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-9 sin %-6 sin %-2 sin %1       fade h 0.19 2.52 0.78  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + p")
      _lt_rest "$s" ; _lt_log 20b
    done ;}

  # 21a 21b: timbre 5 in Eb (k=+3); timing and gains as 5a 5b
  #   A5: Eb2 77.78 Hz, E3+30c, Eb4, Gb4 | B: Cm7 C4 Eb4 G4 Bb4 | clash Gb4/G4 22.0 Hz
  _lt_v21a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-30 sin %-6 sin %-3 sin %-16.7  fade h 0.09 2.27 01.35 gain $gb
      _lt_run "${_lt_to[@]}" play -q -n -c1 synth sin %-9 sin %-6 sin %-2 sin %1       fade h 0.19 2.33 0.78  gain $g
      _lt_rest 0.54 ; _lt_log 21a
    done ;}
  _lt_v21b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-30 sin %-6 sin %-3 sin %-16.7  fade h 0.09 2.33 01.35 gain $g
      _lt_run "${_lt_to[@]}" play -q -n -c2 synth sin %-9 sin %-6 sin %-2 sin %1       fade h 0.19 2.27 0.78  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + p")
      _lt_rest "$s" ; _lt_log 21b
    done ;}

  # --- bass voices: 1255 and its restatements extended downward, highest tone to lowest
  # floor: chord B gains its root an octave below (b1-12) in place of its top tone (b5),
  #        so every chord carries a bass; A chords unchanged; B a minor triad over its root.
  # deep:  the floor voice one octave down (every %n - 12); intervals inside chords kept.
  # extension: every duration (fade-in, chord length, fade-out, rest, random rest) scaled by
  #        floor x = 1 + 1.15 * f(Bb2) / f(pedal)   floor Eb x1.431 ... floor Bb x1.575
  #        deep  x = 1 + 1.21 * f(Bb2) / f(pedal)   deep G x1.719 ... deep long Bb x2.21 ... deep F low x4.23
  #        lower voices get proportionally more time to settle; chords run under timeout -k 2 (4.7 x).
  # gain offset, added to the given gain (default -55), graded 0.5 dB per semitone of pedal:
  #        floor Eb +1.5 ... floor Bb +4; deep calibrated so deep long Bb is +12.5: deep G +8 ...
  #        below Bb2 a second slope, 9.5/13 dB per semitone: deep A +13.23 ... deep A low +22,
  #        deep F low +24.92. given -55: deep A low plays at -33.
  # tones listed low to high as Hz; chords and in-voice gain ratios as the source voices.

  # ---- floor Eb: voices 46 47 48 from restated 19 20 21; pedal Eb4 311.1 Hz
  #      extension 43.1% (x1.431), guard 6.725 s, gain offset +1.5
  # 46a 46b: timbre 1, floor Eb
  #   A: E1 41.2, E3+30c 167.7, Eb4 311.1, Gb4 370.0 Hz
  #   B: C3 130.8, C4 261.6, Eb4 311.1, G4 392.0 Hz | clash Gb4/G4 beats 22.0 Hz
  _lt_v46a () { local g=$1 ; _lt_init ; _lt_tf=1.431 ; _lt_guard 6.725
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-41 sin %-6 sin %-3 sin %-16.7  fade h 0.129 3.291 1.932 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-9 sin %-6 sin %-2 sin %-21       fade h 0.272 3.291 1.116  gain $g
      _lt_rest 0.773 ; _lt_log 46a
    done ;}
  _lt_v46b () { local g=$1 s= ; _lt_init ; _lt_tf=1.431 ; _lt_guard 6.725
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-41 sin %-6 sin %-3 sin %-16.7  fade h 0.129 3.291 1.932 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-9 sin %-6 sin %-2 sin %-21       fade h 0.272 3.291 1.116  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + 1.431 * p")
      _lt_rest "$s" ; _lt_log 46b
    done ;}
  # 47a 47b: timbre 2, floor Eb
  #   A: E1 41.2, E3+30c 167.7, Eb4 311.1, Gb4 370.0 Hz
  #   B: C3 130.8, C4 261.6, Eb4 311.1, G4 392.0 Hz | clash Gb4/G4 beats 22.0 Hz
  _lt_v47a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.431 ; _lt_guard 6.725
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-41 sin %-6 sin %-3 sin %-16.7  fade h 0.129 3.606 1.932 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-9 sin %-6 sin %-2 sin %-21       fade h 0.272 3.606 1.116  gain $gb
      _lt_rest 1.917 ; _lt_log 47a
    done ;}
  _lt_v47b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.431 ; _lt_guard 6.725
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-41 sin %-6 sin %-3 sin %-16.7  fade h 0.129 3.606 1.932 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-9 sin %-6 sin %-2 sin %-21       fade h 0.272 3.606 1.116  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + 1.431 * p")
      _lt_rest "$s" ; _lt_log 47b
    done ;}
  # 48a 48b: timbre 5, floor Eb
  #   A: Eb2 77.8, E3+30c 167.7, Eb4 311.1, Gb4 370.0 Hz
  #   B: C3 130.8, C4 261.6, Eb4 311.1, G4 392.0 Hz | clash Gb4/G4 beats 22.0 Hz
  _lt_v48a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init ; _lt_tf=1.431 ; _lt_guard 6.725
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-30 sin %-6 sin %-3 sin %-16.7  fade h 0.129 3.248 1.932 gain $gb
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-9 sin %-6 sin %-2 sin %-21       fade h 0.272 3.334 1.116  gain $g
      _lt_rest 0.773 ; _lt_log 48a
    done ;}
  _lt_v48b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init ; _lt_tf=1.431 ; _lt_guard 6.725
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-30 sin %-6 sin %-3 sin %-16.7  fade h 0.129 3.334 1.932 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-9 sin %-6 sin %-2 sin %-21       fade h 0.272 3.248 1.116  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + 1.431 * p")
      _lt_rest "$s" ; _lt_log 48b
    done ;}

  # ---- floor D: voices 34 35 36 from restated 16 17 18; pedal D4 293.7 Hz
  #      extension 45.6% (x1.456), guard 6.845 s, gain offset +2
  # 34a 34b: timbre 1, floor D
  #   A: Eb1 38.9, Eb3+30c 158.3, D4 293.7, F4 349.2 Hz
  #   B: B2 123.5, B3 246.9, D4 293.7, F#4 370.0 Hz | clash F4/F#4 beats 20.8 Hz
  _lt_v34a () { local g=$1 ; _lt_init ; _lt_tf=1.456 ; _lt_guard 6.845
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-42 sin %-7 sin %-4 sin %-17.7  fade h 0.131 3.35 1.966 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-10 sin %-7 sin %-3 sin %-22      fade h 0.277 3.35 1.136  gain $g
      _lt_rest 0.786 ; _lt_log 34a
    done ;}
  _lt_v34b () { local g=$1 s= ; _lt_init ; _lt_tf=1.456 ; _lt_guard 6.845
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-42 sin %-7 sin %-4 sin %-17.7  fade h 0.131 3.35 1.966 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-10 sin %-7 sin %-3 sin %-22      fade h 0.277 3.35 1.136  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + 1.456 * p")
      _lt_rest "$s" ; _lt_log 34b
    done ;}
  # 35a 35b: timbre 2, floor D
  #   A: Eb1 38.9, Eb3+30c 158.3, D4 293.7, F4 349.2 Hz
  #   B: B2 123.5, B3 246.9, D4 293.7, F#4 370.0 Hz | clash F4/F#4 beats 20.8 Hz
  _lt_v35a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.456 ; _lt_guard 6.845
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-42 sin %-7 sin %-4 sin %-17.7  fade h 0.131 3.67 1.966 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-10 sin %-7 sin %-3 sin %-22      fade h 0.277 3.67 1.136  gain $gb
      _lt_rest 1.952 ; _lt_log 35a
    done ;}
  _lt_v35b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.456 ; _lt_guard 6.845
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-42 sin %-7 sin %-4 sin %-17.7  fade h 0.131 3.67 1.966 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-10 sin %-7 sin %-3 sin %-22      fade h 0.277 3.67 1.136  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + 1.456 * p")
      _lt_rest "$s" ; _lt_log 35b
    done ;}
  # 36a 36b: timbre 5, floor D
  #   A: D2 73.4, Eb3+30c 158.3, D4 293.7, F4 349.2 Hz
  #   B: B2 123.5, B3 246.9, D4 293.7, F#4 370.0 Hz | clash F4/F#4 beats 20.8 Hz
  _lt_v36a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init ; _lt_tf=1.456 ; _lt_guard 6.845
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-31 sin %-7 sin %-4 sin %-17.7  fade h 0.131 3.306 1.966 gain $gb
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-10 sin %-7 sin %-3 sin %-22      fade h 0.277 3.393 1.136  gain $g
      _lt_rest 0.786 ; _lt_log 36a
    done ;}
  _lt_v36b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init ; _lt_tf=1.456 ; _lt_guard 6.845
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-31 sin %-7 sin %-4 sin %-17.7  fade h 0.131 3.393 1.966 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-10 sin %-7 sin %-3 sin %-22      fade h 0.277 3.306 1.136  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + 1.456 * p")
      _lt_rest "$s" ; _lt_log 36b
    done ;}

  # ---- floor Db: voices 49 50 51 from restated 13 14 15; pedal Db4 277.2 Hz
  #      extension 48.4% (x1.484), guard 6.973 s, gain offset +2.5
  # 49a 49b: timbre 1, floor Db
  #   A: D1 36.7, D3+30c 149.4, Db4 277.2, E4 329.6 Hz
  #   B: Bb2 116.5, Bb3 233.1, Db4 277.2, F4 349.2 Hz | clash E4/F4 beats 19.6 Hz
  _lt_v49a () { local g=$1 ; _lt_init ; _lt_tf=1.484 ; _lt_guard 6.973
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-43 sin %-8 sin %-5 sin %-18.7  fade h 0.134 3.412 2.003 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-11 sin %-8 sin %-4 sin %-23     fade h 0.282 3.412 1.157  gain $g
      _lt_rest 0.801 ; _lt_log 49a
    done ;}
  _lt_v49b () { local g=$1 s= ; _lt_init ; _lt_tf=1.484 ; _lt_guard 6.973
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-43 sin %-8 sin %-5 sin %-18.7  fade h 0.134 3.412 2.003 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-11 sin %-8 sin %-4 sin %-23     fade h 0.282 3.412 1.157  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + 1.484 * p")
      _lt_rest "$s" ; _lt_log 49b
    done ;}
  # 50a 50b: timbre 2, floor Db
  #   A: D1 36.7, D3+30c 149.4, Db4 277.2, E4 329.6 Hz
  #   B: Bb2 116.5, Bb3 233.1, Db4 277.2, F4 349.2 Hz | clash E4/F4 beats 19.6 Hz
  _lt_v50a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.484 ; _lt_guard 6.973
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-43 sin %-8 sin %-5 sin %-18.7  fade h 0.134 3.738 2.003 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-11 sin %-8 sin %-4 sin %-23     fade h 0.282 3.738 1.157  gain $gb
      _lt_rest 1.988 ; _lt_log 50a
    done ;}
  _lt_v50b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.484 ; _lt_guard 6.973
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-43 sin %-8 sin %-5 sin %-18.7  fade h 0.134 3.738 2.003 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-11 sin %-8 sin %-4 sin %-23     fade h 0.282 3.738 1.157  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + 1.484 * p")
      _lt_rest "$s" ; _lt_log 50b
    done ;}
  # 51a 51b: timbre 5, floor Db
  #   A: Db2 69.3, D3+30c 149.4, Db4 277.2, E4 329.6 Hz
  #   B: Bb2 116.5, Bb3 233.1, Db4 277.2, F4 349.2 Hz | clash E4/F4 beats 19.6 Hz
  _lt_v51a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init ; _lt_tf=1.484 ; _lt_guard 6.973
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-32 sin %-8 sin %-5 sin %-18.7  fade h 0.134 3.368 2.003 gain $gb
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-11 sin %-8 sin %-4 sin %-23     fade h 0.282 3.457 1.157  gain $g
      _lt_rest 0.801 ; _lt_log 51a
    done ;}
  _lt_v51b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init ; _lt_tf=1.484 ; _lt_guard 6.973
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-32 sin %-8 sin %-5 sin %-18.7  fade h 0.134 3.457 2.003 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-11 sin %-8 sin %-4 sin %-23     fade h 0.282 3.368 1.157  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + 1.484 * p")
      _lt_rest "$s" ; _lt_log 51b
    done ;}

  # ---- floor C: voices 40 41 42 from 1 2 5; pedal C4 261.6 Hz
  #      extension 51.2% (x1.512), guard 7.108 s, gain offset +3
  # 40a 40b: timbre 1, floor C
  #   A: Db1 34.6, Db3+30c 141.0, C4 261.6, Eb4 311.1 Hz
  #   B: A2 110.0, A3 220.0, C4 261.6, E4 329.6 Hz | clash Eb4/E4 beats 18.5 Hz
  _lt_v40a () { local g=$1 ; _lt_init ; _lt_tf=1.512 ; _lt_guard 7.108
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-44 sin %-9 sin %-6 sin %-19.7  fade h 0.136 3.478 2.042 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-12 sin %-9 sin %-5 sin %-24     fade h 0.287 3.478 1.18  gain $g
      _lt_rest 0.817 ; _lt_log 40a
    done ;}
  _lt_v40b () { local g=$1 s= ; _lt_init ; _lt_tf=1.512 ; _lt_guard 7.108
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-44 sin %-9 sin %-6 sin %-19.7  fade h 0.136 3.478 2.042 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-12 sin %-9 sin %-5 sin %-24     fade h 0.287 3.478 1.18  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + 1.512 * p")
      _lt_rest "$s" ; _lt_log 40b
    done ;}
  # 41a 41b: timbre 2, floor C
  #   A: Db1 34.6, Db3+30c 141.0, C4 261.6, Eb4 311.1 Hz
  #   B: A2 110.0, A3 220.0, C4 261.6, E4 329.6 Hz | clash Eb4/E4 beats 18.5 Hz
  _lt_v41a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.512 ; _lt_guard 7.108
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-44 sin %-9 sin %-6 sin %-19.7  fade h 0.136 3.811 2.042 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-12 sin %-9 sin %-5 sin %-24     fade h 0.287 3.811 1.18  gain $gb
      _lt_rest 2.026 ; _lt_log 41a
    done ;}
  _lt_v41b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.512 ; _lt_guard 7.108
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-44 sin %-9 sin %-6 sin %-19.7  fade h 0.136 3.811 2.042 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-12 sin %-9 sin %-5 sin %-24     fade h 0.287 3.811 1.18  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + 1.512 * p")
      _lt_rest "$s" ; _lt_log 41b
    done ;}
  # 42a 42b: timbre 5, floor C
  #   A: C2 65.4, Db3+30c 141.0, C4 261.6, Eb4 311.1 Hz
  #   B: A2 110.0, A3 220.0, C4 261.6, E4 329.6 Hz | clash Eb4/E4 beats 18.5 Hz
  _lt_v42a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init ; _lt_tf=1.512 ; _lt_guard 7.108
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-33 sin %-9 sin %-6 sin %-19.7  fade h 0.136 3.433 2.042 gain $gb
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-12 sin %-9 sin %-5 sin %-24     fade h 0.287 3.524 1.18  gain $g
      _lt_rest 0.817 ; _lt_log 42a
    done ;}
  _lt_v42b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init ; _lt_tf=1.512 ; _lt_guard 7.108
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-33 sin %-9 sin %-6 sin %-19.7  fade h 0.136 3.524 2.042 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-12 sin %-9 sin %-5 sin %-24     fade h 0.287 3.433 1.18  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + 1.512 * p")
      _lt_rest "$s" ; _lt_log 42b
    done ;}

  # ---- floor B: voices 28 29 30 from restated 10 11 12; pedal B3 246.9 Hz
  #      extension 54.3% (x1.543), guard 7.251 s, gain offset +3.5
  # 28a 28b: timbre 1, floor B
  #   A: C1 32.7, C3+30c 133.1, B3 246.9, D4 293.7 Hz
  #   B: G#2 103.8, G#3 207.7, B3 246.9, D#4 311.1 Hz | clash D4/D#4 beats 17.5 Hz
  _lt_v28a () { local g=$1 ; _lt_init ; _lt_tf=1.543 ; _lt_guard 7.251
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-45 sin %-10 sin %-7 sin %-20.7  fade h 0.139 3.548 2.083 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-13 sin %-10 sin %-6 sin %-25    fade h 0.293 3.548 1.203  gain $g
      _lt_rest 0.833 ; _lt_log 28a
    done ;}
  _lt_v28b () { local g=$1 s= ; _lt_init ; _lt_tf=1.543 ; _lt_guard 7.251
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-45 sin %-10 sin %-7 sin %-20.7  fade h 0.139 3.548 2.083 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-13 sin %-10 sin %-6 sin %-25    fade h 0.293 3.548 1.203  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + 1.543 * p")
      _lt_rest "$s" ; _lt_log 28b
    done ;}
  # 29a 29b: timbre 2, floor B
  #   A: C1 32.7, C3+30c 133.1, B3 246.9, D4 293.7 Hz
  #   B: G#2 103.8, G#3 207.7, B3 246.9, D#4 311.1 Hz | clash D4/D#4 beats 17.5 Hz
  _lt_v29a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.543 ; _lt_guard 7.251
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-45 sin %-10 sin %-7 sin %-20.7  fade h 0.139 3.888 2.083 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-13 sin %-10 sin %-6 sin %-25    fade h 0.293 3.888 1.203  gain $gb
      _lt_rest 2.067 ; _lt_log 29a
    done ;}
  _lt_v29b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.543 ; _lt_guard 7.251
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-45 sin %-10 sin %-7 sin %-20.7  fade h 0.139 3.888 2.083 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-13 sin %-10 sin %-6 sin %-25    fade h 0.293 3.888 1.203  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + 1.543 * p")
      _lt_rest "$s" ; _lt_log 29b
    done ;}
  # 30a 30b: timbre 5, floor B
  #   A: B1 61.7, C3+30c 133.1, B3 246.9, D4 293.7 Hz
  #   B: G#2 103.8, G#3 207.7, B3 246.9, D#4 311.1 Hz | clash D4/D#4 beats 17.5 Hz
  _lt_v30a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init ; _lt_tf=1.543 ; _lt_guard 7.251
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-34 sin %-10 sin %-7 sin %-20.7  fade h 0.139 3.502 2.083 gain $gb
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-13 sin %-10 sin %-6 sin %-25    fade h 0.293 3.595 1.203  gain $g
      _lt_rest 0.833 ; _lt_log 30a
    done ;}
  _lt_v30b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init ; _lt_tf=1.543 ; _lt_guard 7.251
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-34 sin %-10 sin %-7 sin %-20.7  fade h 0.139 3.595 2.083 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-13 sin %-10 sin %-6 sin %-25    fade h 0.293 3.502 1.203  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + 1.543 * p")
      _lt_rest "$s" ; _lt_log 30b
    done ;}

  # ---- floor Bb: voices 22 23 24 from restated 7 8 9; pedal Bb3 233.1 Hz
  #      extension 57.5% (x1.575), guard 7.402 s, gain offset +4
  # 22a 22b: timbre 1, floor Bb
  #   A: B0 30.9, B2+30c 125.6, Bb3 233.1, Db4 277.2 Hz
  #   B: G2 98.0, G3 196.0, Bb3 233.1, D4 293.7 Hz | clash Db4/D4 beats 16.5 Hz
  _lt_v22a () { local g=$1 ; _lt_init ; _lt_tf=1.575 ; _lt_guard 7.402
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-46 sin %-11 sin %-8 sin %-21.7  fade h 0.142 3.622 2.126 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-14 sin %-11 sin %-7 sin %-26    fade h 0.299 3.622 1.228  gain $g
      _lt_rest 0.851 ; _lt_log 22a
    done ;}
  _lt_v22b () { local g=$1 s= ; _lt_init ; _lt_tf=1.575 ; _lt_guard 7.402
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-46 sin %-11 sin %-8 sin %-21.7  fade h 0.142 3.622 2.126 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-14 sin %-11 sin %-7 sin %-26    fade h 0.299 3.622 1.228  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + 1.575 * p")
      _lt_rest "$s" ; _lt_log 22b
    done ;}
  # 23a 23b: timbre 2, floor Bb
  #   A: B0 30.9, B2+30c 125.6, Bb3 233.1, Db4 277.2 Hz
  #   B: G2 98.0, G3 196.0, Bb3 233.1, D4 293.7 Hz | clash Db4/D4 beats 16.5 Hz
  _lt_v23a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.575 ; _lt_guard 7.402
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-46 sin %-11 sin %-8 sin %-21.7  fade h 0.142 3.969 2.126 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-14 sin %-11 sin %-7 sin %-26    fade h 0.299 3.969 1.228  gain $gb
      _lt_rest 2.111 ; _lt_log 23a
    done ;}
  _lt_v23b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.575 ; _lt_guard 7.402
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-46 sin %-11 sin %-8 sin %-21.7  fade h 0.142 3.969 2.126 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-14 sin %-11 sin %-7 sin %-26    fade h 0.299 3.969 1.228  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + 1.575 * p")
      _lt_rest "$s" ; _lt_log 23b
    done ;}
  # 24a 24b: timbre 5, floor Bb
  #   A: Bb1 58.3, B2+30c 125.6, Bb3 233.1, Db4 277.2 Hz
  #   B: G2 98.0, G3 196.0, Bb3 233.1, D4 293.7 Hz | clash Db4/D4 beats 16.5 Hz
  _lt_v24a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init ; _lt_tf=1.575 ; _lt_guard 7.402
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-35 sin %-11 sin %-8 sin %-21.7  fade h 0.142 3.575 2.126 gain $gb
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-14 sin %-11 sin %-7 sin %-26    fade h 0.299 3.67 1.228  gain $g
      _lt_rest 0.851 ; _lt_log 24a
    done ;}
  _lt_v24b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init ; _lt_tf=1.575 ; _lt_guard 7.402
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-35 sin %-11 sin %-8 sin %-21.7  fade h 0.142 3.67 2.126 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-14 sin %-11 sin %-7 sin %-26    fade h 0.299 3.575 1.228  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + 1.575 * p")
      _lt_rest "$s" ; _lt_log 24b
    done ;}

  # ---- floor A: voices 88 89 90 from 1 2 5 in A, floor change; pedal A3 220.0 Hz
  #      extension 60.9% (x1.609), guard 7.563 s, gain offset +4.5
  # 88a 88b: timbre 1, floor A
  #   A: Bb0 29.1, Bb2+30c 118.6, A3 220.0, C4 261.6 Hz
  #   B: F#2 92.5, F#3 185.0, A3 220.0, C#4 277.2 Hz | clash C4/C#4 beats 15.6 Hz
  _lt_v88a () { local g=$1 ; _lt_init ; _lt_tf=1.609 ; _lt_guard 7.563
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-47 sin %-12 sin %-9 sin %-22.7  fade h 0.145 3.701 2.172 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-15 sin %-12 sin %-8 sin %-27     fade h 0.306 3.701 1.255  gain $g
      _lt_rest 0.869 ; _lt_log 88a
    done ;}
  _lt_v88b () { local g=$1 s= ; _lt_init ; _lt_tf=1.609 ; _lt_guard 7.563
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-47 sin %-12 sin %-9 sin %-22.7  fade h 0.145 3.701 2.172 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-15 sin %-12 sin %-8 sin %-27     fade h 0.306 3.701 1.255  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + 1.609 * p")
      _lt_rest "$s" ; _lt_log 88b
    done ;}
  # 89a 89b: timbre 2, floor A
  #   A: Bb0 29.1, Bb2+30c 118.6, A3 220.0, C4 261.6 Hz
  #   B: F#2 92.5, F#3 185.0, A3 220.0, C#4 277.2 Hz | clash C4/C#4 beats 15.6 Hz
  _lt_v89a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.609 ; _lt_guard 7.563
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-47 sin %-12 sin %-9 sin %-22.7  fade h 0.145 4.055 2.172 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-15 sin %-12 sin %-8 sin %-27     fade h 0.306 4.055 1.255  gain $gb
      _lt_rest 2.156 ; _lt_log 89a
    done ;}
  _lt_v89b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.609 ; _lt_guard 7.563
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-47 sin %-12 sin %-9 sin %-22.7  fade h 0.145 4.055 2.172 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-15 sin %-12 sin %-8 sin %-27     fade h 0.306 4.055 1.255  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + 1.609 * p")
      _lt_rest "$s" ; _lt_log 89b
    done ;}
  # 90a 90b: timbre 5, floor A
  #   A: A1 55.0, Bb2+30c 118.6, A3 220.0, C4 261.6 Hz
  #   B: F#2 92.5, F#3 185.0, A3 220.0, C#4 277.2 Hz | clash C4/C#4 beats 15.6 Hz
  _lt_v90a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init ; _lt_tf=1.609 ; _lt_guard 7.563
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-36 sin %-12 sin %-9 sin %-22.7  fade h 0.145 3.653 2.172 gain $gb
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-15 sin %-12 sin %-8 sin %-27     fade h 0.306 3.749 1.255  gain $g
      _lt_rest 0.869 ; _lt_log 90a
    done ;}
  _lt_v90b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init ; _lt_tf=1.609 ; _lt_guard 7.563
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-36 sin %-12 sin %-9 sin %-22.7  fade h 0.145 3.749 2.172 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-15 sin %-12 sin %-8 sin %-27     fade h 0.306 3.653 1.255  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + 1.609 * p")
      _lt_rest "$s" ; _lt_log 90b
    done ;}

  # ---- floor Ab: voices 91 92 93 from 1 2 5 in Ab, floor change; pedal Ab3 207.7 Hz
  #      extension 64.5% (x1.645), guard 7.733 s, gain offset +5
  # 91a 91b: timbre 1, floor Ab
  #   A: A0 27.5, A2+30c 111.9, Ab3 207.7, B3 246.9 Hz
  #   B: F2 87.3, F3 174.6, Ab3 207.7, C4 261.6 Hz | clash B3/C4 beats 14.7 Hz
  _lt_v91a () { local g=$1 ; _lt_init ; _lt_tf=1.645 ; _lt_guard 7.733
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-48 sin %-13 sin %-10 sin %-23.7  fade h 0.148 3.784 2.221 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-16 sin %-13 sin %-9 sin %-28     fade h 0.313 3.784 1.283  gain $g
      _lt_rest 0.889 ; _lt_log 91a
    done ;}
  _lt_v91b () { local g=$1 s= ; _lt_init ; _lt_tf=1.645 ; _lt_guard 7.733
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-48 sin %-13 sin %-10 sin %-23.7  fade h 0.148 3.784 2.221 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-16 sin %-13 sin %-9 sin %-28     fade h 0.313 3.784 1.283  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + 1.645 * p")
      _lt_rest "$s" ; _lt_log 91b
    done ;}
  # 92a 92b: timbre 2, floor Ab
  #   A: A0 27.5, A2+30c 111.9, Ab3 207.7, B3 246.9 Hz
  #   B: F2 87.3, F3 174.6, Ab3 207.7, C4 261.6 Hz | clash B3/C4 beats 14.7 Hz
  _lt_v92a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.645 ; _lt_guard 7.733
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-48 sin %-13 sin %-10 sin %-23.7  fade h 0.148 4.146 2.221 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-16 sin %-13 sin %-9 sin %-28     fade h 0.313 4.146 1.283  gain $gb
      _lt_rest 2.205 ; _lt_log 92a
    done ;}
  _lt_v92b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.645 ; _lt_guard 7.733
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-48 sin %-13 sin %-10 sin %-23.7  fade h 0.148 4.146 2.221 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-16 sin %-13 sin %-9 sin %-28     fade h 0.313 4.146 1.283  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + 1.645 * p")
      _lt_rest "$s" ; _lt_log 92b
    done ;}
  # 93a 93b: timbre 5, floor Ab
  #   A: Ab1 51.9, A2+30c 111.9, Ab3 207.7, B3 246.9 Hz
  #   B: F2 87.3, F3 174.6, Ab3 207.7, C4 261.6 Hz | clash B3/C4 beats 14.7 Hz
  _lt_v93a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init ; _lt_tf=1.645 ; _lt_guard 7.733
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-37 sin %-13 sin %-10 sin %-23.7  fade h 0.148 3.735 2.221 gain $gb
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-16 sin %-13 sin %-9 sin %-28     fade h 0.313 3.834 1.283  gain $g
      _lt_rest 0.889 ; _lt_log 93a
    done ;}
  _lt_v93b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init ; _lt_tf=1.645 ; _lt_guard 7.733
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-37 sin %-13 sin %-10 sin %-23.7  fade h 0.148 3.834 2.221 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-16 sin %-13 sin %-9 sin %-28     fade h 0.313 3.735 1.283  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + 1.645 * p")
      _lt_rest "$s" ; _lt_log 93b
    done ;}

  # ---- deep G: voices 61 62 63 from 1 2 5 in G, floor change, an octave down; pedal G3 196.0 Hz
  #      extension 71.9% (x1.719), guard 8.082 s, gain offset +8
  # 61a 61b: timbre 1, deep G
  #   A: Ab0 26.0, Ab2+30c 105.6, G3 196.0, Bb3 233.1 Hz
  #   B: E2 82.4, E3 164.8, G3 196.0, B3 246.9 Hz | clash Bb3/B3 beats 13.9 Hz
  _lt_v61a () { local g=$1 ; _lt_init ; _lt_tf=1.72 ; _lt_guard 8.082
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-49 sin %-14 sin %-11 sin %-24.7  fade h 0.155 3.955 2.321 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-17 sin %-14 sin %-10 sin %-29     fade h 0.327 3.955 1.341  gain $g
      _lt_rest 0.929 ; _lt_log 61a
    done ;}
  _lt_v61b () { local g=$1 s= ; _lt_init ; _lt_tf=1.72 ; _lt_guard 8.082
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-49 sin %-14 sin %-11 sin %-24.7  fade h 0.155 3.955 2.321 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-17 sin %-14 sin %-10 sin %-29     fade h 0.327 3.955 1.341  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + 1.719 * p")
      _lt_rest "$s" ; _lt_log 61b
    done ;}
  # 62a 62b: timbre 2, deep G
  #   A: Ab0 26.0, Ab2+30c 105.6, G3 196.0, Bb3 233.1 Hz
  #   B: E2 82.4, E3 164.8, G3 196.0, B3 246.9 Hz | clash Bb3/B3 beats 13.9 Hz
  _lt_v62a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.72 ; _lt_guard 8.082
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-49 sin %-14 sin %-11 sin %-24.7  fade h 0.155 4.333 2.321 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-17 sin %-14 sin %-10 sin %-29     fade h 0.327 4.333 1.341  gain $gb
      _lt_rest 2.304 ; _lt_log 62a
    done ;}
  _lt_v62b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.72 ; _lt_guard 8.082
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-49 sin %-14 sin %-11 sin %-24.7  fade h 0.155 4.333 2.321 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-17 sin %-14 sin %-10 sin %-29     fade h 0.327 4.333 1.341  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + 1.719 * p")
      _lt_rest "$s" ; _lt_log 62b
    done ;}
  # 63a 63b: timbre 5, deep G
  #   A: G1 49.0, Ab2+30c 105.6, G3 196.0, Bb3 233.1 Hz
  #   B: E2 82.4, E3 164.8, G3 196.0, B3 246.9 Hz | clash Bb3/B3 beats 13.9 Hz
  _lt_v63a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init ; _lt_tf=1.72 ; _lt_guard 8.082
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-38 sin %-14 sin %-11 sin %-24.7  fade h 0.155 3.903 2.321 gain $gb
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-17 sin %-14 sin %-10 sin %-29     fade h 0.327 4.006 1.341  gain $g
      _lt_rest 0.929 ; _lt_log 63a
    done ;}
  _lt_v63b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init ; _lt_tf=1.72 ; _lt_guard 8.082
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-38 sin %-14 sin %-11 sin %-24.7  fade h 0.155 4.006 2.321 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-17 sin %-14 sin %-10 sin %-29     fade h 0.327 3.903 1.341  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + 1.719 * p")
      _lt_rest "$s" ; _lt_log 63b
    done ;}

  # ---- deep Gb: voices 64 65 66 from 1 2 5 in Gb, floor change, an octave down; pedal Gb3 185.0 Hz
  #      extension 76.2% (x1.762), guard 8.283 s, gain offset +8.5
  # 64a 64b: timbre 1, deep Gb
  #   A: G0 24.5, G2+30c 99.7, Gb3 185.0, A3 220.0 Hz
  #   B: Eb2 77.8, Eb3 155.6, Gb3 185.0, Bb3 233.1 Hz | clash A3/Bb3 beats 13.1 Hz
  _lt_v64a () { local g=$1 ; _lt_init ; _lt_tf=1.762 ; _lt_guard 8.283
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-50 sin %-15 sin %-12 sin %-25.7  fade h 0.159 4.053 2.379 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-18 sin %-15 sin %-11 sin %-30     fade h 0.335 4.053 1.375  gain $g
      _lt_rest 0.952 ; _lt_log 64a
    done ;}
  _lt_v64b () { local g=$1 s= ; _lt_init ; _lt_tf=1.762 ; _lt_guard 8.283
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-50 sin %-15 sin %-12 sin %-25.7  fade h 0.159 4.053 2.379 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-18 sin %-15 sin %-11 sin %-30     fade h 0.335 4.053 1.375  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + 1.762 * p")
      _lt_rest "$s" ; _lt_log 64b
    done ;}
  # 65a 65b: timbre 2, deep Gb
  #   A: G0 24.5, G2+30c 99.7, Gb3 185.0, A3 220.0 Hz
  #   B: Eb2 77.8, Eb3 155.6, Gb3 185.0, Bb3 233.1 Hz | clash A3/Bb3 beats 13.1 Hz
  _lt_v65a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.762 ; _lt_guard 8.283
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-50 sin %-15 sin %-12 sin %-25.7  fade h 0.159 4.441 2.379 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-18 sin %-15 sin %-11 sin %-30     fade h 0.335 4.441 1.375  gain $gb
      _lt_rest 2.361 ; _lt_log 65a
    done ;}
  _lt_v65b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.762 ; _lt_guard 8.283
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-50 sin %-15 sin %-12 sin %-25.7  fade h 0.159 4.441 2.379 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-18 sin %-15 sin %-11 sin %-30     fade h 0.335 4.441 1.375  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + 1.762 * p")
      _lt_rest "$s" ; _lt_log 65b
    done ;}
  # 66a 66b: timbre 5, deep Gb
  #   A: Gb1 46.2, G2+30c 99.7, Gb3 185.0, A3 220.0 Hz
  #   B: Eb2 77.8, Eb3 155.6, Gb3 185.0, Bb3 233.1 Hz | clash A3/Bb3 beats 13.1 Hz
  _lt_v66a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init ; _lt_tf=1.762 ; _lt_guard 8.283
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-39 sin %-15 sin %-12 sin %-25.7  fade h 0.159 4 2.379 gain $gb
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-18 sin %-15 sin %-11 sin %-30     fade h 0.335 4.106 1.375  gain $g
      _lt_rest 0.952 ; _lt_log 66a
    done ;}
  _lt_v66b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init ; _lt_tf=1.762 ; _lt_guard 8.283
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-39 sin %-15 sin %-12 sin %-25.7  fade h 0.159 4.106 2.379 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-18 sin %-15 sin %-11 sin %-30     fade h 0.335 4 1.375  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + 1.762 * p")
      _lt_rest "$s" ; _lt_log 66b
    done ;}

  # ---- deep F: voices 67 68 69 from 1 2 5 in F, floor change, an octave down; pedal F3 174.6 Hz
  #      extension 80.8% (x1.808), guard 8.496 s, gain offset +9
  # 67a 67b: timbre 1, deep F
  #   A: Gb0 23.1, Gb2+30c 94.1, F3 174.6, Ab3 207.7 Hz
  #   B: D2 73.4, D3 146.8, F3 174.6, A3 220.0 Hz | clash Ab3/A3 beats 12.3 Hz
  _lt_v67a () { local g=$1 ; _lt_init ; _lt_tf=1.808 ; _lt_guard 8.496
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-51 sin %-16 sin %-13 sin %-26.7  fade h 0.163 4.157 2.44 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-19 sin %-16 sin %-12 sin %-31     fade h 0.343 4.157 1.41  gain $g
      _lt_rest 0.976 ; _lt_log 67a
    done ;}
  _lt_v67b () { local g=$1 s= ; _lt_init ; _lt_tf=1.808 ; _lt_guard 8.496
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-51 sin %-16 sin %-13 sin %-26.7  fade h 0.163 4.157 2.44 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-19 sin %-16 sin %-12 sin %-31     fade h 0.343 4.157 1.41  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + 1.808 * p")
      _lt_rest "$s" ; _lt_log 67b
    done ;}
  # 68a 68b: timbre 2, deep F
  #   A: Gb0 23.1, Gb2+30c 94.1, F3 174.6, Ab3 207.7 Hz
  #   B: D2 73.4, D3 146.8, F3 174.6, A3 220.0 Hz | clash Ab3/A3 beats 12.3 Hz
  _lt_v68a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.808 ; _lt_guard 8.496
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-51 sin %-16 sin %-13 sin %-26.7  fade h 0.163 4.555 2.44 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-19 sin %-16 sin %-12 sin %-31     fade h 0.343 4.555 1.41  gain $gb
      _lt_rest 2.422 ; _lt_log 68a
    done ;}
  _lt_v68b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.808 ; _lt_guard 8.496
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-51 sin %-16 sin %-13 sin %-26.7  fade h 0.163 4.555 2.44 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-19 sin %-16 sin %-12 sin %-31     fade h 0.343 4.555 1.41  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + 1.808 * p")
      _lt_rest "$s" ; _lt_log 68b
    done ;}
  # 69a 69b: timbre 5, deep F
  #   A: F1 43.7, Gb2+30c 94.1, F3 174.6, Ab3 207.7 Hz
  #   B: D2 73.4, D3 146.8, F3 174.6, A3 220.0 Hz | clash Ab3/A3 beats 12.3 Hz
  _lt_v69a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init ; _lt_tf=1.808 ; _lt_guard 8.496
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-40 sin %-16 sin %-13 sin %-26.7  fade h 0.163 4.103 2.44 gain $gb
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-19 sin %-16 sin %-12 sin %-31     fade h 0.343 4.212 1.41  gain $g
      _lt_rest 0.976 ; _lt_log 69a
    done ;}
  _lt_v69b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init ; _lt_tf=1.808 ; _lt_guard 8.496
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-40 sin %-16 sin %-13 sin %-26.7  fade h 0.163 4.212 2.44 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-19 sin %-16 sin %-12 sin %-31     fade h 0.343 4.103 1.41  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + 1.808 * p")
      _lt_rest "$s" ; _lt_log 69b
    done ;}

  # ---- deep E: voices 94 95 96 from 1 2 5 in E, floor change, an octave down; pedal E3 164.8 Hz
  #      extension 85.6% (x1.856), guard 8.721 s, gain offset +9.5
  # 94a 94b: timbre 1, deep E
  #   A: F0 21.8, F2+30c 88.8, E3 164.8, G3 196.0 Hz
  #   B: C#2 69.3, C#3 138.6, E3 164.8, G#3 207.7 Hz | clash G3/G#3 beats 11.7 Hz
  _lt_v94a () { local g=$1 ; _lt_init ; _lt_tf=1.856 ; _lt_guard 8.721
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-52 sin %-17 sin %-14 sin %-27.7  fade h 0.167 4.268 2.505 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-20 sin %-17 sin %-13 sin %-32     fade h 0.353 4.268 1.447  gain $g
      _lt_rest 1.002 ; _lt_log 94a
    done ;}
  _lt_v94b () { local g=$1 s= ; _lt_init ; _lt_tf=1.856 ; _lt_guard 8.721
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-52 sin %-17 sin %-14 sin %-27.7  fade h 0.167 4.268 2.505 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-20 sin %-17 sin %-13 sin %-32     fade h 0.353 4.268 1.447  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + 1.856 * p")
      _lt_rest "$s" ; _lt_log 94b
    done ;}
  # 95a 95b: timbre 2, deep E
  #   A: F0 21.8, F2+30c 88.8, E3 164.8, G3 196.0 Hz
  #   B: C#2 69.3, C#3 138.6, E3 164.8, G#3 207.7 Hz | clash G3/G#3 beats 11.7 Hz
  _lt_v95a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.856 ; _lt_guard 8.721
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-52 sin %-17 sin %-14 sin %-27.7  fade h 0.167 4.676 2.505 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-20 sin %-17 sin %-13 sin %-32     fade h 0.353 4.676 1.447  gain $gb
      _lt_rest 2.487 ; _lt_log 95a
    done ;}
  _lt_v95b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.856 ; _lt_guard 8.721
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-52 sin %-17 sin %-14 sin %-27.7  fade h 0.167 4.676 2.505 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-20 sin %-17 sin %-13 sin %-32     fade h 0.353 4.676 1.447  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + 1.856 * p")
      _lt_rest "$s" ; _lt_log 95b
    done ;}
  # 96a 96b: timbre 5, deep E
  #   A: E1 41.2, F2+30c 88.8, E3 164.8, G3 196.0 Hz
  #   B: C#2 69.3, C#3 138.6, E3 164.8, G#3 207.7 Hz | clash G3/G#3 beats 11.7 Hz
  _lt_v96a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init ; _lt_tf=1.856 ; _lt_guard 8.721
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-41 sin %-17 sin %-14 sin %-27.7  fade h 0.167 4.212 2.505 gain $gb
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-20 sin %-17 sin %-13 sin %-32     fade h 0.353 4.324 1.447  gain $g
      _lt_rest 1.002 ; _lt_log 96a
    done ;}
  _lt_v96b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init ; _lt_tf=1.856 ; _lt_guard 8.721
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-41 sin %-17 sin %-14 sin %-27.7  fade h 0.167 4.324 2.505 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-20 sin %-17 sin %-13 sin %-32     fade h 0.353 4.212 1.447  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + 1.856 * p")
      _lt_rest "$s" ; _lt_log 96b
    done ;}

  # ---- deep Eb: voices 52 53 54 from floor Eb an octave down; pedal Eb3 155.6 Hz
  #      extension 90.6% (x1.906), guard 8.96 s, gain offset +10
  # 52a 52b: timbre 1, deep Eb
  #   A: E0 20.6, E2+30c 83.8, Eb3 155.6, Gb3 185.0 Hz
  #   B: C2 65.4, C3 130.8, Eb3 155.6, G3 196.0 Hz | clash Gb3/G3 beats 11.0 Hz
  _lt_v52a () { local g=$1 ; _lt_init ; _lt_tf=1.906 ; _lt_guard 8.96
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-53 sin %-18 sin %-15 sin %-28.7  fade h 0.172 4.385 2.574 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-21 sin %-18 sin %-14 sin %-33       fade h 0.362 4.385 1.487  gain $g
      _lt_rest 1.029 ; _lt_log 52a
    done ;}
  _lt_v52b () { local g=$1 s= ; _lt_init ; _lt_tf=1.906 ; _lt_guard 8.96
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-53 sin %-18 sin %-15 sin %-28.7  fade h 0.172 4.385 2.574 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-21 sin %-18 sin %-14 sin %-33       fade h 0.362 4.385 1.487  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + 1.906 * p")
      _lt_rest "$s" ; _lt_log 52b
    done ;}
  # 53a 53b: timbre 2, deep Eb
  #   A: E0 20.6, E2+30c 83.8, Eb3 155.6, Gb3 185.0 Hz
  #   B: C2 65.4, C3 130.8, Eb3 155.6, G3 196.0 Hz | clash Gb3/G3 beats 11.0 Hz
  _lt_v53a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.906 ; _lt_guard 8.96
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-53 sin %-18 sin %-15 sin %-28.7  fade h 0.172 4.804 2.574 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-21 sin %-18 sin %-14 sin %-33       fade h 0.362 4.804 1.487  gain $gb
      _lt_rest 2.555 ; _lt_log 53a
    done ;}
  _lt_v53b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=1.906 ; _lt_guard 8.96
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-53 sin %-18 sin %-15 sin %-28.7  fade h 0.172 4.804 2.574 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-21 sin %-18 sin %-14 sin %-33       fade h 0.362 4.804 1.487  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + 1.906 * p")
      _lt_rest "$s" ; _lt_log 53b
    done ;}
  # 54a 54b: timbre 5, deep Eb
  #   A: Eb1 38.9, E2+30c 83.8, Eb3 155.6, Gb3 185.0 Hz
  #   B: C2 65.4, C3 130.8, Eb3 155.6, G3 196.0 Hz | clash Gb3/G3 beats 11.0 Hz
  _lt_v54a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init ; _lt_tf=1.906 ; _lt_guard 8.96
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-42 sin %-18 sin %-15 sin %-28.7  fade h 0.172 4.328 2.574 gain $gb
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-21 sin %-18 sin %-14 sin %-33       fade h 0.362 4.442 1.487  gain $g
      _lt_rest 1.029 ; _lt_log 54a
    done ;}
  _lt_v54b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init ; _lt_tf=1.906 ; _lt_guard 8.96
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-42 sin %-18 sin %-15 sin %-28.7  fade h 0.172 4.442 2.574 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-21 sin %-18 sin %-14 sin %-33       fade h 0.362 4.328 1.487  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + 1.906 * p")
      _lt_rest "$s" ; _lt_log 54b
    done ;}

  # ---- deep Db: voices 55 56 57 from floor Db an octave down; pedal Db3 138.6 Hz
  #      extension 101.7% (x2.017), guard 9.482 s, gain offset +11
  # 55a 55b: timbre 1, deep Db
  #   A: D0 18.4, D2+30c 74.7, Db3 138.6, E3 164.8 Hz
  #   B: Bb1 58.3, Bb2 116.5, Db3 138.6, F3 174.6 Hz | clash E3/F3 beats 9.8 Hz
  _lt_v55a () { local g=$1 ; _lt_init ; _lt_tf=2.017 ; _lt_guard 9.482
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-55 sin %-20 sin %-17 sin %-30.7  fade h 0.182 4.64 2.724 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-23 sin %-20 sin %-16 sin %-35     fade h 0.383 4.64 1.574  gain $g
      _lt_rest 1.089 ; _lt_log 55a
    done ;}
  _lt_v55b () { local g=$1 s= ; _lt_init ; _lt_tf=2.017 ; _lt_guard 9.482
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-55 sin %-20 sin %-17 sin %-30.7  fade h 0.182 4.64 2.724 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-23 sin %-20 sin %-16 sin %-35     fade h 0.383 4.64 1.574  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + 2.017 * p")
      _lt_rest "$s" ; _lt_log 55b
    done ;}
  # 56a 56b: timbre 2, deep Db
  #   A: D0 18.4, D2+30c 74.7, Db3 138.6, E3 164.8 Hz
  #   B: Bb1 58.3, Bb2 116.5, Db3 138.6, F3 174.6 Hz | clash E3/F3 beats 9.8 Hz
  _lt_v56a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=2.017 ; _lt_guard 9.482
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-55 sin %-20 sin %-17 sin %-30.7  fade h 0.182 5.084 2.724 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-23 sin %-20 sin %-16 sin %-35     fade h 0.383 5.084 1.574  gain $gb
      _lt_rest 2.703 ; _lt_log 56a
    done ;}
  _lt_v56b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=2.017 ; _lt_guard 9.482
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-55 sin %-20 sin %-17 sin %-30.7  fade h 0.182 5.084 2.724 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-23 sin %-20 sin %-16 sin %-35     fade h 0.383 5.084 1.574  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + 2.017 * p")
      _lt_rest "$s" ; _lt_log 56b
    done ;}
  # 57a 57b: timbre 5, deep Db
  #   A: Db1 34.6, D2+30c 74.7, Db3 138.6, E3 164.8 Hz
  #   B: Bb1 58.3, Bb2 116.5, Db3 138.6, F3 174.6 Hz | clash E3/F3 beats 9.8 Hz
  _lt_v57a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init ; _lt_tf=2.017 ; _lt_guard 9.482
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-44 sin %-20 sin %-17 sin %-30.7  fade h 0.182 4.58 2.724 gain $gb
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-23 sin %-20 sin %-16 sin %-35     fade h 0.383 4.701 1.574  gain $g
      _lt_rest 1.089 ; _lt_log 57a
    done ;}
  _lt_v57b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init ; _lt_tf=2.017 ; _lt_guard 9.482
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-44 sin %-20 sin %-17 sin %-30.7  fade h 0.182 4.701 2.724 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-23 sin %-20 sin %-16 sin %-35     fade h 0.383 4.58 1.574  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + 2.017 * p")
      _lt_rest "$s" ; _lt_log 57b
    done ;}

  # ---- deep C: voices 58 59 60 from floor C an octave down; pedal C3 130.8 Hz
  #      extension 107.8% (x2.078), guard 9.767 s, gain offset +11.5
  # 58a 58b: timbre 1, deep C
  #   A: Db0 17.3, Db2+30c 70.5, C3 130.8, Eb3 155.6 Hz
  #   B: A1 55.0, A2 110.0, C3 130.8, E3 164.8 Hz | clash Eb3/E3 beats 9.3 Hz
  _lt_v58a () { local g=$1 ; _lt_init ; _lt_tf=2.078 ; _lt_guard 9.767
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-56 sin %-21 sin %-18 sin %-31.7  fade h 0.187 4.779 2.805 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-24 sin %-21 sin %-17 sin %-36     fade h 0.395 4.779 1.621  gain $g
      _lt_rest 1.122 ; _lt_log 58a
    done ;}
  _lt_v58b () { local g=$1 s= ; _lt_init ; _lt_tf=2.078 ; _lt_guard 9.767
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-56 sin %-21 sin %-18 sin %-31.7  fade h 0.187 4.779 2.805 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-24 sin %-21 sin %-17 sin %-36     fade h 0.395 4.779 1.621  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + 2.078 * p")
      _lt_rest "$s" ; _lt_log 58b
    done ;}
  # 59a 59b: timbre 2, deep C
  #   A: Db0 17.3, Db2+30c 70.5, C3 130.8, Eb3 155.6 Hz
  #   B: A1 55.0, A2 110.0, C3 130.8, E3 164.8 Hz | clash Eb3/E3 beats 9.3 Hz
  _lt_v59a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=2.078 ; _lt_guard 9.767
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-56 sin %-21 sin %-18 sin %-31.7  fade h 0.187 5.237 2.805 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-24 sin %-21 sin %-17 sin %-36     fade h 0.395 5.237 1.621  gain $gb
      _lt_rest 2.785 ; _lt_log 59a
    done ;}
  _lt_v59b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=2.078 ; _lt_guard 9.767
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-56 sin %-21 sin %-18 sin %-31.7  fade h 0.187 5.237 2.805 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-24 sin %-21 sin %-17 sin %-36     fade h 0.395 5.237 1.621  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + 2.078 * p")
      _lt_rest "$s" ; _lt_log 59b
    done ;}
  # 60a 60b: timbre 5, deep C
  #   A: C1 32.7, Db2+30c 70.5, C3 130.8, Eb3 155.6 Hz
  #   B: A1 55.0, A2 110.0, C3 130.8, E3 164.8 Hz | clash Eb3/E3 beats 9.3 Hz
  _lt_v60a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init ; _lt_tf=2.078 ; _lt_guard 9.767
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-45 sin %-21 sin %-18 sin %-31.7  fade h 0.187 4.717 2.805 gain $gb
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-24 sin %-21 sin %-17 sin %-36     fade h 0.395 4.842 1.621  gain $g
      _lt_rest 1.122 ; _lt_log 60a
    done ;}
  _lt_v60b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init ; _lt_tf=2.078 ; _lt_guard 9.767
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-45 sin %-21 sin %-18 sin %-31.7  fade h 0.187 4.842 2.805 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-24 sin %-21 sin %-17 sin %-36     fade h 0.395 4.717 1.621  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + 2.078 * p")
      _lt_rest "$s" ; _lt_log 60b
    done ;}

  # ---- deep long Bb: voices 43 44 45 from floor Bb an octave down; pedal Bb2 116.5 Hz
  #      extension 121.0% (x2.21), guard 10.387 s, gain offset +12.5
  # 43a 43b: timbre 1, deep long Bb
  #   A: B-1 15.4, B1+30c 62.8, Bb2 116.5, Db3 138.6 Hz
  #   B: G1 49.0, G2 98.0, Bb2 116.5, D3 146.8 Hz | clash Db3/D3 beats 8.2 Hz
  _lt_v43a () { local g=$1 ; _lt_init ; _lt_tf=2.21 ; _lt_guard 10.387
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-58 sin %-23 sin %-20 sin %-33.7  fade h 0.199 5.083 2.984 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-26 sin %-23 sin %-19 sin %-38    fade h 0.42 5.083 1.724  gain $g
      _lt_rest 1.193 ; _lt_log 43a
    done ;}
  _lt_v43b () { local g=$1 s= ; _lt_init ; _lt_tf=2.21 ; _lt_guard 10.387
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-58 sin %-23 sin %-20 sin %-33.7  fade h 0.199 5.083 2.984 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-26 sin %-23 sin %-19 sin %-38    fade h 0.42 5.083 1.724  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + 2.21 * p")
      _lt_rest "$s" ; _lt_log 43b
    done ;}
  # 44a 44b: timbre 2, deep long Bb
  #   A: B-1 15.4, B1+30c 62.8, Bb2 116.5, Db3 138.6 Hz
  #   B: G1 49.0, G2 98.0, Bb2 116.5, D3 146.8 Hz | clash Db3/D3 beats 8.2 Hz
  _lt_v44a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=2.21 ; _lt_guard 10.387
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-58 sin %-23 sin %-20 sin %-33.7  fade h 0.199 5.569 2.984 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-26 sin %-23 sin %-19 sin %-38    fade h 0.42 5.569 1.724  gain $gb
      _lt_rest 2.961 ; _lt_log 44a
    done ;}
  _lt_v44b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=2.21 ; _lt_guard 10.387
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-58 sin %-23 sin %-20 sin %-33.7  fade h 0.199 5.569 2.984 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-26 sin %-23 sin %-19 sin %-38    fade h 0.42 5.569 1.724  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + 2.21 * p")
      _lt_rest "$s" ; _lt_log 44b
    done ;}
  # 45a 45b: timbre 5, deep long Bb
  #   A: Bb0 29.1, B1+30c 62.8, Bb2 116.5, Db3 138.6 Hz
  #   B: G1 49.0, G2 98.0, Bb2 116.5, D3 146.8 Hz | clash Db3/D3 beats 8.2 Hz
  _lt_v45a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init ; _lt_tf=2.21 ; _lt_guard 10.387
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-47 sin %-23 sin %-20 sin %-33.7  fade h 0.199 5.017 2.984 gain $gb
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-26 sin %-23 sin %-19 sin %-38    fade h 0.42 5.149 1.724  gain $g
      _lt_rest 1.193 ; _lt_log 45a
    done ;}
  _lt_v45b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init ; _lt_tf=2.21 ; _lt_guard 10.387
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-47 sin %-23 sin %-20 sin %-33.7  fade h 0.199 5.149 2.984 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-26 sin %-23 sin %-19 sin %-38    fade h 0.42 5.017 1.724  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + 2.21 * p")
      _lt_rest "$s" ; _lt_log 45b
    done ;}

  # ---- deep A: voices 70 71 72 from 1 2 5 in A, floor change, an octave down; pedal A2 110.0 Hz
  #      extension 128.2% (x2.282), guard 10.725 s, gain offset +13.23
  # 70a 70b: timbre 1, deep A
  #   A: Bb-1 14.6, Bb1+30c 59.3, A2 110.0, C3 130.8 Hz
  #   B: F#1 46.2, F#2 92.5, A2 110.0, C#3 138.6 Hz | clash C3/C#3 beats 7.8 Hz
  _lt_v70a () { local g=$1 ; _lt_init ; _lt_tf=2.282 ; _lt_guard 10.725
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-59 sin %-24 sin %-21 sin %-34.7  fade h 0.205 5.248 3.081 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-27 sin %-24 sin %-20 sin %-39     fade h 0.434 5.248 1.78  gain $g
      _lt_rest 1.232 ; _lt_log 70a
    done ;}
  _lt_v70b () { local g=$1 s= ; _lt_init ; _lt_tf=2.282 ; _lt_guard 10.725
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-59 sin %-24 sin %-21 sin %-34.7  fade h 0.205 5.248 3.081 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-27 sin %-24 sin %-20 sin %-39     fade h 0.434 5.248 1.78  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + 2.282 * p")
      _lt_rest "$s" ; _lt_log 70b
    done ;}
  # 71a 71b: timbre 2, deep A
  #   A: Bb-1 14.6, Bb1+30c 59.3, A2 110.0, C3 130.8 Hz
  #   B: F#1 46.2, F#2 92.5, A2 110.0, C#3 138.6 Hz | clash C3/C#3 beats 7.8 Hz
  _lt_v71a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=2.282 ; _lt_guard 10.725
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-59 sin %-24 sin %-21 sin %-34.7  fade h 0.205 5.751 3.081 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-27 sin %-24 sin %-20 sin %-39     fade h 0.434 5.751 1.78  gain $gb
      _lt_rest 3.058 ; _lt_log 71a
    done ;}
  _lt_v71b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=2.282 ; _lt_guard 10.725
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-59 sin %-24 sin %-21 sin %-34.7  fade h 0.205 5.751 3.081 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-27 sin %-24 sin %-20 sin %-39     fade h 0.434 5.751 1.78  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + 2.282 * p")
      _lt_rest "$s" ; _lt_log 71b
    done ;}
  # 72a 72b: timbre 5, deep A
  #   A: A0 27.5, Bb1+30c 59.3, A2 110.0, C3 130.8 Hz
  #   B: F#1 46.2, F#2 92.5, A2 110.0, C#3 138.6 Hz | clash C3/C#3 beats 7.8 Hz
  _lt_v72a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init ; _lt_tf=2.282 ; _lt_guard 10.725
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-48 sin %-24 sin %-21 sin %-34.7  fade h 0.205 5.18 3.081 gain $gb
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-27 sin %-24 sin %-20 sin %-39     fade h 0.434 5.317 1.78  gain $g
      _lt_rest 1.232 ; _lt_log 72a
    done ;}
  _lt_v72b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init ; _lt_tf=2.282 ; _lt_guard 10.725
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-48 sin %-24 sin %-21 sin %-34.7  fade h 0.205 5.317 3.081 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-27 sin %-24 sin %-20 sin %-39     fade h 0.434 5.18 1.78  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + 2.282 * p")
      _lt_rest "$s" ; _lt_log 72b
    done ;}

  # ---- deep G low: voices 73 74 75 from 1 2 5 in G, floor change, two octaves below G4 pedal; pedal G2 98.0 Hz
  #      extension 143.9% (x2.439), guard 11.463 s, gain offset +14.69
  # 73a 73b: timbre 1, deep G low
  #   A: Ab-1 13.0, Ab1+30c 52.8, G2 98.0, Bb2 116.5 Hz
  #   B: E1 41.2, E2 82.4, G2 98.0, B2 123.5 Hz | clash Bb2/B2 beats 6.9 Hz
  _lt_v73a () { local g=$1 ; _lt_init ; _lt_tf=2.439 ; _lt_guard 11.463
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-61 sin %-26 sin %-23 sin %-36.7  fade h 0.22 5.61 3.293 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-29 sin %-26 sin %-22 sin %-41     fade h 0.463 5.61 1.902  gain $g
      _lt_rest 1.317 ; _lt_log 73a
    done ;}
  _lt_v73b () { local g=$1 s= ; _lt_init ; _lt_tf=2.439 ; _lt_guard 11.463
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-61 sin %-26 sin %-23 sin %-36.7  fade h 0.22 5.61 3.293 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-29 sin %-26 sin %-22 sin %-41     fade h 0.463 5.61 1.902  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + 2.439 * p")
      _lt_rest "$s" ; _lt_log 73b
    done ;}
  # 74a 74b: timbre 2, deep G low
  #   A: Ab-1 13.0, Ab1+30c 52.8, G2 98.0, Bb2 116.5 Hz
  #   B: E1 41.2, E2 82.4, G2 98.0, B2 123.5 Hz | clash Bb2/B2 beats 6.9 Hz
  _lt_v74a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=2.439 ; _lt_guard 11.463
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-61 sin %-26 sin %-23 sin %-36.7  fade h 0.22 6.146 3.293 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-29 sin %-26 sin %-22 sin %-41     fade h 0.463 6.146 1.902  gain $gb
      _lt_rest 3.268 ; _lt_log 74a
    done ;}
  _lt_v74b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=2.439 ; _lt_guard 11.463
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-61 sin %-26 sin %-23 sin %-36.7  fade h 0.22 6.146 3.293 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-29 sin %-26 sin %-22 sin %-41     fade h 0.463 6.146 1.902  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + 2.439 * p")
      _lt_rest "$s" ; _lt_log 74b
    done ;}
  # 75a 75b: timbre 5, deep G low
  #   A: G0 24.5, Ab1+30c 52.8, G2 98.0, Bb2 116.5 Hz
  #   B: E1 41.2, E2 82.4, G2 98.0, B2 123.5 Hz | clash Bb2/B2 beats 6.9 Hz
  _lt_v75a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init ; _lt_tf=2.439 ; _lt_guard 11.463
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-50 sin %-26 sin %-23 sin %-36.7  fade h 0.22 5.536 3.293 gain $gb
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-29 sin %-26 sin %-22 sin %-41     fade h 0.463 5.683 1.902  gain $g
      _lt_rest 1.317 ; _lt_log 75a
    done ;}
  _lt_v75b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init ; _lt_tf=2.439 ; _lt_guard 11.463
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-50 sin %-26 sin %-23 sin %-36.7  fade h 0.22 5.683 3.293 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-29 sin %-26 sin %-22 sin %-41     fade h 0.463 5.536 1.902  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + 2.439 * p")
      _lt_rest "$s" ; _lt_log 75b
    done ;}

  # ---- deep E low: voices 76 77 78 from 1 2 5 at pedal E2, floor change; pedal 82.4 Hz
  #      extension 171.1% (x2.711), guard 12.743 s, gain offset +16.88
  # 76a 76b: timbre 1, deep E low
  #   A: F-1 10.9, F1+30c 44.4, E2 82.4, G2 98.0 Hz
  #   B: C#1 34.6, C#2 69.3, E2 82.4, G#2 103.8 Hz | clash G2/G#2 beats 5.8 Hz
  _lt_v76a () { local g=$1 ; _lt_init ; _lt_tf=2.711 ; _lt_guard 12.743
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-64 sin %-29 sin %-26 sin %-39.7  fade h 0.244 6.236 3.66 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-32 sin %-29 sin %-25 sin %-44     fade h 0.515 6.236 2.115  gain $g
      _lt_rest 1.464 ; _lt_log 76a
    done ;}
  _lt_v76b () { local g=$1 s= ; _lt_init ; _lt_tf=2.711 ; _lt_guard 12.743
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-64 sin %-29 sin %-26 sin %-39.7  fade h 0.244 6.236 3.66 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-32 sin %-29 sin %-25 sin %-44     fade h 0.515 6.236 2.115  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + 2.711 * p")
      _lt_rest "$s" ; _lt_log 76b
    done ;}
  # 77a 77b: timbre 2, deep E low
  #   A: F-1 10.9, F1+30c 44.4, E2 82.4, G2 98.0 Hz
  #   B: C#1 34.6, C#2 69.3, E2 82.4, G#2 103.8 Hz | clash G2/G#2 beats 5.8 Hz
  _lt_v77a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=2.711 ; _lt_guard 12.743
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-64 sin %-29 sin %-26 sin %-39.7  fade h 0.244 6.832 3.66 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-32 sin %-29 sin %-25 sin %-44     fade h 0.515 6.832 2.115  gain $gb
      _lt_rest 3.633 ; _lt_log 77a
    done ;}
  _lt_v77b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=2.711 ; _lt_guard 12.743
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-64 sin %-29 sin %-26 sin %-39.7  fade h 0.244 6.832 3.66 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-32 sin %-29 sin %-25 sin %-44     fade h 0.515 6.832 2.115  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + 2.711 * p")
      _lt_rest "$s" ; _lt_log 77b
    done ;}
  # 78a 78b: timbre 5, deep E low
  #   A: E0 20.6, F1+30c 44.4, E2 82.4, G2 98.0 Hz
  #   B: C#1 34.6, C#2 69.3, E2 82.4, G#2 103.8 Hz | clash G2/G#2 beats 5.8 Hz
  _lt_v78a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init ; _lt_tf=2.711 ; _lt_guard 12.743
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-53 sin %-29 sin %-26 sin %-39.7  fade h 0.244 6.154 3.66 gain $gb
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-32 sin %-29 sin %-25 sin %-44     fade h 0.515 6.317 2.115  gain $g
      _lt_rest 1.464 ; _lt_log 78a
    done ;}
  _lt_v78b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init ; _lt_tf=2.711 ; _lt_guard 12.743
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-53 sin %-29 sin %-26 sin %-39.7  fade h 0.244 6.317 3.66 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-32 sin %-29 sin %-25 sin %-44     fade h 0.515 6.154 2.115  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + 2.711 * p")
      _lt_rest "$s" ; _lt_log 78b
    done ;}

  # ---- deep B low: voices 79 80 81 from 1 2 5 at pedal B1, floor change; pedal 61.7 Hz
  #      extension 228.4% (x3.284), guard 15.436 s, gain offset +20.54
  # 79a 79b: timbre 1, deep B low
  #   A: C-1 8.2, C1+30c 33.3, B1 61.7, D2 73.4 Hz
  #   B: G#0 26.0, G#1 51.9, B1 61.7, D#2 77.8 Hz | clash D2/D#2 beats 4.4 Hz
  _lt_v79a () { local g=$1 ; _lt_init ; _lt_tf=3.284 ; _lt_guard 15.436
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-69 sin %-34 sin %-31 sin %-44.7  fade h 0.296 7.554 4.434 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-37 sin %-34 sin %-30 sin %-49     fade h 0.624 7.554 2.562  gain $g
      _lt_rest 1.773 ; _lt_log 79a
    done ;}
  _lt_v79b () { local g=$1 s= ; _lt_init ; _lt_tf=3.284 ; _lt_guard 15.436
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-69 sin %-34 sin %-31 sin %-44.7  fade h 0.296 7.554 4.434 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-37 sin %-34 sin %-30 sin %-49     fade h 0.624 7.554 2.562  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + 3.284 * p")
      _lt_rest "$s" ; _lt_log 79b
    done ;}
  # 80a 80b: timbre 2, deep B low
  #   A: C-1 8.2, C1+30c 33.3, B1 61.7, D2 73.4 Hz
  #   B: G#0 26.0, G#1 51.9, B1 61.7, D#2 77.8 Hz | clash D2/D#2 beats 4.4 Hz
  _lt_v80a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=3.284 ; _lt_guard 15.436
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-69 sin %-34 sin %-31 sin %-44.7  fade h 0.296 8.276 4.434 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-37 sin %-34 sin %-30 sin %-49     fade h 0.624 8.276 2.562  gain $gb
      _lt_rest 4.401 ; _lt_log 80a
    done ;}
  _lt_v80b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=3.284 ; _lt_guard 15.436
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-69 sin %-34 sin %-31 sin %-44.7  fade h 0.296 8.276 4.434 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-37 sin %-34 sin %-30 sin %-49     fade h 0.624 8.276 2.562  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + 3.284 * p")
      _lt_rest "$s" ; _lt_log 80b
    done ;}
  # 81a 81b: timbre 5, deep B low
  #   A: B-1 15.4, C1+30c 33.3, B1 61.7, D2 73.4 Hz
  #   B: G#0 26.0, G#1 51.9, B1 61.7, D#2 77.8 Hz | clash D2/D#2 beats 4.4 Hz
  _lt_v81a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init ; _lt_tf=3.284 ; _lt_guard 15.436
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-58 sin %-34 sin %-31 sin %-44.7  fade h 0.296 7.455 4.434 gain $gb
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-37 sin %-34 sin %-30 sin %-49     fade h 0.624 7.652 2.562  gain $g
      _lt_rest 1.773 ; _lt_log 81a
    done ;}
  _lt_v81b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init ; _lt_tf=3.284 ; _lt_guard 15.436
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-58 sin %-34 sin %-31 sin %-44.7  fade h 0.296 7.652 4.434 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-37 sin %-34 sin %-30 sin %-49     fade h 0.624 7.455 2.562  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + 3.284 * p")
      _lt_rest "$s" ; _lt_log 81b
    done ;}

  # ---- deep A low: voices 82 83 84 from 1 2 5 at pedal A1, floor change; pedal 55.0 Hz
  #      extension 256.4% (x3.564), guard 16.75 s, gain offset +22
  # 82a 82b: timbre 1, deep A low
  #   A: Bb-2 7.3, Bb0+30c 29.6, A1 55.0, C2 65.4 Hz
  #   B: F#0 23.1, F#1 46.2, A1 55.0, C#2 69.3 Hz | clash C2/C#2 beats 3.9 Hz
  _lt_v82a () { local g=$1 ; _lt_init ; _lt_tf=3.564 ; _lt_guard 16.75
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-71 sin %-36 sin %-33 sin %-46.7  fade h 0.321 8.197 4.811 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-39 sin %-36 sin %-32 sin %-51     fade h 0.677 8.197 2.78  gain $g
      _lt_rest 1.925 ; _lt_log 82a
    done ;}
  _lt_v82b () { local g=$1 s= ; _lt_init ; _lt_tf=3.564 ; _lt_guard 16.75
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-71 sin %-36 sin %-33 sin %-46.7  fade h 0.321 8.197 4.811 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-39 sin %-36 sin %-32 sin %-51     fade h 0.677 8.197 2.78  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + 3.564 * p")
      _lt_rest "$s" ; _lt_log 82b
    done ;}
  # 83a 83b: timbre 2, deep A low
  #   A: Bb-2 7.3, Bb0+30c 29.6, A1 55.0, C2 65.4 Hz
  #   B: F#0 23.1, F#1 46.2, A1 55.0, C#2 69.3 Hz | clash C2/C#2 beats 3.9 Hz
  _lt_v83a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=3.564 ; _lt_guard 16.75
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-71 sin %-36 sin %-33 sin %-46.7  fade h 0.321 8.981 4.811 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-39 sin %-36 sin %-32 sin %-51     fade h 0.677 8.981 2.78  gain $gb
      _lt_rest 4.776 ; _lt_log 83a
    done ;}
  _lt_v83b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=3.564 ; _lt_guard 16.75
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-71 sin %-36 sin %-33 sin %-46.7  fade h 0.321 8.981 4.811 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-39 sin %-36 sin %-32 sin %-51     fade h 0.677 8.981 2.78  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + 3.564 * p")
      _lt_rest "$s" ; _lt_log 83b
    done ;}
  # 84a 84b: timbre 5, deep A low
  #   A: A-1 13.8, Bb0+30c 29.6, A1 55.0, C2 65.4 Hz
  #   B: F#0 23.1, F#1 46.2, A1 55.0, C#2 69.3 Hz | clash C2/C#2 beats 3.9 Hz
  _lt_v84a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init ; _lt_tf=3.564 ; _lt_guard 16.75
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-60 sin %-36 sin %-33 sin %-46.7  fade h 0.321 8.09 4.811 gain $gb
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-39 sin %-36 sin %-32 sin %-51     fade h 0.677 8.304 2.78  gain $g
      _lt_rest 1.925 ; _lt_log 84a
    done ;}
  _lt_v84b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init ; _lt_tf=3.564 ; _lt_guard 16.75
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-60 sin %-36 sin %-33 sin %-46.7  fade h 0.321 8.304 4.811 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-39 sin %-36 sin %-32 sin %-51     fade h 0.677 8.09 2.78  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + 3.564 * p")
      _lt_rest "$s" ; _lt_log 84b
    done ;}

  # ---- deep F low: voices 85 86 87 from 1 2 5 at pedal F1, floor change; pedal 43.7 Hz
  #      extension 323.0% (x4.23), guard 19.882 s, gain offset +24.92
  # 85a 85b: timbre 1, deep F low
  #   A: Gb-2 5.8, Gb0+30c 23.5, F1 43.7, Ab1 51.9 Hz
  #   B: D0 18.4, D1 36.7, F1 43.7, A1 55.0 Hz | clash Ab1/A1 beats 3.1 Hz
  _lt_v85a () { local g=$1 ; _lt_init ; _lt_tf=4.23 ; _lt_guard 19.882
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-75 sin %-40 sin %-37 sin %-50.7  fade h 0.381 9.73 5.711 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-43 sin %-40 sin %-36 sin %-55     fade h 0.804 9.73 3.3  gain $g
      _lt_rest 2.284 ; _lt_log 85a
    done ;}
  _lt_v85b () { local g=$1 s= ; _lt_init ; _lt_tf=4.23 ; _lt_guard 19.882
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-75 sin %-40 sin %-37 sin %-50.7  fade h 0.381 9.73 5.711 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-43 sin %-40 sin %-36 sin %-55     fade h 0.804 9.73 3.3  gain $g
      read -r s < <(dc -e "3 k 1 $(($RANDOM %49 + 1)) / 0.50 + 4.23 * p")
      _lt_rest "$s" ; _lt_log 85b
    done ;}
  # 86a 86b: timbre 2, deep F low
  #   A: Gb-2 5.8, Gb0+30c 23.5, F1 43.7, Ab1 51.9 Hz
  #   B: D0 18.4, D1 36.7, F1 43.7, A1 55.0 Hz | clash Ab1/A1 beats 3.1 Hz
  _lt_v86a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=4.23 ; _lt_guard 19.882
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-75 sin %-40 sin %-37 sin %-50.7  fade h 0.381 10.66 5.711 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-43 sin %-40 sin %-36 sin %-55     fade h 0.804 10.66 3.3  gain $gb
      _lt_rest 5.669 ; _lt_log 86a
    done ;}
  _lt_v86b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.06) ; _lt_init ; _lt_tf=4.23 ; _lt_guard 19.882
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-75 sin %-40 sin %-37 sin %-50.7  fade h 0.381 10.66 5.711 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-43 sin %-40 sin %-36 sin %-55     fade h 0.804 10.66 3.3  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 1.00 + 4.23 * p")
      _lt_rest "$s" ; _lt_log 86b
    done ;}
  # 87a 87b: timbre 5, deep F low
  #   A: F-1 10.9, Gb0+30c 23.5, F1 43.7, Ab1 51.9 Hz
  #   B: D0 18.4, D1 36.7, F1 43.7, A1 55.0 Hz | clash Ab1/A1 beats 3.1 Hz
  _lt_v87a () { local g=$1 gb= ; read -r gb < <(_lt_gk "$g" 0.03) ; _lt_init ; _lt_tf=4.23 ; _lt_guard 19.882
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-64 sin %-40 sin %-37 sin %-50.7  fade h 0.381 9.603 5.711 gain $gb
      _lt_run "${_lt_tv[@]}" play -q -n -c1 synth sin %-43 sin %-40 sin %-36 sin %-55     fade h 0.804 9.857 3.3  gain $g
      _lt_rest 2.284 ; _lt_log 87a
    done ;}
  _lt_v87b () { local g=$1 gb= s= ; read -r gb < <(_lt_gk "$g" 0.22) ; _lt_init ; _lt_tf=4.23 ; _lt_guard 19.882
    while [ -z "$_lt_q" ] ; do
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-64 sin %-40 sin %-37 sin %-50.7  fade h 0.381 9.857 5.711 gain $g
      _lt_run "${_lt_tv[@]}" play -q -n -c2 synth sin %-43 sin %-40 sin %-36 sin %-55     fade h 0.804 9.603 3.3  gain $gb
      read -r s < <(dc -e "3 k 1 $(($RANDOM %42 + 1)) / 0.52 + 4.23 * p")
      _lt_rest "$s" ; _lt_log 87b
    done ;}




  # --- supervisor helpers
  _lt_alive () { local p= ; for p ; do kill -0 "$p" 2>/dev/null && return 0 ; done ; return 1 ;}
  _lt_tree () { # print the given pids and all descendants, parents first (one ps snapshot)
    ps -A -o pid= -o ppid= | awk -v roots="$*" '
      { kids[$2] = kids[$2] " " $1 }
      END { n = split(roots, q, " ")
        for (i = 1; i <= n; i++) { print q[i]; m = split(kids[q[i]], c, " "); for (j = 1; j <= m; j++) q[++n] = c[j] } }' ;}
  _lt_reap () { # hard stop: freeze voices, snapshot trees, TERM, CONT, KILL stragglers after 1s
    local p= i=0 ; local -a all=() live=()        # arrays: no reliance on IFS word splitting
    [ -z "$_lt_reaped" ] || return 0 ; _lt_reaped=1 ; trap '' INT
    [ ${#_lt_pids[@]} -gt 0 ] || [ -n "$_lt_tailp" ] || return 0
    [ ${#_lt_pids[@]} -eq 0 ] || kill -STOP "${_lt_pids[@]}" 2>/dev/null  # no respawn while the tree is read
    while read -r p ; do all+=( "$p" ) ; done < <(_lt_tree "${_lt_pids[@]}" $_lt_tailp)
    [ ${#all[@]} -gt 0 ] || return 0
    kill -TERM "${all[@]}" 2>/dev/null ; kill -CONT "${all[@]}" 2>/dev/null
    while [ $i -lt 10 ] ; do live=()
      for p in "${all[@]}" ; do kill -0 "$p" 2>/dev/null && live+=( "$p" ) ; done
      [ ${#live[@]} -gt 0 ] || break ; sleep 0.1 ; i=$((i+1)) ; done
    [ ${#live[@]} -eq 0 ] || kill -KILL "${live[@]}" 2>/dev/null
    wait 2>/dev/null ; printf '\n' 2>/dev/null ||: ;}

  # --- arguments
  # inherited shell state must not change behavior: word splitting, errexit, nounset, pipefail
  IFS=$' \t\n' ; set +e +u ; set +o pipefail
  _lt_g=-55 _lt_off=0 _lt_f= _lt_i=0 _lt_tailp= _lt_reaped= _lt_stage=0 _lt_old= _lt_sz=0 _lt_tmp= _lt_sup=${BASHPID-}
  _lt_pids=() _lt_to=() _lt_tv=() _lt_tbin= _lt_tdash=
  [ -n "$_lt_sup" ] || read -r _lt_sup < <(exec sh -c 'echo $PPID')   # bash 3.2: no BASHPID
  [ "${1-}" != -f ] || { _lt_f=1 ; shift ;}                # force: admit -25 dB and louder
  case ${1-} in
    -[0-9]*|-.[0-9]*) _lt_g=$1 ; shift ;;
    [0-9]*|.[0-9]*|+*) printf 'lacks: gain %s must be negative dB, eg -55\n' "$1" >&2 ; exit 2 ;;
  esac
  case $_lt_g in *[!0-9.-]*|?*-*|*.*.*) printf 'lacks: bad gain %s\n' "$_lt_g" >&2 ; exit 2 ;; esac
  [ "${1-}" != -f ] || { _lt_f=1 ; shift ;}
  case ${1-} in @*) _lt_off=${1#@} ; shift                 # offset added to the gain (wrappers grade by pitch)
    case $_lt_off in ''|*[!0-9.+-]*|?*[+-]*|*.*.*) printf 'lacks: bad offset @%s\n' "$_lt_off" >&2 ; exit 2 ;; esac
    read -r _lt_g < <(awk -v g="$_lt_g" -v o="$_lt_off" 'BEGIN { print g + o }') ;; esac
  awk -v g="$_lt_g" 'BEGIN { exit !(g + 0 < 0) }' || { printf 'lacks: gain %s must be below 0 dB\n' "$_lt_g" >&2 ; exit 2 ;}
  [ -n "$_lt_f" ] || awk -v g="$_lt_g" 'BEGIN { exit !(g + 0 < -25) }' || {
    printf 'lacks: effective gain %s dB is -25 or louder; give -f first to force\n' "$_lt_g" >&2 ; exit 2 ;}
  [ $# -gt 0 ] || set -- 1a 1b 2a 2b 5a 5b 5a 5b
  for v ; do declare -F "_lt_v$v" >/dev/null || { printf 'lacks: unknown voice %s
' "$v" >&2 ; exit 2 ;} ; done
  for v in play dc ; do command -v $v >/dev/null || { printf 'lacks: %s not found\n' "$v" >&2 ; exit 127 ;} ; done
  # timeout dialects disagree on "--": GNU refuses it after the duration, others require it; probe once
  for v in timeout gtimeout ; do command -v $v >/dev/null || continue
    $v -k 2 4.7 -- true >/dev/null 2>&1 && { _lt_tbin=$v _lt_tdash=-- ; break ;}
    $v -k 2 4.7 true >/dev/null 2>&1 && { _lt_tbin=$v _lt_tdash= ; break ;} ; done
  _lt_guard 4.7 ; _lt_to=( "${_lt_tv[@]}" )
  [ -n "$_lt_tbin" ] || printf 'lacks: no usable timeout; hung chords will not be reaped\n' >&2

  # --- single instance via pid file (lackstop reads it)
  [ -d "$HOME/Downloads" ] && _lt_tmp="$HOME/Downloads/tmp" || _lt_tmp="$HOME/tmp"
  mkdir -p "$_lt_tmp" || exit 1
  [ -s "$_lt_tmp/lacktone.pid" ] && read -r _lt_old <"$_lt_tmp/lacktone.pid" && kill -0 "$_lt_old" 2>/dev/null &&
    { printf 'lacks: already running as pid %s (lackstop)\n' "$_lt_old" >&2 ; exit 1 ;}
  printf '%s\n' "$_lt_sup" >"$_lt_tmp/lacktone.pid"

  # --- log: bounded growth
  [ -f "$_lt_tmp/lacktone" ] && read -r _lt_sz < <(wc -c <"$_lt_tmp/lacktone") ||:
  [ "$_lt_sz" -le 1048576 ] || { tail -n 200 "$_lt_tmp/lacktone" >"$_lt_tmp/lacktone.trim" &&
    mv -f "$_lt_tmp/lacktone.trim" "$_lt_tmp/lacktone" ;}
  printf '\n%x_%s %s ' "$(date +%s)" "$(date +%Y%m%d)" "$_lt_name" >>"$_lt_tmp/lacktone"

  # --- INT counts stages; TERM/HUP (lackstop now, closed terminal) cut; EXIT always reaps
  trap '_lt_stage=$((_lt_stage+1))' INT
  trap '_lt_stage=9' TERM HUP
  trap '_lt_reap ; rm -f "$_lt_tmp/lacktone.pid"' EXIT

  tail -F -n 1 "$_lt_tmp/lacktone" & _lt_tailp=$!
  for v ; do "_lt_v$v" "$_lt_g" & _lt_pids+=( $! ) ; done

  # bare wait returns >128 on a trapped signal, 0 only if every child has ended
  until [ "$_lt_stage" -ne 0 ] ; do wait && _lt_stage=9 ; done
  [ "$_lt_stage" -ne 1 ] || {
    printf '\n[lacks] finishing chords in flight; ctrl-c again to cut\n' >&2
    kill -USR1 "${_lt_pids[@]}" 2>/dev/null
    # poll, not wait pid...: bash 5.2 without job control can block in wait after the pids are reaped
    # bounded at 21.9s (longest guard 19.88 + kill grace 2): a hung play never holds the fade open
    _lt_i=0 ; while [ "$_lt_stage" -eq 1 ] && [ $_lt_i -lt 110 ] && _lt_alive "${_lt_pids[@]}" ; do
      sleep 0.2 ; _lt_i=$((_lt_i+1)) ; done ;}
  )

lackstop () { # stop a running lacks from any shell; arg1 "now" skips the fade
  local d= p=
  [ -d "$HOME/Downloads" ] && d="$HOME/Downloads/tmp" || d="$HOME/tmp"
  [ -s "$d/lacktone.pid" ] && read -r p <"$d/lacktone.pid" && [ -n "$p" ] && kill -0 "$p" 2>/dev/null ||
    { printf 'lackstop: not running\n' >&2 ; return 1 ;}
  [ "${1-}" = now ] && kill -TERM "$p" || kill -INT "$p" ;}

# --- aliases: lack01 lowest pedal ... lack29 highest restated; lacks itself plays the ref chorus
lack01 () { lackdeep_f1 "$@" ;}
lack02 () { lackdeep_a1 "$@" ;}
lack03 () { lackdeep_b1 "$@" ;}
lack04 () { lackdeep_e2 "$@" ;}
lack05 () { lackdeep_g2 "$@" ;}
lack06 () { lackdeep_a2 "$@" ;}
lack07 () { lackdeep_bb2 "$@" ;}
lack08 () { lackdeep_c3 "$@" ;}
lack09 () { lackdeep_db3 "$@" ;}
lack10 () { lackdeep_eb3 "$@" ;}
lack11 () { lackdeep_e3 "$@" ;}
lack12 () { lackdeep_f3 "$@" ;}
lack13 () { lackdeep_gb3 "$@" ;}
lack14 () { lackdeep_g3 "$@" ;}
lack15 () { lackfloor_ab3 "$@" ;}
lack16 () { lackfloor_a3 "$@" ;}
lack17 () { lackfloor_bb3 "$@" ;}
lack18 () { lackfloor_b3 "$@" ;}
lack19 () { lackfloor_c4 "$@" ;}
lack20 () { lackfloor_db4 "$@" ;}
lack21 () { lackfloor_d4 "$@" ;}
lack22 () { lackfloor_eb4 "$@" ;}
lack23 () { lackreref_bb3 "$@" ;}
lack24 () { lackreref_b3 "$@" ;}
lack25 () { lackreref_c4 "$@" ;}
lack26 () { lackreref_db4 "$@" ;}
lack27 () { lackreref_d4 "$@" ;}
lack28 () { lackreref_eb4 "$@" ;}
lack29 () { lackreref_gb4 "$@" ;}

# --- wrappers: the named sets, listed by lacks -h; alias in the first comment column -----------
# arg1 gain, in dB below digital full scale (0 dB), default -55. It MUST be negative, and the
#     default is deliberately quiet. The scale is logarithmic and the safe region is the low,
#     very negative one: every 6 dB up doubles the signal, and a set sums many sine tones whose
#     peaks can align. On a typical chain -20 already plays at about 80% of what the amplifier
#     and speakers can deliver; settings that look modest, -15 or -10, can drive the chain to
#     clipping and damage speakers and amplifiers, subwoofers first. Start at the default and
#     raise in steps of 2 to 3 dB. lacks refuses an effective gain of 0 dB or above, and of
#     -25 dB or louder unless -f (force) comes first: lack_refchorus_c4 -f -24.
# @offset: the bass sets add a fixed dB offset to arg1. Effective gain = arg1 + offset, so
#     deep F1 at the default plays at -55 + 24.92 = -30.08, and given -40 it plays at -15.08.
#     Judge any arg1 for a bass set by the effective gain, not by the number typed.
# calibration, for checking against the voice definitions (p = pedal %n from A4; C4 = -9):
#     vol-cal     floor  @ = 3.0 - 0.5*(p+9)            floor Eb4 p=-6 @1.5 ... floor Bb3 p=-11 @4
#                 deep   @ = 5.5 - 0.5*(p+9)            anchor deep Bb2 long, p=-23 @12.5 (by ear: -42.5)
#     vol-cal x2  deep below Bb2: @ = 12.5 + (9.5/13)*(-23-p)
#                                                       anchor deep A1, p=-36 @22 (by ear: sounded right at
#                                                       -52 given under vol-cal, i.e. +3 dB)
#     time        every duration x = 1 + c * 2^((-23-p)/12); floor c=1.15, deep c=1.21
#                                                       anchor deep Bb2 long x2.21 (by ear, from x2.15)
# the ref chorus first, then its development stages, then the sets from lack29 down to lack01
lack_refchorus_c4 () { lacks "${@:--55}"        1a  1b  2a  2b  5a  5b  5a  5b  ;} # lacks  C4 chorus ref     dev 1255, reference: Db and C basses balanced
# development stages in C, played by voice index (named only where shown):
#   lacks -55 1a 1b                          C4 timbre 1     dev 1
#   lacks -55 2a 2b                          C4 timbre 2     dev 2
#   lacks -55 5a 5b                          C4 timbre 5     dev 5
#   lacks -55 1a 1b 5a 5b                    C4 pair 1 5     dev 15
#   lacks -55 1a 1b 2a 2b                    C4 pair 1 2     dev 12
#   lacks -55 1a 1b 2a 2b 5a 5b              C4 trio 1 2 5   dev 125
#   lacks -55 1a 1b 5a 5b 5a 5b              C4 trio 1 5 5   dev 155
#   lacks -55 1a 1b 2a 2b 5a 5b 5a 5b        C4 trio 1 2 5 5 dev 1255, the ref chorus: lack_refchorus_c4, or lacks (defaults)
#   lacks -55 1a 1b 2a 2b 5a 5b 5a 5b 5a 5b  C4 chorus dense dev 12555, extra 5: C bass leads
# restated ref: the ref chorus transposed by key, or in C with chord B's top tone moved to a bass G2
lackreref_gb4     () { lacks "${@:--55}"        97a 97b 98a 98b 99a 99b 99a 99b ;} # lack29 Gb4  restated ref 1255 up 6
lackreref_eb4     () { lacks "${@:--55}"        19a 19b 20a 20b 21a 21b 21a 21b ;} # lack28 Eb4  restated ref 1255 up 3
lackreref_d4      () { lacks "${@:--55}"        16a 16b 17a 17b 18a 18b 18a 18b ;} # lack27 D4   restated ref 1255 up 2
lackreref_db4     () { lacks "${@:--55}"        13a 13b 14a 14b 15a 15b 15a 15b ;} # lack26 Db4  restated ref 1255 up 1
lackreref_c4      () { lacks "${@:--55}"        3a  3b  4a  4b  6a  6b  6a  6b  ;} # lack25 C4   restated ref 1255, chord B top G4 to bass G2
lackreref_b3      () { lacks "${@:--55}"        10a 10b 11a 11b 12a 12b 12a 12b ;} # lack24 B3   restated ref 1255 down 1
lackreref_bb3     () { lacks "${@:--55}"        7a  7b  8a  8b  9a  9b  9a  9b  ;} # lack23 Bb3  restated ref 1255 down 2
# floor: the ref chorus with a bass under chord B (its root an octave below), by falling pedal
lackfloor_eb4     () { lacks "${@:--55}" @1.5   46a 46b 47a 47b 48a 48b 48a 48b ;} # lack22 floor Eb4         time x1.431 vol-cal
lackfloor_d4      () { lacks "${@:--55}" @2     34a 34b 35a 35b 36a 36b 36a 36b ;} # lack21 floor D4          time x1.456 vol-cal
lackfloor_db4     () { lacks "${@:--55}" @2.5   49a 49b 50a 50b 51a 51b 51a 51b ;} # lack20 floor Db4         time x1.484 vol-cal
lackfloor_c4      () { lacks "${@:--55}" @3     40a 40b 41a 41b 42a 42b 42a 42b ;} # lack19 floor C4          time x1.512 vol-cal
lackfloor_b3      () { lacks "${@:--55}" @3.5   28a 28b 29a 29b 30a 30b 30a 30b ;} # lack18 floor B3          time x1.543 vol-cal
lackfloor_bb3     () { lacks "${@:--55}" @4     22a 22b 23a 23b 24a 24b 24a 24b ;} # lack17 floor Bb3         time x1.575 vol-cal
lackfloor_a3      () { lacks "${@:--55}" @4.5   88a 88b 89a 89b 90a 90b 90a 90b ;} # lack16 floor A3          time x1.609 vol-cal
lackfloor_ab3     () { lacks "${@:--55}" @5     91a 91b 92a 92b 93a 93b 93a 93b ;} # lack15 floor Ab3         time x1.645 vol-cal
# deep: the floor an octave down; "long" marks Bb2, anchor of the time and first-slope gain calibration
lackdeep_g3       () { lacks "${@:--55}" @8     61a 61b 62a 62b 63a 63b 63a 63b ;} # lack14 deep G3           time x1.719 vol-cal
lackdeep_gb3      () { lacks "${@:--55}" @8.5   64a 64b 65a 65b 66a 66b 66a 66b ;} # lack13 deep Gb3          time x1.762 vol-cal
lackdeep_f3       () { lacks "${@:--55}" @9     67a 67b 68a 68b 69a 69b 69a 69b ;} # lack12 deep F3           time x1.808 vol-cal
lackdeep_e3       () { lacks "${@:--55}" @9.5   94a 94b 95a 95b 96a 96b 96a 96b ;} # lack11 deep E3           time x1.856 vol-cal
lackdeep_eb3      () { lacks "${@:--55}" @10    52a 52b 53a 53b 54a 54b 54a 54b ;} # lack10 deep Eb3          time x1.906 vol-cal
lackdeep_db3      () { lacks "${@:--55}" @11    55a 55b 56a 56b 57a 57b 57a 57b ;} # lack09 deep Db3          time x2.017 vol-cal
lackdeep_c3       () { lacks "${@:--55}" @11.5  58a 58b 59a 59b 60a 60b 60a 60b ;} # lack08 deep C3           time x2.078 vol-cal
lackdeep_bb2      () { lacks "${@:--55}" @12.5  43a 43b 44a 44b 45a 45b 45a 45b ;} # lack07 deep Bb2 long     time x2.21  vol-cal
lackdeep_a2       () { lacks "${@:--55}" @13.23 70a 70b 71a 71b 72a 72b 72a 72b ;} # lack06 deep A2           time x2.282 vol-cal x2
lackdeep_g2       () { lacks "${@:--55}" @14.69 73a 73b 74a 74b 75a 75b 75a 75b ;} # lack05 deep G2           time x2.439 vol-cal x2
lackdeep_e2       () { lacks "${@:--55}" @16.88 76a 76b 77a 77b 78a 78b 78a 78b ;} # lack04 deep E2           time x2.711 vol-cal x2
lackdeep_b1       () { lacks "${@:--55}" @20.54 79a 79b 80a 80b 81a 81b 81a 81b ;} # lack03 deep B1           time x3.284 vol-cal x2
lackdeep_a1       () { lacks "${@:--55}" @22    82a 82b 83a 83b 84a 84b 84a 84b ;} # lack02 deep A1           time x3.564 vol-cal x2
lackdeep_f1       () { lacks "${@:--55}" @24.92 85a 85b 86a 86b 87a 87b 87a 87b ;} # lack01 deep F1           time x4.23  vol-cal x2
