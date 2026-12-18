# App definition template. Files starting with "_" are ignored.
# Copy to apps/<name>.sh, fill in, then test with:  ./setup --dry-run apps <name>
# One guide per method, with examples: docs/apps/
#
# Everything installs into ~/.local (no root). Pick ONE METHOD:
#
#   release  download a prebuilt binary from GitHub Releases   (preferred: fast, no build deps)
#   make     git clone + make + make PREFIX=~/.local install
#   cmake    git clone + cmake build + cmake --install
#   cargo    git clone + cargo install --locked
#   go       git clone + go install
#   script   your own build() function (optionally after a git clone)
#
# Always pin a version (REF = tag or commit, never a branch) — see docs/security.md.

METHOD=release

# ── release ──
URL="https://github.com/OWNER/REPO/releases/download/v1.2.3/tool-v1.2.3-x86_64-unknown-linux-musl.tar.gz"
SHA256="paste-output-of-sha256sum-here"   # curl -fsSL "$URL" | sha256sum
BIN="tool"                                # binary name inside the archive -> ~/.local/bin/tool

# ── make / cmake / cargo / go / script ──
# REPO="https://github.com/OWNER/REPO.git"
# REF="v1.2.3"
# NEEDS=(cargo)            # commands that must exist first (install them via packages/)
# GO_PKG="./cmd/tool"      # go only, default "."

# ── script ──
# build() {
#   # Runs inside the cloned repo when REPO is set. $PREFIX = ~/.local
#   ./configure --prefix="$PREFIX"
#   make -j"$(nproc)" install
# }
