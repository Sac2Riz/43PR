#!/usr/bin/env bash
# Icône de notifications de waybar (ajout Kévin).
# Compte les notifications de l'historique Quickshell : même fichier et même calcul que
# la barre Quickshell (Bar.qml, notifCount). Ne modifie rien.
# « notifications.sh basculer » (clic sur l'icône) : ouvre / ferme le panneau Quickshell,
# collé au bord droit de l'écran actif, sous l'icône (sinon il s'ouvre à gauche).
if [[ "$1" == basculer ]]; then
    # mode « barre en haut » : Quickshell place le panneau 4 px sous la barre (31 px = hauteur
    # de waybar) ; le côté droit et la hauteur sont des réglages du panneau
    # (state/sidepanel-state.json : panelSide, panelHeight)
    read -r ecran largeur < <(hyprctl monitors -j | jq -r '.[] | select(.focused) | "\(.name) \(.width)"')
    exec qs ipc call sidepanel toggleAt "${ecran:-eDP-1}" top $(( ${largeur:-1920} - 30 )) 31
fi

f="$HOME/.cache/43pr/notifications.json"
n=$(jq length "$f" 2>/dev/null || echo 0)
[[ "$n" =~ ^[0-9]+$ ]] || n=0
dnd=$(qs ipc call notifications isDnd 2>/dev/null)

if [[ "$dnd" == true ]]; then
    icone="󰂛"; classe="dnd"; info="Ne pas déranger activé"
elif (( n > 0 )); then
    icone="󰂚"; classe="non-vide"; info="$n notification(s)"
else
    icone="󰂜"; classe="vide"; info="Aucune notification"
fi
texte="$icone"
(( n > 0 )) && texte="$icone $n"
printf '{"text":"%s","tooltip":"%s\\nclic : panneau · clic droit : ne pas déranger","class":"%s"}\n' \
    "$texte" "$info" "$classe"
