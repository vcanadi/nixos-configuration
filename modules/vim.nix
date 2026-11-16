{ pkgs }:
let myExtraConfig = ''

  colorscheme lunaperche
  ri Normal guibg=NONE
  hi Normal ctermbg=NONE
  set background=light

  " transparent bg
  autocmd vimenter * hi Normal guibg=NONE ctermbg=NONE
  " For Vim<8, replace EndOfBuffer by NonText
  autocmd vimenter * hi EndOfBuffer guibg=NONE ctermbg=NONE

  let g:mapleader = ','
  set nu
  set tabstop=2
  set shiftwidth=2
  set softtabstop=2
  set expandtab
  syntax on
  filetype plugin on
  set ignorecase
  set smartcase
  set hlsearch
  set noswapfile

" vim without plugins
  set path+=**
  set wildmode=longest,list,full
  set wildmenu
  set t_ut=
  set t_Co=256

  let g:netrw_banner=0        " disable annoying banner
  let g:netrw_browse_split=4  " open in prior window
  let g:netrw_altv=1          " open splits to the right
  let g:netrw_liststyle=3     " tree view
  " let g:netrw_list_hide=netrw_gitignore#Hide()
  " let g:netrw_list_hide.=',\(^\|\s\s\)\zs\.\S\+'

  cabb W w
  cabb Q q

" plugin shortcuts

  " function! Jsonl()
  "   exe "%!jsonlint --sort preserve -f"
  "   exe ":set foldmethod=syntax"
  " endfunction
  " :command Jsonl call Jsonl()

  " setlocal foldmethod=syntax

  function! CloseTree()
    if (winnr("$") == 1 && exists("b:NERDTree") && b:NERDTree.isTabTree()) | q | endif
  endfunction

  function! NERDTreeToggleInCurDir()
    " If NERDTree is open in the current buffer
    if (exists("t:NERDTreeBufName") && bufwinnr(t:NERDTreeBufName) != -1)
      exe ":NERDTreeClose"
    else
      if (expand("%:t") != "" )
         exe ":NERDTreeFind"
      else
        exe ":NERDTreeToggle"
      endif
    endif
  endfunction

  function! ToggleTree()
    if (winnr("$") == 1 && exists("b:NERDTree") && b:NERDTree.isTabTree()) | q | else | NERDTreeFind | endif
  endfunction

  nnoremap <leader>f :call NERDTreeToggleInCurDir()<CR>
  nnoremap <leader>z za

" os clipboard
  set clipboard=unnamedplus

" spell check

  set spell
  set spelllang=en_us

  autocmd bufenter * call CloseTree()

  autocmd StdinReadPre * let s:std_in=1
  autocmd VimEnter * if argc() == 1 && isdirectory(argv()[0]) && !exists("s:std_in") | exe 'NERDTree' argv()[0] | wincmd p | ene | endif

  highlight Pmenu ctermfg=0 ctermbg=NONE

  " Movement between windows
  nnoremap <C-J> <C-W><C-J>
  nnoremap <C-K> <C-W><C-K>
  nnoremap <C-L> <C-W><C-L>
  nnoremap <C-H> <C-W><C-H>

  augroup BgHighlight
    autocmd!
    autocmd WinEnter * set cul
    autocmd WinLeave * set nocul
  augroup END

  autocmd BufWritePre * %s/\s\+$//e

  if has('persistent_undo')      "check if your vim version supports it
    set undofile                 "turn on the feature
    set undodir=$HOME/.vim/undo  "directory where the undo files will be stored
    endif

" fzf bindings
  let g:fzf_layout = { 'down': '40%' }
  map <Leader>r :Files<CR>

" ack binding
  map ; :Rg<space>

" COC

" floating window bg color
highligh CocFloating ctermbg=NONE


" GoTo code navigation.
nnoremap <silent> gd <Plug>(coc-definition)
nnoremap <silent> gy <Plug>(coc-type-definition)
nnoremap <silent> gi <Plug>(coc-implementation)
nnoremap <silent> gr <Plug>(coc-references)

map <Leader>al <Plug>(coc-codeaction-line)
map <Leader>ac <Plug>(coc-codeaction-cursor)
map <Leader>ao <Plug>(coc-codelens-action)

nnoremap <Leader>kd :<C-u>CocList diagnostics<Cr>
nnoremap <Leader>kc :<C-u>CocList commands<Cr>
nnoremap <Leader>ko :<C-u>CocList outline<Cr>
nnoremap <Leader>kr :<C-u>CocListResume<Cr>

inoremap <silent><expr> <c-space> coc#refresh()

" Highlight the symbol and its references when holding the cursor.
autocmd CursorHold * silent call CocActionAsync('highlight')
autocmd User CocJumpPlaceholder call CocActionAsync('showSignatureHelp')

set signcolumn=yes

" TAB completion
inoremap <silent><expr> <TAB>
      \ coc#pum#visible() ? coc#pum#next(1) :
      \ CheckBackspace() ? "\<Tab>" :
      \ coc#refresh()
inoremap <expr><S-TAB> coc#pum#visible() ? coc#pum#prev(1) : "\<C-h>"

function! CheckBackspace() abort
  let col = col('.') - 1
  return !col || getline('.')[col - 1]  =~# '\s'
endfunction

" Use K to show documentation in preview window.
nnoremap <silent> K :call ShowDocumentation()<CR>

function! ShowDocumentation()
  if CocAction('hasProvider', 'hover')
    call CocActionAsync('doHover')
  else
    call feedkeys('K', 'in')
  endif
endfunction


command! -buffer -nargs=0 AgdaLoad call AgdaLoad(v:false)
command! -buffer -nargs=0 AgdaVersion call AgdaVersion(v:false)
command! -buffer -nargs=0 AgdaReload silent! make!|redraw!
command! -buffer -nargs=0 AgdaRestartAgda exec s:python_cmd 'AgdaRestart()'
command! -buffer -nargs=0 AgdaShowImplicitArguments exec s:python_cmd "sendCommand('ShowImplicitArgs True')"
command! -buffer -nargs=0 AgdaHideImplicitArguments exec s:python_cmd "sendCommand('ShowImplicitArgs False')"
command! -buffer -nargs=0 AgdaToggleImplicitArguments exec s:python_cmd "sendCommand('ToggleImplicitArgs')"
command! -buffer -nargs=0 AgdaConstraints exec s:python_cmd "sendCommand('Cmd_constraints')"
command! -buffer -nargs=0 AgdaMetas exec s:python_cmd "sendCommand('Cmd_metas')"
command! -buffer -nargs=0 AgdaSolveAll exec s:python_cmd "sendCommand('Cmd_solveAll')"
command! -buffer -nargs=1 AgdaShowModule call AgdaShowModule(<args>)
command! -buffer -nargs=1 AgdaWhyInScope call AgdaWhyInScope(<args>)
command! -buffer -nargs=1 AgdaSetRewriteMode exec s:python_cmd "setRewriteMode('<args>')"
command! -buffer -nargs=0 AgdaSetRewriteModeAsIs exec s:python_cmd "setRewriteMode('AsIs')"
command! -buffer -nargs=0 AgdaSetRewriteModeNormalised exec s:python_cmd "setRewriteMode('Normalised')"
command! -buffer -nargs=0 AgdaSetRewriteModeSimplified exec s:python_cmd "setRewriteMode('Simplified')"
command! -buffer -nargs=0 AgdaSetRewriteModeHeadNormal exec s:python_cmd "setRewriteMode('HeadNormal')"
command! -buffer -nargs=0 AgdaSetRewriteModeInstantiated exec s:python_cmd "setRewriteMode('Instantiated')"

" C-c C-l -> \l
nnoremap <buffer> <LocalLeader>l :AgdaReload<CR>

" C-c C-d -> \t
nnoremap <buffer> <LocalLeader>t :call AgdaInfer()<CR>

" C-c C-r -> \r
nnoremap <buffer> <LocalLeader>r :call AgdaRefine("False")<CR>
nnoremap <buffer> <LocalLeader>R :call AgdaRefine("True")<CR>

" C-c C-space -> \g
nnoremap <buffer> <LocalLeader>g :call AgdaGive()<CR>

" C-c C-g -> \c
nnoremap <buffer> <LocalLeader>c :call AgdaMakeCase()<CR>

" C-c C-a -> \a
nnoremap <buffer> <LocalLeader>a :call AgdaAuto()<CR>

" C-c C-, -> \e
nnoremap <buffer> <LocalLeader>e :call AgdaContext()<CR>

" C-u C-c C-n -> \n
nnoremap <buffer> <LocalLeader>n :call AgdaNormalize("IgnoreAbstract")<CR>

" C-c C-n -> \N
nnoremap <buffer> <LocalLeader>N :call AgdaNormalize("DefaultCompute")<CR>

" C-c C-w -> y
nnoremap <buffer> <LocalLeader>h :call AgdaHelperFunction()<CR>

" M-. -> \d
nnoremap <buffer> <LocalLeader>d :call AgdaGotoAnnotation()<CR>

" C-c C-? -> m
nnoremap <buffer> <LocalLeader>m :AgdaMetas<CR>

" Show/reload metas
" C-c C-? -> C-e
nnoremap <buffer> <C-e> :AgdaMetas<CR>
inoremap <buffer> <C-e> <C-o>:AgdaMetas<CR>

" Go to next/previous meta
" C-c C-f -> C-g
nnoremap <buffer> <silent> <C-g>  :let _s=@/<CR>/ {!\\| ?<CR>:let @/=_s<CR>2l
inoremap <buffer> <silent> <C-g>  <C-o>:let _s=@/<CR><C-o>/ {!\\| ?<CR><C-o>:let @/=_s<CR><C-o>2l

" C-c C-b -> C-y
nnoremap <buffer> <silent> <C-y>  2h:let _s=@/<CR>? {!\\| \?<CR>:let @/=_s<CR>2l
inoremap <buffer> <silent> <C-y>  <C-o>2h<C-o>:let _s=@/<CR><C-o>? {!\\| \?<CR><C-o>:let @/=_s<CR><C-o>2l

let s:python_cmd = 'python3'

set backupcopy=yes

'';
  in
{
  enable = true;
  viAlias = true;
  vimAlias = true;
  extraConfig = myExtraConfig;
  coc.enable = true;
  coc.settings = {
    "suggest" = {
      "noselect" = true;
      "enablePreview" = true;
      "enablePreselect" = false;
      "disableKind" = true;
      "snippetsSupport" = false;
    };
    "diagnostic" = {
      "virtualText" = true;
      "virtualTextCurrentLineOnly" = false;
      "virtualTextLines" = 1;
      "virtualTextPrefix" = " —— ";
    };
    "list.height" = 20;
    "codeLens.enable" = false;
    "coc.preferences.enableMarkdown" = true;
    "coc.preferences.jumpCommand" = "tab drop";
    languageserver = {
      haskell = {
          command = "haskell-language-server-wrapper";
          args = [ "--lsp" ];
          rootPatterns = [
            "hie.yaml"
          ];
          filetypes = [ "hs" "lhs" "haskell" "lhaskell" ];
          initializationOptions.languageServerHaskell = {
            hlintOn = true;
            hlint.config.flags = [ "-Wunused-imports" ];
            maxNumberOfProblems = 10;
            completionSnippetsOn = true;
          };
      };
      typescript = {
        command = "typescript-language-server";
        args = [ "--stdio" ];
        rootPatterns = [
          "package.json"
          "tsconfig.json"
          "jsconfig.json"
        ];
        filetypes = [
          "typescript"
          "typescriptreact"
          "javascript"
          "javascriptreact"
        ];
      };
      # fsharp = {
      #   command = "fsautocomplete";
      #   args = [];
      #   rootPatterns = [
      #     "*.fsproj"
      #     "*.sln"
      #   ];
      #   trace.server = "verbose";
      #   requireRootPattern = false;
      #   filetypes = [
      #     "fsharp"
      #     "fsscript"
      #   ];
      # };
    };
  };

  plugins = with pkgs.vimPlugins;  [
    vim-commentary
    vim-fugitive
    fzf-wrapper
    fzf-vim
    ghcid
    haskell-vim
    coc-nvim
    coc-json

    syntastic
    nvim-lspconfig
    nerdtree
    vim-gitgutter
    vim-nix
    agda-vim
    vim-lsp
  ];

  extraPackages = with pkgs; [
    hunspell
    hunspellDicts.en_US
  ];
}
