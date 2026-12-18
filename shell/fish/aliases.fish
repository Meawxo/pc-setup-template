# Aliases for fish. bash/zsh versions live in shell/sh/aliases.sh.

fish_add_path -g ~/.local/bin

alias ll 'ls -lah'
abbr --add .. 'cd ..'
abbr --add gs 'git status'
abbr --add gl 'git log --oneline --graph --decorate -20'
