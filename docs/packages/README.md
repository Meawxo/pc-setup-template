# Packages

Everything in `packages/*.txt` is installed by `./setup packages` (and by `./setup install`).
Every list uses the same format: **one entry per line, `#` starts a comment, blank lines are ignored**.

## All supported types

| Type | File | Root? | Distros | Guide |
|---|---|---|---|---|
| apt | `packages/apt.txt` | yes | Debian, Ubuntu, Mint, Pop!_OS | [apt.md](apt.md) |
| dnf | `packages/dnf.txt` | yes | Fedora, RHEL-likes | [dnf.md](dnf.md) |
| pacman | `packages/pacman.txt` | yes | Arch, Manjaro, EndeavourOS | [pacman.md](pacman.md) |
| zypper | `packages/zypper.txt` | yes | openSUSE | [zypper.md](zypper.md) |
| Flatpak | `packages/flatpak.txt` | no (per-user) | any | [flatpak.md](flatpak.md) |
| Snap | `packages/snap.txt` | yes | mainly Ubuntu | [snap.md](snap.md) |
| AUR | `packages/aur.txt` | helper asks | Arch only | [aur.md](aur.md) |
| pipx (Python tools) | `packages/pipx.txt` | no | any | [pipx.md](pipx.md) |
| cargo (Rust tools from crates.io) | `packages/cargo.txt` | no | any | [cargo.md](cargo.md) |
| npm (Node tools) | `packages/npm.txt` | no | any | [npm.md](npm.md) |
| go (Go tools) | `packages/go.txt` | no | any | [go.md](go.md) |

Only the list for **this machine's** package manager is used (apt *or* dnf *or* …).
Flatpak, Snap, pipx, cargo, npm and go lists are used on every distro, as long as the tool is installed.

Programs that aren't in any of these (GitHub releases, AppImages, source builds) go in `apps/`
instead. See [../apps/README.md](../apps/README.md).

## Which one should I use?

1. **Distro package** (apt/dnf/pacman/zypper): first choice. Reviewed, signed, updated with the system.
2. **Flatpak**: desktop apps that are old or missing in your distro. Sandboxed, same on every distro.
3. **Language tool lists** (pipx/cargo/npm/go): command-line tools from those ecosystems,
   when the distro version is too old.
4. **Snap / AUR**: when the app is only published there.
5. **`apps/`**: everything else.

## Order

`./setup packages` runs in this order: distro packages, then snaps, flatpaks, AUR, pipx, cargo,
npm, go. So you can install `pipx`, `cargo`, `npm`, `golang`, `flatpak` or `snapd` through the
distro list, and the tool lists can use them in the same run.

## Root

Only distro packages and snaps need root. Setup lists them all, then asks for sudo **once**.
If you say no, or use `--no-sudo`, those are skipped and everything per-user still installs.
See [../running.md](../running.md#root-access-sudo).

## Missing tools

If a list has entries but its tool isn't installed (no `flatpak`, `snap`, `pipx`, …), setup
prints a warning and skips that list. It doesn't fail. Add the tool to your distro list.
