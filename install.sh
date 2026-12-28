#!/bin/bash
# Install the ssh-switch command and its bar widget (run again after editing).
set -e
dir=$(dirname "$(realpath "$0")")
target="$HOME/.config/omarchy/plugins/daryn.ssh-profile"
mkdir -p "$HOME/.local/bin" "$target/i18n"
ln -sfn "$dir/ssh-switch" "$HOME/.local/bin/ssh-switch"
cp "$dir"/plugin/{manifest.json,BarWidget.qml} "$target/"
cp "$dir"/plugin/i18n/*.json "$target/i18n/"
omarchy plugin validate "$target"
omarchy-shell -q shell reloadPlugins
jq -e '[.. | strings] | index("daryn.ssh-profile")' "$HOME/.config/omarchy/shell.json" >/dev/null 2>&1 ||
  omarchy bar put daryn.ssh-profile --after omarchy.clock
