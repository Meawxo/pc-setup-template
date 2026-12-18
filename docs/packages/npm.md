# npm: Node.js command-line tools

**File:** `packages/npm.txt` · **Root:** no · **Used when:** `npm` exists

## Example

```
# packages/npm.txt
prettier
typescript
@anthropic-ai/claude-code      # scoped packages work
pnpm@9                         # pin a major version
```

## What setup runs

```bash
npm install -g --prefix ~/.local <all packages>
```

`--prefix ~/.local` puts the commands into `~/.local/bin` and the packages into
`~/.local/lib/node_modules`. **No `sudo npm install -g`**: that's a common source of
permission problems.

## Requirements

`npm` must be installed: `npm` from your distro list, or a version manager like nvm or fnm for
newer Node. If you use a version manager, global packages belong to *that* Node version.

## Finding names

https://www.npmjs.com. To see what's installed:

```bash
npm ls -g --prefix ~/.local --depth=0
```

## Gotchas

- **Re-running reinstalls/updates** the listed packages to the newest version that matches the
  given range.
- **Switching Node versions** (nvm/fnm) can break tools with native modules. Run setup again.
- **Project tools** (eslint, jest) belong in a project's `package.json`, not here. Use `npx`.

## Removing

Delete the line, then `npm uninstall -g --prefix ~/.local <name>`.
