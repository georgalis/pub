# makefile --- lacktone: check, doc, install, uninstall, dist
# 6b08b571 20261126 144049 PST  doc: markdown.sh writes beside the source and prints the output name (README.md -> index.html)
# 6b08b3d3 20261126 143355 PST  doc renders md to md.html with markdown.sh from PATH; docs install in share/lacktone
# 6b08ae49 20261126 141017 PST  PREFIX defaults to /usr/local for root, $HOME for users
# 6b08a898 20261126 134600 PST  lacks.sh wrapper in $(PREFIX)/sub; dist extracts to lacktone-{xs}/
# 6b08a295 20261126 132021 PST  install under $(DESTDIR)$(PREFIX); dist as lacktone-{hex seconds}.tgz
# portable across bmake and GNU make: no conditionals, no pattern rules; empty
# directory settings resolve in the recipe shell, so the default follows the user

PREFIX    ?=
SCRIPTDIR ?=
MANDIR    ?=
INSTALL   ?= install

SRC  = lacktone.fn.bash
SH   = lacks.sh
MAN  = lacktone.1
DOCS = README.md lacktone-acoustic-analysis.md
HTML = index.html lacktone-acoustic-analysis.md.html
DIST = $(SRC) $(SH) $(MAN) $(DOCS) makefile

# p prefix (root /usr/local, users $HOME), s scripts, m man tree; each overridable
LAYOUT = p='$(PREFIX)'; s='$(SCRIPTDIR)'; m='$(MANDIR)'; \
	[ -n "$$p" ] || { [ "`id -u`" = 0 ] && p=/usr/local || p=$$HOME ;}; \
	[ -n "$$s" ] || s=$$p/sub; [ -n "$$m" ] || m=$$p/share/man; d='$(DESTDIR)'

all: check

# syntax of the instrument and wrapper, presence of every shipped file
check:
	bash -n $(SRC)
	bash -n $(SH)
	@for f in $(DIST) ; do [ -r "$$f" ] || { echo "missing $$f" >&2 ; exit 1 ;} ; done
	@echo "lacktone: check ok"

# html beside each md when markdown.sh (or a markdown executable) is on PATH: it
# takes the md as arg1, writes the page beside it (README.md -> index.html, x.md
# -> x.md.html) and prints the page path; a missing renderer or a failed render
# leaves the md alone and never stops install
doc:
	@md=`command -v markdown.sh || command -v markdown || :`; \
	[ -n "$$md" ] || { echo "lacktone: no markdown.sh on PATH; md documents only" ; exit 0 ;}; \
	for f in $(DOCS) ; do \
	  o=`"$$md" "$$f"` && [ -s "$$o" ] && echo "lacktone: $$f -> $${o##*/}" || \
	  echo "lacktone: $$f not rendered" >&2 ; \
	done

install: check doc
	@$(LAYOUT); set -x; \
	$(INSTALL) -d "$$d$$s" "$$d$$p/share/lacktone" "$$d$$m/man1" && \
	$(INSTALL) -m 0644 $(SRC) "$$d$$p/share/lacktone/" && \
	$(INSTALL) -m 0755 $(SH) "$$d$$s/" && \
	$(INSTALL) -m 0644 $(DOCS) "$$d$$p/share/lacktone/" && \
	for f in $(HTML) ; do [ ! -f "$$f" ] || $(INSTALL) -m 0644 "$$f" "$$d$$p/share/lacktone/" || exit 1 ; done && \
	$(INSTALL) -m 0644 $(MAN) "$$d$$m/man1/" && \
	{ { set +x ;} 2>/dev/null; echo "lacktone: source $$p/share/lacktone/$(SRC) from a shell profile, or run $$s/$(SH)" ;}

# every rm names its literal class: lacks.sh, share/lacktone, man1/lacktone.1; html by name
uninstall:
	@$(LAYOUT); set -x; \
	rm -f "$$d$$s/lacks.sh"; \
	rm -f "$$d$$p/share/lacktone/lacktone.fn.bash"; \
	rm -f "$$d$$p/share/lacktone/README.md" "$$d$$p/share/lacktone/lacktone-acoustic-analysis.md"; \
	rm -f "$$d$$p/share/lacktone/index.html" "$$d$$p/share/lacktone/lacktone-acoustic-analysis.md.html"; \
	rm -f "$$d$$m/man1/lacktone.1"; \
	rmdir "$$d$$p/share/lacktone" || :

# lacktone-{xs}.tgz extracting to lacktone-{xs}/, staged in .lacktone-dist
dist: check
	@xs=`printf '%x' \`date +%s\``; \
	rm -rf ./.lacktone-dist; mkdir -p ./.lacktone-dist/lacktone-$$xs; \
	cp -p $(DIST) ./.lacktone-dist/lacktone-$$xs/; \
	( cd ./.lacktone-dist && tar -czf ../lacktone-$$xs.tgz lacktone-$$xs ) && \
	rm -rf ./.lacktone-dist && echo "lacktone-$$xs.tgz"

clean:
	rm -rf ./.lacktone-dist
	rm -f ./index.html ./lacktone-acoustic-analysis.md.html
	rm -f ./lacktone-*.tgz

.PHONY: all check doc install uninstall dist clean
