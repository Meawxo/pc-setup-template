#!/usr/bin/env bash
# Fresh-machine entry point: installs git, clones this repo, runs ./setup install.
#
#   bash <(curl -fsSL https://raw.githubusercontent.com/YOUR-USER/pc-setup/main/bootstrap.sh)
#
# Use `bash <(...)`, not `curl | bash`, so the script can still ask you questions.
# Extra arguments are passed to ./setup, e.g. `... bootstrap.sh) --dry-run`.
#
# Env overrides: SETUP_REPO_URL (where to clone from), SETUP_DIR (where to clone to).
set -euo pipefail

REPO_URL="${SETUP_REPO_URL:-https://github.com/YOUR-USER/pc-setup.git}"
DEST="${SETUP_DIR:-$HOME/.setup}"

if [[ $REPO_URL == *YOUR-USER* ]]; then
  echo "error: set your repo first: edit REPO_URL in bootstrap.sh, or run with SETUP_REPO_URL=https://github.com/<you>/<repo>.git" >&2
  exit 1
fi

sudo_() { if [[ $EUID -eq 0 ]]; then "$@"; else sudo "$@"; fi; }

if ! command -v git >/dev/null 2>&1; then
  echo "==> Installing git"
  if   command -v apt-get >/dev/null; then sudo_ apt-get update && sudo_ apt-get install -y git
  elif command -v dnf     >/dev/null; then sudo_ dnf install -y git
  elif command -v pacman  >/dev/null; then sudo_ pacman -S --needed --noconfirm git
  elif command -v zypper  >/dev/null; then sudo_ zypper --non-interactive install git
  else echo "error: no supported package manager — install git manually" >&2; exit 1
  fi
fi

if [[ -d $DEST/.git ]]; then
  echo "==> Updating $DEST"
  git -C "$DEST" pull --ff-only
else
  echo "==> Cloning $REPO_URL into $DEST"
  git clone "$REPO_URL" "$DEST"
fi

exec "$DEST/setup" "$@" install
