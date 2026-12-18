# shellcheck shell=bash
# Settings (dotfiles): ./setup settings | capture | diff
#
# settings/files.list   — allowlist of paths relative to $HOME
# settings/home/<path>  — the stored copy
# hosts/<host>/home/<path> — per-machine override (wins over settings/home)

settings_list() { read_list "$SETUP_ROOT/settings/files.list"; }

# settings_src REL — where the repo copy of REL lives for this machine.
settings_src() {
  local override="$SETUP_ROOT/hosts/$(host_name)/home/$1"
  if [[ -e $override ]]; then echo "$override"; else echo "$SETUP_ROOT/settings/home/$1"; fi
}

is_managed() { [[ -L $1 && $(readlink -f "$1") == "$SETUP_ROOT"/* ]]; }

# settings_action REL — what the user must do after REL changed (see lib/actions.sh).
settings_action() {
  case $1 in
    .profile|.bash_profile|.zprofile|.xprofile|.xinitrc|.Xresources|.pam_environment|.config/environment.d*)
      action relogin "Log out and back in: ~/$1 is only read at login" ;;
    .config/monitors.xml|.config/gtk-*|.config/dconf*|.config/autostart*|.config/kde*|.config/plasma*|.config/kwin*|.config/kglobalshortcutsrc|.config/xfce4*|.config/i3*|.config/sway*|.config/hypr*)
      action relogin "Log out and back in: desktop settings changed (~/$1)" ;;
    .bashrc|.zshrc|.config/fish*|.aliases*|.inputrc)
      action terminal "Open a new terminal: shell config changed (~/$1)" ;;
    .config/fontconfig*)
      action apps "Restart open apps: font settings changed (~/$1)" ;;
    .config/systemd/user*)
      action apps "systemd user units changed: run systemctl --user daemon-reload" ;;
    .config/*)
      local app=${1#.config/}; app=${app%%/*}
      action apps "Restart $app if it's running: its config changed" ;;
  esac
}

# ./setup settings — apply: symlink repo copies into $HOME.
cmd_settings() {
  local rel src count=0
  while IFS= read -r rel; do
    src=$(settings_src "$rel")
    if [[ ! -e $src ]]; then
      warn "$rel is listed but not stored in the repo (run ./setup capture on the old machine)"
      continue
    fi
    link_path "$src" "$HOME/$rel"
    ((LINK_CHANGED)) && settings_action "$rel"
    count=$((count + 1))
  done < <(settings_list)
  ((count)) || warn "No settings applied — add paths to settings/files.list"
}

# ./setup capture — copy listed files from this machine into settings/home/.
cmd_capture() {
  local rel src dst
  while IFS= read -r rel; do
    src="$HOME/$rel"
    dst="$SETUP_ROOT/settings/home/$rel"
    if is_managed "$src"; then ok "$rel (already managed by repo)"; continue; fi
    if [[ ! -e $src ]]; then warn "$rel: not found on this machine"; continue; fi
    run mkdir -p "$(dirname "$dst")"
    run rm -rf "$dst"
    run cp -RL --preserve=mode,timestamps "$src" "$dst"
    ok "captured $rel"
  done < <(settings_list)

  scan_secrets "$SETUP_ROOT/settings/home" "$SETUP_ROOT/hosts"
  log "Review before committing:  git -C \"$SETUP_ROOT\" status settings/ && git -C \"$SETUP_ROOT\" diff settings/"
}

# ./setup diff — show where this machine differs from the repo.
cmd_diff() {
  local rel src dst
  while IFS= read -r rel; do
    src=$(settings_src "$rel")
    dst="$HOME/$rel"
    if [[ -L $dst && $(readlink "$dst") == "$src" ]]; then
      continue                                         # linked => always in sync
    elif [[ ! -e $src ]]; then
      echo "only on machine: ~/$rel"
    elif [[ ! -e $dst ]]; then
      echo "only in repo:    ~/$rel"
    else
      diff -ru --color=auto "$src" "$dst" || true
    fi
  done < <(settings_list)
}

# scan_secrets DIR... — cheap pattern check; use gitleaks for real coverage.
scan_secrets() {
  local pattern='BEGIN [A-Z ]*PRIVATE KEY|gh[pousr]_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{20,}|AKIA[0-9A-Z]{16}|sk-[A-Za-z0-9_-]{20,}|xox[abprs]-[A-Za-z0-9-]{10,}|(password|passwd|secret|token|api[_-]?key)[[:space:]]*[=:][[:space:]]*[^[:space:]]{6,}'
  local -a dirs=() hits=()
  local d
  for d in "$@"; do [[ -d $d ]] && dirs+=("$d"); done
  ((${#dirs[@]})) || return 0

  mapfile -t hits < <(grep -rIlEi "$pattern" "${dirs[@]}" 2>/dev/null || true)
  if ((${#hits[@]})); then
    warn "Possible secrets found — check these before committing:"
    printf '    %s\n' "${hits[@]#"$SETUP_ROOT"/}" >&2
  fi
  if need gitleaks; then
    gitleaks dir --no-banner "${dirs[@]}" || warn "gitleaks reported findings (see above)"
  fi
}
