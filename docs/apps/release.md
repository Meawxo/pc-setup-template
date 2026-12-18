# Method: `release` (prebuilt binaries)

Downloads a file from a project's GitHub Releases page, checks its checksum, and installs one
binary into `~/.local/bin`. **The fastest and simplest method.** Use it whenever a project
publishes Linux builds.

## Example: `.tar.gz` archive

```bash
# apps/ripgrep.sh
METHOD=release
URL="https://github.com/BurntSushi/ripgrep/releases/download/14.1.1/ripgrep-14.1.1-x86_64-unknown-linux-musl.tar.gz"
SHA256="<sha256 of the file>"
BIN="rg"
```

## Example: `.zip` archive

```bash
# apps/terraform.sh
METHOD=release
URL="https://releases.hashicorp.com/terraform/1.10.3/terraform_1.10.3_linux_amd64.zip"
SHA256="<sha256 of the file>"
BIN="terraform"
```

Any HTTPS URL works, not only GitHub.

## Example: plain binary (no archive)

```bash
# apps/kubectl.sh
METHOD=release
URL="https://dl.k8s.io/release/v1.32.0/bin/linux/amd64/kubectl"
SHA256="<sha256 of the file>"
BIN="kubectl"
```

If the URL isn't an archive, the downloaded file itself is installed as `~/.local/bin/$BIN`.

## Fields

| Field | Meaning |
|---|---|
| `URL` | direct download link. It **must contain the version**, so it never changes |
| `SHA256` | checksum. **Required**, and a mismatch stops the install |
| `BIN` | for archives: the file name to look for inside. For plain binaries: the name to install as |

Supported archives: `.tar.gz` `.tgz` `.tar.xz` `.tar.bz2` `.tar.zst` `.zip`.

## Getting the checksum

Best: from the project, if it publishes one (`checksums.txt`, `SHA256SUMS`, `<file>.sha256`
next to the download). It comes from the author, so it also protects against a tampered download.

Otherwise compute it yourself:

```bash
curl -fsSL "<URL>" | sha256sum
```

## Picking the right file

Release pages often list many files. For a normal PC choose:

- **Linux** + **x86_64** / **amd64** (or **aarch64** / **arm64** on ARM machines),
- **`musl`** if available: static builds that run on any distro. Otherwise `gnu`.

## What setup does

1. Downloads `URL` to a temp folder (`curl`, 3 retries).
2. Verifies `SHA256`, and stops if it doesn't match.
3. Extracts the archive and finds the file named `BIN`.
4. Installs it to `~/.local/bin/$BIN` with mode `0755`.

## Limits

- Installs **one binary**. For man pages, shell completions or several binaries, use
  [script](script.md).
- Doesn't work for **private** repos (curl has no login). See [private.md](private.md).
- No "latest" auto-update, on purpose. Update by changing `URL` and `SHA256`.
