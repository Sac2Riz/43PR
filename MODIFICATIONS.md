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
- **Fichiers dépôt** : `system/etc/snapper/configs/root` (config par défaut de
  `snapper create-config`, timeline horaire, nettoyage automatique).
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
- **Statut** : sans objet ; flatpak abandonné (15/12/2026), voir « Tri des paquets ».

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
- **Statut** : remplacé par greetd (15/12/2026) ; gardé comme secours si greetd est
  désactivé (connexion console sur tty1).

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
  non ajouté à packages.txt ; désinstallé le 15/12/2026).
- **Statut** : sans objet (fonctionne d'origine).

### hypridle : verrouillage, extinction de l'écran, mise en veille (14/12/2026)
- **Quoi** : hypridle verrouille l'écran après 15 min d'inactivité, éteint l'écran
  après 30 min (rallumé à la reprise d'activité) et met en veille après 1 h. L'écran est
  aussi verrouillé avant chaque mise en veille (`before_sleep_cmd`), et
  `inhibit_sleep = 3` fait attendre la veille jusqu'à ce que le verrouillage soit effectif.
- **Verrouillage** : écran de verrouillage Quickshell (`qs ipc call lock lock`, le même que
  Super+Tab, protocole ext-session-lock), et non hyprlock, retiré par le dépôt amont.
- **Lancement** : service systemd utilisateur fourni par le paquet
  (`hypridle.service`, lié à `graphical-session.target`) : démarre et s'arrête avec la
  session Hyprland, redémarré en cas d'erreur. Ajouté à `USER_SERVICES` dans `install.sh`.
- **Particularités** : avec la config Lua, `hyprctl dispatch` attend du Lua :
  `hyprctl dispatch 'hl.dsp.dpms({action = "off"})'` (l'ancienne syntaxe `dpms off`
  échoue). Tout contact sur le pavé tactile compte comme une activité et remet les
  compteurs à zéro.
- **Test** : délais de 20/40/60 s (copie temporaire de la config) : verrouillage,
  extinction, mise en veille et réveil validés le 14/12/2026.
- **Fichiers dépôt** : `.config/hypr/hypridle.conf`, `install.sh`, `packages.txt`.
- **Hors dépôt** : lien `~/.config/systemd/user/graphical-session.target.wants/hypridle.service`
  (créé par `systemctl --user enable`).
- **Paquets** : `hypridle`.
- **Statut** : actif.

### Incident : profil Wi-Fi de la box supprimé pendant un test (14/12/2026)
- **Quoi** : le profil NetworkManager du Wi-Fi de la box (`SSID de la box`) a été supprimé
  à 19:02:22 ; seul `lo` restait dans `nmcli connection show`. Profil recréé à la main
  par Kévin (le mot de passe n'est noté nulle part dans ce dépôt).
- **Cause** : lancement automatique de `wlctl` par Claude Code dans un pseudo-terminal
  (`script -qec "timeout 3 wlctl"`) pour vérifier qu'il démarrait.
  `journalctl -u NetworkManager` : `audit: op="connection-delete" name="SSID de la box"
  pid=148391 uid=1000 result="success"`, 0,15 s après le démarrage de wlctl, dont la
  sortie affichait « … is removed ». Le déclencheur exact n'est pas connu (probablement
  des octets reçus sur l'entrée du terminal et interprétés comme la touche « oublier
  ce réseau ») ; il n'a pas été reproduit volontairement.
- **Règle adoptée** : ne jamais lancer d'outil réseau interactif (wlctl, nmtui, bluetui…)
  en test automatique ; vérifier seulement `--version` / `--help`. Ajoutée à CLAUDE.md.
- **Fichiers / paquets / hors dépôt** : aucun changement de configuration réseau.
- **Statut** : résolu (profil recréé, connexion rétablie).

### Applications : yazi, bluetui, wlctl, wiremix, VS Code, Discord (14/12/2026)
- **Quoi** :
  - `yazi` + `poppler fd ripgrep fzf zoxide 7zip` (aperçus et recherche) ;
  - `bluetui` (Bluetooth), `wlctl-bin` (Wi-Fi via NetworkManager, fork d'impala ;
    ni impala ni iwd installés, configuration réseau inchangée), `wiremix` (audio PipeWire) ;
  - `visual-studio-code-bin` (version Microsoft, pour la compatibilité des extensions) ;
  - `discord`.
- **Wayland** : VS Code et Discord tournent en Wayland natif (`xwayland = False` dans
  `hyprctl clients`). Pour VS Code, `~/.config/code-flags.conf` (lu par `/usr/bin/code`)
  rend le choix explicite : `--ozone-platform-hint=auto` et `--enable-wayland-ime`.
- **Lanceur** : yazi, wiremix, VS Code et Discord ont leur propre entrée `.desktop`.
  Entrées ajoutées pour bluetui et wlctl (`Terminal=true` : le lanceur Quickshell les
  ouvre dans kitty).
- **Vérifications** : `--version` pour les outils en terminal ; yazi lancé 3 s sans erreur.
  Voir l'incident Wi-Fi ci-dessus : les outils réseau ne sont plus lancés en test automatique.
- **Fichiers dépôt** : `.config/code-flags.conf` (lié par install.sh),
  `home/.local/share/applications/bluetui.desktop`,
  `home/.local/share/applications/wlctl.desktop`, `packages.txt`.
- **Hors dépôt** : liens `~/.local/share/applications/{bluetui,wlctl}.desktop` vers le dépôt.
- **Paquets** : `yazi poppler fd ripgrep fzf zoxide 7zip bluetui wiremix discord`
  (officiels), `wlctl-bin visual-studio-code-bin` (AUR).
- **Statut** : actif.

### kitty en Wayland natif (14/12/2026)
- **Quoi** : `linux_display_server auto` (au lieu de `x11`) dans `kitty.conf`.
- **Pourquoi** : kitty tournait sous XWayland (`hyprctl clients` : `xwayland = True`).
  Cause : le dépôt amont (commit a3d1a92) force `x11` pour contourner un échec d'EGL sur
  les vieux GPU Intel Ivy Bridge (HD 4000). L'UHD 620 gère EGL : test en Wayland sans
  erreur, nouvelles fenêtres `xwayland = False`. Aucune variable d'environnement de
  `hyprland.lua` ne forçait X11.
- **À surveiller** : une mise à jour du dépôt amont (`update.sh`) peut remettre `x11`.
- **Fichiers dépôt** : `.config/kitty/kitty.conf`.
- **Statut** : actif.

### Firefox comme navigateur, Brave retiré de la config (14/12/2026)
- **Quoi** : `browser = "firefox"` dans `hyprland.lua` ; règle de fenêtre Brave (en
  commentaire) adaptée à Firefox dans `rules.lua` ; Firefox défini comme navigateur par
  défaut XDG (`xdg-settings` + `xdg-mime` pour http, https, text/html, xhtml).
- **Pourquoi** : le dépôt amont utilise Brave, non installé et non voulu. Super+B
  (`default-browser.py`) et `$BROWSER` (terminal, VS Code) lisent le navigateur XDG par
  défaut : il est maintenant fixé explicitement, au lieu de dépendre du fait que Firefox
  soit le seul navigateur installé.
- **Non modifié** : les listes de navigateurs pris en charge de Quickshell
  (`KeybindsPage.qml` : choix dans Réglages, affiché seulement si installé ;
  `Bar.qml`, `MediaOsd.qml` : détection des lecteurs multimédias). Firefox y figure déjà.
- **Fichiers dépôt** : `.config/hypr/hyprland.lua`, `.config/hypr/rules.lua`.
- **Hors dépôt** : `~/.config/mimeapps.list` (fichier réécrit par les applications, donc
  non lié au dépôt : à refaire avec les commandes de la section Réinstallation).
- **Statut** : actif.

### Droits d'exécution des scripts, réordonnancement de xed (14/12/2026)
- **Quoi** : bit exécutable (755) commité pour `update-dot-cursor.py`,
  `spotify-queue.py`, `spotify_cdp.py` ; changement de `xed/accels` annulé.
- **Pourquoi** : `install.sh` (et `update.sh`) fait `chmod +x` sur tous les `.sh`/`.py`
  de `.config`, ce qui laissait ces trois fichiers « modifiés » dans git. Une fois les
  droits commités, la différence ne revient plus. `core.fileMode` est laissé à `true`
  pour continuer à voir les vrais changements de droits. `xed/accels` : simple
  déplacement d'une ligne commentée par xed, sans effet (s'il revient à chaque
  utilisation de xed, envisager d'ignorer ce fichier).
- **Fichiers dépôt** : les trois scripts ci-dessus (droits seulement).
- **Statut** : actif.

### github-cli et publication du dépôt (14/12/2026)
- **Quoi** : installation de `github-cli`, connexion avec `gh auth login` (GitHub.com,
  HTTPS, identifiants git gérés par gh, connexion par le navigateur), puis
  `git push origin main` vers le fork public `Sac2Riz/43PR`.
- **Avant publication** : le nom du réseau Wi-Fi (cité dans l'entrée de l'incident) a été
  remplacé par « SSID de la box » et les commits locaux non poussés ont été réécrits
  (`git filter-branch`), pour qu'il n'apparaisse pas dans l'historique public. Règle
  ajoutée à CLAUDE.md.
- **Hors dépôt** : `~/.config/gh/` (jeton d'accès : ne jamais l'ajouter au dépôt).
- **Paquets** : `github-cli`.
- **Statut** : actif.

### Jeton GitHub dans le trousseau chiffré (gnome-keyring) (14/12/2026)
- **Quoi** :
  - `.config/gh/` ajouté au `.gitignore` (vérifié avec `git check-ignore`) ;
  - gnome-keyring installé, démarré par le socket systemd utilisateur
    `gnome-keyring-daemon.socket` (activé par le paquet, ajouté à `USER_SERVICES` dans
    `install.sh`) ;
  - `/etc/pam.d/login` : `pam_gnome_keyring.so` (lignes `optional`) pour créer et
    déverrouiller le trousseau « login » avec le mot de passe de session sur le TTY1 ;
  - `gh auth logout` puis `gh auth login` pour ranger le jeton dans le trousseau.
- **Pourquoi** : `gh auth login` avait écrit le jeton en clair dans
  `~/.config/gh/hosts.yml` (droits 600, jamais suivi par git : aucun `gho_` dans
  l'historique). Avec un service Secret Service disponible, gh le range chiffré.
- **Fichiers dépôt** : `.gitignore`, `install.sh`, `packages.txt`,
  `system/etc/pam.d/login`.
- **Hors dépôt** : `/etc/pam.d/login` (sauvegarde de l'original :
  `/etc/pam.d/login.avant-keyring`), trousseau `~/.local/share/keyrings/`.
- **Paquets** : `gnome-keyring`, `libsecret`.
- **Vérification** : après redémarrage, `gkr-pam: unlocked login keyring` dans le journal ;
  `gh auth status` affiche `(keyring)` et `hosts.yml` ne contient plus `oauth_token`.
- **Statut** : actif.

### Aide-mémoire (14/12/2026)
- **Quoi** : `AIDE-MEMOIRE.md` à la racine du dépôt : raccourcis Hyprland (relevés avec
  `hyprctl binds`), touches Fn, hypridle, outils en terminal, paquets, snapper, git, gh.
- **Pourquoi** : retrouver rapidement les raccourcis et commandes de cette installation.
- **Fichiers dépôt** : `AIDE-MEMOIRE.md` (à mettre à jour quand un raccourci change).
- **Statut** : actif.

### Commandes `raccourcis` et `outils` (Super+F1 / Super+F2) (14/12/2026)
- **Quoi** : deux commandes avec recherche en direct (fzf, correspondance exacte), ouvertes
  aussi par Super+F1 / Super+F2 dans une fenêtre kitty flottante centrée (1100×650).
  - `raccourcis` : les raccourcis Hyprland sont lus **automatiquement** : 
    `aide/extraire-raccourcis.lua` exécute la vraie config (hyprland.lua → keybinds.lua,
    états Quickshell) avec un faux objet `hl` qui note chaque `bind`. Touches affichées en
    AZERTY (code:10 → &, twosuperior → ², XF86… → Fn+F…). Description : commentaire
    `-- aide: …` sur la ligne du bind (ajouté pour Super+Espace et la loupe), sinon devinée
    d'après l'action. Le reste (ZenBook, kitty, yazi, Firefox, VS Code, wiremix, wlctl,
    bluetui, Discord, Claude Code, commandes snapper / gh / git / nmcli) est dans
    `aide/raccourcis.txt`, maintenu à la main ; chaque raccourci y a été vérifié dans la
    config réelle (table de kitty, omni.ja de Firefox) ou la doc officielle (PDF VS Code,
    docs Claude Code, README yazi / wlctl / wiremix / bluetui). Discord : non vérifiable
    (site d'aide inaccessible aux outils), section à compléter à la main.
  - `outils` : liste calculée à chaque lancement (`pacman -Qqe`, AUR via `pacman -Qqm`),
    descriptions françaises dans `aide/outils.txt` (sinon description pacman « à traduire »),
    origine : partie 43PR ou « Ajouts Kévin » de packages.txt, ou ligne « **Paquets** » /
    commande pacman de ce journal ; sinon « ⚠ NON SUIVI ».
- **Constat au 14/12/2026** : 15 paquets non suivis : socle de l'installation Arch (base,
  linux, linux-firmware, intel-ucode, mesa, vulkan-intel, intel-media-driver, sof-firmware,
  sudo, nano, man-db, btrfs-progs), intel-gpu-tools, wev, yay-bin-debug.
- **Détails** : les couleurs suivent le thème (palette 16 couleurs du terminal, `fzf
  --color=16`). La fenêtre utilise `remember_window_size=no`, sinon kitty impose la taille
  de sa dernière fenêtre et ignore la règle `size`. Hyprland : motif de classe en
  expression régulière (`^(aide-memoire)$`), pas en motif Lua.
- **Fichiers dépôt** : `bin/raccourcis`, `bin/outils`, `aide/aide_commun.py`,
  `aide/extraire-raccourcis.lua`, `aide/raccourcis.txt`, `aide/outils.txt`,
  `.config/hypr/keybinds.lua`, `.config/hypr/rules.lua`, `AIDE-MEMOIRE.md`, `packages.txt`.
- **Hors dépôt** : liens `~/.local/bin/raccourcis` et `~/.local/bin/outils` (le PATH de
  zsh contient déjà `~/.local/bin`, ligne 93 du .zshrc).
- **Paquets** : `lua` (déjà présent comme dépendance, rendu explicite), `fzf` (déjà suivi).
- **Statut** : actif.

### Tri des paquets : 16 paquets désinstallés (15/12/2026)
- **Quoi** : désinstallation (`pacman -Rns`, 70 paquets avec les dépendances, ~226 Mio)
  des applications graphiques remplacées par des équivalents terminal ; snapshot snapper
  « Avant tri des paquets » pris juste avant.
- **Abandonnés (15/12/2026)** :
  - `mpvpaper` abandonné (15/12/2026) : fonds d'écran vidéo. Le sélecteur de fonds
    (non modifié) sait encore en lancer : choisir une vidéo n'aura plus d'effet.
    `live-wallpaper-pause.sh` n'est plus lancé au démarrage (le script reste).
  - `gpu-screen-recorder` abandonné (15/12/2026) : Super+R (enregistrement vidéo)
    désactivé, gardé en commentaire dans keybinds.lua.
  - `tesseract`, `tesseract-data-eng` abandonnés (15/12/2026) : Maj+F12 (OCR) désactivé,
    gardé en commentaire.
  - `network-manager-applet` abandonné (15/12/2026) : `nm-applet` retiré du démarrage ;
    Wi-Fi par wlctl.
  - `blueman` abandonné (15/12/2026) : Bluetooth par bluetui.
  - `pavucontrol` abandonné (15/12/2026) : son par wiremix.
  - `thunar`, `thunar-volman`, `thunar-archive-plugin`, `tumbler` abandonnés (15/12/2026) :
    Super+E ouvre yazi dans kitty (`fileManager = "kitty -e yazi"`) ; yazi devient
    l'application par défaut des dossiers ; `udiskie` remplace thunar-volman.
  - `xed` abandonné (15/12/2026) : éditeur de texte par VS Code ou dans le terminal.
  - `nwg-look` abandonné (15/12/2026) : thème GTK déjà géré par le script de thème 43PR.
  - `nvtop` abandonné (15/12/2026) : pas de carte graphique dédiée (btop suffit).
  - `flatpak` abandonné (15/12/2026) : aucune application Flatpak ; les pages Mises à jour
    et Stockage de Quickshell vérifient sa présence et l'ignorent.
  - `wev` abandonné (15/12/2026) : installé seulement pour un diagnostic.
  - `hyprlock` : déjà absent (retiré par le dépôt amont), rien à faire.
- **Fichiers dépôt** : `.config/hypr/hyprland.lua` (fileManager, démarrage : nm-applet et
  live-wallpaper-pause retirés, udiskie ajouté), `.config/hypr/keybinds.lua` (Super+R et
  Maj+F12 en commentaire), `.config/hypr/rules.lua` (règles pavucontrol, blueman,
  nm-connection-editor retirées), `bin/raccourcis` (yazi lancé par `kitty -e` reconnu),
  `packages.txt`, `aide/outils.txt`, `AIDE-MEMOIRE.md`.
- **Hors dépôt** : `~/.config/mimeapps.list` : `inode/directory=yazi.desktop`
  (`xdg-mime default yazi.desktop inode/directory`).
- **Paquets** : `udiskie` (montage automatique des clés USB, lancé par Hyprland, sans icône).
- **Laissés en place** : configs `.config/xed` et `.config/nwg-look` du dépôt amont
  (sans effet, recréées par update.sh) ; réglage OCR de Quickshell (sans effet).
- **Statut** : actif.

### Fenêtres flottantes : déplacer / redimensionner au pavé tactile (15/12/2026)
- **Constat** : les raccourcis existaient et étaient actifs (Super+Espace bascule en
  flottant, Super+clic gauche déplace, Super+clic droit redimensionne), mais au pavé
  tactile il faut garder Super, enfoncer le pavé et glisser en même temps.
- **Quoi** : deux raccourcis « souris » sur des touches du clavier (possibilité prévue par
  Hyprland pour les pavés tactiles) : Super+Ctrl maintenus + glisser un doigt = déplacer,
  Super+Alt maintenus + glisser un doigt = redimensionner.
- **Fichiers dépôt** : `.config/hypr/keybinds.lua`, `bin/raccourcis` (noms des touches),
  `AIDE-MEMOIRE.md`.
- **Paquets / hors dépôt** : aucun.
- **Statut** : actif, à confirmer par un test au pavé tactile.

### Écran de verrouillage : fond d'écran flouté au lieu des fenêtres (15/12/2026)
- **Constat** : Lock.qml affiche déjà par défaut le fond d'écran flouté (réglages par
  défaut : « Use wallpaper », flou 85 %), mais il lit le fond actuel dans
  `~/.cache/43pr/last-wallpaper`, écrit seulement par le sélecteur de fonds. Le fond ayant
  été posé par l'installateur (script de thème, `~/.local/state/43pr/state.json`), ce
  fichier n'existait pas : repli sur une capture d'écran, donc fenêtres visibles.
- **Quoi** : `wallpaper-restore.sh` (lancé à chaque démarrage de Hyprland) écrit ce fichier
  à partir de `state.json`. Lock.qml, le sélecteur et leurs réglages ne sont pas modifiés.
  Vérifié avec l'aperçu (`qs ipc call lock preview`) : fond flouté, aucune fenêtre.
- **Fichiers dépôt** : `.config/hypr/scripts/wallpaper-restore.sh`.
- **Hors dépôt** : `~/.cache/43pr/last-wallpaper` (recréé automatiquement).
- **Paquets** : aucun.
- **Statut** : actif.

### Barre : waybar remplace la barre Quickshell (15/12/2026)
- **Quoi** : barre waybar d'après https://github.com/cooxeo/waybar-config (commit db4209c,
  3 fichiers : config, style, palette grise), en haut. Quickshell reste lancé pour tout le
  reste (verrouillage, menus, sélecteur de fonds, réglages, notifications, sons) ; seule sa
  barre est masquée (`services/BarBus.qml` : `visible: false`).
- **Adaptations de la config d'origine** :
  - clics Bluetooth / Wi-Fi / son : bluetui / wlctl / wiremix dans un kitty flottant centré
    900×600 (`tui.sh`, classe `waybar-<appli>`, règle `waybar-tui` de rules.lua), un second
    clic referme ; clic droit sur le son : couper (l'original : blueman-manager,
    nm-connection-editor, couper au clic gauche) ;
  - marche/arrêt : menu d'alimentation Quickshell (`qs ipc call powermenu toggle`) ;
    l'original faisait `hyprctl dispatch exit` (fermeture de session sans confirmation,
    de plus invalide avec la config Lua de Hyprland 0.57) ;
  - nouvelle icône de notifications (`notifications.sh`) : nombre = taille de l'historique
    `~/.cache/43pr/notifications.json`, même calcul que la barre Quickshell (pas de notion de
    « non lu » dans Quickshell) ; état « ne pas déranger » via `qs ipc call notifications
    isDnd`. Clic : panneau Quickshell ancré au bord droit (`qs ipc call sidepanel toggleAt
    <écran> right 40 0`, sinon il s'ouvre à gauche, ancienne place de la barre) ; clic
    droit : ne pas déranger. Le panneau lui-même n'est pas modifié ;
  - horloge en français (`locale` + format `{:L…}`), clic sur l'horloge (swaync) retiré,
    police du calendrier corrigée (« Awaita Mono » n'existe pas) ;
  - icône Wi-Fi selon le signal, couleurs d'alerte de la batterie (30 % / 20 %).
- **Couleurs** : modèle `.config/43pr/templates/waybar-colors.css` ajouté aux cibles du script
  de thème (`targets.toml`, cible `[waybar]`) → `~/.config/waybar/colors.css` (généré, ignoré
  par git), waybar rechargé par SIGUSR2 à chaque changement de fond d'écran. Matugen et les
  autres cibles inchangés.
- **Raccourci** : Super+Maj+W affiche / masque waybar (`pkill -SIGUSR1 -x waybar`) au lieu de
  la barre Quickshell.
- **Piège rencontré** : les icônes Font Awesome (caractères spéciaux) se perdent si on recopie
  la config à la main : config régénérée par script depuis le fichier original.
- **Fichiers dépôt** : `.config/waybar/{config.jsonc,style.css,notifications.sh,tui.sh}`,
  `.config/43pr/templates/waybar-colors.css`, `.config/43pr/targets.toml`,
  `.config/quickshell/services/BarBus.qml`, `.config/hypr/hyprland.lua` (démarrage de waybar),
  `.config/hypr/keybinds.lua`, `.config/hypr/rules.lua`, `.gitignore`, `packages.txt`,
  `aide/outils.txt`, `aide/raccourcis.txt`, `AIDE-MEMOIRE.md`.
- **Hors dépôt** : liens `~/.config/waybar/*` et `~/.config/43pr/templates/waybar-colors.css`
  (créés par install.sh comme les autres fichiers de .config), `~/.config/waybar/colors.css`
  (généré par `theme.py apply`).
- **Paquets** : `waybar` (+ 13 dépendances), `jq` (déjà présent, rendu suivi).
- **Statut** : actif.

### Démarrage : écran de connexion greetd + tuigreet (15/12/2026)
- **Constat** : `~/.zprofile` fonctionnait (Hyprland avait pour parent direct `login`) ;
  l'« invite de commande » au démarrage était la connexion console de tty1
  (`zenbook login:`), après laquelle Hyprland démarrait seul.
- **Choix** : greetd + tuigreet (écran de connexion texte), plutôt que connexion automatique
  puis verrouillage Quickshell. Sécurité identique à avant : pas de session ouverte sans mot
  de passe ; le trousseau est déverrouillé par le mot de passe de connexion.
- **Quoi** : greetd sur tty1 (remplace getty@tty1, `Conflicts=` du service) lance
  `tuigreet --time --remember --asterisks --greeting '…' --cmd start-hyprland` sous
  l'utilisateur `greeter` ; après le mot de passe, `start-hyprland`. PAM de greetd complété
  par `pam_gnome_keyring.so` (auth + session auto_start), comme `/etc/pam.d/login`.
- **Vérifié après redémarrage** : chaîne greetd → start-hyprland → Hyprland ; waybar,
  Quickshell (barre masquée), udiskie, hypridle lancés ; nm-applet absent ; trousseau
  `login` déverrouillé, `gh auth status` : (keyring). Message sans effet dans le journal :
  « gkr-pam: couldn't unlock the login keyring » pour l'utilisateur `greeter` (aucun
  processus ne reste sous cet utilisateur).
- **Secours** : Ctrl+Alt+F2 = console ; `sudo systemctl disable greetd` puis redémarrer pour
  revenir à la connexion console (le `.zprofile` relance Hyprland).
- **Fichiers dépôt** : `system/etc/greetd/config.toml`, `system/etc/pam.d/greetd`,
  `packages.txt`, `aide/outils.txt`, `AIDE-MEMOIRE.md`.
- **Hors dépôt** : `/etc/greetd/config.toml`, `/etc/pam.d/greetd` (copies dans `system/`),
  service `greetd.service` activé.
- **Paquets** : `greetd`, `greetd-tuigreet`.
- **Statut** : actif.

### waybar : batterie stable, panneau de notifications sous la barre (15/12/2026)
- **Batterie** : un clic basculait vers `format-alt` (`{icon}{capacity}%`, sans espace),
  d'où l'impression que l'icône rapetissait. `format-alt` retiré (le clic ne change plus
  rien) ; espace ajouté dans `format-full`.
- **Panneau de notifications** : ouvert au bord droit en mode « vertical », il ignorait la
  barre du haut et la recouvrait. Il est maintenant ouvert en mode « barre en haut »
  (`qs ipc call sidepanel toggleAt <écran> top <largeur − 30> 31`, 31 px = hauteur de
  waybar) : Quickshell le place 4 px sous la barre. Côté droit et hauteur réduite par les
  réglages existants du panneau (Réglages → Side panel : PANEL SIDE = right, HEIGHT = 85 %),
  écrits dans `~/.config/quickshell/state/sidepanel-state.json`. Code du panneau inchangé.
- **Icône « réglage » avec 5 %** : c'est la luminosité de l'écran (module `backlight`,
  icône soleil de Font Awesome), rien à changer.
- **Fichiers dépôt** : `.config/waybar/config.jsonc`, `.config/waybar/notifications.sh`.
- **Hors dépôt** : `~/.config/quickshell/state/sidepanel-state.json` (dossier state/ ignoré
  par git ; modifiable par l'interface de réglages).
- **Paquets** : aucun.
- **Statut** : actif.

### Orphelins de l'installation AUR retirés (15/12/2026)
- **Constat** : après le tri des paquets, `pacman -Qdtq` listait encore `meson` (outil de
  compilation installé le 14/12 pour construire mpvpaper) et `mpvpaper-debug` ;
  `yay-bin-debug` (symboles de débogage de yay, installé explicitement) ne servait à rien.
- **Quoi** : `pacman -Rns meson mpvpaper-debug yay-bin-debug`, qui a aussi retiré `ninja` et
  `python-tqdm`. Plus aucun orphelin (`pacman -Qdtq` vide).
- **Abandonnés (15/12/2026)** : `meson`, `mpvpaper-debug`, `yay-bin-debug`, `ninja`,
  `python-tqdm` (aucun n'était dans packages.txt).
- **Fichiers dépôt / hors dépôt** : aucun. **Paquets** : aucun ajouté.
- **Statut** : fait.

---

## Réinstallation

Ordre des opérations sur une installation neuve (Arch installé sur btrfs avec les
sous-volumes `@`, `@home`, `@log`, `@pkg`, `@snapshots`).

### Avant `./install.sh`

```sh
# Dépôt (en premier : les étapes suivantes lisent ~/dotfiles/system/)
sudo pacman -S --needed git
git clone https://github.com/Sac2Riz/43PR.git ~/dotfiles
git -C ~/dotfiles config user.name "Sac2Riz"
git -C ~/dotfiles config user.email "22239092+Sac2Riz@users.noreply.github.com"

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

# Trousseau déverrouillé à la connexion (PAM, lignes optional)
sudo pacman -S --needed gnome-keyring libsecret
sudo cp /etc/pam.d/login /etc/pam.d/login.avant-keyring
sudo install -m 644 ~/dotfiles/system/etc/pam.d/login /etc/pam.d/login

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

# hypridle (normalement déjà fait par install.sh via USER_SERVICES)
systemctl --user enable --now hypridle.service

# Entrées du lanceur pour bluetui et wlctl
mkdir -p ~/.local/share/applications
for f in bluetui wlctl; do
    ln -sfn ~/dotfiles/home/.local/share/applications/$f.desktop ~/.local/share/applications/$f.desktop
done

# Commandes raccourcis et outils (Super+F1 / Super+F2)
mkdir -p ~/.local/bin
ln -sfn ~/dotfiles/bin/raccourcis ~/.local/bin/raccourcis
ln -sfn ~/dotfiles/bin/outils ~/.local/bin/outils

# yazi pour ouvrir les dossiers
xdg-mime default yazi.desktop inode/directory

# Panneau de notifications à droite, 85 % de hauteur (réglages Quickshell, si absents)
[ -e ~/.config/quickshell/state/sidepanel-state.json ] || echo '{"panelSide": "right", "panelHeight": 85}' > ~/.config/quickshell/state/sidepanel-state.json

# Couleurs de waybar (génère ~/.config/waybar/colors.css depuis la palette actuelle)
python3 ~/.config/43pr/bin/theme.py apply

# Firefox navigateur par défaut
env -u BROWSER xdg-settings set default-web-browser firefox.desktop
xdg-mime default firefox.desktop x-scheme-handler/http x-scheme-handler/https text/html application/xhtml+xml

# Écran de connexion greetd + tuigreet (à activer sans --now : il prendrait tty1)
sudo pacman -S --needed greetd greetd-tuigreet
sudo install -m 644 ~/dotfiles/system/etc/greetd/config.toml /etc/greetd/config.toml
sudo install -m 644 ~/dotfiles/system/etc/pam.d/greetd /etc/pam.d/greetd
sudo systemctl enable greetd.service

# GitHub (après une reconnexion pour que le trousseau soit ouvert ;
# GitHub.com, HTTPS, Yes, navigateur) : le jeton va dans gnome-keyring
gh auth login
grep -q oauth_token ~/.config/gh/hosts.yml && echo 'ATTENTION : jeton en clair'
```
