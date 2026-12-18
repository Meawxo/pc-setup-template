# Snap: Ubuntu's app store

**File:** `packages/snap.txt` · **Root:** yes · **Used when:** `snap` exists

## Example

```
# packages/snap.txt
spotify
code --classic          # flags go after the name
nvim --classic
postman
```

## What setup runs

For each line, if the snap isn't installed yet:

```bash
sudo snap install <name> [flags]
```

Already installed snaps are skipped (setup checks `snap list <name>`).

## Finding names

```bash
snap find vscode
snap info code          # shows if it needs --classic
snap list               # what you have now
```

Or browse https://snapcraft.io.

## Flags

| Flag | When |
|---|---|
| `--classic` | the snap needs full system access (most dev tools: `code`, `nvim`, `go`). `snap info` says so |
| `--edge` / `--beta` / `--candidate` | a pre-release channel |
| `--channel=1.2/stable` | a specific version track |

## Requirements

`snapd` must be installed. It is by default on Ubuntu. On other distros add `snapd` to your
list, but most people there use [Flatpak](flatpak.md) instead.

## Gotchas

- **Snap or Flatpak?** If an app exists in both, pick one and stay with it. Flatpak works the
  same on every distro, Snap is mainly for Ubuntu.
- **Needs root**, so it's skipped with `--no-sudo`.
- **Auto-updates:** snaps update themselves in the background. Setup doesn't pin versions.

## Removing

Delete the line, then `sudo snap remove <name>`.
