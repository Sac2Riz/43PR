# Aide-mémoire

ZenBook Flip 13, Arch Linux + Hyprland + Quickshell, clavier AZERTY.
« Super » = touche Windows. Raccourcis relevés avec `hyprctl binds` le 14/12/2026.

**Version interactive, toujours à jour** (recherche en direct, Échap pour quitter) :

| Commande | Raccourci | Contenu |
|---|---|---|
| `raccourcis` | Super+F1 | tous les raccourcis : Hyprland (lus dans la config), ZenBook, kitty, yazi, Firefox, VS Code, wiremix, wlctl, bluetui, Claude Code, commandes utiles |
| `outils` | Super+F2 | logiciels installés, leur rôle, leur commande et leur origine ; signale les paquets non suivis |

Sections ajoutées à la main : `~/dotfiles/aide/raccourcis.txt` ; descriptions des logiciels : `~/dotfiles/aide/outils.txt`.

## Raccourcis clavier

### Applications et Quickshell
| Raccourci | Action |
|---|---|
| Super+T | terminal (kitty) |
| Super+D | lanceur d'applications |
| Super+E | gestionnaire de fichiers (yazi dans kitty) |
| Super+B | navigateur (Firefox) |
| Super+V | historique du presse-papiers |
| Super+S | panneau latéral |
| Super+I | réglages Quickshell |
| Super+C | notes et rappels |
| Super+W | choisir un fond d'écran |
| Super+Maj+W | afficher / masquer la barre (waybar) |
| Super+O | opacité |
| Super+: | thème clair / sombre |
| Super+Maj+C | pipette à couleurs |
| Super+X | changer de disposition clavier |
| Super+M | couper / rétablir le micro |
| Super+F1 | aide-mémoire des raccourcis (`raccourcis`) |
| Super+F2 | logiciels installés et leur rôle (`outils`) |

### Fenêtres
| Raccourci | Action |
|---|---|
| Super+Q | fermer la fenêtre |
| Super+F | plein écran |
| Super+Espace | fenêtre flottante : bascule (centrée, 70 % de l'écran) |
| Super+clic gauche maintenu + glisser | déplacer la fenêtre (souris) |
| Super+clic droit maintenu + glisser | redimensionner la fenêtre (souris) |
| **Super+Ctrl maintenus + glisser un doigt** | déplacer la fenêtre (pavé tactile) |
| **Super+Alt maintenus + glisser un doigt** | redimensionner la fenêtre (pavé tactile) |
| Super+H / J / K / L | focus à gauche / bas / haut / droite |
| Super+Maj+H / J / K / L | déplacer la fenêtre |
| Super+Ctrl+H / J / K / L | redimensionner |
| Super+molette | loupe (zoom) |

### Espaces de travail (rangée du haut, sans Maj)
| Raccourci | Action |
|---|---|
| Super+& é " ' ( - è _ ç à | aller à l'espace 1 … 10 |
| Super+Maj+& é " … à | envoyer la fenêtre vers l'espace 1 … 10 |

### Session
| Raccourci | Action |
|---|---|
| Super+Tab | verrouiller l'écran |
| Super+² | menu d'alimentation (veille, redémarrage, arrêt…) |
| Super+Maj+E | quitter Hyprland (retour au TTY) |

### Captures
| Raccourci | Action |
|---|---|
| Suppr | capture de tout l'écran (`~/Pictures/Screenshots` + presse-papiers) |
| Maj+Suppr | capture d'une zone |

### Touches Fn
| Touche | Action |
|---|---|
| Fn+F2 / Fn+F3 | volume − / + |
| Fn+F4 / Fn+F5 | luminosité de l'écran − / + |
| Fn+F7 | rétroéclairage du clavier (cycle 0 → 1 → 2 → 3, géré par le noyau) |
| Verr. Maj | majuscules **et** chiffres de la rangée du haut (comme Windows) |

## Démarrage

Écran de connexion tuigreet (greetd) : identifiant (mémorisé), mot de passe, puis Hyprland.
En cas de problème : Ctrl+Alt+F2 ouvre une console de secours ;
`sudo systemctl disable greetd` puis redémarrer = retour à la connexion console.

## Barre du haut (waybar)

| Clic | Action |
|---|---|
| Wi-Fi / Bluetooth / son | wlctl / bluetui / wiremix en fenêtre flottante (2e clic : fermer) |
| clic droit sur le son | couper / rétablir le son |
| cloche (nombre de notifications) | panneau de notifications Quickshell ; clic droit : ne pas déranger |
| logo à gauche | menu d'alimentation |

## Mise en veille automatique (hypridle)
15 min sans activité : verrouillage · 30 min : écran éteint · 1 h : mise en veille.
Toucher le pavé tactile compte comme une activité.
```sh
systemctl --user status hypridle      # état
systemctl --user stop hypridle        # désactiver jusqu'à la prochaine session (film…)
```
Config : `~/dotfiles/.config/hypr/hypridle.conf`.

## Outils en terminal
Tous disponibles aussi depuis le lanceur (Super+D).

| Commande | Rôle | À retenir |
|---|---|---|
| `yazi` | gestionnaire de fichiers | flèches pour naviguer, Entrée ouvrir, Espace sélectionner, `y`/`x`/`p` copier/couper/coller, `d` corbeille, `a` créer (`nom/` = dossier), `r` renommer, `s`/`S` chercher nom/contenu, `z` recherche floue (fzf), `Z` dossiers fréquents (zoxide), `.` fichiers cachés, `q` quitter, `~` aide |
| `wlctl` | Wi-Fi (NetworkManager) | `?` pour l'aide ; `wlctl doctor` diagnostique un Wi-Fi qui ne marche pas |
| `bluetui` | Bluetooth | `?` pour l'aide |
| `wiremix` | volume et sorties audio (PipeWire) | `?` pour l'aide |
| `btop` | processus, CPU, mémoire | `q` quitter |
| `nmcli connection show` | profils Wi-Fi enregistrés | |

## Paquets
```sh
sudo pacman -Syu              # tout mettre à jour (dépôts officiels)
yay                           # tout mettre à jour, AUR compris
sudo pacman -S nom            # installer (officiel)
yay -S nom                    # installer depuis l'AUR
sudo pacman -Rns nom          # désinstaller avec ses dépendances inutiles
pacman -Qe                    # paquets installés explicitement
```
Tout nouveau paquet gardé : l'ajouter à `packages.txt`, section « Ajouts Kévin ».

## Instantanés (snapper)
Un instantané est pris automatiquement avant et après chaque `pacman`/`yay`, plus un
par heure.
```sh
sudo snapper list                       # lister
sudo snapper status 41..42              # fichiers changés entre deux instantanés
sudo snapper undochange 41..42          # annuler ces changements
```
Restaurer tout le système (si l'ordinateur ne démarre plus correctement) : démarrer sur
une clé Arch et remplacer le sous-volume `@` par l'instantané voulu (le fstab n'utilise
pas `subvolid=`, ce qui rend cela possible).

## Dépôt de configuration (~/dotfiles)
Ne jamais déplacer `~/dotfiles` : `~/.config` y pointe par des liens symboliques.
```sh
cd ~/dotfiles
git status                    # ce qui a changé
git add fichier && git commit -m "message"
git push                      # envoyer sur GitHub (Sac2Riz/43PR)
hyprctl reload                # recharger Hyprland après une modification
hyprctl configerrors          # vérifier qu'il n'y a pas d'erreur
```
Journal de toutes les modifications et procédure de réinstallation :
`~/dotfiles/MODIFICATIONS.md`.

## GitHub
```sh
gh auth status                # connexion et emplacement du jeton
gh repo view --web            # ouvrir le dépôt dans Firefox
```
Le jeton est rangé dans le trousseau chiffré (gnome-keyring), déverrouillé à la connexion.
