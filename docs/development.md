# Development

## How it works

`./setup` is a small bash CLI. It loads everything in `lib/` and dispatches to a
`cmd_<name>` function:

| File | Contains |
|---|---|
| `lib/common.sh` | logging, `run` (dry-run aware), `backup_path`, `link_path`, distro detection |
| `lib/sudo.sh` | `sudo_begin` (explain + ask + keep-alive), `sudo_end` |
| `lib/actions.sh` | follow-up detection: `action`, `actions_begin/detect/report`, `reboot_required` |
| `lib/packages.sh` | `cmd_packages` |
| `lib/apps.sh` | `cmd_apps`, which loops over `apps/*.sh` |
| `lib/install-app.sh` | installs ONE app, run as a separate process |
| `lib/shell.sh` | `cmd_shell` |
| `lib/settings.sh` | `cmd_settings`, `cmd_capture`, `cmd_diff`, secret scan |
| `lib/doctor.sh` | `cmd_doctor` |

Design rules. Keep them when changing things:

- **Idempotent.** Every command can run any number of times. Check before changing anything.
- **Back up before replacing.** Use `link_path` / `backup_path`, never a bare `rm`.
- **Every change goes through `run`**, so `--dry-run` stays truthful.
- **Isolated failures.** `install` runs each step, and `apps` runs each app, in its own process,
  so one failure doesn't stop everything and the summary shows what broke.
- **No root for user files.** Only package installs use root. Call `sudo_begin "<reason>"`
  first (it explains, asks, and returns 1 if root isn't available), then `as_root <cmd>`.
- **Tell the user what's left.** If a change needs a new terminal, re-login or reboot, call
  `action <reboot|relogin|gnome-restart|terminal|apps> "<message>"`. For changes you can't
  report directly, add a line to `state_snapshot` in `lib/actions.sh` and a check in
  `actions_detect`. The before/after comparison then catches it.

Process layout: the top-level `./setup` takes the "before" snapshot and prints the follow-up
report on exit, even on failure. `install` runs each step as a child (`SETUP_CHILD=1`) that
only appends to `output/actions`. The sudo session is shared through `SUDO_READY`.

## Adding a command

1. Create `lib/foo.sh` with a `cmd_foo` function.
2. Add `foo` to the `source` loop and the `case` in `./setup`, plus a line in `usage`.
3. If it should be part of `install`, add it to the step list in `cmd_install`.
   If it changes the system, add it to the `actions_begin` case in `./setup` too.
4. Document it in the README command table.

## Testing

Never test on your real `$HOME` first. Options, from fastest to safest:

**Dry run:**
```bash
./setup --dry-run install
```

**Fake HOME** (good for shell, settings and apps; `--no-sudo` keeps it away from real packages):
```bash
export HOME=$(mktemp -d); ./setup --yes --no-sudo install; ./setup doctor
```
To test the follow-up messages, fake the session: `XDG_SESSION_TYPE=wayland XDG_CURRENT_DESKTOP=GNOME ./setup ...`

**Container** (closest to a fresh machine):
```bash
docker run --rm -it -v "$PWD":/repo:ro ubuntu:24.04 bash -c '
  apt-get update -qq && apt-get install -y -qq sudo git >/dev/null
  useradd -m -G sudo t && echo "t ALL=(ALL) NOPASSWD:ALL" >/etc/sudoers.d/t
  cp -r /repo /home/t/setup && chown -R t /home/t/setup
  su - t -c "cd setup && ./setup --yes install && ./setup doctor"'
```
Swap in `fedora`, `archlinux` etc. to test other distros.

**Lint:**
```bash
shellcheck -x setup bootstrap.sh lib/*.sh shell/sh/*.sh   # sudo apt install shellcheck
fish -n shell/fish/*.fish
```

## Ideas / not done yet

- GitHub Actions: shellcheck + container test on every push.
- Encrypted secrets (age/sops).
- GNOME/KDE settings via `dconf dump/load` (would also report GNOME follow-ups).
- Optional auto-reboot / auto-logout prompt at the end of `install`.
- `./setup update` (git pull + re-run).
- Uninstall for apps (track installed files).
