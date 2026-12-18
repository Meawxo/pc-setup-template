# Loaded from ~/.bashrc / ~/.zshrc (line added by `./setup shell`).
# Sources every other *.sh file in this folder. Keep files POSIX/bash+zsh compatible.
for _setup_f in "$SETUP_REPO_DIR"/shell/sh/*.sh; do
  [ "$_setup_f" = "$SETUP_REPO_DIR/shell/sh/init.sh" ] && continue
  [ -r "$_setup_f" ] && . "$_setup_f"
done
unset _setup_f
