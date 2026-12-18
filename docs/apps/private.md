# Private repositories

Your own private GitHub projects work with every source method (`cargo`, `go`, `make`,
`cmake`, `script`). git just needs your login.

## Without a login: fails right away, doesn't hang

Setup disables git's password prompt, so a private repo without credentials fails with a hint
instead of waiting for input:

```
error: myapp: can't access https://github.com/OWNER/myapp.git — if it's private,
run 'gh auth login && gh auth setup-git' (or use an SSH URL). See docs/apps/private.md
```

## Option 1: HTTPS + gh (easiest)

Once per machine:

```bash
gh auth login        # log in with the browser
gh auth setup-git    # git now uses gh's token for github.com
```

Then use normal HTTPS URLs:

```bash
# apps/myapp.sh
METHOD=cargo
REPO="https://github.com/OWNER/myapp.git"
REF="v0.3.0"
NEEDS=(cargo)
```

Add `gh` to your package list (`gh` on apt/dnf/zypper, `github-cli` on pacman) so it's on
every new machine.

## Option 2: SSH

Add the machine's SSH key to GitHub (https://github.com/settings/keys), then use the SSH URL:

```bash
REPO="git@github.com:OWNER/myapp.git"
```

## Release downloads from a private repo

`METHOD=release` uses curl, which has no GitHub login, so it gets a 404. Use `script` with
`gh release download`:

```bash
# apps/myapp.sh
METHOD=script
NEEDS=(gh tar)
build() {
  gh release download v1.0.0 -R OWNER/myapp -p '*linux-x86_64.tar.gz' --clobber
  tar -xf ./*linux-x86_64.tar.gz
  install -m 0755 myapp "$PREFIX/bin/myapp"
}
```

`gh` checks the download over HTTPS with your login. Add a `sha256sum -c` line too if you
publish checksums.

## Don'ts

- **Never put a token in an app file** or in a URL (`https://<token>@github.com/...`). It ends
  up in git history.
- If the app file itself reveals something private (names, internal URLs), keep `pc-setup`
  private as well.
