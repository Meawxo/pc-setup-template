# Method: `go` (Go, from git)

Clones a Go project at a fixed tag or commit and installs it with `go install`.

> Has the project a public `go install path@version`? Then [`packages/go.txt`](../packages/go.md)
> is simpler. Does it ship binaries? Then [`release`](release.md) needs no Go at all.
> Use this method for private repos or specific commits.

## Example: main package at the repo root

```bash
# apps/glow.sh
METHOD=go
REPO="https://github.com/charmbracelet/glow.git"
REF="v2.0.0"
NEEDS=(go)
```

## Example: main package in a subfolder

```bash
# apps/lazydocker.sh
METHOD=go
REPO="https://github.com/jesseduffield/lazydocker.git"
REF="v0.24.1"
GO_PKG="."              # the folder with package main. Often "./cmd/<name>"
NEEDS=(go)
```

## What setup runs

```bash
git clone <REPO> output/cache/<name>
git checkout --detach <REF>
GOBIN=~/.local/bin go install <GO_PKG>
```

## Fields

| Field | Meaning |
|---|---|
| `REPO`, `REF` | git URL and tag/commit |
| `GO_PKG` | package to install, relative to the repo. Default `.` Use `./...` to install every command in the repo |

## Requirements

`go`: `golang` (apt/dnf/zypper) or `go` (pacman), or https://go.dev/dl for the newest version.
Recent projects often need a newer Go than the distro has. The build error says which version.

## Gotchas

- **Build flags / version info:** some projects set the version with `-ldflags`. If that
  matters, use `script`: `go build -ldflags "-X main.version=$REF" -o "$PREFIX/bin/tool" .`
- **CGO:** projects using C libraries need a C compiler and the `-dev` packages.
