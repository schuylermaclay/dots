" minimal, plugin-free vim config.
" neovim (~/.config/nvim, LazyVim) is the main editor; this keeps plain vim feeling the same
" for quick edits, ssh sessions and `sudo vim`. options and keys mirror LazyVim's defaults plus
" the overrides in nvim/lua/config/{options,keymaps}.lua.

let mapleader = "\<Space>"
let maplocalleader = "\\"

" --- options (LazyVim defaults) ---
set nocompatible
filetype plugin indent on
syntax enable
set number relativenumber
set cursorline
set signcolumn=yes
set termguicolors
set mouse=a
set clipboard=unnamed            " system clipboard, like nvim's unnamedplus
set ignorecase smartcase
set incsearch hlsearch
set expandtab shiftwidth=2 tabstop=2 softtabstop=2 shiftround
set autoindent smartindent
set nowrap linebreak
set scrolloff=4 sidescrolloff=8
set splitbelow splitright
set hidden autoread confirm
set noshowmode laststatus=2
set wildmenu wildmode=longest:full,full
set wildignore+=.DS_Store,*/node_modules/*,*/.git/*
set timeoutlen=300 ttimeout ttimeoutlen=10
set updatetime=200
set backspace=indent,eol,start
set encoding=utf-8
set list listchars=tab:>\ ,trail:·,nbsp:+
set grepprg=rg\ --vimgrep grepformat=%f:%l:%c:%m
set shortmess+=I
set virtualedit=block
set foldlevel=99

" state lives under ~/.vim, out of the way
for s:dir in ['undodir', 'swp', 'tmp']
  call mkdir(expand('~/.vim/' . s:dir), 'p')
endfor
set undofile undodir=~/.vim/undodir
set directory=~/.vim/swp//
set backupdir=~/.vim/tmp//
set viminfofile=~/.vim/viminfo

" thin cursor in insert mode
let &t_SI = "\<Esc>[6 q"
let &t_SR = "\<Esc>[4 q"
let &t_EI = "\<Esc>[2 q"

silent! colorscheme habamax

" --- keys: personal overrides (same as nvim keymaps.lua / better-escape) ---
inoremap jk <Esc>
nnoremap H ^
nnoremap L $

" --- keys: LazyVim equivalents ---
" window navigation
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l
" splits and windows
nnoremap <leader>- <C-w>s
nnoremap <leader><Bar> <C-w>v
nnoremap <leader>wd <C-w>c
" buffers
nnoremap <leader>bd :bdelete<CR>
nnoremap <leader>bb :buffer #<CR>
nnoremap [b :bprevious<CR>
nnoremap ]b :bnext<CR>
" save, quit
nnoremap <C-s> :write<CR>
inoremap <C-s> <Esc>:write<CR>
nnoremap <leader>qq :quitall<CR>
" clear search highlight (LazyVim: <leader>ur; mapping <Esc> itself breaks arrow keys in terminal vim)
nnoremap <silent> <leader>ur :nohlsearch<CR>
" move by visual line when wrapped
nnoremap <expr> j v:count == 0 ? 'gj' : 'j'
nnoremap <expr> k v:count == 0 ? 'gk' : 'k'
" keep selection when indenting
vnoremap < <gv
vnoremap > >gv
" move lines
nnoremap <A-j> :move .+1<CR>==
nnoremap <A-k> :move .-2<CR>==
" file explorer (netrw stands in for neo-tree)
nnoremap <leader>e :Lexplore<CR>
let g:netrw_banner = 0
let g:netrw_liststyle = 3
let g:netrw_winsize = 25

" find files / grep via homebrew's fzf, when present (stands in for LazyVim's picker)
if isdirectory('/opt/homebrew/opt/fzf')
  set runtimepath+=/opt/homebrew/opt/fzf
  nnoremap <leader><space> :FZF<CR>
  nnoremap <leader>ff :FZF<CR>
endif
nnoremap <leader>/ :silent grep!<Space>
augroup quickfix_open
  autocmd!
  autocmd QuickFixCmdPost grep cwindow | redraw!
augroup END

" --- autocmds (same as LazyVim) ---
augroup lazyvim_like
  autocmd!
  " return to last cursor position
  autocmd BufReadPost * if line("'\"") > 1 && line("'\"") <= line("$") | exe "normal! g`\"" | endif
  " equalize splits on resize
  autocmd VimResized * wincmd =
  " makefiles need real tabs
  autocmd FileType make setlocal noexpandtab
augroup END
