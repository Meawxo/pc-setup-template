# shellcheck shell=bash
# Root access: explained first, asked for once, kept alive during long runs.
#
# Only system packages need root. Everything else installs into $HOME.
# --no-sudo (NO_SUDO=1) skips every step that needs root.

: "${NO_SUDO:=0}" "${SUDO_READY:=0}"
export NO_SUDO SUDO_READY
_SUDO_KEEPALIVE_PID=""

in_admin_group() { id -nG | tr ' ' '\n' | grep -qxE 'sudo|wheel|admin'; }

# sudo_begin REASON... — get root access for the listed reasons.
# Returns 1 if root isn't available or the user said no; the caller should skip that work.
sudo_begin() {
  [[ $EUID -eq 0 ]] && return 0
  if [[ $NO_SUDO == 1 ]]; then
    warn "Skipped (needs root, --no-sudo): $*"
    return 1
  fi
  if [[ $DRY_RUN == 1 ]]; then
    printf '  [dry-run] would ask for sudo to: %s\n' "$@"
    return 0
  fi
  if ! need sudo; then
    warn "sudo is not installed — can't: $*"
    return 1
  fi
  if [[ $SUDO_READY == 1 ]] && sudo -n true 2>/dev/null; then
    return 0                                        # already asked earlier in this run
  fi

  log "These steps need root (sudo):"
  printf '    - %s\n' "$@"
  in_admin_group || warn "Your user isn't in the sudo/wheel group, so this will probably fail. Ask an admin, or use --no-sudo."
  if ! confirm "Allow sudo for this?"; then
    warn "No root access — skipping: $*"
    return 1
  fi
  if ! sudo -v; then
    warn "sudo failed (wrong password or not allowed) — skipping: $*"
    return 1
  fi
  SUDO_READY=1
  export SUDO_READY
  _sudo_keepalive
}

# Refresh the sudo timestamp in the background so long app builds
# don't make sudo ask again halfway through. Stops when this process exits.
_sudo_keepalive() {
  [[ -n $_SUDO_KEEPALIVE_PID ]] && return 0
  local parent=$$
  ( while kill -0 "$parent" 2>/dev/null; do sudo -n true 2>/dev/null; sleep 50; done ) >/dev/null 2>&1 &
  _SUDO_KEEPALIVE_PID=$!
}

sudo_end() {
  if [[ -n $_SUDO_KEEPALIVE_PID ]]; then kill "$_SUDO_KEEPALIVE_PID" 2>/dev/null || true; fi
  _SUDO_KEEPALIVE_PID=""
}
