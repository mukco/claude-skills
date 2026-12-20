---
name: nvim
description: Open code locations in the user's running Neovim (via the `nv` command) instead of describing them or linking GitHub. Use when the user says "show me", "open it", "open in nvim/vim/my editor", "take me there", "jump to", "put these in quickfix", or otherwise asks to look at code you referenced.
---

# Show code in the user's Neovim

The user reads code in Neovim, in a Herdr pane beside this one. `nv` sends
locations to that Neovim over its socket and focuses its pane, so they land
in their real editor with LSP and can keep navigating. If no Neovim is
running in the workspace, `nv` starts one in a split.

```bash
nv path/to/file.ts:142            # one location: opens it, cursor on the line
nv path/to/file.ts:142:9          # with column
nv "a.ts:12 defines X" "b.ts:40 calls X" "c.ts:7 calls X"
                                  # several: quickfix list, notes shown per entry
nv https://github.com/owner/repo/blob/main/src/x.ts#L10
                                  # GitHub blob link -> local checkout
```

Rules:

- Run `nv` only when the user asks to see something; don't steal their focus
  unprompted. Pass `--no-focus` if they want it opened but to stay here.
- Paths resolve against the current directory; prefer the exact
  `file:line` you already cited.
- For "show me where X is used" style requests, find the sites first
  (Grep/LSP), then send them all in one `nv` call with a short note on each
  so they can walk them with `]q` / `[q`.
- Order quickfix entries the way the user should read them (definition first,
  then callers in flow order).
- When you list code locations in prose, write them as markdown `file://`
  links (see ~/.claude/CLAUDE.md) so the user can Ctrl+click them.
- If `nv` errors with "no local checkout", the GitHub repo isn't cloned where
  it looked (current git root or `~/code/<repo>`); tell the user rather than
  falling back to a browser link.

Implementation lives in the `mukco/nvim` repo: `~/.config/nvim/bin/nv` (linked to `~/.local/bin/nv` by its `claude/setup.sh`) and
`~/.config/nvim/lua/config/remote_open.lua`.
