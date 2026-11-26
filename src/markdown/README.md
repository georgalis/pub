## [src](../)
# [Markdown](./)

One markdown file, read natively on GitHub and rendered by the `markdown` function as standalone HTML for a static host. Sourcing `markdown.fn.bash` defines the function; its help document is at once the feature reference, the command reference, and the regression corpus that holds the renderer to GitHub-flavored behavior. The directory is also the `markdown` skill: its `SKILL.md` states the authoring convention the renderer serves.

_(c) 2026 George Georgalis <george@iuxta.com> Unlimited use with attribution._

The help document is emitted by the function itself (`markdown -H`, or `make help`), so the copy here is a convenience: regenerate it after any change and the two cannot drift. `make install` regenerates it before installing.

- [markdown.fn.bash](./markdown.fn.bash) --- defines the `markdown` function, bash and POSIX awk: GFM blocks and inline, footnotes in source form, `{#id}` anchors, local `.md` link rewriting, a contents directive, front matter as head elements and a table, and the built-in corpus. The body runs in a subshell, so nothing but the function touches the calling shell.
- [markdown.sh](./markdown.sh) --- wrapper: sources the function and runs it in its own process, with the same arguments; for callers without a login environment (an editor hook on write, cron, make) and for keeping the function out of every child environment.
- [vim-markdown.md](./vim-markdown.md) --- vim configuration that renders a markdown buffer to HTML on every write, through the wrapper.
- [markdown-help.md](./markdown-help.md) --- usage, output conventions, features, divergences from GitHub, and 61 regression cases.
- [SKILL.md](./SKILL.md) --- the authoring convention for documents read two ways: local link form, breadcrumb titles, and the README genre.
- [default.css](./default.css) --- typographic presentation for the rendered pages, keyed to native elements, plus the front matter table hooks: level key rows, mid-word breaks for unspaced values, and nested lines hanging from their own indentation.
- [makefile](./makefile) --- `test`, `help`, `install`, `uninstall`, `clean`; installs the function, help, stylesheet and skill under `$PREFIX/share/markdown/`, and the wrapper in `$PREFIX/sub/`.
- [frontmatter-decision.md](./frontmatter-decision.md) --- the study behind front matter handling: purpose, a Synectics excursion, the options weighed, and the decisions taken; the reference for any later reevaluation.

## Quick reference

```
usage: markdown input.md        render to input.md.html, print its realpath
       markdown -f input.md     print the HTML fragment to stdout (- reads stdin)
       markdown -H              print markdown-help.md (usage, features, corpus)
       markdown -c [corpus.md]  run the regression corpus (default: built in)
       markdown -h              print this usage
```

- `make install` tests, then installs under `$HOME` for an ordinary user or `/usr/local` for root (`make PREFIX=/opt/local install` to choose): the function, help, stylesheet and skill in `share/markdown/`, the wrapper in `sub/`, beside other batch scripts (`bin/` is kept for binaries).
- Two ways to invoke, same arguments: `. ~/share/markdown/markdown.fn.bash` defines `markdown` in the current shell, for a profile that chooses to load it (exported, it carries about 98 KB into every child environment); `markdown.sh`, with `$PREFIX/sub` on `PATH`, runs it in its own process with nothing in the environment.
- `markdown README.md` writes `index.html`, the page a static host serves for the bare directory; links to `./README.md` become `./`.
- Rendered pages link `/default.css` (site baseline) then `./default.css` (local override); copy the installed `default.css` to whichever the site uses.
- `markdown -c` (or `make test`) exits 1 on any failure; a new case starts as a scratch file checked with `-f`, then joins the corpus.
- A table of contents (stays invisible on GitHub): `<!--contents 2 3 pre="## Contents" post="---"-->`.
- Front matter, when well formed, opens the page on a table and fills `<title>` and `<meta>`; otherwise it renders as markdown, as written.
