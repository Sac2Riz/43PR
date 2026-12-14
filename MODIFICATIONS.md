# Journal des modifications

Machine : ASUS ZenBook Flip 13 UX362FA (i7-8565U, Intel UHD 620, 8 Go RAM, 1920x1080)
Système : Arch Linux, btrfs + snapper, Hyprland + Quickshell (fork de 43PR/dotfiles)

But : pouvoir réinstaller la machine à partir de ce dépôt en gardant ce qui sert
encore. Chaque entrée indique son statut : **actif**, ou **abandonné (date)**.
Les fichiers système modifiés sont copiés dans `system/` en reproduisant leur
chemin réel (`system/etc/fstab` → `/etc/fstab`). Les fichiers de `$HOME` hors
`~/.config` sont dans `home/`.

---

## Installation de base (14/12/2026)

### fstab : suppression des `subvolid=` et `/boot` en 0077
- **Quoi** : dans `/etc/fstab`, retrait des options `subvolid=` (seul `subvol=` reste) ;
  `/boot` (vfat) monté avec `fmask=0077,dmask=0077`.
- **Pourquoi** : avec `subvolid=`, une restauration de snapshot (qui remplace `@` par un
  autre sous-volume, donc avec un autre ID) ne démarre plus. `fmask/dmask=0077` évite
  que `/boot` (dont la graine aléatoire de systemd-boot) soit lisible par tous.
- **Fichiers dépôt** : `system/etc/fstab` (référence : les UUID sont propres à ce disque,
  ne pas copier tel quel sur un autre disque).
- **Hors dépôt** : `/etc/fstab`.
- **Paquets** : aucun.
- **Statut** : actif.

### zram (swap compressé en RAM)
- **Quoi** : `/etc/systemd/zram-generator.conf` : `zram-size = ram / 2`, `zstd`.
- **Pourquoi** : 8 Go de RAM, pas de partition de swap ; zram évite les blocages
  mémoire sans user le SSD.
- **Fichiers dépôt** : `system/etc/systemd/zram-generator.conf`.
- **Hors dépôt** : `/etc/systemd/zram-generator.conf` (le service `systemd-zram-setup@zram0`
  est créé automatiquement au démarrage).
- **Paquets** : `zram-generator`.
- **Statut** : actif.

### snapper + snap-pac
- **Quoi** : configuration snapper `root` pour `/`, sous-volume `@snapshots` monté sur
  `/.snapshots`, timers `snapper-timeline.timer` et `snapper-cleanup.timer` activés,
  snap-pac crée un snapshot avant/après chaque transaction pacman.
- **Pourquoi** : pouvoir revenir en arrière après une mise à jour ou une erreur de config.
- **Fichiers dépôt** : `system/etc/snapper/configs/root` (à copier avec sudo, voir
  « À compléter » en bas de fichier).
- **Hors dépôt** : `/etc/snapper/configs/root`, `/etc/conf.d/snapper`, ligne `/.snapshots`
  de `/etc/fstab`, timers systemd ci-dessus.
- **Paquets** : `snapper`, `snap-pac`.
- **Statut** : actif.

### yay-bin installé à la main
- **Quoi** : `yay-bin` compilé avec `makepkg -si` avant de lancer `./install.sh`.
- **Pourquoi** : l'installation automatique de yay par `install.sh` avait échoué, et le
  script saute alors tous les paquets AUR.
- **Fichiers dépôt** : aucun.
- **Paquets** : `yay-bin` (AUR), dépendances de compilation `base-devel git`.
- **Statut** : actif.

### Avertissement Flathub d'install.sh ignoré
- **Quoi** : `install.sh` a affiché un avertissement sur le dépôt Flathub, ignoré.
- **Constat au 14/12/2026** : le dépôt `flathub` est pourtant bien configuré (niveau
  système, `flatpak remotes`), aucune application Flatpak installée. Rien à refaire.
- **Statut** : sans objet.

### Clavier français dans Hyprland
- **Quoi** : `kb_layout = "fr"` dans le bloc `input` de `hyprland.lua`.
- **Pourquoi** : clavier AZERTY (le dépôt amont est en `us`).
- **Fichiers dépôt** : `.config/hypr/hyprland.lua`.
- **Statut** : actif.

### Dossier `~/.local/share/zsh`
- **Quoi** : création de `~/.local/share/zsh`.
- **Pourquoi** : `.zshrc` y range l'historique des dossiers ; sans lui, erreur
  `chpwd_recent_filehandler` à chaque `cd`.
- **Hors dépôt** : `~/.local/share/zsh/`.
- **Statut** : actif.

### `~/.zprofile` : Hyprland au démarrage sur le TTY1
- **Quoi** : `~/.zprofile` lance `exec start-hyprland` si on est sur le TTY1 hors Wayland
  (pas de gestionnaire de connexion).
- **Fichiers dépôt** : `home/.zprofile` ; `~/.zprofile` est un lien symbolique vers lui
  (`install.sh` ne gère que `.config/` et `.zshrc`, d'où le lien manuel).
- **Statut** : actif.

### Firefox
- **Quoi** : installation de Firefox.
- **Pourquoi** : nécessaire pour la connexion de Claude Code (le navigateur par défaut
  du dépôt, Brave, n'est pas installé).
- **Paquets** : `firefox`.
- **Statut** : actif.

---

## Personnalisations

### Raccourcis compatibles AZERTY (14/12/2026)
- **Quoi** : les raccourcis des espaces de travail (Super+1…0, Super+Maj+1…0) utilisent
  les codes de touches `code:10` à `code:19` ; le menu d'alimentation passe de `GRAVE`
  à `twosuperior` (touche ²) et le thème clair/sombre de `period` à `colon` (touche :).
  La page Réglages > Raccourcis de Quickshell affiche ces valeurs par défaut et sait
  enregistrer les touches ² et :.
- **Pourquoi** : Hyprland compare le symbole produit par la touche *sans* modificateur.
  En AZERTY, la rangée du haut donne & é " ' ( … et non 1 2 3, la touche ` n'existe pas,
  et le point demande Maj : ces raccourcis ne se déclenchaient jamais.
- **Fichiers dépôt** : `.config/hypr/keybinds.lua`,
  `.config/quickshell/modules/settings/pages/KeybindsPage.qml`.
- **Statut** : actif.

### Verr. Maj donne les chiffres (14/12/2026)
- **Quoi** : `kb_options = "caps:digits_row"` dans le bloc `input` de `hyprland.lua`.
- **Pourquoi** : comportement de Windows : avec Verr. Maj, la rangée du haut donne
  1 2 3… sans tenir Maj, en plus des majuscules. Les autres touches (ù , ; : ! etc.)
  ne changent pas. Préféré à `caps:shiftlock`, qui verrouille Maj sur *toutes* les
  touches (ù → %, ! → §, ; → .…).
- **Fichiers dépôt** : `.config/hypr/hyprland.lua`.
- **Statut** : actif.

### Rétroéclairage du clavier : diagnostic, aucune modification (14/12/2026)
- **Symptôme** : rétroéclairage du clavier éteint, semblait ne pas fonctionner.
- **Diagnostic** :
  - `brightnessctl --list` : périphérique `asus::kbd_backlight` présent (niveaux 0 à 3),
    piloté par `asus-nb-wmi` ; il était à 0.
  - `brightnessctl -d asus::kbd_backlight set 2` fonctionne sans root (accès via
    systemd-logind) : aucun groupe ni règle udev nécessaire.
  - Test wev + relevé des niveaux : **Fn+F7** fait tourner 0 → 1 → 2 → 3 → 0. La touche
    est gérée par le noyau (`asus-nb-wmi`) et n'envoie aucun `XF86KbdBrightnessUp/Down`
    à Hyprland : un raccourci dans keybinds.lua serait inutile.
  - Fn+F2/F3 (volume) et Fn+F4/F5 (luminosité écran) fonctionnent via les raccourcis
    existants de keybinds.lua.
- **Cause** : le niveau était à 0 et `systemd-backlight@leds:asus::kbd_backlight`
  restaure au démarrage le niveau de l'extinction précédente ; il suffit d'appuyer
  sur Fn+F7.
- **Fichiers dépôt / paquets / hors dépôt** : aucun (`wev` installé pour le diagnostic,
  non ajouté à packages.txt).
- **Statut** : sans objet (fonctionne d'origine).

---

## Réinstallation

Ordre des opérations sur une installation neuve (Arch installé sur btrfs avec les
sous-volumes `@`, `@home`, `@log`, `@pkg`, `@snapshots`).

### Avant `./install.sh`

```sh
# fstab : retirer les subvolid= et vérifier fmask/dmask=0077 sur /boot
sudo sed -i 's/,subvolid=[0-9]*//' /etc/fstab
sudo nano /etc/fstab          # comparer avec system/etc/fstab (UUID différents !)

# zram
sudo pacman -S --needed zram-generator
sudo cp ~/dotfiles/system/etc/systemd/zram-generator.conf /etc/systemd/
sudo systemctl daemon-reload && sudo systemctl start systemd-zram-setup@zram0

# snapper (le sous-volume @snapshots doit être monté sur /.snapshots)
sudo pacman -S --needed snapper snap-pac
sudo umount /.snapshots && sudo rmdir /.snapshots
sudo snapper -c root create-config /
sudo btrfs subvolume delete /.snapshots
sudo mkdir /.snapshots && sudo mount -a
sudo cp ~/dotfiles/system/etc/snapper/configs/root /etc/snapper/configs/root
sudo systemctl enable --now snapper-timeline.timer snapper-cleanup.timer

# yay
sudo pacman -S --needed base-devel git
git clone https://aur.archlinux.org/yay-bin.git /tmp/yay-bin
(cd /tmp/yay-bin && makepkg -si)

# Firefox
sudo pacman -S --needed firefox
```

### Après `./install.sh`

```sh
mkdir -p ~/.local/share/zsh
ln -sfn ~/dotfiles/home/.zprofile ~/.zprofile
```
