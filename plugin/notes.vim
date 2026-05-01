" notes.vim — per-project persistent notes sidebar
" Stores notes in ~/.config/nvim/notes/<project>.md
" Toggle with <leader>N or :Notes

if exists('g:loaded_notes_plugin')
  finish
endif
let g:loaded_notes_plugin = 1

let s:notes_dir = expand(get(g:, 'notes_dir', '~/.config/nvim/notes/'))

if !isdirectory(s:notes_dir)
  call mkdir(s:notes_dir, 'p')
endif

function! s:NotesFilePath()
  let l:git_root = trim(system('git rev-parse --show-toplevel 2>/dev/null'))
  if v:shell_error == 0 && !empty(l:git_root)
    let l:slug = fnamemodify(l:git_root, ':t')
  else
    let l:slug = fnamemodify(getcwd(), ':t')
  endif
  return s:notes_dir . l:slug . '.md'
endfunction

function! s:SetupNotesBuffer()
  setlocal filetype=markdown
  setlocal wrap linebreak
  setlocal nonumber norelativenumber signcolumn=no foldcolumn=0
  setlocal winfixwidth
  setlocal nobuflisted
  nnoremap <buffer> <leader>N <C-w>p
  nnoremap <buffer> <BS> <Nop>
  nnoremap <buffer> <C-^> <Nop>
  nnoremap <buffer> <C-o> <Nop>
  nnoremap <buffer> <C-i> <Nop>
endfunction

function! ToggleNotes()
  let l:notes_file = s:NotesFilePath()
  let l:notes_buf = bufnr(l:notes_file)

  if l:notes_buf != -1
    let l:notes_win = bufwinnr(l:notes_buf)
    if l:notes_win != -1
      " Visible — hide it
      execute l:notes_win . 'wincmd w'
      hide
      return
    else
      " Buffer exists but is hidden — show it on the right
      execute 'botright vsp'
      execute 'buffer ' . l:notes_buf
      execute 'vertical resize 70'
      call s:SetupNotesBuffer()
      normal! G
      return
    endif
  endif

  " First open — create the buffer
  execute 'botright vsp ' . fnameescape(l:notes_file)
  execute 'vertical resize 70'
  call s:SetupNotesBuffer()
  normal! G
endfunction

nnoremap <leader>N :call ToggleNotes()<CR>
command! Notes call ToggleNotes()
