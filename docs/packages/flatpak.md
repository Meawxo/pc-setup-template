# Flatpak: desktop apps from Flathub

**File:** `packages/flatpak.txt` · **Root:** no (installed `--user`) · **Used when:** `flatpak` exists

## Example

```
# packages/flatpak.txt
org.mozilla.firefox
org.telegram.desktop
com.spotify.Client
com.obsproject.Studio
md.obsidian.Obsidian
com.github.tchx84.Flatseal       # manage Flatpak permissions
```

Entries are **app IDs**, not plain names.

## What setup runs

```bash
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user -y --noninteractive flathub <all apps>
```

Flathub is added automatically. Apps are installed for your user only, so no sudo is needed.

## Finding app IDs

```bash
flatpak search obsidian
flatpak list --app --columns=application     # what you have now: good starting list
```

Or browse https://flathub.org. The ID is at the end of the app page's URL.

## Requirements

`flatpak` must be installed. Add it to your distro list (`flatpak` on apt/dnf/pacman/zypper).
On Ubuntu, `gnome-software-plugin-flatpak` adds Flatpak apps to the Software app too.

## Gotchas

- **First Flatpak on a machine:** new apps only appear in the app menu after you log out and
  back in. Setup detects this and tells you (see [../running.md](../running.md)).
- **Permissions:** Flatpak apps are sandboxed. If an app can't see a folder, use Flatseal.
- **Updates** aren't done by setup. Run `flatpak update`, or let GNOME Software do it.
- **System vs user:** apps you installed system-wide before are a separate install. Setup only
  manages `--user` ones.

## Removing

Delete the line, then `flatpak uninstall --user <app-id>`.
