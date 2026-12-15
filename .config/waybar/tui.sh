#!/usr/bin/env bash
# Ouvre une appli terminal (bluetui, wlctl, wiremix) dans une fenêtre kitty flottante et
# centrée (règle « waybar-tui » de rules.lua). Un second clic referme la fenêtre.
# (ajout Kévin)
app="$1"
case "$app" in
    bluetui|wlctl|wiremix) ;;
    *) echo "usage : tui.sh bluetui|wlctl|wiremix" >&2; exit 1 ;;
esac
classe="waybar-$app"
if pkill -f -- "kitty --class $classe "; then
    exit 0
fi
exec kitty --class "$classe" -o remember_window_size=no -e "$app"
