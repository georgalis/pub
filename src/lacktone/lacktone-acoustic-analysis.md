### [/](../../)
## [lacktone](../)
# lacktone voices: acoustic analysis

lacktone is a sine-tone synthesizer that runs as a set of small looping shell programs. Each program sounds soft chords of pure sine tones, and as their chords overlap they form a slow, breathing drone that never quite repeats. It was made to sit beneath a noisy room and lend it a quality the room lacks; left running, it becomes a quiet, non-intrusive sonic atmosphere. This paper introduces the instrument, then follows its sound from the first chord to the deepest register it reaches.

<!--contents 2 3 pre="## Contents" post="---"-->

## What lacktone is

Most drones are a single held note, or a recording looped until the seam shows. lacktone is neither. Each of its voices is a short program that plays two chords, rests, and plays them again, and each command starts a set of these voices at once. The voices run at slightly different speeds, and several of them roll a die for the length of every rest. As they drift in and out of step, their chords pile up, thin out, and lean against one another. The result is a living harmonic bed whose surface keeps changing while its character holds.

Nothing in it is sampled or recorded. Every tone is a pure sine, the simplest sound there is: a single frequency with no overtones. That purity makes the instrument unusually transparent. What is heard is exactly what the voices play together, plus the room they play into.

It is played from a terminal. One command starts a set of voices, and the same terminal shows a running tally of each chord as it sounds. One ctrl-c lets every voice finish the chord it is on and fall silent on its own fade, and a second ctrl-c stops everything at once. The default level is low, -55 dB, because the instrument is meant to be lived with rather than listened at.

## What it sounds like

The heart of it is a single phrase. A middle C holds through everything, a pedal that never leaves. Above it, a minor third lifts to a major one, so each pass moves from shadow into light. Beneath it, two bass notes a half-step apart, Db and C, trade places, one unsettled and one at home. Eight voices play that phrase at once, each starting a little early or late, so the chords bloom, rub, clear and gather again.

At close range it sounds like a softly bowed chord heard from another room: warm, slightly restless, never loud. When the minor and major thirds overlap they rub, a quick flutter that comes and goes. When the voices align, the pedal swells, and when they scatter it sinks back. No two minutes are the same, but every minute is plainly the same instrument.

The family carries that phrase into seven keys and down three registers:

- **The C sets:** the phrase at its original pitch.
- **The restated chorus:** the reference chorus moved into six other keys, from Bb3 to Gb4, and once more in C with one treble tone moved into the bass.
- **Floor:** adds a bass line under every chord.
- **Deep:** moves the floor an octave down.
- **Low:** continues below, to a 44 Hz pedal and sub-bass tones that are felt more than heard.

The lower sets play slower and louder in proportion to their depth, so on a system with real low-frequency extension the phrase arrives as a slow, heavy throb that fills the room.

## Who it is for

lacktone is for people who enjoy sonic landscapes: ambient drones, field recordings, the hum of a space as much as the music played in it. It is easy to leave running. One command starts it, it loops indefinitely, and at its default level it stays out of the way, building a non-intrusive atmosphere under whatever else the room holds.

What such a listener may find in it:

- **A loop that does not wear.** Each voice repeats, but rolled rests, mismatched periods and start-up timing keep the ensemble from returning at a fixed point, so there is no seam for the ear to learn and then tire of.
- **A center for a noisy room.** Fans, traffic and machinery are aimless. A drone with a clear pedal and a slow harmonic motion gives the ear something to rest against, and the room's noise can recede behind it.
- **The system and the room made audible.** Pure tones hide nothing. Imaging, room resonance, low-frequency extension and how a system handles very quiet material all come forward as the sets descend, and the deep sets, and the lowest of them most, come into their own on capable subwoofers.
- **A range of moods.** The C sets are light enough for a working afternoon. The floor sets add body. The deep and low sets turn the room itself into part of the instrument.
- **An open instrument.** Every voice is a few lines of plain text. Pitches, chord lengths, rests and levels can all be changed and heard straight away, so the instrument is as much a workshop as a sound.

## A first listen

A good first session moves down through the family:

1. **`lacks`:** the reference chorus, eight voices at the home pitch, the sound everything else is measured against.
2. **`lack19`** (`lackfloor_c4`): the same phrase with a bass under every second chord.
3. **`lack07`** (`lackdeep_bb2`): deep Bb2 long, an octave and a step below the floor, slower and fuller.
4. **`lack02`** (`lackdeep_a1`): for systems that reach well below 30 Hz.

Let each run for several minutes; the character of a set only emerges as its voices drift. One ctrl-c ends a set gracefully. Every set takes a gain in place of the default, for example `lacks -50`, and the bass sets keep their balance against the others at any level.

## How the figures were made

The rest of this paper explains why the instrument sounds the way it does. Its figures describe `lacktone.fn.bash` rev 6b08a931, played at the default gain of -55 dB, and come from three sources, labeled where they appear:

- **Arithmetic:** pitches, intervals, periods, cycle counts, extension factors and gain offsets follow directly from the parameters.
- **Simulation:** overlap, gaps, bass shares, clash episodes and repetition come from a time-step model of the voice schedules (20 ms steps, three runs of 20 to 25 minutes each). The model assumes about 35 ms of start-up lag per chord; the playing machine's actual lag was not measured.
- **Listening impressions:** descriptions of how a property sounds are readings consistent with the arithmetic and the simulation, offered as things to listen for.

"Roughness" here is the sensory grain two close pure tones make against each other, as measured on the Plomp-Levelt curve in Sethares's form[^1][^2] and scaled by the ear's critical bandwidth[^3]. It is not dissonance in the music-theory sense.

## The notes

Each `synth sin %n` is a pure sine, n semitones from A4 = 440 Hz. With no overtones in play, everything heard comes from the fundamentals and how they meet.

| Chord | Played by | `%n` | Hz | Note |
|---|---|---|---|---|
| A1 | timbres 1 and 2 (first chord) | -44 | 34.65 | Db1 |
| | | -19.7 | 141.01 | Db3 +30 cents |
| | | -9 | 261.63 | C4 |
| | | -6 | 311.13 | Eb4 |
| A5 | timbre 5 (first chord) | -33 | 65.41 | C2 |
| | | -19.7, -9, -6 | | Db3+30c, C4, Eb4 (as A1) |
| B | every timbre (second chord) | -12 | 220.00 | A3 |
| | | -9 | 261.63 | C4 |
| | | -5 | 329.63 | E4 |
| | | -2 | 392.00 | G4 |

There are six pitch classes: C, Db, Eb, E, G and A. One tone sits off the tempered grid: `%-19.7`, 30 cents sharp of Db3. In its register it adds color rather than grain, and its main contribution is to the scattered combination tones of the first chords, described below.

Two features hold the phrase together:

- **The pedal.** C4 sounds in all three chords, so it is in every voice, in both chords, all the time.
- **The swapped bass.** A1 and A5 share their upper three tones and differ only underneath: Db1 under A1, C2 under A5.

## The three chords

**A5: C2, Db3+30c, C4, Eb4.** A C-minor shape with no fifth and a flat second above the root. The C2 sits exactly two octaves under the pedal, which anchors the chord. Its color is Phrygian: C, Db, Eb.

**A1: Db1, Db3+30c, C4, Eb4.** The same upper voicing over a Db sub-bass. Over Db, the C4 pedal becomes a major seventh and Eb4 a ninth, so the chord reads as Dbmaj9 without third or fifth. Against the pedal, that Db is the Phrygian flat two, the bass that wants to settle onto C. A1 is the suspended twin of A5.

**B: A3, C4, E4, G4.** Am7, which is also C6, and the only chord with a major third over C (E4).

**Within each voice,** chord A gives way to chord B. Over C, Eb4 rises a semitone to E4, so every pass moves from shadow into light.

**Across voices,** the bass trades Db for C: voices on A1 hold Db while voices on A5 hold C. Which bass comes forward at any moment depends on which voices happen to be in their first chord.

**Grain of each chord** (pure-tone model, equal levels, sub-bass excluded):

| Sounding together | Roughness index | Main source |
|---|---|---|
| A1 or A5 alone | 0.14 to 0.17 | C4/Eb4: 49.5 Hz apart, 0.47 of a critical band |
| B alone | 0.34 | three neighbor pairs packed into 220 to 392 Hz |
| A and B overlapping | 0.79 to 0.82 | **Eb4 against E4: 18.5 Hz apart, 0.17 of a critical band** |

The Eb4/E4 semitone is the grainiest pair in the whole system. Plomp and Levelt found pure-tone pairs harshest at about a quarter of a critical band[^1], and this pair sits close to that. It sounds only when one voice's first chord overlaps another voice's second chord. **The clash belongs to the ensemble, never to a single voice.**

**Combination tones** point the same way. Inside B they agree with the chord: E4 minus A3 lands on 109.6 Hz (A2, -6 cents), and G4 minus C4 on 130.4 Hz (C3, -6 cents). Inside the A upper triad they scatter: 120.6 Hz (B2 -41c), 170.1 Hz (F3 -45c) and 49.5 Hz (G1 +18c). That is part of why A sounds shadowed and B clear, though at quiet playback levels it is a background effect.

## How a voice breathes

`fade h IN STOP OUT`: a half-sine fade-in, a stop at STOP seconds, and a half-sine fade-out lasting OUT and ending at the stop. Each voice plays chord A, then chord B, then rests, and repeats. Every chord starts its sines from zero phase.

| Voice | Channels | A: length, fade-out, gain | B: length, fade-out, gain | Rest (s) | Period (s) |
|---|---|---|---|---|---|
| 1a | 1 | 2.30, 1.35, g | 2.30, 0.78, g | 0.54 | 5.14 |
| 1b | 2 | 2.30, 1.35, g | 2.30, 0.78, g | 0.50 + 1/N, N 1..49; mean 0.59 | 5.19 mean |
| 2a | 1 | 2.52, 1.35, g | 2.52, 0.78, g - 3.3 dB | 1.34 | 6.38 |
| 2b | 2 | 2.52, 1.35, g | 2.52, 0.78, g - 3.3 dB | 1.00 + 1/N, N 1..42; mean 1.10 | 6.14 mean |
| 5a | 1 | 2.27, 1.35, g - 1.65 dB | 2.33, 0.78, g | 0.54 | 5.14 |
| 5b | 2 | 2.33, 1.35, g | 2.27, 0.78, g - 12.1 dB | 0.52 + 1/N, N 1..42; mean 0.62 | 5.22 mean |

g is the gain the voice receives. Periods are nominal, before start-up lag, and each pass adds three chord starts.

What these timings do over time:

- **1a and 5a march in step.** 2.30 + 2.30 + 0.54 and 2.27 + 2.33 + 0.54 both come to 5.14 s. They start together, so their first chords line up, then their second chords, indefinitely, drifting only by start-up lag. Together they set a steady 5.14 s pulse.
- **Timbre 2 walks slower.** 6.38/5.14 = 1.24, close to 5:4, so 2a comes back around to the 1a/5a pair about every 26 s. That is the longest repeating structure in the sound.
- **The b voices roll their rests.** The 1/N draw is lopsided: most rests sit near the minimum, but 8 to 10% of passes add 0.25 to 1.0 s. A b voice trails its a twin for several cycles, then jumps.
- **5b leans on its first chord.** It plays B 12 dB below A, so 5b mostly supplies A5. 5a weights the other way.
- **A single voice breathes in and out.** Chord A fades fully out before B begins, and the voice then rests. Continuity comes only from the other voices filling those breaths.

## Phase, drift and the chorus

When two voices sound the same tone at overlapping times, what reaches the ear depends on their start-time offset dt. Each chord restarts its sine at zero phase, so two copies of a tone at frequency f sit 2 pi f dt apart in phase. Together they range from +6 dB (in phase) to silence (opposed), and where the cancellation falls depends on frequency: a 1.28 ms offset cancels G4 at 392 Hz, while cancelling C2 at 65 Hz takes 7.6 ms. **Every overlap of matching chords lays down its own comb-filter coloring, redrawn on each pass**, much as a rotating speaker sweeps its notches through a held organ chord.

Three things move the offsets:

- **Start-up lag** of a few to tens of milliseconds scrambles phase above about 30 Hz from pass to pass.
- **Rolled rests** shift the b voices by 20 to 1000 ms.
- **Mismatched periods** walk timbre 2 against the 1a/5a pair by about 1.2 s a cycle.

The pedal is summed from as many as eight voices at once. In the simulation its combined level varies by about 5 dB (standard deviation) from chord to chord in every multi-voice set, so the pedal never settles at one level. This is the chorus at the heart of the sound. Doubled voices (two 5a, two 5b) add pairs whose phases scramble independently, which deepens the swirl. If there were no start-up lag, the doubled pairs would lock and the coloring would freeze in place.

## The C sets in continuous play

Simulated, three runs averaged:

- **Gap:** time spent more than 20 dB below one full chord.
- **Clash:** Eb4 and E4 both above 30% amplitude.
- **Bass C2:Db1:** energy ratio of the two sub-tones.
- **Repetition peak:** the strongest self-similarity of the level envelope at lags from 3 to 90 s.

| Set | Gap % | Mean voices | Level spread dB | Clash % | Clash episode s (mean / 90th pct.) | Release episode s | Bass C2:Db1 | Repetition peak |
|---|---|---|---|---|---|---|---|---|
| 1 | 4.4 | 1.6 | 5.5 | 25 | --- | --- | Db1 only | 0.90 at 5.3 s |
| 2 | 8.2 | 1.5 | 6.0 | 21 | --- | --- | Db1 only | 0.76 at 6.3 s |
| 5 | 6.7 | 1.6 | 7.0 | 13 | 0.92 / 1.70 | 2.63 | C2 only | 0.93 at 5.3 s |
| 12 | 0.4 | 3.1 | 3.2 | 60 | --- | --- | Db1 only | 0.43 |
| 125 | 0.1 | 4.7 | 3.0 | 67 | 1.50 / 2.68 | 0.74 | 0.44 | 0.44 |
| 1255 | 0.07 | 6.2 | 3.0 | 72 | 1.63 / 3.14 | 0.61 | 0.87 | 0.49 |
| 12555 | 0.04 | 7.8 | 3.0 | 77 | 1.71 / 3.57 | 0.51 | 1.29 | 0.51 |

Down the series:

- **A single timbre is periodic and leaves audible gaps.** Its repetition peak sits at its own period.
- **From 12 onward the gaps close** and the level holds within about 3 dB.
- **Each added voice** lengthens the clash time and its episodes and strengthens the pulse, while the calm stretches between clashes shorten.
- **The bass shifts steadily,** from Db1 alone (12) through Db-leaning (125) to C-leaning (12555), following how many voices carry each first chord.

**1255** has four voices on A1 (Db bass), 1a 1b 2a 2b, and four on A5 (C bass), 5a 5b 5a 5b:

- **Bass:** C2 and Db1 carry nearly equal energy (0.87), so the question of which bass comes home stays open.
- **Pulse:** 1a and both 5a lock together, and the five drifting voices (1b, 2a, 2b, both 5b) outnumber them, so the 5.14 s pulse is felt without taking over.
- **Clash and release:** about 1.6 s of Eb/E rub alternates with about 0.6 s of calm, roughly 2.7:1.
- **Chorus:** the doubled 5a and 5b pairs lay two independent swirls over the A5 tones.

## The restated chorus

A lacktone voice is not a single note. It is a small program that plays two four-tone chords in turn, each with its own length, fades and gain, then rests. In the source each chord is one line, a `play ... synth` call naming four sine tones. A set is a list of such voices, and the reference chorus is eight of them: timbres 1, 2 and 5, with 5 doubled. Restating the chorus means making new voices that play changed chords, because a tone exists only inside the voice that sounds it.

**In another key** the restatement is a plain transposition. Every tone of every voice moves by the same number of semitones, so every interval, the pedal, the swapped bass, the clash semitone and every timing relation come along unchanged. What register changes is the speed of the clash and the depth of the bass:

| Set (alias) | Pedal Hz | A1 sub Hz | A5 root Hz | Chord B | Clash beat Hz | Clash, share of critical band |
|---|---|---|---|---|---|---|
| Gb4 restated (lack29) | 370.0 | 49.00 | 92.50 | Ebm7 | 26.2 | 0.23 |
| Eb4 restated (lack28) | 311.1 | 41.20 | 77.78 | Cm7 | 22.0 | 0.20 |
| D4 restated (lack27) | 293.7 | 38.89 | 73.42 | Bm7 | 20.8 | 0.19 |
| Db4 restated (lack26) | 277.2 | 36.71 | 69.30 | Bbm7 | 19.6 | 0.18 |
| B3 restated (lack24) | 246.9 | 32.70 | 61.74 | G#m7 | 17.5 | 0.16 |
| Bb3 restated (lack23) | 233.1 | 30.87 | 58.27 | Gm7 | 16.5 | 0.16 |

Across these keys the clash beats at 16 to 26 Hz. That is the seam where slow wavering gives way to grain: Fastl and Zwicker place the fluctuation maximum near 4 Hz and the onset of roughness at about 15 Hz, with roughness strongest near 70 Hz[^4]. The lower keys lean toward a quick flutter; Gb4, the highest, leans furthest into grain.

**In C** (`lackreref_c4`, alias lack25) a transposition would change nothing, so the restatement moves one tone instead. Voices 3, 4 and 6 are copies of 1, 2 and 5, a and b variants alike, in which the top tone of chord B, G4 at 392 Hz, drops two octaves to G2 at 98 Hz. The same pitch class leaves the treble and becomes the bass. Every other tone, every timing value, the gains and the rolled rests are exactly those of the source voice. Chord B becomes Am7 over G, and the bass under it is G, the fifth below the pedal. The floor sets, by contrast, put the root A2 there. So C now has three distinct sets: the chorus with no bass under chord B, the restatement with G, and the floor with A.

The restatement needs voices of its own because no existing voice plays the changed chord, and the tones of one voice cannot be swapped into another at play time. Rebuilding it from voices 1, 2 and 5 would only reproduce the reference chorus. Keeping 3, 4 and 6 as literal copies with the one tone moved preserves the rule every voice follows: each line can be tuned by ear on its own. None of the three duplicates a voice of the chorus; they differ from 1, 2 and 5 only by that tone.

## Floor: bass under every chord

The floor sets replace chord B's top tone with its root an octave down. The first chords are unchanged. In C, B becomes A2, A3, C4, E4.

**Harmony.** B becomes a minor triad over its own root and gives up its C6 double reading. The bass now moves within every phrase, from Db or C under the first chord to A under the second (flat two or one, then six). The new A2 at 110.0 Hz lands 6 cents from the combination tone B already makes (E4 minus A3 = 109.6 Hz), so it reinforces a pitch the chord already implies rather than adding a new one.

**Bass presence (simulated, floor 1255 in C):**

| | Db1 share | C2 share | A2 share | Time with a bass tone above 30% |
|---|---|---|---|---|
| 1255 | 0.54 | 0.46 | --- | 90% |
| floor 1255 | 0.30 | 0.25 | 0.45 | 99% |

The bass almost never drops out, and its energy splits about evenly across three notes. The Db/C pair keeps the same balance it has in 1255, about 1.2:1.

**Grain.** Dropping the top tone takes out chord B's top pair (E4/G4 in C), and its roughness index falls from 0.34 to 0.25. The second chord turns smoother and darker, and the Eb/E rub and the moving bass come forward against it.

**What to listen for.** Every phrase now ends on a bass entry, so the b voices' rolled rests arrive as irregular footfalls in the low end. The bass shared by every voice's second chord (A2 in C) is summed from up to eight voices with scrambled phase, so it swells and dips. The room's own resonances shape every low tone as well. Together these make a floor set feel more alive than the same timing an octave up.

## Deep and low: from grain to throb

The deep sets are the floor sets an octave down. The lowest deep sets (deep G2, E2, B1, A1 and F1) continue the same build to pedals from 98 Hz down to 44 Hz. Every interval inside the chords holds; what changes is how those intervals behave this far down.

**The clash slows to a pulse.** It halves with each octave: 13.9 Hz at deep G3, 8.2 Hz at deep Bb2 long, 3.9 Hz at deep A1, 3.1 Hz at deep F1. By deep G3 it has crossed below the onset of roughness. From deep B1 down (4.4 Hz and lower) it sits at the fluctuation maximum[^4]. The Eb/E rub of the upper keys becomes a slow, regular throb, like a swell running under a moored hull.

**The chords thicken.** The ear's critical band stops narrowing below about 500 Hz[^3], so intervals that sound open in the treble crowd into a single band in the bass. The pure-tone roughness index climbs as the register drops:

| Register | A1 | A5 | Floor B |
|---|---|---|---|
| floor Eb4 | 0.11 | 0.13 | 0.20 |
| floor C4 | 0.13 | 0.17 | 0.25 |
| deep G3 | 0.18 | 0.26 | 0.35 |
| deep C3 | 0.27 | 0.42 | 0.54 |
| deep Bb2 long | 0.30 | 0.47 | 0.60 |
| deep G2 | 0.34 | 0.56 | 0.69 |
| deep A1 | 0.46 | 0.84 | 0.92 |

The index measures how tightly the tones pack, not how harsh they sound. At these slow rates the packing is heard as beating and weight rather than as treble grain.

**Sub-bass becomes something felt.** The A1 sub falls from 41 Hz (floor Eb4) to 15 Hz (deep Bb2 long), 7.3 Hz (deep A1) and 5.8 Hz (deep F1). The A5 root falls from 78 Hz to 29 Hz, 13.8 Hz and 10.9 Hz. ISO 226 maps equal loudness only from 20 Hz upward[^5]. Below that, the tones are taken in through capable transducers and the room more than through the ear, in the territory of the 32-foot organ stop, whose low C sits at about 16 Hz. In the low sets, the Db/C trade between the two first-chord basses moves into this felt range.

## Extension: time for the room

Every floor and deep voice multiplies all its time values (fade-in, chord length, fade-out, fixed rest, rolled rest) by one factor x:

- **floor:** x = 1 + 1.15 * f(Bb2) / f(pedal)
- **deep and low:** x = 1 + 1.21 * f(Bb2) / f(pedal)

f(Bb2) is 116.5 Hz, the pedal of deep Bb2 long, where the deep factor reaches x2.21. Each voice's timeout guard scales with it (4.7 * x).

**Each set keeps its own proportions.** Because a set scales as a whole, everything inside it holds: the 1a/5a lockstep, the near 5:4 walk of timbre 2, the lopsided rolled rests and the fade shapes. Only the clock changes, so the clash and release, the chorus and the pulse all unfold more slowly in the lower sets.

**Cycles per chord.** Without extension, a 2.3 s chord would hold 716 pedal cycles at floor Eb4 and 100 at deep F1, a spread of 7.1:1. With extension the counts are 1024 and 425, a spread of 2.4:1. Low chords get more time in proportion to their slower swing, so a long, slow-fading low tone can bloom into the room and ring down before the next chord arrives. The rule narrows the spread without closing it: lower sets still hold fewer cycles per chord, which keeps them sounding slow and heavy.

**The phrase lengthens.** The equivalent of 1a's 5.14 s cycle runs from 7.4 s at floor Eb4 through 11.4 s at deep Bb2 long to 18.3 s at deep A1 and 21.7 s at deep F1. At the bottom, one full A-B phrase with its rest takes over 20 s.

## Gain offsets: level matched to the ear

The bass sets keep -55 as the starting gain and add a fixed offset to whatever gain is given (`@offset` in the wrappers). Two slopes set the offsets:

- **Floor Eb down to deep Bb2 long:** 0.5 dB per semitone the pedal falls, 6 dB per octave. The deep sets are calibrated so deep Bb2 long sits at +12.5.
- **Below deep Bb2 long:** a steeper 9.5/13 dB per semitone, about 8.8 dB per octave. That sets deep A1 at +22 and deep F1 at +24.92.

Given -50 instead of -55, every set plays 5 dB louder, so the balance across the family holds at any listening level.

**Why the low end needs more.** Equal-loudness contours chart the sound pressure at which pure tones of different frequencies are heard as equally loud[^5]. At the quiet levels these voices play at, the lower frequencies need considerably more pressure to be heard as equally loud. The graded offsets are an ear-tuned allowance for that, and the steeper second slope reflects how quickly sensitivity falls away in the lowest octaves. Played one after another, the lower sets come in at a matching level instead of receding behind the upper ones.

## The family at a glance

| Set (alias) | Pedal | A1 sub Hz | A5 root Hz | B bass Hz | Clash beat Hz | Extension | A chord (s) | Pedal cycles | Sub cycles | Cycle (s) | Offset | At -55 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| floor Eb4 (lack22) | Eb4 311 | 41.2 | 77.8 | 130.8 | 22.0 | x1.431 | 3.29 | 1024 | 136 | 7.4 | +1.5 | -53.5 |
| floor D4 (lack21) | D4 294 | 38.9 | 73.4 | 123.5 | 20.8 | x1.456 | 3.35 | 983 | 130 | 7.5 | +2 | -53 |
| floor Db4 (lack20) | Db4 277 | 36.7 | 69.3 | 116.5 | 19.6 | x1.484 | 3.41 | 946 | 125 | 7.6 | +2.5 | -52.5 |
| floor C4 (lack19) | C4 262 | 34.6 | 65.4 | 110.0 | 18.5 | x1.512 | 3.48 | 910 | 120 | 7.8 | +3 | -52 |
| floor B3 (lack18) | B3 247 | 32.7 | 61.7 | 103.8 | 17.5 | x1.543 | 3.55 | 876 | 116 | 7.9 | +3.5 | -51.5 |
| floor Bb3 (lack17) | Bb3 233 | 30.9 | 58.3 | 98.0 | 16.5 | x1.575 | 3.62 | 844 | 112 | 8.1 | +4 | -51 |
| floor A3 (lack16) | A3 220 | 29.1 | 55.0 | 92.5 | 15.6 | x1.609 | 3.70 | 814 | 108 | 8.3 | +4.5 | -50.5 |
| floor Ab3 (lack15) | Ab3 208 | 27.5 | 51.9 | 87.3 | 14.7 | x1.645 | 3.78 | 786 | 104 | 8.5 | +5 | -50 |
| deep G3 (lack14) | G3 196 | 26.0 | 49.0 | 82.4 | 13.9 | x1.719 | 3.95 | 775 | 103 | 8.8 | +8 | -47 |
| deep Gb3 (lack13) | Gb3 185 | 24.5 | 46.2 | 77.8 | 13.1 | x1.762 | 4.05 | 750 | 99 | 9.1 | +8.5 | -46.5 |
| deep F3 (lack12) | F3 175 | 23.1 | 43.7 | 73.4 | 12.3 | x1.808 | 4.16 | 726 | 96 | 9.3 | +9 | -46 |
| deep E3 (lack11) | E3 165 | 21.8 | 41.2 | 69.3 | 11.7 | x1.856 | 4.27 | 704 | 93 | 9.5 | +9.5 | -45.5 |
| deep Eb3 (lack10) | Eb3 156 | 20.6 | 38.9 | 65.4 | 11.0 | x1.906 | 4.38 | 682 | 90 | 9.8 | +10 | -45 |
| deep Db3 (lack09) | Db3 139 | 18.4 | 34.6 | 58.3 | 9.8 | x2.017 | 4.64 | 643 | 85 | 10.4 | +11 | -44 |
| deep C3 (lack08) | C3 131 | 17.3 | 32.7 | 55.0 | 9.3 | x2.078 | 4.78 | 625 | 83 | 10.7 | +11.5 | -43.5 |
| deep Bb2 long (lack07) | Bb2 117 | 15.4 | 29.1 | 49.0 | 8.2 | x2.21 | 5.08 | 592 | 78 | 11.4 | +12.5 | -42.5 |
| deep A2 (lack06) | A2 110 | 14.6 | 27.5 | 46.2 | 7.8 | x2.282 | 5.25 | 577 | 76 | 11.7 | +13.23 | -41.77 |
| deep G2 (lack05) | G2 98 | 13.0 | 24.5 | 41.2 | 6.9 | x2.439 | 5.61 | 550 | 73 | 12.5 | +14.69 | -40.31 |
| deep E2 (lack04) | E2 82 | 10.9 | 20.6 | 34.6 | 5.8 | x2.711 | 6.24 | 514 | 68 | 13.9 | +16.88 | -38.12 |
| deep B1 (lack03) | B1 62 | 8.2 | 15.4 | 26.0 | 4.4 | x3.284 | 7.55 | 466 | 62 | 16.9 | +20.54 | -34.46 |
| deep A1 (lack02) | A1 55 | 7.3 | 13.8 | 23.1 | 3.9 | x3.564 | 8.20 | 451 | 60 | 18.3 | +22 | -33 |
| deep F1 (lack01) | F1 44 | 5.8 | 10.9 | 18.4 | 3.1 | x4.23 | 9.73 | 425 | 56 | 21.7 | +24.92 | -30.08 |

- **A chord:** timbre 1's first-chord length after extension.
- **Pedal cycles and Sub cycles:** oscillations of the pedal and of the A1 sub within that chord.
- **Cycle:** the extended equivalent of 1a's 5.14 s period.

## Listening notes and limits

- **Start-up lag.** The model assumes a median of 35 ms. A slower machine lengthens every period by the same amount for every voice, which keeps the 1a/5a lockstep and deepens the chorus.
- **Pure tones.** Every roughness figure assumes clean sines. Transducer distortion adds faint harmonics, which matter most in the low sets, where a second harmonic can land near another voice's bass and add a slow beat of its own.
- **The room.** Below about 100 Hz, the room's resonances shape level and decay as much as the parameters do. The model includes no room; the listening position and the room complete the sound.
- **The ear.** The roughness index, fluctuation rates and equal-loudness references describe tendencies. Each set's settings were arrived at by ear, and the listening position is the final reference.

## One phrase, many speeds

The pedal holds, the third lifts, and the two basses trade beneath it, in every set from floor Eb4 to deep F1. Descent changes how each element arrives. Near the top the Eb/E rub sits at the seam between flutter and grain. Lower, it slows to a beat, and at the bottom it rolls past at a few cycles a second, in the band where the ear tracks fluctuation most closely. The Db/C trade, a choice of bass in C, sinks below hearing and is felt through the floor. The extension gives each register time in proportion to its slower swing, and the offsets give it level in proportion to the ear's need, so the phrase arrives slower and fuller in every register while remaining recognizably the same phrase. Started with one command and left to run, it does what it was made for: it gives a noisy room a center, and something worth hearing in it.

[^1]: Plomp, R., & Levelt, W. J. M. (1965). Tonal consonance and critical bandwidth. *Journal of the Acoustical Society of America*, 38(4), 548-560. [doi:10.1121/1.1909741](https://doi.org/10.1121/1.1909741). Pure-tone pairs heard as harshest near one quarter of a critical bandwidth; smooth beyond a full band.

[^2]: Sethares, W. A. (1993). Local consonance and the relationship between timbre and scale. *Journal of the Acoustical Society of America*, 94(3), 1218-1228. [Abstract and paper](https://sethares.engr.wisc.edu/papers/consance.html). Source of the parameterized dissonance curve used for the roughness index.

[^3]: Zwicker, E., & Terhardt, E. (1980). Analytical expressions for critical-band rate and critical bandwidth as a function of frequency. *Journal of the Acoustical Society of America*, 68, 1523-1525. [Abstract](https://fastl.userweb.mwn.de/ter/ab/047.html). Critical-bandwidth formula used for the band ratios; the bandwidth levels off near 100 Hz below about 500 Hz.

[^4]: Fastl, H., & Zwicker, E. (2007). Roughness. In *Psychoacoustics: Facts and Models*, 3rd ed. Springer. [Chapter](https://rd.springer.com/chapter/10.1007/978-3-540-68888-4_11). Fluctuation peaks near 4 Hz modulation; roughness rises from about 15 Hz and peaks near 70 Hz.

[^5]: ISO 226:2023, *Acoustics --- Normal equal-loudness-level contours*. International Organization for Standardization. [Standard page](https://www.iso.org/standard/83117.html). Pure-tone equal-loudness contours, tabulated for one-third-octave frequencies from 20 Hz to 12 500 Hz.
