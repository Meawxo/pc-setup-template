# zypper: openSUSE Tumbleweed / Leap

**File:** `packages/zypper.txt` · **Root:** yes · **Used when:** `zypper` exists

## Example

```
# packages/zypper.txt
git
curl
htop
gh
gcc
make
fira-code-fonts
```

## What setup runs

```bash
sudo zypper --non-interactive install <all packages>
```

## Finding package names

```bash
zypper search ripgrep
zypper info ripgrep
zypper search --installed-only --userinstalled    # what you installed by hand (needs recent zypper)
```

Or search on https://software.opensuse.org.

## Gotchas

- **Patterns** (groups) use the `pattern:` prefix: `pattern:devel_basis`.
- **Packman** (codecs) and other extra repos aren't enabled by default. Add them with an `apps/`
  script or by hand first.
- **Tumbleweed vs Leap:** Leap has older versions, and some packages exist on only one of them.
- **Less tested:** this distro is supported, but it's tested less than Ubuntu.
  Try `./setup --dry-run packages` first.

## Removing

Delete the line, then `sudo zypper remove <name>`.
