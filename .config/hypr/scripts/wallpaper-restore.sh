#!/usr/bin/env bash
# Draw the wallpaper recorded by theme.py (set by the installer or the picker).
state="${XDG_STATE_HOME:-$HOME/.local/state}/43pr/state.json"

img="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("wallpaper",""))' "$state" 2>/dev/null)"
[[ -f "$img" ]] || exit 0

# Ajout Kévin : l'écran de verrouillage Quickshell lit le fond actuel dans ce fichier,
# que seul le sélecteur écrit ; sans lui, il montre une capture des fenêtres ouvertes.
mkdir -p "$HOME/.cache/43pr"
echo "$img" > "$HOME/.cache/43pr/last-wallpaper"

# Wait for the awww daemon to be ready (up to ~5s)
for _ in {1..20}; do
    awww query >/dev/null 2>&1 && break
    sleep 0.25
done

awww img "$img" -t none
