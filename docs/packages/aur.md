# AUR: Arch User Repository

**File:** `packages/aur.txt` · **Root:** the helper asks for sudo when installing · **Used when:** Arch-based distro **and** `paru` or `yay` is installed

## Example

```
# packages/aur.txt
visual-studio-code-bin
google-chrome
spotify
```

## What setup runs

```bash
paru -S --needed --noconfirm <all packages>     # or yay, if paru isn't installed
```

## Installing an AUR helper first

Setup doesn't install the helper. Do it once by hand (both need `base-devel` and `git` from
`pacman.txt`):

```bash
git clone https://aur.archlinux.org/paru-bin.git /tmp/paru-bin
cd /tmp/paru-bin && makepkg -si
```

Or automate it with an `apps/` script (see [../apps/script.md](../apps/script.md)).
EndeavourOS ships `yay` already.

## Finding names

```bash
paru -Ss chrome          # or: yay -Ss chrome
pacman -Qqem             # AUR packages you have now: good starting list
```

Or search on https://aur.archlinux.org.

## Gotchas

- **AUR packages are user-submitted and not reviewed.** Every one runs a build script on your
  machine. Prefer `-bin` packages from known maintainers, and read the PKGBUILD for anything
  unfamiliar. See [../security.md](../security.md).
- **Skipped with `--no-sudo`**, because the helper needs sudo to install.
- **Only used on Arch.** On other distros the list is ignored with a warning.
- **Builds can take a long time** (e.g. browsers from source). Prefer `-bin` variants.

## Removing

Delete the line, then `paru -Rs <name>` (or `sudo pacman -Rs <name>`).
