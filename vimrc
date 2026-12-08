"--------------------------------------------------------------------------
" VIM settings from these blogposts and examples
" https://github.com/JJGO/dotfiles/blob/master/vim/.vimrc
" https://github.com/changemewtf/no_plugins
" https://thoughtbot.com/blog/opt-in-project-specific-vim-spell-checking-and-word-completion
"--------------------------------------------------------------------------

"--------------------------------------------------------------------------
" CHEATSHEET - rows for vim/gen-cheatsheet.sh, rerun it after edits
"--------------------------------------------------------------------------

" == fuzzy find ==
" ^p      find file (^p again: all)

" == search ==
" Enter   clear search highlight
" -8      Ack search word under cursor

" == marks ==
" mx      toggle mark x
" dmx     delete mark x
" :delm!  delete all marks
" :marks  show marks
" ]'      next mark
" ['      prev mark

" == buffers ==
" ]b      next buffer
" [b      prev buffer
" --      alternate buffer
" -b      pick buffer
" :BOnly  close all but curr buffer

" == quickfix ==
" ]q      next quickfix entry
" [q      prev quickfix entry

" == modes ==
" F2      file tree
" F7      pencil auto-format
" F8      read-only lock

" == toggles ==
" -ts     spell check
" -tw     whitespace
" -tu     undo tree
" -tq     quickfix list

" == writing ==
" [a      prev wiki link
" ]a      next wiki link
" gf      open wiki link / bible ref
" gd      jump wiki / footnote def
" gx      open URL
" gC      caps lock (normal)
" ^Gc     caps lock (insert)
" Q       reformat paragraph
" -at     align table (markdown)
" -af     align & flip outer pipes

" == zettelkasten ==
" -zt     open tags list
" -zh     hub notes in quickfix
" -zn     create new note

" == code ==
" gd      go to definition
" gi      show hover info
" gr      rename symbol
" gh      show hover actions
" -fr     find references
" ]e      next lint error
" [e      prev lint error
" :w      save & refresh LSP

" == tests ==
" -tt     save & test this
" -ta     save & test all

" == git ==
" ]c      next hunk
" [c      prev hunk
" -hp     preview hunk
" -hs     stage hunk
" -hu     undo hunk
" :Git    status (gq closes)

" == config ==
" -rc     reload vim config
" -cc     change colorscheme
"--------------------------------------------------------------------------

" no need to support legacy vi nuances
set nocompatible

" just set color scheme when on limited host
if !executable('curl')
    " for limited terminals
    colorscheme desert
    finish
endif

" install vim-plug if not found
if empty(glob('~/.vim/autoload/plug.vim'))
    silent !curl -fLo ~/.vim/autoload/plug.vim --create-dirs
      \ https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
endif

" clear this file's autocmds so a reload (-rc) won't stack copies
augroup vimrc
    autocmd!
augroup END

" run PlugInstall if there are missing plugins
autocmd vimrc VimEnter * if len(filter(values(g:plugs), '!isdirectory(v:val.dir)'))
  \| PlugInstall --sync | source ~/.vimrc
\| endif

" load plugins using vim-plug
call plug#begin('~/.vim/plugged')

" enhance GUI
Plug 'tpope/vim-sensible'           " initialize VIM with better defaults
Plug 'sjl/badwolf'                  " use favorite colorschemes
Plug 'nanotech/jellybeans.vim'
Plug 'NLKNguyen/papercolor-theme'
Plug 'morhetz/gruvbox'
Plug 'joshdick/onedark.vim'
Plug 'lifepillar/vim-solarized8'
Plug 'airblade/vim-gitgutter'       " show changed lines
Plug 'kshenoy/vim-signature'        " show marks in the sign column
Plug 'tpope/vim-fugitive'           " add direct git access
Plug 'vim-airline/vim-airline'      " use enhanced status line
Plug 'vim-airline/vim-airline-themes'
if executable('fzf')
    Plug 'junegunn/fzf'                 " add a great fuzzy file finder
    Plug 'junegunn/fzf.vim'

    " project files respect .gitignore; all files add the
    " gitignored ones, skipping .git
    if executable('rg')
        let $FZF_DEFAULT_COMMAND = 'rg --files'
        let g:fzf_files_all_source = 'rg --files --hidden --no-ignore --glob "!.git/*"'
    else
        let g:fzf_files_all_source = 'find . -path "*/.git" -prune -o -type f -print'
    endif

    " find project files; ^p again in the picker widens to all files
    nnoremap <silent> <C-p> :call fzf#vim#files('', fzf#vim#with_preview({'options': [
        \ '--prompt', 'Project> ',
        \ '--bind', 'ctrl-p:change-prompt(All> )+reload('
        \     . g:fzf_files_all_source . ')']}))<CR>
else
    Plug 'ctrlpvim/ctrlp.vim'           " add a solid fuzzy file finder
    " git-aware file search; skip cache for fresh results
    let g:ctrlp_use_caching = 0
    let g:ctrlp_user_command = ['.git', 'cd %s && git ls-files -co --exclude-standard', 'find %s -type f']
endif
Plug 'mileszs/ack.vim'              " add better grep & quickfix
Plug 'mbbill/undotree'              " see undo history & branches
Plug 'christoomey/vim-tmux-navigator' " add smart pane switching VIM & tmux
" extend VIM moves
Plug 'tpope/vim-capslock'           " add software caps lock
Plug 'tpope/vim-commentary'         " comment stuff out fast
Plug 'tpope/vim-surround'           " wrangle surrounding parens & more
Plug 'godlygeek/tabular'            " align columns of text (req by tidytable)
if isdirectory(expand('~/workspace/vim-tidytable'))
    " use dev version when present
    Plug '~/workspace/vim-tidytable'
else
    Plug 'genebarker/vim-tidytable' " align markdown tables fast
endif
Plug 'vim-scripts/argtextobj.vim'   " change & delete arguments fast
Plug 'michaeljsmith/vim-indent-object' " change & delete indented text fast
Plug 'tommcdo/vim-exchange'         " swap vim selections fast
Plug 'tpope/vim-repeat'             " add repeat support to extended moves
" support writing
Plug 'bullets-vim/bullets.vim'      " better bullet handling
Plug 'preservim/vim-pencil'         " better wrapping for writing
if isdirectory(expand('~/workspace/vim-journal'))
    " use dev version when present
    Plug '~/workspace/vim-journal'
else
    Plug 'genebarker/vim-journal'   " navigate markdown references fast
endif
if isdirectory(expand('~/workspace/vim-zk'))
    " use dev version when present
    Plug '~/workspace/vim-zk'
else
    Plug 'genebarker/vim-zk'        " add zettelkasten tag & search support
endif
" extend programming support
Plug 'dense-analysis/ale'           " add linting and LSP support
Plug 'junegunn/vader.vim'           " add vimscript testing support
Plug 'vim-test/vim-test'            " add fast testing support

call plug#end()

" show vim-pencil mode in status line
let g:airline_section_x = '%{PencilMode()}'

" turn on vim-pencil for text files
augroup pencil
    autocmd!
    autocmd FileType markdown,text call pencil#init()
    " set default formatoptions
    autocmd FileType markdown,text setlocal formatoptions=jcqln1t
    " teach 'n' formatoption what a markdown list item looks like:
    " unordered (- * +) or ordered (1. 1)) so auto-wrap never merges bullets
    autocmd FileType markdown,text let &l:formatlistpat = '^\s*[-*+]\s\+\|^\s*\d\+[.)]\s\+'
augroup END

" enable folding for markdown files
let g:markdown_folding = 1
autocmd vimrc FileType markdown,text setlocal foldlevel=99

" set programming pref's (that diff from defaults)
autocmd vimrc FileType java setlocal foldmethod=syntax
autocmd vimrc FileType java setlocal foldlevel=99
autocmd vimrc FileType java setlocal tabstop=2 softtabstop=2 shiftwidth=2 expandtab
autocmd vimrc FileType python setlocal foldmethod=indent
autocmd vimrc FileType python setlocal foldlevel=99
autocmd vimrc FileType xml setlocal tabstop=2 softtabstop=2 shiftwidth=2 expandtab

" turn on extra Java syntax highlighting (off by default):
" java.lang names, method decls & signatures, generics, and
" whitespace errors
let g:java_highlight_java_lang_ids = 1
let g:java_highlight_functions = "style"
let g:java_highlight_signature = 1
let g:java_highlight_generics = 1
let g:java_space_errors = 1

" configure ALE plugin
let g:ale_linters = {
\   'python' : ['pylsp', 'pylint'],
\   'java' : ['eclipselsp', 'checkstyle'],
\   'xml': ['xmllint'],
\   'markdown': ['rumdl'],
\}
let g:ale_fixers = {
\   'python' : ['black', 'isort'],
\   'java' : ['google_java_format'],
\}

let g:ale_lint_on_text_changed = 'always'
let g:ale_lint_on_save = 1
let g:ale_fix_on_save = 1
let g:ale_completion_enabled = 1

" ALE treats Git Bash vim (win32unix) as Windows and wraps jobs in
" cmd.exe, but still quotes for bash - every linter dies; force bash
if has('win32unix')
    let g:ale_shell = '/usr/bin/bash'
    let g:ale_shell_arguments = '-c'
endif

let g:ale_java_eclipselsp_path = expand('~/bin/jdt-language-server')
let g:ale_java_checkstyle_executable = expand('~/bin/checkstyle')
let g:ale_java_checkstyle_config = 'checkstyle.xml'
let g:ale_java_google_java_format_executable = expand('~/bin/google-java-format')

" hover in a wrapping popup, capped at the usual 76 cols
let g:ale_hover_to_floating_preview = 1
let g:ale_floating_preview_popup_opts = {'maxwidth': 76}

" configure Ack plugin
" search with rg: fast, respects .gitignore, one tool for fzf and Ack
if executable('rg')
    let g:ackprg = 'rg --vimgrep --smart-case'
    set grepprg=rg\ --vimgrep\ --smart-case
    set grepformat=%f:%l:%c:%m
endif

" configure Journal plugin
let g:journal_ref_key = 'a'

" use nice split window when running tests
let g:test#strategy = "vimterminal"

" no swap files, use undo files instead
set noswapfile
set undodir=~/.vim/undodir
if !isdirectory(&undodir)
    call mkdir(&undodir, "p")
endif
set undofile

" tmux passes focus events (focus-events on), but vim only asks for
" them under xterm TERMs - ask under tmux-256color too
if !empty($TMUX) && empty(&t_fe)
    let &t_fe = "\<Esc>[?1004h"
    let &t_fd = "\<Esc>[?1004l"
    execute "set <FocusGained>=\<Esc>[I"
    execute "set <FocusLost>=\<Esc>[O"
endif

" reload buffers changed outside vim (e.g. by Jaz) on return
autocmd vimrc FocusGained,BufEnter,CursorHold * ++nested silent! checktime

" fire CursorHold quickly (default 4s) so git signs and outside
" edits show up almost at once
set updatetime=100

" use system clipboard for copy & paste
set clipboard=unnamed

" show line numbering
set number relativenumber

" keep the sign column open so text doesn't shift as git, mark and
" lint signs come and go
set signcolumn=yes

" show tabs and non-breakable spaces
set listchars=tab:>-,trail:~,nbsp:+,eol:$

" turn spell check on for text files and git messages
autocmd vimrc FileType markdown setlocal spell
autocmd vimrc FileType gitcommit setlocal spell
autocmd vimrc FileType text setlocal spell

" use US english dictionary
set spelllang=en_us

" use project dictionary if available
if filereadable("spellfile.utf-8.add")
    " initialize if necessary
    if !filereadable("spellfile.utf-8.add.spl")
        mkspell spellfile.utf-8.add
    endif
    set spellfile=spellfile.utf-8.add
endif

" autocomplete with dictionary words when spell check on
set complete+=kspell

" set visual cue for the max width I like my text files
" and the wrap for 'gq' command
set colorcolumn=76

" set text width for auto-wrapping and manual formatting (gq)
autocmd vimrc FileType markdown,text setlocal textwidth=76

" use one space between sentences
set nojoinspaces

" show one line per line
set nowrap

" tab defaults are spaces and 4 spaces per
set tabstop=4
set softtabstop=4
set shiftwidth=4
set expandtab

" guess indent level
set smartindent

" highlight current line
set cursorline

" show mode as cursor shape: bar = insert, underline = replace,
" block = normal (start in block, bash prompt restores bar on exit)
let &t_SI = "\e[5 q"
let &t_SR = "\e[4 q"
let &t_EI = "\e[2 q"
let &t_ti .= "\e[2 q"

" always show status line at the bottom
set laststatus=2

" show command as it's keyed on status line
set showcmd

" lets have syntax coloring
syntax enable

" select favorite colorschemes
" - first is the default, keep it 256-color safe (for Apple Terminal)
" - suffix with ! for light background mode
" - set their customizations
let g:my_themes = ['badwolf', 'jellybeans', 'PaperColor', 'PaperColor!', 'gruvbox', 'gruvbox!', 'onedark', 'solarized8']
let g:jellybeans_use_term_italics = 1
let g:gruvbox_italic = 1

" restore theme from previous session; it's saved by name so the
" list can be reordered or trimmed (unknown name = first theme)
let g:theme_state_file = expand('~/.vim/theme_state')
let g:current_theme_index = 0
if filereadable(g:theme_state_file)
    let g:current_theme_index = max([0,
        \ index(g:my_themes, get(readfile(g:theme_state_file), 0, ''))])
endif

" apply customization on scheme change
function! CustomizeScheme()
    if g:colors_name ==# 'badwolf'
        hi! link SpellBad ErrorMsg
        hi! link SpellLocal SignColumn
        hi! link SpellRare WarningMsg
    elseif g:colors_name ==# 'gruvbox'
        hi! link SpellBad GruvboxRed
        hi! link SpellCap GruvboxPurple
        hi! link SpellRare GruvboxBlue
        hi! link SpellLocal GruvboxAqua
    endif
endfunction
autocmd vimrc ColorScheme * call CustomizeScheme()

" make sure syntax highlighting reset
" on scheme change
function! DeepChangeScheme(scheme)
    " check for light background marker
    if a:scheme =~# '!$'
        set background=light
        let l:theme_name = substitute(a:scheme, '!$', '', '')
    else
        set background=dark
        let l:theme_name = a:scheme
    endif

    " reset to vim defaults
    hi clear
    if exists('syntax_on')
        syntax reset
    endif

    " clear any lingering colorscheme name
    if exists('g:colors_name')
        unlet g:colors_name
    endif

    execute 'colorscheme ' . l:theme_name
endfunction

" set initial colorscheme
if $TERM ==# 'xterm-256color' || $TERM ==# 'tmux-256color' || $TERM ==# 'alacritty'
    if $TERM_PROGRAM !=# 'Apple_Terminal'
        set termguicolors
    endif
    " apply saved theme (first theme if none saved)
    call DeepChangeScheme(g:my_themes[g:current_theme_index])
else
    " for limited terminals
    colorscheme desert
endif

" open new split pane on right/bottom
" (feels more natural)
set splitright
set splitbelow

" make sure can backspace behaves more reasonably
" (i.e. allow before insertion point set with 'i')
set backspace=indent,eol,start

" enable mouse support
set mouse+=a

" when lowercase used do case-insensitive search
" (if it contains any capital letters, case-sensitive)
set ignorecase
set smartcase

" enable searching as you type and highlight the matches
set incsearch
set hlsearch

" allow buffer to be hidden
set hidden

" search down into subfolders
set path+=**

" include markdown files in file search
set suffixesadd=.md

" display all matching files option
set wildmenu

" setup leader shortcuts
let mapleader = "-"

" == search ==
" (but let Enter still jump to the entry in a quickfix list)
nnoremap <expr> <CR> &buftype ==# 'quickfix' ? "\<CR>" : ":noh\<CR>"
nnoremap <leader>8 :Ack <cword><CR>

" == buffers ==
nnoremap ]b :bnext<CR>
nnoremap [b :bprevious<CR>
nnoremap <leader>- <C-^>
if executable('fzf')
    nnoremap <leader>b :Buffers<CR>
else
    nnoremap <leader>b :ls<CR>:b<Space>
endif
command! BOnly execute '%bd|e#|bd#'

" == quickfix ==
nnoremap ]q :cnext<CR>
nnoremap [q :cprev<CR>

" == modes ==
nnoremap <F2> :Lexplore<CR>
noremap <silent> <F7> :<C-u>PFormatToggle<cr>
inoremap <silent> <F7> <C-o>:PFormatToggle<cr>
nnoremap <silent> <F8> :setlocal modifiable!<CR>

" == toggles ==
nnoremap <leader>ts :setlocal spell!<CR>
nnoremap <leader>tw :set list!<CR>
nnoremap <leader>tu :UndotreeToggle<CR>
nnoremap <expr> <leader>tq empty(filter(getwininfo(),
    \ 'v:val.quickfix && !v:val.loclist')) ? ":copen\<CR>" : ":cclose\<CR>"

" == writing ==
nnoremap Q gqap
nnoremap <leader>at :TidyMarkdownTable<CR>
nnoremap <leader>af :TidyMarkdownTable!<CR>

" == code ==
nnoremap gd :ALEGoToDefinition<CR>
nnoremap gi :ALEHover<CR>
nnoremap gr :ALERename<CR>
nnoremap gh :ALECodeAction<CR>
nnoremap <leader>fr :ALEFindReferences -quickfix\| copen<CR>
nnoremap ]e :ALENext<CR>
nnoremap [e :ALEPrevious<CR>

" == tests ==
nnoremap <leader>tt :w \| :TestFile<CR>
nnoremap <leader>ta :w \| :TestSuite<CR>

" == config ==
nnoremap <leader>rc :source $MYVIMRC<CR>

" look & feel shortcuts
function! GotoNextColorscheme()
  let g:current_theme_index = (g:current_theme_index + 1) % len(g:my_themes)
  call DeepChangeScheme(g:my_themes[g:current_theme_index])
  " persist theme selection
  call writefile([g:my_themes[g:current_theme_index]], g:theme_state_file)
  redraw | echo ":colorscheme " . g:colors_name
endfunction
command! NextColorscheme call GotoNextColorscheme()
nnoremap <Leader>cc :NextColorscheme<CR>

" rebuild help tags each launch so docs in local dev plugins
" (~/workspace/vim-*, tags gitignored) stay current
silent! helptags ALL
