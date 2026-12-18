# Method: `cmake` (CMake projects)

Clones a project, builds it with CMake in Release mode, and installs it into `~/.local`.

## Example

```bash
# apps/neovim.sh
METHOD=cmake
REPO="https://github.com/neovim/neovim.git"
REF="v0.10.3"
NEEDS=(cmake make cc gettext)
```

## What setup runs

```bash
git clone <REPO> output/cache/<name>
git checkout --detach <REF>
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=~/.local
cmake --build build -j<cpu count>
cmake --install build
```

## Example: extra CMake options

Use `script` to pass project options:

```bash
# apps/mytool.sh
METHOD=script
REPO="https://github.com/OWNER/REPO.git"
REF="v2.1.0"
NEEDS=(cmake ninja c++)
build() {
  cmake -S . -B build -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DBUILD_TESTING=OFF -DWITH_GUI=ON
  cmake --build build
  cmake --install build
}
```

## Requirements

`cmake`, a C/C++ compiler (`build-essential` / `base-devel` / `gcc gcc-c++`), and the project's
libraries. Optionally `ninja` (`ninja-build` on apt/dnf) for faster builds.

## Gotchas

- **Missing package error** (`Could NOT find Foo`): install the `-dev` / `-devel` package for Foo.
- **Git submodules:** if the project uses them, use `script` and run
  `git submodule update --init --recursive` first in `build()`.
- **Old CMake:** distro CMake can be too old. Use `pipx install cmake` (see
  [../packages/pipx.md](../packages/pipx.md)) for a newer one.
- **Stale cache:** if a rebuild fails after changing `REF`, delete `output/cache/<name>/build`.
