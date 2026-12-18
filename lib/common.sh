# shellcheck shell=bash
# Shared helpers. Sourced by ./setup and lib/install-app.sh — not run directly.

SETUP_ROOT="${SETUP_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
: "${DRY_RUN:=0}" "${ASSUME_YES:=0}"
: "${BACKUP_DIR:=$HOME/.setup-backup/$(date +%Y%m%d-%H%M%S)}"
export SETUP_ROOT DRY_RUN ASSUME_YES BACKUP_DIR

OUTPUT_DIR="$SETUP_ROOT/output"      # logs + build cache, git-ignored
CACHE_DIR="$OUTPUT_DIR/cache"
LOG_FILE="$OUTPUT_DIR/setup.log"
PREFIX="$HOME/.local"                # apps install here, no root needed
export PREFIX
mkdir -p "$OUTPUT_DIR"

if [[ -t 1 ]]; then
  C_RESET=$'\e[0m' C_BOLD=$'\e[1m' C_RED=$'\e[31m' C_GREEN=$'\e[32m' C_YELLOW=$'\e[33m' C_BLUE=$'\e[34m'
else
  C_RESET='' C_BOLD='' C_RED='' C_GREEN='' C_YELLOW='' C_BLUE=''
fi

# ── logging ────────────────────────────────────────────────────────────────
_log_file() { printf '%s %s\n' "$(date '+%F %T')" "$*" >>"$LOG_FILE"; }
log()  { printf '%s==>%s %s\n' "$C_BLUE$C_BOLD" "$C_RESET" "$*"; _log_file "INFO  $*"; }
ok()   { printf '  %sok%s %s\n' "$C_GREEN" "$C_RESET" "$*"; _log_file "OK    $*"; }
warn() { printf '%swarn:%s %s\n' "$C_YELLOW" "$C_RESET" "$*" >&2; _log_file "WARN  $*"; }
die()  { printf '%serror:%s %s\n' "$C_RED" "$C_RESET" "$*" >&2; _log_file "ERROR $*"; exit 1; }

# ── execution ──────────────────────────────────────────────────────────────
# run CMD...  — execute, or only print it when --dry-run is set.
run() {
  if [[ $DRY_RUN == 1 ]]; then
    printf '  %s[dry-run]%s' "$C_YELLOW" "$C_RESET"; printf ' %q' "$@"; printf '\n'
    return 0
  fi
  _log_file "RUN  $(printf ' %q' "$@")"
  "$@"
}

as_root() { if [[ $EUID -eq 0 ]]; then run "$@"; else run sudo "$@"; fi; }

need() { command -v "$1" >/dev/null 2>&1; }

confirm() {
  [[ $ASSUME_YES == 1 ]] && return 0
  [[ -t 0 ]] || return 1
  local reply
  read -r -p "$1 [y/N] " reply
  [[ $reply == [yY]* ]]
}

# ── system ─────────────────────────────────────────────────────────────────
detect_pm() {
  local pm
  for pm in apt-get dnf pacman zypper; do
    if need "$pm"; then echo "${pm%-get}"; return 0; fi
  done
  return 1
}

host_name() { uname -n; }

# read_list FILE — print non-empty lines with #comments stripped.
read_list() {
  [[ -f $1 ]] || return 0
  sed -e 's/#.*//' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' "$1" | grep -v '^$' || true
}

# ── files ──────────────────────────────────────────────────────────────────
# backup_path PATH — copy an existing file/dir into $BACKUP_DIR before we touch it.
backup_path() {
  local target=$1
  [[ -e $target || -L $target ]] || return 0
  local dest="$BACKUP_DIR/${target#"$HOME"/}"
  run mkdir -p "$(dirname "$dest")"
  run cp -a "$target" "$dest"
}

# link_path SRC DST — make DST a symlink to SRC (backing up whatever was there).
# Sets LINK_CHANGED=1 if it actually changed something, 0 if it was already linked.
link_path() {
  local src=$1 dst=$2
  [[ $dst == "$HOME"/?* ]] || die "Refusing to touch path outside \$HOME: $dst"
  LINK_CHANGED=0
  if [[ -L $dst && $(readlink "$dst") == "$src" ]]; then
    ok "${dst/#$HOME/\~} (already linked)"
    return 0
  fi
  LINK_CHANGED=1
  backup_path "$dst"
  run mkdir -p "$(dirname "$dst")"
  run rm -rf "$dst"
  run ln -s "$src" "$dst"
  ok "${dst/#$HOME/\~} -> ${src#"$SETUP_ROOT"/}"
}
