# go: Go tools

**File:** `packages/go.txt` · **Root:** no · **Used when:** `go` exists

## Example

```
# packages/go.txt
github.com/jesseduffield/lazygit@v0.44.1
github.com/junegunn/fzf@v0.57.0
golang.org/x/tools/gopls@latest
mvdan.cc/sh/v3/cmd/shfmt@v3.10.0
```

Each entry is **`<package path>@<version>`**. The version is required; use `@latest` if you
really don't care. Entries without `@` are rejected with a warning.

## What setup runs

For each entry:

```bash
GOBIN=~/.local/bin go install <package>@<version>
```

## Requirements

`go` must be installed (`golang` on apt/dnf/zypper, `go` on pacman), or from https://go.dev/dl
for the newest version.

## Finding the package path

It's usually on the project's README under "Install", as `go install <path>@latest`. The path
is often the repo URL, sometimes with `/cmd/<name>` at the end.

## This list vs. `apps/` with `METHOD=go`

| Use | When |
|---|---|
| `packages/go.txt` | there's a public `go install` path. Simplest |
| [`apps/` METHOD=go](../apps/go.md) | private repo, or you need to build from a specific commit |
| [`apps/` METHOD=release](../apps/release.md) | the project ships prebuilt binaries. No Go needed |

## Removing

Delete the line, then `rm ~/.local/bin/<binary>`.
