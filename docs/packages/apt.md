# apt: Debian, Ubuntu, Mint, Pop!_OS

**File:** `packages/apt.txt` · **Root:** yes · **Used when:** `apt-get` exists

## Example

```
# packages/apt.txt
git
curl
htop
build-essential     # compilers for apps/ that build from source
fonts-firacode
gnome-tweaks
```

## What setup runs

```bash
sudo apt-get update
sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y <all packages>
```

`DEBIAN_FRONTEND=noninteractive` prevents installer questions from blocking the run.
Packages that are already installed are skipped by apt itself.

## Finding package names

```bash
apt search ripgrep          # search
apt show ripgrep            # details + version
dpkg -l | grep ripgrep      # is it installed?
apt-mark showmanual         # everything you installed by hand: good starting list
```

Or search on https://packages.ubuntu.com / https://packages.debian.org.

## Gotchas

- **One wrong name fails the whole list.** apt installs all or nothing. If a name doesn't exist
  on this release, nothing from the list gets installed. Check with `apt show <name>`.
- **Names differ from other distros:** `fd-find` (binary `fdfind`), `bat` (binary `batcat` on
  older releases), `build-essential` instead of `base-devel`.
- **Ubuntu vs Debian:** some packages exist on only one of them. If you use both, keep the list
  to packages they share, or move the rest to Flatpak.
- **Extra repositories (PPAs, vendor repos):** not managed by the list. Add them with an
  `apps/` script (`METHOD=script`) or by hand before running setup.
- **Snaps in disguise:** on Ubuntu, `apt install firefox` / `chromium` installs the snap.
  List them in [snap.md](snap.md) or [flatpak.md](flatpak.md) instead, so it's clear.

## Removing

Delete the line, then `sudo apt remove <name>`. Setup never uninstalls anything.
