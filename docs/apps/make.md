# Method: `make` (Makefile projects)

Clones a project and runs `make`, then `make install` into `~/.local`.

## Example

```bash
# apps/fzy.sh
METHOD=make
REPO="https://github.com/jhawthorn/fzy.git"
REF="1.0"
NEEDS=(make cc)
```

## What setup runs

```bash
git clone <REPO> output/cache/<name>
git checkout --detach <REF>
make -j<cpu count>
make PREFIX=~/.local install
```

## Does the Makefile support `PREFIX`?

This method only works if the project's `install` target uses `PREFIX`. Check:

```bash
grep -n 'PREFIX' Makefile
```

| What you see | Do this |
|---|---|
| `PREFIX ?= /usr/local` or similar | works as is |
| `DESTDIR` but no `PREFIX` | use `script`: `make install DESTDIR="$PREFIX" PREFIX=` (check where files end up) |
| `./configure` script in the repo | it's autotools, so use `script` (below) |
| hard-coded `/usr/bin` | use `script` and copy the binary yourself |

## Example: autotools (`./configure`)

```bash
# apps/tmux.sh
METHOD=script
REPO="https://github.com/tmux/tmux.git"
REF="3.5a"
NEEDS=(make cc autoconf automake pkg-config bison)
build() {
  sh autogen.sh                    # only for git checkouts. Release tarballs ship ./configure
  ./configure --prefix="$PREFIX"
  make -j"$(nproc)"
  make install
}
```

## Requirements

`make` and a C compiler: `build-essential` (apt), `gcc make` (dnf/zypper), `base-devel`
(pacman), plus the project's `-dev` / `-devel` libraries. Its README lists them.

## Gotchas

- **Missing headers** (`fatal error: foo.h: No such file`): install the `-dev` package for that
  library through `packages/`.
- **Stale builds:** if a rebuild after changing `REF` fails oddly, delete `output/cache/<name>`.
