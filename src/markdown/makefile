# makefile --- markdown.fn.bash and markdown.sh: test, help, install, uninstall
#
#   make              test the markdown function (corpus) and the wrapper
#   make help         regenerate markdown-help.md from the function
#   make install      test, regenerate help, install under $(PREFIX)
#   make uninstall    remove the installed files, and the share directory if empty
#   make clean        remove pages rendered here (*.md.html, index.html)
#
# PREFIX defaults to $HOME for an ordinary user and /usr/local for root, and
# may be set on the command line: make PREFIX=/opt/local install. Installed:
# markdown.fn.bash (the function, sourced), markdown-help.md, default.css,
# and SKILL.md in $(PREFIX)/share/markdown, mode 644; the markdown.sh wrapper
# in $(PREFIX)/sub (batch scripts; bin is kept for binaries), mode 755, which
# finds the function at ../share/markdown.
# Each file is written beside its destination and moved into place, carrying
# its source timestamp. Plain POSIX make syntax, so GNU make and BSD make both
# run it.
#
# (c) 2026 George Georgalis <george@iuxta.com> Unlimited use with attribution.

SHELL = /bin/sh
BASH = bash
FILES = markdown.fn.bash markdown-help.md default.css SKILL.md
SUB = markdown.sh

all: test

test:
	$(BASH) -c '. ./markdown.fn.bash && markdown -c'
	$(BASH) ./markdown.sh -f - < README.md > /dev/null && echo "ok   markdown.sh wrapper"

help: markdown-help.md

markdown-help.md: markdown.fn.bash
	$(BASH) -c '. ./markdown.fn.bash && markdown -H' > $@.tmp && mv -f $@.tmp $@

install: test markdown-help.md
	@p='$(PREFIX)'; [ -n "$$p" ] || { [ "$$(id -u)" -eq 0 ] && p=/usr/local || p="$$HOME" ;}; \
	d="$$p/share/markdown"; b="$$p/sub"; mkdir -p "$$d" "$$b" || exit 1; \
	for f in $(FILES); do \
		cp "$$f" "$$d/.$$f.tmp" && chmod 644 "$$d/.$$f.tmp" && touch -r "$$f" "$$d/.$$f.tmp" \
			&& mv -f "$$d/.$$f.tmp" "$$d/$$f" || { rm -f "$$d/.$$f.tmp"; exit 1 ;}; \
		echo "installed $$d/$$f"; \
	done; \
	for f in $(SUB); do \
		cp "$$f" "$$b/.$$f.tmp" && chmod 755 "$$b/.$$f.tmp" && touch -r "$$f" "$$b/.$$f.tmp" \
			&& mv -f "$$b/.$$f.tmp" "$$b/$$f" || { rm -f "$$b/.$$f.tmp"; exit 1 ;}; \
		echo "installed $$b/$$f"; \
	done; \
	echo "function: . $$d/markdown.fn.bash"; \
	echo "wrapper:  $$b/markdown.sh (on PATH for editor hooks)"

uninstall:
	@p='$(PREFIX)'; [ -n "$$p" ] || { [ "$$(id -u)" -eq 0 ] && p=/usr/local || p="$$HOME" ;}; \
	d="$$p/share/markdown"; b="$$p/sub"; \
	for f in $(FILES); do \
		[ -e "$$d/$$f" ] && { rm -f "$$d/$$f" && echo "removed $$d/$$f" ;} || :; \
	done; \
	for f in $(SUB); do \
		[ -e "$$b/$$f" ] && { rm -f "$$b/$$f" && echo "removed $$b/$$f" ;} || :; \
	done; \
	rmdir "$$d" 2>/dev/null || :

clean:
	rm -f *.md.html index.html markdown-help.md.tmp

.PHONY: all test help install uninstall clean
