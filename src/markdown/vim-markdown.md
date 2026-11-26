# vim: render markdown on write

_(c) 2026 George Georgalis <george@iuxta.com> Unlimited use with attribution._

With this configuration in `~/.vimrc`, every write of a markdown buffer renders it to HTML beside the source, through the [markdown.sh](./markdown.sh) wrapper. The wrapper runs the `markdown` function in its own process, so the hook works where vim has no login environment and nothing has sourced [markdown.fn.bash](./markdown.fn.bash).

```vim
" Enable auto-mark-up only if markdown.sh is found in PATH and filetype is markdown
if executable('markdown.sh')
  set shortmess+=F
  augroup MarkdownCompileOnWrite
    autocmd!
    autocmd BufWritePost * call s:CompileMarkdownOnWrite()
  augroup END
endif
function! s:CompileMarkdownOnWrite() abort
  if &filetype !=# 'markdown'
    return
  endif
  let l:out = system('markdown.sh ' . shellescape(expand('%:p')))
  let l:out = substitute(l:out, '\n\+$', '', '')
  if v:shell_error
    echohl ErrorMsg
    echom 'markdown.sh failed: ' . l:out
    echohl None
  elseif !empty(l:out)
    echom l:out
  endif
endfunction
" :help E171, :help :autocmd-nested -- https://vimhelp.org/repeat.txt.html#%3Aautocmd ~F
" :help executable() -- https://vimhelp.org/builtin.txt.html#executable%28%29 ~F
" :help shortmess, :help :echom -- https://vimhelp.org/options.txt.html#%27shortmess%27 ~F
```

What it relies on:

- `markdown.sh` on vim's `PATH` when vim starts; the check runs once, at startup. `make install` places it in `$PREFIX/sub` (`$HOME/sub` for an ordinary user, `/usr/local/sub` for root), the directory for batch scripts, with `markdown.fn.bash` under `$PREFIX/share/markdown/`, where the wrapper finds it; that `sub` directory must be on the `PATH` vim inherits.
- On success the wrapper prints the output realpath, which appears as the message after the write (`input.md.html`, or `index.html` for a `README.md`). On failure the message shows the error instead, and the HTML is left as it was: a page is written to a temporary file and moved into place, so a failed render never leaves a truncated one.
- The renderer accepts paths of `[A-Za-z0-9,._/-]` ending in `.md`. A markdown buffer outside that (a space in its path, a `.markdown` extension) reports the error on each write and renders nothing.
- `set shortmess+=F` quiets vim's file-info messages (`:help shortmess`), so the render result is the message left in view.
