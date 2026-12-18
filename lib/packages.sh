# shellcheck shell=bash
# ./setup packages — install everything listed in packages/*.txt
#
#   needs root (asked once via sudo_begin):  <pm>.txt (apt/dnf/pacman/zypper), snap.txt
#   per-user, no root:                       flatpak.txt, aur.txt*, pipx.txt, cargo.txt, npm.txt, go.txt
#   (* the AUR helper asks for sudo itself when installing)

# Packages listed for this machine's package manager.
system_packages() { read_list "$SETUP_ROOT/packages/$1.txt"; }

# What in packages/ needs root on this machine — one line per reason (used by install too).
root_reasons() {
  local pm=$1 n
  n=$(system_packages "$pm" | wc -l)
  ((n)) && echo "install $n $pm packages: $(system_packages "$pm" | paste -sd " ")"
  n=$(read_list "$SETUP_ROOT/packages/snap.txt" | wc -l)
  ((n)) && need snap && echo "install $n snaps: $(read_list "$SETUP_ROOT/packages/snap.txt" | cut -d' ' -f1 | paste -sd " ")"
  return 0
}

cmd_packages() {
  local pm status=0 have_root=0
  pm=$(detect_pm) || die "No supported package manager found (apt, dnf, pacman, zypper)."

  local -a reasons
  mapfile -t reasons < <(root_reasons "$pm")
  if ((${#reasons[@]})); then
    if sudo_begin "${reasons[@]}"; then have_root=1
    elif [[ $NO_SUDO != 1 ]]; then status=1; fi     # wanted root but didn't get it
  fi

  ((have_root)) && { _install_system "$pm" || status=1; }
  ((have_root)) && { _install_snaps || status=1; }
  _install_flatpaks || status=1
  _install_aur "$pm" || status=1
  _install_tools || status=1
  return "$status"
}

_install_system() {
  local pm=$1
  local -a pkgs
  mapfile -t pkgs < <(system_packages "$pm")
  if ((${#pkgs[@]} == 0)); then
    warn "packages/$pm.txt is empty or missing — skipping system packages"
    return 0
  fi
  log "Installing ${#pkgs[@]} packages with $pm"
  case $pm in
    apt)    as_root apt-get update &&
            as_root env DEBIAN_FRONTEND=noninteractive apt-get install -y "${pkgs[@]}" ;;
    dnf)    as_root dnf install -y "${pkgs[@]}" ;;
    pacman) as_root pacman -S --needed --noconfirm "${pkgs[@]}" ;;
    zypper) as_root zypper --non-interactive install "${pkgs[@]}" ;;
  esac
}

# snap.txt lines may carry flags: "code --classic"
_install_snaps() {
  local -a lines
  mapfile -t lines < <(read_list "$SETUP_ROOT/packages/snap.txt")
  ((${#lines[@]})) || return 0
  need snap || { warn "snap isn't installed — skipping ${#lines[@]} snaps (add 'snapd' to your package list)"; return 0; }
  log "Installing ${#lines[@]} snaps"
  local line rc=0 name
  for line in "${lines[@]}"; do
    name=${line%% *}
    if snap list "$name" >/dev/null 2>&1; then ok "snap $name (already installed)"; continue; fi
    # shellcheck disable=SC2086  # intentional word splitting: name + flags
    as_root snap install $line || rc=1
  done
  return "$rc"
}

_install_flatpaks() {
  local -a apps
  mapfile -t apps < <(read_list "$SETUP_ROOT/packages/flatpak.txt")
  ((${#apps[@]})) || return 0
  need flatpak || { warn "flatpak isn't installed — skipping ${#apps[@]} flatpak apps (add 'flatpak' to your package list)"; return 0; }
  log "Installing ${#apps[@]} flatpak apps (per-user, no root)"
  run flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo &&
  run flatpak install --user -y --noninteractive flathub "${apps[@]}"
}

# AUR (Arch only) through yay or paru. Never run as root; the helper asks for sudo itself.
_install_aur() {
  local pm=$1 helper=""
  local -a pkgs
  mapfile -t pkgs < <(read_list "$SETUP_ROOT/packages/aur.txt")
  ((${#pkgs[@]})) || return 0
  [[ $pm == pacman ]] || { warn "aur.txt is only used on Arch-based systems — skipping"; return 0; }
  if [[ $NO_SUDO == 1 ]]; then warn "Skipped (AUR helpers need sudo, --no-sudo): ${pkgs[*]}"; return 0; fi
  if need paru; then helper=paru; elif need yay; then helper=yay; else
    warn "No AUR helper (yay or paru) found — skipping ${#pkgs[@]} AUR packages. Install one first (see docs/examples.md)."
    return 0
  fi
  log "Installing ${#pkgs[@]} AUR packages with $helper"
  run "$helper" -S --needed --noconfirm "${pkgs[@]}"
}

# Language package managers — all per-user, binaries end up in ~/.local/bin (or ~/.cargo/bin).
_install_tools() {
  local rc=0
  local -a list
  _tool_list() { mapfile -t list < <(read_list "$SETUP_ROOT/packages/$1.txt"); ((${#list[@]})); }
  _tool_need() { need "$1" || { warn "$1 isn't installed — skipping packages/$2.txt (add $1 to your package list)"; return 1; }; }

  if _tool_list pipx && _tool_need pipx pipx; then
    log "Installing ${#list[@]} Python tools with pipx"
    local p
    for p in "${list[@]}"; do
      if pipx list --short 2>/dev/null | grep -q "^${p%%[=<>\[]*} "; then ok "pipx $p (already installed)"; else run pipx install "$p" || rc=1; fi
    done
  fi
  if _tool_list cargo && _tool_need cargo cargo; then
    log "Installing ${#list[@]} Rust tools with cargo (from crates.io; can take a while)"
    run cargo install --locked --root "$PREFIX" "${list[@]}" || rc=1
  fi
  if _tool_list npm && _tool_need npm npm; then
    log "Installing ${#list[@]} Node tools with npm (into ~/.local, no root)"
    run npm install -g --prefix "$PREFIX" "${list[@]}" || rc=1
  fi
  if _tool_list go && _tool_need go go; then
    log "Installing ${#list[@]} Go tools with go install"
    local g
    for g in "${list[@]}"; do
      [[ $g == *@* ]] || { warn "go.txt: '$g' has no @version — use pkg@vX.Y.Z (or @latest)"; rc=1; continue; }
      run env GOBIN="$PREFIX/bin" go install "$g" || rc=1
    done
  fi
  return "$rc"
}
