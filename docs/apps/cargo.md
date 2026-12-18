# Method: `cargo` (Rust, from git)

Clones a Rust project at a fixed tag or commit and installs it with `cargo install`.

> Is the tool on crates.io? Then [`packages/cargo.txt`](../packages/cargo.md) is simpler.
> Does it ship Linux binaries? Then [`release`](release.md) is much faster.
> Use this method for GitHub-only projects, specific commits, or private repos.

## Example

```bash
# apps/hexyl.sh
METHOD=cargo
REPO="https://github.com/sharkdp/hexyl.git"
REF="v0.16.0"
NEEDS=(cargo)
```

## Example: workspace with several crates

If the repo is a workspace, point cargo at the right crate with `script`:

```bash
# apps/mytool.sh
METHOD=script
REPO="https://github.com/OWNER/REPO.git"
REF="v1.0.0"
NEEDS=(cargo)
build() {
  cargo install --locked --path crates/mytool-cli --root "$PREFIX"
}
```

## What setup runs

```bash
git clone <REPO> output/cache/<name>      # or fetch, if already cloned
git checkout --detach <REF>
cargo install --locked --path . --root ~/.local
```

Binaries go to `~/.local/bin`.

## Requirements

- `cargo`: `cargo` from your distro, or rustup (https://rustup.rs) for a newer Rust.
- A C compiler for most crates: `build-essential` / `base-devel` / `gcc`.
- Some crates need system libraries (`libssl-dev`, `pkg-config`). The build error says which.

## Gotchas

- **`--locked` fails** if the project's `Cargo.lock` is out of date. That's a project bug.
  Use `script` with `cargo install --path . --root "$PREFIX"` (without `--locked`).
- **Old Rust:** distro Rust can be too old for new projects. Use rustup.
- **Rebuilds** reuse the cached clone in `output/cache/<name>`.
