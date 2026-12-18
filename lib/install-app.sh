#!/usr/bin/env bash
# Install ONE app described by apps/<name>.sh. Called by `./setup apps`.
# Runs as a separate process so `set -e` aborts only this app.
set -euo pipefail
# shellcheck source=lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

app_file=$1

# Defaults — the app file overrides these.
NAME=$(basename "$app_file" .sh)
REPO="" REF="" METHOD="" URL="" SHA256="" BIN="" GO_PKG="."
NEEDS=()
# shellcheck source=/dev/null
source "$app_file"

[[ -n $METHOD ]] || die "$NAME: METHOD is not set"
log "App: $NAME ($METHOD${REF:+ @ $REF})"

for cmd in "${NEEDS[@]}"; do
  need "$cmd" || die "$NAME: needs '$cmd' — add it to packages/ and run ./setup packages"
done

if [[ $DRY_RUN == 1 ]]; then
  echo "  [dry-run] would install $NAME via $METHOD into $PREFIX"
  exit 0
fi

mkdir -p "$CACHE_DIR" "$PREFIX/bin"
src="$CACHE_DIR/$NAME"

fetch_source() {
  [[ -n $REPO && -n $REF ]] || die "$NAME: REPO and REF are required for METHOD=$METHOD"
  # Never hang on a username/password prompt (private repos) — fail with a hint instead.
  export GIT_TERMINAL_PROMPT=0
  local hint="can't access $REPO — if it's private, run 'gh auth login && gh auth setup-git' (or use an SSH URL). See docs/apps/private.md"
  if [[ -d $src/.git ]]; then
    git -C "$src" fetch --quiet --tags origin || die "$NAME: $hint"
  else
    git clone --quiet "$REPO" "$src" || die "$NAME: $hint"
  fi
  git -C "$src" checkout --quiet --detach "$REF"
  cd "$src"
}

install_release() {
  [[ -n $URL && -n $BIN ]] || die "$NAME: URL and BIN are required for METHOD=release"
  [[ -n $SHA256 ]] || die "$NAME: SHA256 is required for METHOD=release (see docs/apps/release.md)"

  local tmp file found
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  file="$tmp/${URL##*/}"

  curl -fsSL --retry 3 -o "$file" "$URL" \
    || die "$NAME: download failed: $URL (private repo releases can't be fetched with curl — use METHOD=script with 'gh release download', see docs/apps/private.md)"
  echo "$SHA256  $file" | sha256sum -c --quiet - || die "$NAME: checksum mismatch — refusing to install"

  case $file in
    *.tar.gz|*.tgz|*.tar.xz|*.tar.bz2|*.tar.zst) tar -xf "$file" -C "$tmp" ;;
    *.zip) unzip -q "$file" -d "$tmp" ;;
    *) found=$file ;;  # plain binary
  esac
  if [[ -z ${found:-} ]]; then
    found=$(find "$tmp" -type f -name "$BIN" -print -quit)
    [[ -n $found ]] || die "$NAME: '$BIN' not found inside the downloaded archive"
  fi
  install -m 0755 "$found" "$PREFIX/bin/$BIN"
}

case $METHOD in
  release) install_release ;;
  make)    fetch_source
           make -j"$(nproc)"
           make PREFIX="$PREFIX" install ;;
  cmake)   fetch_source
           cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX"
           cmake --build build -j"$(nproc)"
           cmake --install build ;;
  cargo)   fetch_source
           cargo install --locked --path . --root "$PREFIX" ;;
  go)      fetch_source
           GOBIN="$PREFIX/bin" go install "$GO_PKG" ;;
  script)  declare -F build >/dev/null || die "$NAME: METHOD=script requires a build() function"
           if [[ -n $REPO ]]; then fetch_source; else mkdir -p "$src" && cd "$src"; fi
           build ;;
  *)       die "$NAME: unknown METHOD '$METHOD' (release|make|cmake|cargo|go|script)" ;;
esac

ok "$NAME installed"
