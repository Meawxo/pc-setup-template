# cargo: Rust tools from crates.io

**File:** `packages/cargo.txt` · **Root:** no · **Used when:** `cargo` exists

## Example

```
# packages/cargo.txt
bat
fd-find          # crate name; the binary is "fd"
eza
zoxide
du-dust
```

Entries are **crate names** from https://crates.io (the crate name can differ from the
command's name).

## What setup runs

```bash
cargo install --locked --root ~/.local <all crates>
```

Binaries go into `~/.local/bin`. cargo skips crates that are already installed at the latest version.
`--locked` uses the exact dependency versions the author tested.

## Requirements

`cargo` must be installed: `cargo` from your distro list, or rustup (https://rustup.rs) for a
newer Rust. Many crates also need a C compiler (`build-essential` / `base-devel` / `gcc`).

## This list vs. `apps/` with `METHOD=cargo`

| Use | When |
|---|---|
| `packages/cargo.txt` | the tool is published on crates.io. Simplest |
| [`apps/` METHOD=cargo](../apps/cargo.md) | it's only on GitHub, you need a specific commit, or the repo is private |
| [`apps/` METHOD=release](../apps/release.md) | the project ships prebuilt binaries. Much faster than compiling |

## Gotchas

- **Compiling takes time:** a few minutes per tool. If the project publishes Linux binaries,
  [release](../apps/release.md) is faster.
- **Versions aren't pinned.** To pin one, use `cargo install` by hand or `apps/` with a fixed `REF`.
- **Upgrading:** re-running setup upgrades crates that have newer versions.

## Removing

Delete the line, then `cargo uninstall --root ~/.local <crate>`.
