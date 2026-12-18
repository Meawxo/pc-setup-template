# Settings

Settings are config files from your home folder (`~/.gitconfig`, `~/.config/nvim`, …).
The repo stores a copy, and every machine gets a **symlink** to that copy.

## How it works

```
settings/files.list        .gitconfig              <- you list what to manage
settings/home/.gitconfig   (the stored copy)       <- ./setup capture puts it here
~/.gitconfig  ->  <repo>/settings/home/.gitconfig  <- ./setup settings links it
```

Because `~/.gitconfig` is a symlink, editing it edits the repo file. `git status` then
shows the change and you commit it. Nothing drifts silently.

## Moving from an old machine

On the **old** machine:

1. Clone this repo.
2. Add the paths you want to `settings/files.list` (relative to `$HOME`, files or folders):
   ```
   .gitconfig
   .config/fish/config.fish
   .config/nvim
   ```
3. `./setup capture` copies them into `settings/home/` and warns if anything looks like a secret.
4. **Review**: `git status` and `git diff`. Remove anything private (see [security.md](security.md)).
5. Commit and push.

On the **new** machine, set up the repo as in the README's Quick start, or run `./setup settings`
if the repo is already there. Existing files are backed up to `~/.setup-backup/<date>/` before they are replaced.

> Why not a separate `scripts-output/` folder? The git diff already *is* the review step,
> so the capture goes straight into the repo and you check it with `git diff` before committing.

## Per-machine differences

If one machine needs a different version of a file (different monitor setup, work git email…),
put it under `hosts/<hostname>/home/<same path>`:

```
settings/home/.gitconfig                 # default
hosts/work-laptop/home/.gitconfig        # used only on the machine named "work-laptop"
```

Get the host name with `uname -n`. The override is used instead of the default, not merged with it.

For small differences in tools that support includes, an include file is easier than a full copy:
```ini
# settings/home/.gitconfig
[include]
    path = ~/.gitconfig.local     # not managed, different on each machine
```

## Checking state

- `./setup diff` lists files that exist only on the machine or only in the repo, and shows
  content differences for files that aren't linked.
- `./setup doctor` shows how many listed settings are linked.

## What NOT to manage this way

| Thing | Why | Instead |
|---|---|---|
| `~/.ssh`, `~/.gnupg`, `~/.config/gh` | private keys / tokens | copy by hand, or encrypt (see security.md) |
| Browser profiles | huge, contain logins and cookies | browser sync |
| Whole `~/.config` | full of caches, state and secrets | list individual apps |
| GNOME / KDE settings | stored in a database, not files | `dconf dump / > gnome.ini`, restore with `dconf load / < gnome.ini` (could become a `script` step later) |
| Files that apps rewrite all the time | constant noise in git | leave them out |

## When changes take effect

After linking, setup tells you what's needed for each file. Login files (`.profile`,
`environment.d`) and desktop settings (GTK, `monitors.xml`, KDE, i3/sway/Hyprland) need a
re-login. Shell files need a new terminal. Other `~/.config/<app>` folders need that app restarted.
See [running.md](running.md#what-to-do-after-a-run).

## Gotchas

**Moving the repo** breaks the symlinks, because they point to the repo's old location. Run
`./setup settings` (and `./setup shell`) again from the new location to fix them.

Some apps replace a symlink with a normal file when they save. If `./setup doctor` shows a
file as "not linked" after you used the app, run `./setup capture` again, then `./setup settings`.
