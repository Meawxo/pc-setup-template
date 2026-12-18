# pacman: Arch, Manjaro, EndeavourOS

**File:** `packages/pacman.txt` · **Root:** yes · **Used when:** `pacman` exists

## Example

```
# packages/pacman.txt
git
curl
htop
base-devel          # needed for AUR packages and source builds
github-cli          # gh
ttf-fira-code
```

## What setup runs

```bash
sudo pacman -S --needed --noconfirm <all packages>
```

`--needed` skips packages that are already up to date.

## Finding package names

```bash
pacman -Ss ripgrep      # search
pacman -Si ripgrep      # details
pacman -Qe              # explicitly installed packages: good starting list
pacman -Qqen            # same, names only, official repos only (AUR ones listed by -Qqem)
```

Or search on https://archlinux.org/packages.

## Gotchas

- **Partial upgrades:** pacman installs the newest package versions. If your system hasn't been
  updated in a while, run `sudo pacman -Syu` first to avoid library mismatches.
- **Package groups** (like `base-devel`, `gnome`) work in the list.
- **AUR packages don't go here.** Put them in `aur.txt`, see [aur.md](aur.md).
- **Names differ:** `github-cli` (not `gh`), `fd`, `base-devel` instead of `build-essential`.
- **Kernel updates:** after a kernel update setup tells you to reboot, because the running
  kernel's modules are gone (see [../running.md](../running.md)).

## Removing

Delete the line, then `sudo pacman -Rs <name>`.
