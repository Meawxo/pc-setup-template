# AppImage apps

AppImages are single-file desktop apps that run on any distro. Install them with
**`METHOD=release`**: a URL that isn't an archive is installed as a plain executable.

## Example

```bash
# apps/obsidian.sh
METHOD=release
URL="https://github.com/obsidianmd/obsidian-releases/releases/download/v1.7.7/Obsidian-1.7.7.AppImage"
SHA256="<sha256 of the file>"
BIN="obsidian"            # installed as ~/.local/bin/obsidian
```

Run it with `obsidian` from a terminal.

## Adding it to the app menu

AppImages don't create a menu entry by themselves. Use `script` to add a `.desktop` file:

```bash
# apps/obsidian.sh
METHOD=script
NEEDS=(curl sha256sum)
VERSION="1.7.7"
URL="https://github.com/obsidianmd/obsidian-releases/releases/download/v$VERSION/Obsidian-$VERSION.AppImage"
SHA256="<sha256 of the file>"

build() {
  curl -fsSL -o obsidian.AppImage "$URL"
  echo "$SHA256  obsidian.AppImage" | sha256sum -c --quiet -
  install -m 0755 obsidian.AppImage "$PREFIX/bin/obsidian"

  mkdir -p "$PREFIX/share/applications"
  cat >"$PREFIX/share/applications/obsidian.desktop" <<EOF
[Desktop Entry]
Name=Obsidian
Exec=$PREFIX/bin/obsidian %U
Icon=obsidian
Type=Application
Categories=Office;
EOF
}
```

The menu entry appears right away in most desktops. If it doesn't, log out and back in.

## Requirements: FUSE

Most AppImages need FUSE 2 to run:

| Distro | Package for `packages/` |
|---|---|
| Ubuntu 22.04+ / Debian | `libfuse2t64` (24.04+) or `libfuse2` (older) |
| Fedora | `fuse-libs` |
| Arch | `fuse2` |
| openSUSE | `libfuse2` |

Without it you get `dlopen(): error loading libfuse.so.2`. As a fallback, run the app with
`--appimage-extract-and-run`.

## Gotchas

- **Prefer Flatpak** if the app is on Flathub ([../packages/flatpak.md](../packages/flatpak.md)).
  It's sandboxed and updates itself.
- **Electron AppImages on Ubuntu 24.04+** may need `--no-sandbox` because of AppArmor rules.
  Put it in the `.desktop` `Exec=` line if the app won't start.
