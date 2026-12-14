Contexte
-Asus ZenBook Flip 13 UX362FA,i7-8565U,Intel UHD 620, 8Go de RAM, écran 1920x1080
-Arch Linux, btrfs + snapper (snap-pac actif), NetworkManager, PipeWire, shell zsh, yay installé
-Hyprland + Quickshell (fork de 43PR/dotfiles), cloné dans ~/dotfiles
-Clavier AZERTY (fr), langue française
-Priorité à l'autonomie de la batterie : pas de fonds d'écran animés
-Les fichiers de ~/.config sont des liens symboliques vers ~/dotfiles/.config : toujours modifier les fichiers dans ~/dotfiles
-La config Hyprland est en Lua (hyprland.lua, keybinds.lua, rules.lua…) : respecter cette syntaxe (valeurs texte entre guillemets, virgules)
-Verrouillage d'écran : celui de Quickshell (`qs ipc call lock lock`), pas hyprlock

Règles
-Ne jamais déplacer le dossier ~/dotfiles (liens symboliques)
-Me demander avant toute commande sudo, en expliquant en une phrase ce qu'elle fait
-Avant de modifier un fichier, le lire et me montrer le changement prévu
-Après chaque modification de config Hyprland : `hyprctl reload` puis vérifier `hyprctl configerrors`
-Un commit git par tâche terminée, avec un message clair en français
-Après chaque tâche, mettre à jour ~/dotfiles/MODIFICATIONS.md avant le commit :
 quoi, pourquoi (cause trouvée), fichiers du dépôt touchés, paquets installés,
 changements hors dépôt (copiés dans ~/dotfiles/system/ en reproduisant leur chemin),
 statut (actif / abandonné avec date), et la section « Réinstallation » en fin de fichier
-Nouveaux paquets : les ajouter à packages.txt dans la section « # Ajouts Kévin »
-Ne jamais lancer d'outil réseau interactif (wlctl, nmtui, bluetui…) en test automatique :
 vérifier seulement qu'ils démarrent avec --version ou --help (incident du 14/12/2026,
 voir MODIFICATIONS.md). Ne jamais écrire de mot de passe ni de nom (SSID) de
 réseau Wi-Fi dans le dépôt : il est public sur GitHub
