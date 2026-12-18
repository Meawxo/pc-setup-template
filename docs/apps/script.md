# Method: `script` (your own build steps)

For everything the other methods don't cover: you write a `build()` function and setup runs it.

## How it works

- If `REPO` is set, setup clones it at `REF` and runs `build()` **inside the clone**.
- If `REPO` isn't set, `build()` runs in an empty work folder (`output/cache/<name>`).
- The script runs with `set -euo pipefail`: **any failing command stops the app** and it's
  reported as failed. Other apps continue.
- Available variables: `$PREFIX` (= `~/.local`), `$NAME` (app name), `$CACHE_DIR`.

## Example: build from a git repo

```bash
# apps/tmux.sh
METHOD=script
REPO="https://github.com/tmux/tmux.git"
REF="3.5a"
NEEDS=(make cc autoconf automake pkg-config bison)
build() {
  sh autogen.sh
  ./configure --prefix="$PREFIX"
  make -j"$(nproc)" install
}
```

## Example: download several files (binary + completions + man page)

```bash
# apps/gh-dash.sh
METHOD=script
NEEDS=(curl sha256sum tar)
V="4.7.3"
build() {
  curl -fsSL -o app.tar.gz "https://github.com/OWNER/REPO/releases/download/v$V/tool_${V}_linux_amd64.tar.gz"
  echo "<sha256>  app.tar.gz" | sha256sum -c --quiet -
  tar -xf app.tar.gz
  install -Dm 0755 tool              "$PREFIX/bin/tool"
  install -Dm 0644 completions/tool.bash "$PREFIX/share/bash-completion/completions/tool"
  install -Dm 0644 completions/tool.fish "$HOME/.config/fish/completions/tool.fish"
  install -Dm 0644 man/tool.1        "$PREFIX/share/man/man1/tool.1"
}
```

## Example: official install script (pinned)

Some tools only offer an install script. Download a specific version and check its checksum,
**never** pipe a moving URL into a shell:

```bash
# apps/rustup.sh
METHOD=script
NEEDS=(curl sha256sum)
build() {
  command -v rustup >/dev/null && { rustup update; return; }   # already installed: just update
  curl -fsSL -o rustup-init "https://static.rust-lang.org/rustup/archive/1.27.1/x86_64-unknown-linux-gnu/rustup-init"
  echo "<sha256>  rustup-init" | sha256sum -c --quiet -
  chmod +x rustup-init
  ./rustup-init -y --no-modify-path
}
```

## Example: AUR helper (Arch)

```bash
# apps/paru.sh
METHOD=script
REPO="https://aur.archlinux.org/paru-bin.git"
REF="<commit>"
NEEDS=(makepkg git)
build() {
  command -v paru >/dev/null && return 0
  makepkg -si --noconfirm          # makepkg asks for sudo itself to install
}
```

## Example: fonts

```bash
# apps/jetbrains-mono.sh
METHOD=script
NEEDS=(curl unzip sha256sum)
build() {
  curl -fsSL -o font.zip "https://github.com/JetBrains/JetBrainsMono/releases/download/v2.304/JetBrainsMono-2.304.zip"
  echo "<sha256>  font.zip" | sha256sum -c --quiet -
  unzip -oq font.zip -d font
  mkdir -p "$HOME/.local/share/fonts/JetBrainsMono"
  cp font/fonts/ttf/*.ttf "$HOME/.local/share/fonts/JetBrainsMono/"
}
```

Setup notices new fonts, refreshes the font cache and tells you to restart apps
(see [../running.md](../running.md)).

## Rules for `build()`

- **Make it idempotent:** running it twice should be fine. Check first if it's already done.
- **No `sudo`** inside `build()`. System changes belong in `packages/`.
  See [../security.md](../security.md).
- **Pin versions and check checksums** for everything you download.
- **Install into `$PREFIX` or `$HOME`**, never into `/usr`.
