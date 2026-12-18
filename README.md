# pc-setup

A template for **your own** Linux setup: packages, apps, shell aliases and settings in one
repo, so a new machine is ready in one command.

> **Linux only.** Tested on Ubuntu. Should work on Debian, Fedora, Arch and openSUSE
> (apt / dnf / pacman / zypper). Supports bash, zsh and fish.
>
> Use at your own risk. Read the scripts before running them and try `--dry-run` first.

## Make it yours

1. Click **Use this template** → **Create a new repository**. Name it e.g. `pc-setup`.
   **Make it private.** Your settings and app list are personal, and a private repo is the
   safest place for them (see [docs/security.md](docs/security.md)).
2. Clone it and replace `YOUR-USER` with your GitHub name:
   ```bash
   gh repo clone <you>/pc-setup && cd pc-setup
   grep -rl YOUR-USER . --exclude-dir=.git | xargs sed -i "s/YOUR-USER/<you>/g"
   ```
3. Fill it in. Every list has commented examples, and every type has its own guide:
   - `packages/*.txt`: what to install, see [docs/packages/](docs/packages/README.md)
   - `apps/`: GitHub releases, AppImages, source builds, see [docs/apps/](docs/apps/README.md)
   - `shell/`: your aliases, see [docs/shell.md](docs/shell.md)
   - `settings/files.list`: your config files, see [docs/settings.md](docs/settings.md)
4. Try it: `./setup --dry-run install`, then `./setup install`. Commit and push.

### Getting updates from this template

Your copy doesn't update by itself. To pull in improvements later:

```bash
git remote add template https://github.com/LyllKytten/pc-setup-template.git   # once
git fetch template
git merge template/main --allow-unrelated-histories   # --allow-... is only needed the first time
```

Conflicts usually only show up in the example lists you've edited. Keep your version of those.

## Quick start

**New machine, private repo** (recommended). The curl one-liner can't read a private repo,
so log in with `gh` first:

```bash
sudo apt install -y gh git            # or: sudo dnf install gh git / sudo pacman -S github-cli git
gh auth login                         # log in with the browser
gh auth setup-git                     # lets ./setup clone your other private repos too
gh repo clone <you>/pc-setup ~/.setup
~/.setup/setup install
```

**New machine, public repo** (installs git, clones to `~/.setup`, runs everything):

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/<you>/pc-setup/main/bootstrap.sh)
```

**Machine that already has the repo:**

```bash
./setup --dry-run install   # see what would happen
./setup install             # do it
./setup doctor              # check the result
```

**Moving from an old PC:** on the old machine, list your settings in
`settings/files.list`, run `./setup capture`, review with `git diff`, commit and push.
Then set up the new machine as shown above. Full guide: [docs/settings.md](docs/settings.md).

## Commands

| Command | What it does |
|---|---|
| `./setup install` | Everything below, in order: packages, apps, shell, settings |
| `./setup packages` | Install everything in `packages/`: distro packages, Flatpak, Snap, AUR, pipx, cargo, npm, go |
| `./setup apps [name...]` | Download/build apps from `apps/` (all, or just the ones named) |
| `./setup shell` | Hook the aliases in `shell/` into bash, zsh and fish |
| `./setup settings` | Symlink the settings stored in the repo into `$HOME` |
| `./setup capture` | Copy settings from **this** machine into the repo |
| `./setup diff` | Show where this machine differs from the repo |
| `./setup doctor` | Check the machine: distro, desktop, sudo, pending reboot, PATH, what's set up |

| Option | Meaning |
|---|---|
| `-n`, `--dry-run` | Print what would happen, change nothing |
| `-y`, `--yes` | Don't ask for confirmation (sudo may still ask for your password) |
| `--no-sudo` | Skip everything that needs root (system packages), e.g. on a machine where you aren't admin |

## What to expect when it runs

- **Sudo is explained first.** Only system packages need root. Before using sudo it lists
  what will run as root and asks. Your password is asked **once**, at the start of `install`,
  and kept valid while long builds run. Say no, or use `--no-sudo`, and those steps are skipped.
- **Nothing is lost.** Any file that gets replaced is first copied to `~/.setup-backup/<date>/`.
- **Safe to re-run.** Anything already done is skipped.
- **You're told what's left to do.** At the end it checks what changed and tells you
  exactly what's needed, strongest first:
  ```
  ==> To finish, you need to:
    REBOOT    Reboot: system updates need a reboot (linux-image-...)
    RE-LOGIN  Log out and back in: you were added to group(s) 'docker' ...
    GNOME     GNOME extensions changed. Restart GNOME Shell: Alt+F2, type r, Enter (X11 only) ...
    TERMINAL  Open a new terminal (or run: exec $SHELL) to load the aliases
    (one reboot covers everything above)
  ```
- Full details: [docs/running.md](docs/running.md). The log is in `output/setup.log`.

## Layout

```
setup                 # the CLI (start here)
bootstrap.sh          # one-liner entry point for a fresh machine (public repo only)
packages/             # what to install, one per line (*.txt)
  apt dnf pacman zypper  #   distro packages (only this machine's one is used)
  flatpak snap aur       #   app stores
  pipx cargo npm go      #   language tools, per-user
apps/                 # one file per app: GitHub release, AppImage or source build
  _template.sh        #   copy this (files starting with _ are ignored)
shell/
  sh/                 # aliases/functions for bash + zsh
  fish/               # the same for fish
settings/
  files.list          # ALLOWLIST of $HOME paths to manage
  home/               # stored copies, same layout as $HOME
hosts/<hostname>/     # per-machine overrides (hosts/<hostname>/home/...)
lib/                  # internals: you shouldn't need to edit these
docs/                 # guides
output/               # logs + build cache (git-ignored)
```

> Settings and shell hooks point to wherever the repo lives. If you move the folder,
> run `./setup shell` and `./setup settings` again to update the links.

## Docs

- [docs/idea.md](docs/idea.md): why this exists, goals, principles, what's out of scope
- [docs/running.md](docs/running.md): sudo, backups, and what to do after a run (re-login, reboot, GNOME)
- [docs/packages/](docs/packages/README.md): every package type (apt, dnf, pacman, zypper, Flatpak, Snap, AUR, pipx, cargo, npm, go), one guide each
- [docs/apps/](docs/apps/README.md): every app method (release, AppImage, cargo, go, make, cmake, script, private repos), one guide each
- [docs/settings.md](docs/settings.md): capturing and applying settings, per-machine overrides
- [docs/shell.md](docs/shell.md): aliases for bash, zsh and fish
- [docs/security.md](docs/security.md): secrets, pinning versions, **read before making the repo public**
- [docs/development.md](docs/development.md): how it works, testing, adding commands

## License

[MIT](LICENSE). Use it, change it, share it.
