#!/bin/sh
# Link handler for herdr-plugin.toml: resolve the clicked link against the
# clicked pane's directory, so `nv` finds the right local checkout.
PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
url=$HERDR_PLUGIN_CLICKED_URL
cwd=$("$HERDR_BIN_PATH" pane get "$HERDR_PANE_ID" | python3 -c 'import json,sys; print(json.load(sys.stdin)["result"]["pane"]["foreground_cwd"])')
"$HERDR_PLUGIN_ROOT/../nv" --cwd "${cwd:-$HOME}" "$url" && exit 0
# No local checkout (or the file isn't in it): herdr already treated the click
# as handled, so open web links in the browser ourselves rather than do nothing.
case $url in
  https://*) command -v xdg-open >/dev/null && exec xdg-open "$url" || exec open "$url" ;;
esac
exit 1
