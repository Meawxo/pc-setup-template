# Idea

Why this repo exists, what it should do, and what it deliberately doesn't do.
For *how to use it*, see the [README](../README.md).

## The problem

Setting up a new Linux PC by hand takes a day: installing programs one by one, digging old
configs out of backups, retyping aliases, remembering which tool came from which GitHub
project. Something is always forgotten, and every machine ends up a little different.

## The goal

**One repo that turns a fresh Linux install into *your* PC with one command**, and keeps
all your machines the same afterwards.

```bash
gh repo clone YOUR-USER/pc-setup ~/.setup && ~/.setup/setup install
```

## What it manages

| Part | Folder | Idea |
|---|---|---|
| **Packages** | `packages/` | Programs from the distro's package manager and Flathub, as plain lists |
| **Apps** | `apps/` | Programs from GitHub: download a release or build from source, pinned to a version |
| **Shell** | `shell/` | Your aliases and functions, for bash, zsh and fish |
| **Settings** | `settings/` | Config files from `$HOME`, captured from the old PC and linked on the new one |
| **Per-machine** | `hosts/` | The few files that must differ between machines |

## Principles

1. **One command, safe to repeat.** `./setup install` works on a fresh machine and on one
   that's already set up. Running it again only does what's missing.
2. **Nothing is lost.** Every file it replaces is backed up first. `--dry-run` shows the plan
   before anything changes.
3. **Git is the source of truth.** Settings are symlinked to the repo, so every change shows
   up in `git status`. Machines don't drift apart silently.
4. **Allowlist, not snapshot.** Only files you list explicitly are managed. Never "all of
   `~/.config`", because that's how secrets end up on GitHub.
5. **Pinned and verified.** Apps use exact versions and checksums. Nothing installs "whatever
   is on `main` today".
6. **Prefer boring sources.** Distro package, then Flathub, then GitHub release, then building
   from source, in that order.
7. **No root unless needed, and never silently.** Only system packages use `sudo`, after
   showing what will run as root and asking. Everything else goes into `$HOME` / `~/.local`.
8. **Failures are contained.** One broken app doesn't stop the rest, and the summary says
   exactly what failed.
9. **No guessing afterwards.** At the end it says what's still needed: new terminal,
   GNOME Shell restart, re-login or reboot, and why.

## Typical workflows

**New PC**: install Linux, log in to GitHub with `gh`, clone, `./setup install`, then do
what the final "To finish" list says (usually re-login or reboot).

**Changed a config**: it's a symlink, so the repo already has the change. Run `git commit`.

**New tool**: add a line to `packages/*.txt` or a file to `apps/`, run `./setup packages` / `./setup apps`, commit.

**Leaving an old PC**: list its settings in `settings/files.list`, `./setup capture`,
review `git diff`, commit and push.

## Not in scope (for now)

- **Windows / macOS.** Linux only (apt, dnf, pacman, zypper).
- **Storing secrets.** SSH keys, tokens and passwords stay out of the repo. Maybe encrypted
  later (age/sops).
- **Personal data.** Documents, photos and browser profiles belong in backups/sync, not here.
- **Full system config** (`/etc`, drivers, partitions). Only user-level setup plus packages.
- **Uninstalling.** Removing apps is manual (see [apps/README.md](apps/README.md)).

## Why not an existing tool?

[chezmoi](https://www.chezmoi.io/), [GNU Stow](https://www.gnu.org/software/stow/),
[yadm](https://yadm.io/), Ansible and Nix/home-manager all solve parts of this. This repo
stays a small bash project because:

- it covers packages **and** GitHub apps **and** settings in one place, with one command;
- there's nothing to install first: bash and git are on every distro;
- it's small enough to read in an evening and change without learning a new tool.

If it outgrows that, chezmoi (settings + templates + encryption) is the natural next step.

## Future ideas

See the list at the end of [development.md](development.md): CI with shellcheck and
container tests, encrypted secrets, GNOME/KDE settings via `dconf`, `./setup update`,
app uninstall.
