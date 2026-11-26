### [/](../)
# [lacktone](./)

A sine-tone synthesizer that runs as a set of small looping shell programs. Each voice plays soft chords of pure sine tones, and as the voices drift in and out of step they form a slow, breathing drone that never returns to a fixed point. Left running, it makes a quiet, non-intrusive sonic atmosphere for anyone who enjoys sonic landscapes.

_(c) 2026 George Georgalis <george@iuxta.com> Unlimited use with attribution._

The instrument is plain bash. Sourcing the function file defines `lacks`, `lackstop`, the sets and their `lack01` ... `lack29` aliases, and nothing else; `lacks.sh` runs any of them without loading the file into the interactive shell. Playback needs `play` from sox, `dc`, `awk` and `ps`. A `timeout` or `gtimeout` is optional; with one present every chord is guarded against a hung `play`.

- [lacktone.fn.bash](./lacktone.fn.bash) --- the instrument: voice definitions, the supervisor that starts and stops them, the aliases, and the sets from the reference chorus through the restated keys to the floor and deep registers.
- [lacks.sh](./lacks.sh) --- the same functions from `PATH`: sources the instrument per run, so the interactive shell carries none of it; `lacks.sh lack07 -50`, `lacks.sh lackstop`.
- [lacktone.1](./lacktone.1) --- the manual: options, gain, stopping, every set with its pedal, timing and offset; shown by `lacks --help`.
- [lacktone-acoustic-analysis.md](./lacktone-acoustic-analysis.md) --- what the instrument is and sounds like, a first listening session, and an acoustic account of every set: notes, chords, timing, phasing, register, extension and gain.
- [makefile](./makefile) --- check, doc, install, uninstall and dist under `$(DESTDIR)$(PREFIX)`.

## Install

```sh
make check                      # bash -n, and every shipped file present
make doc                        # html pages via markdown.sh on PATH: index.html, *.md.html
make install                    # PREFIX: /usr/local as root, $HOME as a user
make install PREFIX=/opt/lacktone  # any other prefix
make install MANDIR=/opt/man    # a man tree not under $PREFIX/share
make install SCRIPTDIR=/opt/sub # where lacks.sh goes; default $PREFIX/sub
make uninstall                  # same user and settings as the install
make dist                       # lacktone-{xs}.tgz, extracting to lacktone-{xs}/
```

`PREFIX` is `/usr/local` when installing as root and `$HOME` otherwise, so a user install lands in `~/sub`, `~/share/lacktone` and `~/share/man`. Install runs `make doc` first; the md documents are installed in any event, and their pages beside them when a renderer was found: `index.html` from this README, `lacktone-acoustic-analysis.md.html` from the analysis.

| Installed path | Content |
|---|---|
| `$PREFIX/sub/lacks.sh` | the wrapper; on `PATH`, it plays without the functions loaded |
| `$PREFIX/share/lacktone/lacktone.fn.bash` | the instrument; source it from a shell profile, or leave it to `lacks.sh` |
| `$MANDIR/man1/lacktone.1` | the manual (`MANDIR` defaults to `$PREFIX/share/man`) |
| `$PREFIX/share/lacktone/*.md` | this README and the acoustic analysis, with `index.html` and `lacktone-acoustic-analysis.md.html` when rendered |

## Quick reference

```bash
. ~/share/lacktone/lacktone.fn.bash   # a user install; /usr/local/share/... as root

lacks                     # the reference chorus: eight voices in C, -55 dB
lacks -50                 # any negative gain; 0 dB and above is refused
lacks -f -24              # -25 dB or louder (gain plus offset) needs -f, force
lack19                    # floor C4: a bass under every second chord
lack07                    # deep Bb2 long: an octave down, slower, fuller
lack02                    # deep A1: for systems reaching below 30 Hz
lacks -55 1a 2b 5a 5a     # any mix of voices; @offset adds to the gain
lacks -h                  # usage and the set list; --help opens the manual

lacks.sh lack07 -50       # any of the above from PATH, functions not loaded
lacks.sh lackstop now     # first argument a lacktone name, else it goes to lacks
```

Gain is attenuation, so the number runs backward: -55 is quiet, and -20 is already about 80% of what the system can deliver. Floor and deep sets add a fixed offset to whatever gain is given, so a raised gain raises them too. An effective gain of -25 dB or louder is refused unless `-f` (force) comes first, as in `lack07 -f -36`. Begin low.

| Stop | Effect |
|---|---|
| ctrl-c | every voice finishes the chord it is on, then falls silent on its fade |
| ctrl-c again | cut immediately |
| `lackstop` / `lackstop now` | the same two stops, from another shell (or `lacks.sh lackstop`) |

| Family | Aliases | Character |
|---|---|---|
| refchorus | `lacks`, `lack_refchorus_c4` | the phrase at its home pitch, the sound everything is measured against |
| restated | `lack29` (Gb4) ... `lack23` (Bb3) | the chorus in six other keys; `lack25` is C with one treble tone moved to G2 in the bass |
| floor | `lack22` (Eb4) ... `lack15` (Ab3) | a bass under every second chord, chords slightly lengthened |
| deep | `lack14` (G3) ... `lack01` (F1) | the floor an octave and more down, slower and louder by pitch; `lack07` is the calibration anchor |

A running tally of chords is written to `~/Downloads/tmp/lacktone` (or `~/tmp/lacktone`), a line per run: hex seconds and date, the set name, then one `{gain}db-t{time}-{voice}` entry per phrase.
