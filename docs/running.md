# What happens when you run it

## Root access (sudo)

Only **system packages** (`packages/<distro>.txt`) need root. Apps go into `~/.local`, settings
and shell hooks into `$HOME`, flatpaks are installed `--user`, and none of these use sudo.

When root is needed:

1. It lists **exactly what will run as root**:
   ```
   ==> These steps need root (sudo):
       - install 4 apt packages: git curl unzip gh
   Allow sudo for this? [y/N]
   ```
2. If you say yes, sudo asks for your password **once**. `./setup install` asks at the very
   start, so you can walk away during the long part.
3. A background helper keeps the sudo session valid while apps build (sudo normally forgets
   after about 15 minutes), and stops when setup ends.

| Situation | What happens |
|---|---|
| You answer **no** | Root steps are skipped. The rest (apps, shell, settings) still runs |
| `--no-sudo` | Same, without asking. Use it on machines where you aren't admin |
| Your user isn't in `sudo`/`wheel` | It warns that sudo will probably fail before asking |
| `sudo` isn't installed | Root steps are skipped with a warning |
| `--yes` | Skips the "Allow sudo?" question. sudo itself may still ask for the password |
| `--dry-run` | Prints what would run as root and asks for nothing |
| Running as root | Works, but warns that files go to root's `$HOME`, not yours |

Check your situation with `./setup doctor` (the "Root access" section).

The repo **never changes sudo rules** (`/etc/sudoers`) and never stores your password.
If you want password-less sudo for package installs, set it up yourself with `sudo visudo`.
That's a security trade-off, so it's not done automatically.

## Backups

Before any file in `$HOME` is replaced (rc files, settings), it's copied to
`~/.setup-backup/<date-time>/`, keeping the same path. To undo, copy it back:

```bash
cp -a ~/.setup-backup/20261218-181207/.bashrc ~/.bashrc
```

Old backups are never deleted automatically. Clean them up yourself now and then.

## What to do after a run

Some changes only take effect after you do something: open a new terminal, log out, reboot.
After `install`, `packages`, `apps`, `shell` and `settings`, setup checks what changed and
prints a list, strongest first:

| Level | Meaning | Covers |
|---|---|---|
| **REBOOT** | Restart the computer | everything below |
| **RE-LOGIN** | Log out and back in | GNOME, TERMINAL |
| **GNOME** | Restart GNOME Shell (X11 only: `Alt+F2`, `r`, `Enter`) | |
| **TERMINAL** | Open a new terminal, or `exec $SHELL` | |
| **APPS** | Restart the affected apps | |

If nothing is printed, nothing else is needed.

### What it detects

| Change | Detected by | Tells you to |
|---|---|---|
| Kernel / core updates | `/var/run/reboot-required` (Debian/Ubuntu), `dnf needs-restarting -r` (Fedora), running kernel's modules gone (Arch & others) | reboot |
| Added to a group (e.g. `docker`, `libvirt`) | groups in the user database vs. groups of your current session | re-login |
| Login shell changed (`chsh`) | `/etc/passwd` before vs. after | re-login |
| GNOME extensions added/removed | extension folders before vs. after | **X11**: restart GNOME Shell. **Wayland**: re-login (Wayland can't restart the shell) |
| First Flatpak app, session unaware of Flatpak | `XDG_DATA_DIRS` has no flatpak exports | re-login (to see apps in the menu) |
| Autostart entries | `~/.config/autostart` before vs. after | re-login |
| Fonts | font folders before vs. after | font cache is refreshed automatically, then restart apps |
| systemd user units | `~/.config/systemd/user` before vs. after | reloaded automatically, then enable new units |
| Shell aliases hooked in | `./setup shell` changed an rc file | new terminal |
| `~/.local/bin` not in PATH | current `PATH` | new terminal |
| Login-time files: `.profile`, `.xprofile`, `environment.d`, … | `./setup settings` linked them | re-login |
| Desktop settings: GTK, `monitors.xml`, KDE/Plasma, i3/sway/Hyprland, autostart | `./setup settings` linked them | re-login |
| Other app configs in `~/.config/<app>` | `./setup settings` linked them | restart that app |

Your session type and desktop come from `XDG_SESSION_TYPE` (x11 / wayland) and
`XDG_CURRENT_DESKTOP`. `./setup doctor` shows both, plus anything still pending (reboot, new
groups) from earlier runs.

### Limits

- The detection is a best guess. A package can still need something it doesn't know about.
  If something doesn't work right after a run, logging out and back in is the usual fix.
- Detection runs on the machine itself. Over SSH there's no desktop session, so GNOME/X11 hints
  fall back to "re-login".
- `--dry-run` skips the detection, because nothing changed.
