---
name: markdown
description: "Markdown authoring for documents read two ways: rendered natively (e.g. GitHub) and converted to HTML for static hosting."
---

# Markdown

_(c) 2026 George Georgalis <george@iuxta.com> Unlimited use with attribution._

<!-- 6b070079 20261125 073625 PST Wed attribution line parameterized for public use; packaged with markdown.fn.bash -->

This skill is the foundation of markdown authoring where the same file
is read two ways: natively, and converted to HTML for static hosting.
The convention below was chosen for its simplicity and is kept simple
on purpose --- it does not depend on knowing anything about how either
renderer works.

## Standards

Local links, the whole rule: every link to something in the local
directory tree --- a file or another directory --- is written with a
leading `./` for the current directory, or one or more `../` for each
directory up. Never write a local relative link bare. `./notes.md`,
`./dir/notes.md`, `../`, `../../`, `../sibling/` are all correctly
formed; `notes.md` with no prefix is not, regardless of what it
happens to render correctly as in any one viewer. Apply this
uniformly, not case by case --- the convention's value is in never
having to ask, per link, whether this particular one needs it.

Link a directory's own title text to its own path --- an enclosing
catalog, a sibling section, a parent index, or the current document's
own title, all the same way:

    [{enclosing catalog}](../../)
    [{markdown title}](./)

The link exists for the reader's convenience: a title linked to its
own directory can be bookmarked as it stands, so the saved bookmark
carries the page's title rather than a bare path. That is the whole
reason the target is the directory itself at every level of the
hierarchy, including the document's own --- the title is what a reader
wants to see again in their bookmarks, not the filename that produced
it.

Breadcrumb title: when a document's place in a
known enclosing hierarchy is worth showing, its title is expressed as
a short stack of headings, one per ancestor, in descending heading
level toward the document's own (so the document's own title is the
most prominent, `#`, and sits last):

    ### {subject class}
    ## [{enclosing catalog}](../../)
    # [{markdown title}](./)

How many ancestor levels to show, and whether the outermost one is
linked or left bare, is a free choice matched to where the document
actually sits --- there is no fixed depth. What is fixed is the
direction: shallower heading levels for more distant ancestors,
deepest (`#`) for the document itself, and any level that is linked
follows the local-link rule above. A document with no known enclosing
hierarchy, or for which showing one adds nothing, uses a single `#`
title and nothing more; the breadcrumb form is available, not
required.

Cases to avoid: a bare relative link with no `./` or `../` prefix;
inconsistency within one document, where some local links carry the
prefix and others don't.

## README.md is a genre; other markdown documents are not

A `README.md` in a directory of files serves a fixed office: brief
catalog and index of that directory's contents, presenting the files
in the order that unfolds their utility, each with a short statement
of its content or purpose. Because the office is fixed, the structure
is fixed. In order:

  1. **Title** --- required; either a plain `#` heading, or the
     breadcrumb-stack form above when the enclosing hierarchy is
     known and worth showing.
  2. Introductory statement --- optional; a sentence or two of framing
     before the list, when the directory's contents are not
     self-explanatory from titles alone.
  3. **Copyright / attribution line** --- required `_(c) {year}
     {author} <{contact}> {terms}_`, filled with the author's own
     standing attribution for original material; where none is known,
     ask for it rather than invent one.
  4. Contextual material --- optional; whatever a reader needs before
     the list makes sense (a genealogy, a relationship between files,
     a caveat about provenance).
  5. **The list** --- required, and literally a markdown list (`-` or
     numbered), not prose paragraphs under headings. Each item names
     one file, links it under the local-link rule above, and states
     its content or purpose in one clause (may be extended by request).
     Order the items by utility --- the order a reader would want to
     encounter them in --- not alphabetically and not by file type.
  6. Quick-reference material --- optional; commands, a table, a
     pointer to where fuller documentation lives.
  7. Closing coda --- optional: most README files are
     modest by nature, a list of files and what each is for, and are
     complete at the end of the list or the quick reference. A coda
     functions as closure for the reader--- reserve it for the catalog
     contents add up to something the list itself couldn't say, and
     when that is genuinely the case, title the section by what it
     says rather than by the fact that it comes last (`## Notes`,
     `## Closing`).

Only 1, 3, and 5 are required; the rest appear as the directory's
contents actually warrant. Grouping the list under `##` subheadings
(by category, by genealogy) is compatible with this shape as long as
the items within each group remain a literal list, not a run of bolded
paragraph-openers standing in for one --- the latter reads as prose
wearing a list's furniture and does not scan the way a list does.

Every other markdown document --- an essay, a manual, a set of build
notes, a glossary --- is unconstrained by the README office template; its structure
is whatever the document's purpose calls for. What is not optional for
these is internal consistency across documents of the same kind: a
`glossary.md` should look like other `glossary.md` files this corpus
has produced --- same section order, same entry format, same
front-matter convention if any --- even though nothing external
requires a glossary to look any particular way. The convention is
self-imposed and self-referential, established by precedent within the
corpus rather than by a rule stated here; when writing a document of a
kind that already has instances, read one before authoring the next,
and match it. When the kind is new, the document sets the precedent
the next instance of its kind will be held to.
