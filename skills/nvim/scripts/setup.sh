#!/bin/sh
# Installs what this skill drives: `nv` on PATH, the Neovim hook, the herdr
# Ctrl+click plugin, the CLAUDE.md link rule and FORCE_HYPERLINK in Claude
# Code's settings. Everything links back into this folder, so updating the
# skill updates them. Safe to re-run; each step skips if done.
#   setup.sh [repo-dir ...]   directories holding git checkouts, for GitHub links
set -e
dir=$(cd "$(dirname "$0")" && pwd)

mkdir -p "$HOME/.local/bin"
ln -sf "$dir/nv" "$HOME/.local/bin/nv"
echo "nv -> ~/.local/bin/nv"
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) echo "warning: ~/.local/bin is not on PATH; add it in your shell rc" ;;
esac

nvim_plugin="${XDG_CONFIG_HOME:-$HOME/.config}/nvim/plugin"
mkdir -p "$nvim_plugin"
ln -sf "$dir/remote_open.lua" "$nvim_plugin/nv_remote_open.lua"
echo "Neovim hook -> $nvim_plugin/nv_remote_open.lua"

if command -v herdr >/dev/null; then
  herdr plugin link "$dir/herdr-plugin" >/dev/null
  echo "herdr plugin linked"
else
  echo "herdr not found; skipped Ctrl+click plugin (later: herdr plugin link $dir/herdr-plugin)"
fi

if [ $# -gt 0 ]; then
  mkdir -p "$HOME/.config/nv"
  for repo_dir in "$@"; do
    grep -qxF "$repo_dir" "$HOME/.config/nv/repo-dirs" 2>/dev/null || echo "$repo_dir" >> "$HOME/.config/nv/repo-dirs"
  done
  echo "repo dirs in ~/.config/nv/repo-dirs"
fi

# CLAUDE.md holds other global instructions too, so append rather than link.
claude_md="$HOME/.claude/CLAUDE.md"
if ! grep -q '^# Referencing code' "$claude_md" 2>/dev/null; then
  { [ -s "$claude_md" ] && echo; cat "$dir/link-rule.md"; } >> "$claude_md"
  echo "link rule appended to ~/.claude/CLAUDE.md"
fi

# herdr renders OSC 8 hyperlinks but isn't on supports-hyperlinks' list, so
# Claude Code only makes links clickable when told to.
python3 - "$HOME/.claude/settings.json" <<'EOF'
import json, os, sys
path = sys.argv[1]
data = json.load(open(path)) if os.path.exists(path) else {}
env = data.setdefault("env", {})
if env.get("FORCE_HYPERLINK") != "1":
    env["FORCE_HYPERLINK"] = "1"
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        json.dump(data, f, indent=2)
        f.write("\n")
    print("FORCE_HYPERLINK added to ~/.claude/settings.json")
EOF

echo "Done. Restart Claude Code and any running nvim."
