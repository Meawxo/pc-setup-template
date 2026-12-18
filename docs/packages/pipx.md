# pipx: Python command-line tools

**File:** `packages/pipx.txt` · **Root:** no · **Used when:** `pipx` exists

pipx installs each Python tool into its own environment and links the command into
`~/.local/bin`. It's the right way to install Python *programs* (not libraries) without breaking
system Python.

## Example

```
# packages/pipx.txt
httpie
ruff==0.8.4            # pin a version
yt-dlp
poetry
black[jupyter]         # extras work too
```

## What setup runs

For each entry that isn't installed yet:

```bash
pipx install <entry>
```

Already installed tools are skipped (checked with `pipx list --short`).

## Requirements

Add `pipx` to your distro list (`pipx` on apt/dnf/pacman/zypper).

## Finding names

The names are the same as on PyPI: https://pypi.org. To see what you have now:

```bash
pipx list --short
```

## Gotchas

- **Don't use `pip install --user` / `sudo pip install`.** On modern distros it's blocked
  (PEP 668). That's exactly why pipx exists.
- **Upgrading:** `pipx upgrade-all`. Setup only installs. Changing a pinned version in the list
  doesn't upgrade an installed tool: run `pipx install --force <entry>`.
- **Libraries** (requests, numpy) don't belong here. Put them in per-project virtualenvs.

## Removing

Delete the line, then `pipx uninstall <name>`.
