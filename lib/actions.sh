# shellcheck shell=bash
# Follow-up actions: after a run, tell the user what they must do for the
# changes to take effect: open a new terminal, restart GNOME Shell, log out
# and back in, or reboot.
#
# Two sources:
#   1. Steps report things they know about:   action <level> "<message>"
#   2. A before/after snapshot of the system catches the rest (new groups,
#      GNOME extensions, fonts, flatpaks, kernel updates, login shell...).
#
# Levels, strongest first: reboot, relogin, gnome-restart, terminal, apps

ACTIONS_FILE="$OUTPUT_DIR/actions"         # "<level>\t<message>" per line
STATE_BEFORE="$OUTPUT_DIR/state.before"

action() {
  [[ $DRY_RUN == 1 ]] && return 0
  printf '%s\t%s\n' "$1" "$2" >>"$ACTIONS_FILE"
}

session_type() { echo "${XDG_SESSION_TYPE:-tty}"; }       # x11 | wayland | tty
desktop_name() { echo "${XDG_CURRENT_DESKTOP:-none}"; }   # GNOME, ubuntu:GNOME, KDE, ...
is_gnome() { [[ $(desktop_name) == *GNOME* ]]; }

_list_dirs() { find "$@" -mindepth 1 -maxdepth 1 -printf '%f\n' 2>/dev/null | sort | tr '\n' ' '; }

# Everything here, when it changes, needs the user to do something.
state_snapshot() {
  local user; user=$(id -un)
  echo "shell=$(getent passwd "$user" | cut -d: -f7)"
  echo "gnome_ext=$(_list_dirs "$HOME/.local/share/gnome-shell/extensions" /usr/share/gnome-shell/extensions)"
  echo "fonts=$(find "$HOME/.local/share/fonts" "$HOME/.fonts" /usr/share/fonts /usr/local/share/fonts -type f 2>/dev/null | wc -l)"
  echo "flatpaks=$(flatpak list --app --columns=application 2>/dev/null | sort | tr '\n' ' ')"
  echo "user_units=$(_list_dirs "$HOME/.config/systemd/user")"
  echo "autostart=$(_list_dirs "$HOME/.config/autostart")"
}

_state_get() { grep "^$1=" "$2" | cut -d= -f2-; }

# Prints a reason and returns 0 if the system needs a reboot.
reboot_required() {
  if [[ -f /var/run/reboot-required ]]; then                       # Debian/Ubuntu
    local pkgs=""
    [[ -f /var/run/reboot-required.pkgs ]] && pkgs=" ($(sort -u /var/run/reboot-required.pkgs | tr '\n' ' ' | sed 's/ $//'))"
    echo "system updates need a reboot$pkgs"
    return 0
  fi
  if need dnf; then                                                # Fedora: exit 1 = reboot needed
    local rc=0
    dnf needs-restarting -r >/dev/null 2>&1 || rc=$?
    if [[ $rc -eq 1 ]]; then echo "core packages were updated (dnf needs-restarting)"; return 0; fi
  fi
  if [[ ! -d /lib/modules/$(uname -r) && -d /lib/modules ]]; then  # Arch & others: kernel replaced
    echo "the running kernel was replaced by an update"
    return 0
  fi
  return 1
}

# Groups in the user database that the current login session doesn't have yet.
pending_groups() {
  comm -13 <(id -nG | tr ' ' '\n' | sort) <(id -nG "$(id -un)" | tr ' ' '\n' | sort) | tr '\n' ' ' | sed 's/ $//'
}

actions_begin() {
  [[ $DRY_RUN == 1 ]] && return 0
  rm -f "$ACTIONS_FILE"
  state_snapshot >"$STATE_BEFORE"
}

actions_detect() {
  [[ $DRY_RUN == 1 || ! -f $STATE_BEFORE ]] && return 0
  local now reason groups
  now=$(mktemp)
  state_snapshot >"$now"
  _changed() { [[ "$(_state_get "$1" "$STATE_BEFORE")" != "$(_state_get "$1" "$now")" ]]; }

  if reason=$(reboot_required); then action reboot "Reboot: $reason"; fi

  groups=$(pending_groups)
  [[ -n $groups ]] && action relogin "Log out and back in: you were added to group(s) '$groups' (e.g. docker), which only apply to new sessions"

  _changed shell && action relogin "Log out and back in: your login shell changed to $(_state_get shell "$now")"

  if _changed gnome_ext; then
    case "$(session_type)" in
      x11)     action gnome-restart "GNOME extensions changed. Restart GNOME Shell: Alt+F2, type r, Enter (X11 only), then enable them in the Extensions app" ;;
      wayland) action relogin "GNOME extensions changed. GNOME on Wayland can't reload them: log out and back in, then enable them in the Extensions app" ;;
      *)       action relogin "GNOME extensions changed. They load at your next GNOME login" ;;
    esac
  fi

  if _changed fonts; then
    need fc-cache && fc-cache -f >/dev/null 2>&1
    action apps "New fonts installed (font cache refreshed). Restart open apps to see them"
  fi

  if _changed flatpaks && [[ ":${XDG_DATA_DIRS:-}:" != *flatpak/exports/share* ]]; then
    action relogin "Flatpak apps were installed but your session doesn't know about Flatpak yet. Log out and back in to see them in the app menu"
  fi

  if _changed user_units && need systemctl; then
    systemctl --user daemon-reload 2>/dev/null || true
    action apps "systemd user units changed (reloaded). Enable new ones with: systemctl --user enable --now <unit>"
  fi

  _changed autostart && action relogin "Autostart entries changed. They run at your next login"

  if [[ -d $PREFIX/bin && -n $(ls -A "$PREFIX/bin" 2>/dev/null) && ":$PATH:" != *":$PREFIX/bin:"* ]]; then
    action terminal "Open a new terminal: ~/.local/bin isn't in this shell's PATH yet, so new apps won't be found"
  fi

  rm -f "$now"
}

# Print the collected actions, strongest first.
actions_report() {
  if [[ $DRY_RUN == 1 ]]; then
    echo "  (dry-run: follow-up checks skipped)"
    return 0
  fi
  [[ -s $ACTIONS_FILE ]] || return 0

  local -A label=([reboot]=REBOOT [relogin]=RE-LOGIN [gnome-restart]=GNOME [terminal]=TERMINAL [apps]=APPS)
  local level msg top=""
  printf '\n%s==> To finish, you need to:%s\n' "$C_YELLOW$C_BOLD" "$C_RESET"
  for level in reboot relogin gnome-restart terminal apps; do
    while IFS=$'\t' read -r _ msg; do
      [[ -z $top ]] && top=$level
      printf '  %s%-9s%s %s\n' "$C_BOLD" "${label[$level]}" "$C_RESET" "$msg"
    done < <(awk -F'\t' -v l="$level" '$1 == l' "$ACTIONS_FILE" | sort -u)
  done
  case $top in
    reboot)  echo "  (one reboot covers everything above)" ;;
    relogin) echo "  (logging out and back in also covers the terminal/GNOME items)" ;;
  esac
}
