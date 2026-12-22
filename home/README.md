# Shell history

The shared [shell module](./shell.nix) keeps zsh history shared between shells.
Up/Down (and Ctrl+P/Ctrl+N in the default Emacs keymap) navigate the history
saved when the shell started plus commands entered in that shell; commands from
other running shells are skipped. Multiline cursor movement is preserved.
Ctrl+R uses fzf to search all history, including other running shells.

Each tmux pane has its own shell, so commands in one pane don't appear on Up in
another until a new shell is started there.
