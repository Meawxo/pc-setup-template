# shellcheck shell=bash
# ./setup shell — hook shell/ aliases into bash, zsh and fish.
#
# bash/zsh: one line is added to ~/.bashrc / ~/.zshrc (marked, so re-runs don't duplicate it).
# fish:     ~/.config/fish/conf.d/setup-repo.fish is symlinked to shell/fish/init.fish.

SHELL_MARKER='# managed-by: setup-repo'

cmd_shell() {
  local line="SETUP_REPO_DIR=\"$SETUP_ROOT\"; . \"\$SETUP_REPO_DIR/shell/sh/init.sh\"  $SHELL_MARKER"
  local rc sh changed=0

  for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
    sh=$(basename "$rc"); sh=${sh#.}; sh=${sh%rc}
    [[ -e $rc ]] || need "$sh" || continue          # shell not used on this machine

    if [[ -e $rc ]] && grep -qxF "$line" "$rc"; then
      ok "${rc/#$HOME/\~} (already set up)"
      continue
    fi
    backup_path "$rc"
    [[ -e $rc ]] && run sed -i "\|$SHELL_MARKER|d" "$rc"   # drop an old line (e.g. repo moved)
    if [[ $DRY_RUN == 1 ]]; then
      echo "  [dry-run] append to ${rc/#$HOME/\~}: $line"
    else
      printf '\n%s\n' "$line" >>"$rc"
    fi
    ok "${rc/#$HOME/\~}"
    changed=1
  done

  if need fish; then
    link_path "$SETUP_ROOT/shell/fish/init.fish" "$HOME/.config/fish/conf.d/setup-repo.fish"
    ((LINK_CHANGED)) && changed=1
  fi

  if ((changed)); then
    action terminal "Open a new terminal (or run: exec \$SHELL) to load the aliases"
  fi
}
