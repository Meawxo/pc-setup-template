# Apps

Apps are programs that aren't available as a package (see [../packages/README.md](../packages/README.md)),
or that you want in a specific version. Each app is one file: `apps/<name>.sh`.
Everything installs into `~/.local` (binaries in `~/.local/bin`), so no root is needed.

## All methods

| Method | Use it for | Needs | Guide |
|---|---|---|---|
| `release` | prebuilt binaries from GitHub Releases (`.tar.gz`, `.zip`, plain binary) | curl | [release.md](release.md) |
| `release` + `.AppImage` | AppImage desktop apps | curl, FUSE | [appimage.md](appimage.md) |
| `cargo` | Rust projects, built from git | cargo | [cargo.md](cargo.md) |
| `go` | Go projects, built from git | go | [go.md](go.md) |
| `make` | C/C++ projects with a Makefile | make, compiler | [make.md](make.md) |
| `cmake` | C/C++ projects with CMake | cmake, compiler | [cmake.md](cmake.md) |
| `script` | anything else: your own `build()` function | whatever you use | [script.md](script.md) |
| any of the above, private repo | your own private projects | `gh` login or SSH | [private.md](private.md) |

**Best first:** `release` (fast, no compilers), then a language toolchain (`cargo` / `go`),
then `make` / `cmake`, then `script`.

## Add an app

```bash
cp apps/_template.sh apps/mytool.sh
$EDITOR apps/mytool.sh
./setup --dry-run apps mytool     # check it's picked up
./setup apps mytool               # install just this one
```

Files starting with `_` are ignored. Rename an app to `_mytool.sh` to turn it off.

## All fields

| Field | Used by | Meaning |
|---|---|---|
| `METHOD` | all | `release`, `make`, `cmake`, `cargo`, `go`, `script` |
| `URL` | release | download link that contains the version |
| `SHA256` | release | checksum of the download. Required |
| `BIN` | release | binary name inside the archive, installed as `~/.local/bin/$BIN` |
| `REPO` | cargo, go, make, cmake, script (optional) | git URL to clone |
| `REF` | same | **tag or commit** to build, never a branch |
| `NEEDS` | all | commands that must exist first, e.g. `(cargo cmake)` |
| `GO_PKG` | go | package to install, default `.` |
| `build()` | script | your build steps |

Inside `build()` you can use `$PREFIX` (`~/.local`), `$NAME` (app name), `$CACHE_DIR`.

## Dependencies

Install compilers and `-dev` libraries through `packages/`, not inside app files, because
package names differ between distros. `NEEDS` only *checks* that a command exists, so you get
a clear error instead of a broken build halfway through.

## Updating

Change `URL` + `SHA256` (release) or `REF` (source builds), then run `./setup apps <name>`.
Source checkouts are cached in `output/cache/<name>`, so rebuilds don't clone again.

## Removing

Delete what it installed under `~/.local` (usually just `~/.local/bin/<binary>`) and remove
the app file. There's no automatic uninstall, because most build systems don't record what they installed.

## When something fails

- One app failing doesn't stop the others. You get a summary at the end.
- Details are in `output/setup.log`.
- To debug a source build, build by hand in the cache folder: `cd output/cache/<name>`.
