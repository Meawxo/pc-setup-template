# Shell aliases

## Aliases

| File | Shells |
|---|---|
| `shell/sh/*.sh` | bash and zsh (keep the syntax compatible with both) |
| `shell/fish/*.fish` | fish |

Fish syntax is different, so each alias needs a version in both places. Every `*.sh` / `*.fish`
file in those folders is loaded, so you can split things up (`aliases.sh`, `git.sh`, `functions.sh`, …).

`./setup shell` hooks them in:

- **bash/zsh**: adds one marked line to `~/.bashrc` / `~/.zshrc`:
  ```
  SETUP_REPO_DIR="/path/to/repo"; . "$SETUP_REPO_DIR/shell/sh/init.sh"  # managed-by: setup-repo
  ```
  Re-running doesn't add it twice. If you move the repo, run `./setup shell` again to update the path.
- **fish**: symlinks `~/.config/fish/conf.d/setup-repo.fish` to `shell/fish/init.fish`.

After the first `./setup shell`, open a new terminal (setup reminds you). After editing
alias files later, open a new terminal or run `exec $SHELL`. Nothing needs re-running.

To remove: delete the marked line from your rc files and the fish `conf.d` symlink.

Tip for fish: use `abbr` instead of `alias` for commands you type. It expands in place,
so your history shows the real command.

## Packages

Packages moved to their own guides, one per type: [packages/README.md](packages/README.md).
