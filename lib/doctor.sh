# shellcheck shell=bash
# ./setup doctor — show what this machine has and what the repo manages.

_check() { if need "$1"; then ok "$1"; else printf '  %s--%s %s\n' "$C_YELLOW" "$C_RESET" "$1 (missing)"; fi; }

cmd_doctor() {
  local distro="unknown"
  # shellcheck source=/dev/null
  [[ -r /etc/os-release ]] && distro=$(. /etc/os-release && echo "${PRETTY_NAME:-$NAME}")

  log "System"
  echo "  host:            $(host_name)"
  echo "  distro:          $distro"
  echo "  package manager: $(detect_pm || echo 'none supported')"
  echo "  repo:            $SETUP_ROOT"
  echo "  desktop:         $(desktop_name) ($(session_type))"

  log "Pending"
  local reason groups pending=0
  if reason=$(reboot_required); then warn "reboot needed: $reason"; pending=1; fi
  groups=$(pending_groups)
  if [[ -n $groups ]]; then warn "log out and back in: new group(s) '$groups' not active in this session"; pending=1; fi
  ((pending)) || ok "no reboot or re-login pending"

  log "Root access"
  if [[ $EUID -eq 0 ]]; then ok "running as root"
  elif ! need sudo; then warn "sudo not installed — use --no-sudo (system packages will be skipped)"
  elif in_admin_group; then ok "$(id -un) is in an admin group (sudo/wheel)"
  else warn "$(id -un) is not in the sudo/wheel group — use --no-sudo or ask an admin"; fi

  log "Shells";  for c in bash zsh fish; do _check "$c"; done
  log "Tools";   for c in git curl tar unzip sha256sum flatpak; do _check "$c"; done
  log "Build tools (only needed by some apps)"
  for c in make cmake cargo go; do _check "$c"; done

  log "PATH"
  if [[ :$PATH: == *":$PREFIX/bin:"* ]]; then ok "$PREFIX/bin is in PATH"
  else warn "$PREFIX/bin is not in PATH — apps installed there won't be found"; fi

  log "Shell integration"
  local rc
  for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
    [[ -e $rc ]] || continue
    if grep -qF "$SHELL_MARKER" "$rc"; then ok "${rc/#$HOME/\~}"; else warn "${rc/#$HOME/\~} not set up (./setup shell)"; fi
  done
  if need fish; then
    if is_managed "$HOME/.config/fish/conf.d/setup-repo.fish"; then ok "fish"; else warn "fish not set up (./setup shell)"; fi
  fi

  log "Settings"
  local rel linked=0 other=0
  while IFS= read -r rel; do
    if is_managed "$HOME/$rel"; then linked=$((linked + 1)); else other=$((other + 1)); echo "  not linked: ~/$rel"; fi
  done < <(settings_list)
  echo "  $linked linked, $other not linked"
}
