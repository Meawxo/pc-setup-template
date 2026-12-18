# Aliases for bash and zsh. Fish versions live in shell/fish/aliases.fish.

case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac

alias ll='ls -lah'
alias ..='cd ..'
alias gs='git status'
alias gl='git log --oneline --graph --decorate -20'
