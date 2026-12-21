#!/usr/bin/env bash
# Renders the noctalia templates from wallpaper.jpg into seed/ (paths relative to
# ~/.config). Home-manager copies each seed into place only when the file does not
# exist yet, so a fresh machine has working colors before noctalia's first run.
# Run again after changing a template or the default wallpaper, then commit seed/.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
seed="$here/seed"
user="$here/templates"
builtin="$(dirname "$(dirname "$(readlink -f "$(command -v noctalia)")")")/share/noctalia/assets/templates"

# template : output (relative to ~/.config); keep in sync with config.toml
renders=(
  "$user/foot.ini:foot/themes/noctalia"
  "$user/lazygit.yml:lazygit/config.yml"
  "$user/zathurarc:zathura/noctaliarc"
  "$user/broot.hjson:broot/skins/noctalia.hjson"
  "$user/yazi.toml:yazi/flavors/noctalia.yazi/flavor.toml"
  "$user/yazi.tmTheme:yazi/flavors/noctalia.yazi/tmtheme.xml"
  "$builtin/umbriel/umbriel.toml:umbriel/noctalia.toml"
  "$builtin/luciole/colors.toml:luciole/colors.toml"
  "$builtin/gtk/gtk3.css:gtk-3.0/noctalia.css"
  "$builtin/gtk/gtk4.css:gtk-4.0/noctalia.css"
  "$builtin/qt/qtct.conf:qt5ct/colors/noctalia.conf"
  "$builtin/qt/qtct.conf:qt6ct/colors/noctalia.conf"
)

rm -rf "$seed"
args=()
for r in "${renders[@]}"; do
  in=${r%%:*} out=$seed/${r#*:}
  mkdir -p "$(dirname "$out")"
  args+=(-r "$in:$out")
done

# same settings as [theme] in config.toml
noctalia theme "$here/wallpaper.jpg" --dark --pure-black --scheme m3-tonal-spot "${args[@]}" >/dev/null
find "$seed" -type f | sort
