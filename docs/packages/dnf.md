# dnf: Fedora, RHEL, Rocky, Alma

**File:** `packages/dnf.txt` · **Root:** yes · **Used when:** `dnf` exists (and `apt-get` doesn't)

## Example

```
# packages/dnf.txt
git
curl
htop
gcc
make
fira-code-fonts
gnome-tweaks
```

## What setup runs

```bash
sudo dnf install -y <all packages>
```

Already installed packages are skipped by dnf.

## Finding package names

```bash
dnf search ripgrep
dnf info ripgrep
dnf repoquery --userinstalled   # what you installed by hand: good starting list
```

Or search on https://packages.fedoraproject.org.

## Gotchas

- **A missing name fails the whole transaction.** Check names with `dnf info <name>`.
- **Groups** (like `@development-tools`) work in the list too: `@development-tools`.
- **RPM Fusion** (codecs, Steam, NVIDIA): not enabled by default. Enable it once with an
  `apps/` script (`METHOD=script`) or by hand, then list the packages here.
- **Names differ:** `fd-find`, `gcc-c++` (not `g++`), `-devel` suffix instead of `-dev`.
- **Reboot detection:** setup uses `dnf needs-restarting -r` to tell you if a reboot is needed
  (see [../running.md](../running.md)). On new Fedora this needs the dnf plugins package.

## Removing

Delete the line, then `sudo dnf remove <name>`.
