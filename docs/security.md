# Security

This repo runs code with your user rights (and `sudo` for packages) and stores your config.
Two things can go wrong: **leaking secrets** and **running code you didn't mean to run**.

## 1. Secrets: read this before making the repo public

Config files often contain tokens and passwords without it being obvious. Anything pushed to a
public GitHub repo should be treated as leaked forever: deleting it later doesn't help,
because bots scan new commits within minutes.

**Rules:**

- `settings/files.list` is an **allowlist**. Add individual files, never whole folders like `~/.config`.
- Never manage: `~/.ssh`, `~/.gnupg`, `~/.config/gh/hosts.yml`, `~/.netrc`, `~/.docker/config.json`,
  `~/.aws`, `~/.kube`, `.env` files, browser profiles, password manager data.
- Usual hiding places: `.gitconfig` (credential helpers, tokens in URLs), shell rc files
  (`export API_KEY=…`), editor plugin configs, `rclone.conf`, `.npmrc`, `pip.conf`.
- `./setup capture` runs a basic pattern scan and warns about suspicious files. It is **not** complete.
- Install [gitleaks](https://github.com/gitleaks/gitleaks). When it's installed, capture runs it too.
  It's even better as a pre-commit hook (`.git/hooks/pre-commit`):
  ```bash
  #!/bin/sh
  exec gitleaks git --pre-commit --staged --no-banner
  ```
- Keep secrets out of tracked files. Load them from a file that isn't tracked:
  ```bash
  # shell/sh/aliases.sh (tracked)
  [ -f ~/.secrets.sh ] && . ~/.secrets.sh     # ~/.secrets.sh is NOT in the repo
  ```
- If you really need encrypted secrets in the repo, use [age](https://github.com/FiloSottile/age)
  or [sops](https://github.com/getsops/sops). Not built in yet.

**If a secret gets pushed:** revoke or rotate it first, then clean up the history. Rotating is what fixes it.

Simplest protection: **keep the repo private** until you trust your process.

## 2. Running other people's code

`./setup apps` downloads code from GitHub and runs it (builds execute arbitrary scripts).

- **Pin versions.** `REF` must be a tag or commit and release `URL`s must contain the version.
  Never track `main`: if a project gets compromised, you'd install the malicious version
  automatically.
- **Checksums are required** for `release` downloads. A mismatch stops the install. Prefer checksums
  published by the project over ones you computed yourself.
- For extra safety, pin a **commit hash** instead of a tag (tags can be moved).
- Prefer distro packages and Flathub. They are reviewed and signed.
- Apps install into `~/.local` without root. Keep it that way, and don't add `sudo` to `build()` functions.

## 3. Root access

- Only system package installs use sudo. Setup lists what will run as root and asks first.
  Details in [running.md](running.md#root-access-sudo).
- It never edits `/etc/sudoers`, never stores your password, and never runs app builds as root.
- Use `--no-sudo` on machines where you don't want it to touch the system at all.
- Password-less sudo (`NOPASSWD`) would make unattended runs easier, but then any script running
  as your user gets root. Don't enable it just for this.

## 4. The bootstrap one-liner

`bash <(curl … bootstrap.sh)` runs whatever is on your repo's `main` branch. Protect it:
turn on 2FA on GitHub and don't give others write access. If you're unsure, clone and read first:

```bash
git clone https://github.com/YOUR-USER/pc-setup.git ~/.setup && less ~/.setup/bootstrap.sh
```
