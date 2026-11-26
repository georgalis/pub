---
name: frontmatter-decision
description: Front matter in markdown.sh --- purpose, Synectics excursion, option space, naming constraints, latent hazards, and the decision taken.
status: decided
date: 2026-11-24
subject: markdown.sh org 6ac19d83, studied at rev 6ac1a07f, decided at rev 6b068dc1, table reshaped at rev 6b06969f, cells refined at rev 6b070079 as markdown.fn.bash
---
# Front Matter in markdown.sh: Consumed, Shown, or Discarded

_(c) 2026 George Georgalis <george@iuxta.com> Unlimited use with attribution._

A decision study, written before the change it led to. The file set under review is [README.md](./README.md), [default.css](./default.css), [markdown-help.md](./markdown-help.md) and [markdown.sh](./markdown.sh); front matter handling is the only behavior in question, with output file naming examined as the constraint any front matter change must respect. When a change is chosen, the script, the regenerated help corpus, the README and (if styling is touched) the stylesheet ship together as one versioned archive. Since rev 6b070079 the script is the `markdown` function in [markdown.fn.bash](./markdown.fn.bash); the study keeps its original name for the renderer it examined.

This document carries front matter of its own and is therefore a live specimen: on GitHub its opening block appears as a metadata table; rendered by `markdown.sh` before rev 6b068dc1, the block vanished and the page had no `<title>`. The difference between those two readings is the subject. The study below is kept as written; the decision it led to is recorded first.

<!--contents 2 3 pre="## Contents" post="---"-->

## Decision taken

Settled at rev 6b068dc1, the decision combines Option D and Option B: front matter is both consumed and shown, and the deferential `<details>` wrapper of Option E is not used. Only a well-formed block counts; any other block renders as markdown, because the renderer does not correct its input.

- **Well formed** means `---` on the first line, a closing `---` or `...`, and between them only top-level `key: value` lines, indented or `- ` lines belonging to the key above, column-0 `#` comments, and blanks; at least one key, no key repeated, no tab indentation, and no unclosed or trailing-text quote on a flat value.
- **Consumed**: `title`, else `name`, becomes `<title>`; every other flat key becomes `<meta name=key>`. A block scalar folds to one line for its meta; a nested value has none.
- **Shown**: the body opens on a two-column table, one row per key, the key as a row header (`th scope="row"`) and its value beside it. Values are plain text; a nested or block value appears verbatim in a `pre` inside its cell rather than as nested tables, so no YAML parser is needed. Reversal recorded in place: rev 6b068dc1 used GitHub's horizontal layout, keys as the header row and values as one row; rev 6b06969f turned it to keys down the left, which reads more directly and keeps long values such as a skill `description` from widening the table (the concern Option B raised).
- **Held to the body width** (rev 6b06969f): measured at rev 6b068dc1, a front matter table with a long description, a long URL and a nested value ended at 1849 px against a body content edge of 788 px. The envelope defaults now hold every table to the body width, scrolling inside its own box; a front matter value may break inside a long token, and a nested value wraps in its cell. Measured again at 1280 px and 420 px, with and without `default.css`, the table stays within the body.
- **Cells refined** (rev 6b070079, evaluated beside the prior release in every pairing of old and new renderer and stylesheet, with no body table changed):
  - Key rows level with their values: `default.css` gives `th[scope="row"]` the `td` padding and border. A first attempt aligned the rows on their baselines in the renderer; it left a sub-pixel vertical overflow that showed as a scroll bar, then as a cropped last row when clipped, and was withdrawn.
  - A flat value with no spaces (URL, hash, path) comes in a bare `<span>`, which `default.css` breaks mid-word rather than at slashes; prose values still wrap at word breaks.
  - A nested or block value comes one `<span>` per source line, an indented line carrying its leading-space count as `style="--indent: n"`, the first style attribute the renderer emits, as data. `default.css` hangs each wrapped line 6 characters in from where that line begins, at any depth. Unstyled, the block reads exactly as its source; styled, a selection copies exactly as its source, blank lines included. Two inner spans per line (indent, text) were tried first and dropped: copying broke each line at the indent.
- **Retired**: the MultiMarkdown-style skip of leading `Key: value` lines; such lines now render as a paragraph, as on GitHub.
- **Fixed by the same rule**: both latent hazards. An unclosed block, and a block with a stray line, are not well formed and render as written.
- **Unchanged**: output naming. Front matter never influences the output path.

Corpus cases T53, T54 and T57 to T61 hold the behavior. The head elements lie outside the `-f` fragment, so the corpus checks the table, not the head.

## Scope and boundaries

The intent: lay out what front matter is for, how the present renderer treats it, what alternatives exist, and what each would cost, so that any later revision to front matter processing is made with context, ramification and tradeoff in view.

The boundaries. Included are the `---` front matter block, its sibling the MultiMarkdown-style metadata skip (the two share one function call and one line of the divergence table, so they form one decision surface), the HTML document envelope where front matter could land, and the output naming rules that front matter must not disturb. Excluded are every other renderer behavior and any implementation; no code is proposed here.

Disqualifying applications. This study would mislead if read as a claim about GitHub's exact rendering of edge cases --- the GitHub behaviors marked _expected_ below are pattern-derived and unverified against a live repository. It would also mislead if applied to a pipeline whose front matter drives a site generator (layouts, permalinks, collections); `markdown.sh` is a single-file renderer with no such consumer, and that absence is the crux.

## The present behavior, measured

`markdown.sh -c` passes all 56 cases. Front matter is governed by two functions run in sequence at the head of the `END` block: `skip_metadata(skip_front_matter())`.

- `skip_front_matter` consumes a block when line 1 is `---` and line 2 matches `^[^ \t]+:([ \t]|$)`; the block closes at `---` or `...`, **or runs to end of input** when no closer appears.
- `skip_metadata` then consumes a leading run of two or more `Key: value` lines ending at a blank line or end of input.
- Nothing consumed is retained. The envelope (`envelope_head`) emits charset, viewport, inline defaults and two stylesheets, and no `<title>` element at all.

Probes run against the shipped script, beyond the corpus cases T53 to T56:

| Probe | Source opening | Current output | GitHub (expected, unverified) |
|---|---|---|---|
| Unterminated block | `---`, `Note: x`, blank, `# Heading`, `Body para.` | empty --- the whole document is consumed | rule, then content rendered |
| Rule, key line, later rule | `---`, `Warning: read first`, blank, `Body.`, `---`, `More.` | `<p>More.</p>` only; everything before the second rule lost | rule, paragraphs, setext or rule |
| Comment-led YAML | `---`, `# c`, `name: x`, `---` | `<hr />`, `<h1>c</h1>`, `<h2>name: x</h2>` | metadata table |
| Front matter then key lines | block, then `Status: draft`, `Owner: me`, blank, `Body.` | `<p>Body.</p>`; both blocks discarded | table, then a visible paragraph |
| Closer `...` | `---`, `a: 1`, `...` | skipped as front matter | uncertain |
| Nested YAML | `metadata:` with an indented child, flow list | skipped correctly | nested tables |
| Leading blank line | blank, then a valid block | `<hr />`, `<h2>name: x</h2>` | not front matter (rule plus setext heading) |

The last row is agreement, not defect: front matter must begin on line 1 in both renderers. The first two rows are defects in any outcome of the decision; they are listed again under latent hazards.

## What front matter is for

Front matter is a document's declaration of itself, addressed to a reader other than the one reading the prose. The convention was popularized by a static site generator, where the block carries layout, title and permalink for the build to consume[^1]; GitLab, Gitea and others adopted it as a general metadata channel[^4][^5]. In the corpus this renderer serves, the block has at least three recurring offices:

- **Identity** --- `name`, `title`: what the document is called, independent of its filename.
- **Summons** --- `description`: the one sentence by which a machine decides whether to load the document. In a skill file this is the single most consequential line; the body is read only if the description earns it.
- **Provenance and state** --- `date`, `status`, `sources`, `aliases`, revision stamps: when, from where, under what other names.

Three readers meet the block. The **consuming machine** (a skill loader, a build system, a memory index) reads it and never shows it. The **native viewer** --- GitHub --- has no consumer of its own and, since 2013, shows it: GitHub renders this metadata within the page as a horizontal table[^2], nesting tables for structured values[^3]. The **static HTML reader** of `markdown.sh` output currently receives neither consumption nor display.

### Suppression without consumption

That last sentence holds the whole problem, and it needs a name to carry forward: _suppression without consumption_. A site generator hides front matter because it has used it --- the title has gone into `<title>`, the layout has wrapped the page, the date has sorted the index. Suppression there is the visible trace of consumption. `markdown.sh` inherited the suppression but none of the consumption; the block is hidden not because it was used but because hiding is what converters were seen to do. Suppression without consumption is therefore not a design choice so much as a residue of one, and the honest question is whether any renderer that does not consume front matter has a reason to suppress it. GitHub's answer, as a viewer with no consumer, is no. Where `markdown.sh` stands is the decision.

The principle that falls out is compact: front matter should be **consumed or shown** --- moved into the envelope where it does work, or displayed where it informs --- and never merely discarded. Every option below is a position on consumed or shown.

## A Synectics excursion

Synectics, as developed by Gordon and extended by Prince[^6][^7], separates the problem as given from the problem as understood, purges the obvious answers early so they stop crowding the field, then deliberately leaves the problem through analogy --- making the familiar strange --- before force-fitting what the excursion found back onto the problem. The method suits this question because the obvious answers (keep skipping; copy GitHub's table) are both pattern-derived, and the case for something else must come from outside the pattern.

### Problem as given, and the purge

_Problem as given_: should `markdown.sh` skip front matter or render it as GitHub does?

_Purge_ --- the immediate answers, recorded so they can be set aside:

1. Keep skipping; it is clean and it passes the corpus.
2. Render a horizontal table, matching GitHub.
3. Render the raw block in a code fence, as GitLab does.
4. Add a flag and let the caller choose.

### Problem as understood

Restated as "how to" springboards, which is the Synectics form for a goal that invites rather than closes:

- How to let the HTML page carry the document's declaration of itself without disturbing the two-reading invariant (one file, read natively and as static HTML).
- How to give a page whose filename is generic (`README.md`, `SKILL.md`) an identity a browser tab, bookmark or search index can use.
- How to fail safe: a malformed block should never cost the body.
- How to keep the awk program free of a YAML parser it cannot afford.

### Direct analogy: the letter and its envelope

The nearest analogue in the physical world is a posted letter. The envelope carries address, sender and postmark; the letter carries the message. Postal machinery consumes the envelope; the recipient reads the letter; and a careful recipient keeps the envelope with the letter, because the postmark dates it and the return address says who wrote it. A secretary who opened mail and threw every envelope away would deliver the message and lose its provenance --- which is exactly what the static page does today.

The analogy sharpens further. `markdown.sh` already writes an envelope: its function is literally named `envelope_head`. That envelope has an address window (`<title>`) and room for a postmark (`<meta>`), and both are empty. The front matter is a ready-made address with nowhere to go. Consumption, in this picture, is not an invention; it is filling in the envelope the script already prints.

Other direct analogies point the same way. A book's title page verso (copyright, edition, catalog data) is printed, not discarded, yet set apart from chapter one in smaller type. An HTTP response has headers and body; a browser consumes the headers and a developer tool shows them on request. A museum label sits beside the specimen, never on it. Each analogue keeps the metadata, separates it from the body, and lets the reader choose how far to look --- shown, but deferentially.

### Personal analogy: being the block

To be the front matter of a skill file: written first, read first by the loader, the reason the document is ever opened. On GitHub, displayed in a table above the title like a nameplate. Converted to static HTML, erased --- the page now opens on a body that assumes an introduction no one gave. The body is still correct, but it reads like a reply whose question has been removed. The personal analogy names what is lost by suppression: not data, which survives in the source, but the page's capacity to introduce itself.

### Symbolic analogy: a book title for the conflict

Synectics asks for a two-word compression of the paradox, a "book title". Candidates: _Addressed Silence_ --- the block speaks to machines and is mute to readers; _Deferential Header_ --- present, separate, subordinate. The second is the more useful because it names a solution shape rather than the problem: metadata kept on the page but yielding the reader's first attention to the body.

### Fantasy analogy

If the renderer could do anything: the front matter would fold itself into the browser tab and the bookmark, leave a small disclosure triangle at the top of the page for the reader who wants provenance, and say nothing at all to the reader who does not. HTML has that triangle natively: `<details>` with a `<summary>`. It is a native element, consistent with the script's rule of no classes or divisions, invisible in bulk until opened, and styleable from `default.css` without new hooks. The fantasy, once examined, turns out to be ordinary HTML.

### Force fit

Returning the excursion's findings to the problem as understood:

- From the envelope: **consume** identity into `<title>` and summons into `<meta name="description">`. This answers the generic-filename springboard directly.
- From the title page verso and the museum label: **show**, but set apart --- a deferential header.
- From the fantasy: show it inside `<details>`, so the default reading is the body and provenance is one click away.
- From the purge's GitLab answer: when the block is not simple, show it **verbatim** (a `yaml` code fence) rather than parse it; verbatim display is exact and costs no YAML parser.

The force-fit result --- consume what maps cleanly, show everything verbatim and deferentially --- is a synthesis without a direct precedent in the renderers surveyed; GitHub shows without consuming, generators consume without showing, GitLab shows verbatim without consuming. It is offered as a coherent candidate, not a validated one.

## The option space

Each option is given in the itemized-response form: what it does well, what it could grow into, and the concern that must be overcome. Options are ordered with the lower-frequency approaches first, since the familiar ones are least in need of advocacy.

### Option E: consume and show deferentially

The force-fit result. `title` (or `name`) becomes `<title>`; `description` becomes `<meta name="description">`; the full block, verbatim, renders at the top of the body inside `<details><summary>front matter</summary><pre><code class="language-yaml">...</code></pre></details>`.

- Plus: no metadata lost; page identity restored; body unchanged in position and reading flow; no YAML parsing --- only two top-level scalar keys need extraction, by line match; native elements only.
- Potential: `default.css` can style `body > details:first-of-type` without classes; `<title>` fallback to the first `#` heading would give every page a title, front matter or not.
- Concern: diverges from GitHub's table in look, though not in information. Scalar extraction must handle quoting and folded values (`description: >`) or decline them; a declined value simply leaves `<title>` to the fallback. The `language-yaml` class is already within the script's stated exceptions.

### Option D: consume only

`<title>` and `<meta>` from front matter; block otherwise suppressed.

- Plus: smallest visible change; the page gains identity; suppression now has consumption behind it, so it is honest.
- Concern: keys beyond title and description (`status`, `date`, `aliases`) still vanish; the static reader still cannot see what the GitHub reader sees.

### Option C: show verbatim

The block as a `yaml` code fence at the top of the body, no consumption.

- Plus: exact, parser-free, trivially testable, mirrors GitLab.
- Concern: the first thing a reader meets is configuration syntax; on skill pages the long `description` line runs wide in a `pre` styled `width: max-content`.

### Option B: show as a table, GitHub style

Keys as a header row, values as one row; nested values as nested tables.

- Plus: closest visual parity with GitHub, the reference renderer.
- Potential: a transposed (vertical, key-per-row) table reads better when values are long --- a skill `description` in a horizontal table is one very wide cell, a complaint already raised against GitHub's layout[^8].
- Concern: requires a YAML subset parser in awk. Flat `key: value` is easy; block scalars, flow sequences, nested maps and quoted strings are not. Any subset invites the question of what happens outside it, and the answer must be a fallback (to Option C) rather than an error. The skill-file format in this corpus routinely uses multi-line `description` values, so the fallback would be common, not exceptional.

### Option A: status quo, skip

- Plus: zero change; corpus T53 to T56 stand.
- Concern: suppression without consumption persists; generic-named pages stay untitled; the two latent hazards below remain unless fixed separately.

### Option F: caller or document chooses

A flag (`-m skip|pre|table`) or an in-document directive in the manner of `<!--contents-->`, for example `<!--frontmatter details-->`, invisible on GitHub.

- Plus: per-document control without breaking existing pages.
- Concern: a mode is a decision deferred to every author on every document; the directive form also sits below the block it governs, which is legal (input is read whole) but unusual. A default is still required, so this option decides nothing on its own.

### Option G: delegate to yml2md

Extract the block and render it through the companion YAML-to-markdown extractor, then through the renderer.

- Plus: full structural rendering of nested YAML with code that already exists.
- Concern: breaks the single-file self-containment the renderer is built around (portable bash plus one inline awk program); creates a runtime dependency and a corpus that cannot test itself without a second script.

### Comparison

| Option | Page title | Static reader sees metadata | YAML parsing | GitHub visual parity | Body flow disturbed |
|---|---|---|---|---|---|
| E consume and show deferentially | yes | on request | two scalars | partial | no |
| D consume only | yes | no | two scalars | no | no |
| C show verbatim | no | yes | none | partial | yes |
| B show as table | no | yes | subset | high | yes |
| A skip | no | no | none | none | no |
| F mode or directive | per mode | per mode | per mode | per mode | per mode |
| G delegate | no | yes | full, external | high | yes |

## File naming as constraint and ramification

Output naming in `markdown.sh` is purely path-derived: `x.md` becomes `x.md.html`, `README.md` becomes `index.html`, and `rewrite_local` rewrites `./x.md` link targets to `./x.md.html` (and `./README.md` targets to `./`) by string alone, without opening the target. That syntactic determinism is what lets every link resolve without a site build.

The ramification for front matter is a firm boundary: **front matter must never influence the output path**. Site generators routinely honor `permalink` or `slug` keys; adopting that here would let one file's metadata silently break every link pointing at it, since the linking file cannot know the target's front matter. Whatever is chosen, consumption stops at the envelope.

The naming convention also explains why consumption matters more here than in most renderers. The corpus favors generic, role-named files --- `README.md`, `SKILL.md`, `glossary.md` --- whose identity lives elsewhere: in the parent directory name, or in front matter `name`. A directory of skills rendered today yields many pages whose only browser-visible identity is `SKILL.md.html`. The memory-store convention makes the same point from the other side: its `name` key is defined to match the path stem, so filename and front matter agree by rule. Generic filenames delegate identity; front matter is where it was delegated to; and the HTML envelope is the only place a static page can hand it to the browser.

One related observation, outside this decision but adjacent to it: `SKILL.md` renders to `SKILL.md.html`, not `index.html`, so a skill directory without a `README.md` has no directory index on a static host. That is a naming question, recorded here and not pursued.

## Latent hazards, independent of the decision

Two defects in `skip_front_matter` stand whatever option is chosen, and the versioned archive should correct them alongside it.

1. **Unterminated block consumes the document.** With no closing delimiter, the block "runs to end of input", and the page renders empty. The safe behavior --- and, as expected, GitHub's --- is that a block without a closer is not front matter; the opening `---` becomes a rule and the rest renders.
2. **A rule followed by a key-like line captures content.** A document that opens on a thematic break followed by `Warning: ...` or `Note: ...` is treated as front matter up to the next `---` anywhere in the document, which may be a deliberate rule many paragraphs later. Requiring a closer narrows this; requiring every line of the block to look like YAML (key line, indented continuation, list item, comment or blank) closes it.

A third item is a parity gap rather than a defect: a block whose first line is a YAML comment is not recognized, and renders as a rule plus setext headings. The second-line predicate could admit `#` comment lines.

The metadata skip (T54) deserves the same scrutiny under consumed or shown. GitHub renders a leading pair of `Key: value` lines as an ordinary paragraph; `markdown.sh` discards them. That is suppression without consumption in its purest form --- the content is visible natively and absent in HTML, with nothing gained. Options are to retire the skip (aligning with GitHub), or to treat the block exactly as front matter is treated under the chosen option.

## Distribution notes on the familiar answers

Two of the purged answers owe their prominence to how often they appear rather than to fit, and are flagged for that reason.

- _Skip front matter_ is the overwhelmingly common converter behavior because most converters that encounter front matter are site generators, which consume it. The pattern is real; its justification does not transfer to a renderer with no consumer. Visibility bias: high. Confidence that skip is merely inherited here, not chosen: moderate to high, given the absence of any consumer in the script.
- _Render GitHub's table_ is the common viewer behavior because one large viewer did it first and others followed its users' expectations. It is the parity answer, and parity is a stated goal of this renderer; but the table's layout was designed for short scalar values, and the skill-file corpus does not have short values. Institutional influence: moderate.

The uncertain points worth settling empirically before the archive is built: GitHub's handling of an unterminated block, of a `...` closer, and of a block whose YAML fails to parse. One scratch file per case in a test repository answers all three; the results become `Expected` blocks in new corpus cases.

## What the decision requires

The questions OP settles before any code is written:

1. Which position on consumed or shown: A, B, C, D, E, or F with a default.
2. If consuming: which keys map to the envelope (`title` then `name` for `<title>`; `description` for `<meta>`), and whether `<title>` falls back to the first `#` heading when no front matter exists.
3. If showing: verbatim or table; deferential (`<details>`) or open; horizontal or transposed if a table.
4. Whether the metadata skip is retired, kept, or folded into the same treatment.
5. Whether the two latent hazards are fixed in the same archive (recommended, since they share the function).

What the versioned archive then contains: `markdown.sh` with a new `rev` line; `markdown-help.md` regenerated by `markdown.sh -H` so the copy and the source cannot drift; revised T53 to T56 and new `nolive` cases for each hazard and each new behavior; the README divergence table and feature line updated; and `default.css` only if a new element (a `details` block, a metadata table) needs styling.

## The envelope already has an address window

The renderer was built around a document envelope, named it so in its own source, and left the address window blank while discarding the one block in every document written to fill it. GitHub, lacking an envelope, prints the address on the page; site generators, owning one, write the address in and throw the slip away. `markdown.sh` owns the envelope and throws the slip away unwritten --- suppression without consumption, the generator's habit without the generator's reason. Seen whole, the decision is less about tables or fences than about a single verb: front matter is either consumed or shown, and the one outcome the evidence does not support is the present one, in which it is neither. This document's own opening block, invisible in its rendered page and tabled on GitHub, is the specimen of that gap; whichever option closes it, the test is that the block reaches the browser in some form when this page is rendered again.

[^1]: GitHub Docs, "Using YAML frontmatter" --- describes front matter as an authoring convention popularized by Jekyll for adding page metadata. <https://docs.github.com/en/enterprise-server@3.7/contributing/writing-for-github-docs/using-yaml-frontmatter>
[^2]: The GitHub Blog, "Viewing YAML Metadata in your Documents", 27 September 2013 --- announces rendering of front matter as a horizontal table, for any supported prose format. <https://github.blog/news-insights/product-news/viewing-yaml-metadata-in-your-documents/>
[^3]: Atlassian issue BSERV-10580, "Recognize YAML header in Markdown files" --- comment noting GitHub renders the YAML header as nested tables. <https://jira.atlassian.com/browse/BSERV-10580>
[^4]: GitLab Flavored Markdown documentation, Front matter (16.2) --- front matter is displayed as-is, in a box at the top of the document. <https://archives.docs.gitlab.com/16.2/ee/user/markdown.html>; see also GitLab merge request 3072, which chose a formatted code block over tables. <https://gitlab.com/gitlab-org/gitlab-foss/-/merge_requests/3072>
[^5]: Gitea commit 0be25e2 (#11016), "Handle yaml frontmatter" --- adds a metadata extension to render front matter as a table. <https://code.tokarch.uk/third_party/gitea/commit/0be25e21501ccf8c0f27e2fa87aba00ad304c951>
[^6]: William J. J. Gordon, _Synectics: The Development of Creative Capacity_, Harper and Row, 1961 --- origin of making the strange familiar and the familiar strange, and of personal, direct, symbolic and fantasy analogy. No hyperlink verified.
[^7]: George M. Prince, _The Practice of Creativity_, Harper and Row, 1970 --- problem as given and as understood, "how to" springboards, excursion, force fit, and itemized response. No hyperlink verified.
[^8]: refined-github issue 3325, "Markdown Preview: transpose Frontmatter Table" --- users note the horizontal table reads poorly with many fields and propose a transposed layout. <https://oss.issuehunt.io/r/sindresorhus/refined-github/issues/3325>
