"""Fonctions communes à « raccourcis » et « outils » (~/dotfiles/bin).

Les couleurs utilisent la palette 16 couleurs du terminal : elles suivent donc
le thème de kitty (généré par matugen) sans rien configurer de plus.
"""
import os
import shutil
import subprocess
import sys
import unicodedata

COULEUR = sys.stdout.isatty() or os.environ.get("AIDE_COULEUR") == "1"


def c(code, texte):
    return f"\033[{code}m{texte}\033[0m" if COULEUR else texte


def titre(t):        return c("1;34", t)      # accent du thème
def touche(t):       return c("1;36", t)
def discret(t):      return c("2", t)
def alerte(t):       return c("1;31", t)
def jaune(t):        return c("33", t)


def largeur(texte):
    """Largeur affichée (accents = 1 colonne, caractères asiatiques larges = 2)."""
    n = 0
    for ch in texte:
        if unicodedata.combining(ch):
            continue
        n += 2 if unicodedata.east_asian_width(ch) in ("W", "F") else 1
    return n


def cadrer(texte, n):
    return texte + " " * max(0, n - largeur(texte))


def tableau(lignes, colonnes):
    """lignes : liste de tuples de textes bruts ; colonnes : liste de (largeur_max, fonction_couleur).
    Renvoie des chaînes alignées (la dernière colonne n'est pas cadrée)."""
    larg = []
    for i, (lmax, _) in enumerate(colonnes[:-1]):
        vu = max((largeur(l[i]) for l in lignes if len(l) > i), default=0)
        larg.append(min(vu, lmax))
    sortie = []
    for l in lignes:
        morceaux = []
        for i, val in enumerate(l):
            coul = colonnes[i][1]
            if i < len(larg):
                v = val if largeur(val) <= larg[i] else val[: larg[i] - 1] + "…"
                morceaux.append(coul(cadrer(v, larg[i])))
            else:
                morceaux.append(coul(val))
        sortie.append("  ".join(morceaux))
    return sortie


def afficher(lignes, entete, invite="Rechercher : "):
    """Affiche dans fzf (recherche en direct) ; sans terminal ou avec --texte : sortie brute."""
    if "--texte" in sys.argv or not sys.stdout.isatty() or not shutil.which("fzf"):
        print("\n".join(lignes))
        return
    texte = "\n".join(lignes)
    subprocess.run(
        [
            "fzf", "--ansi", "--exact", "--no-sort", "--tiebreak=index", "--layout=reverse",
            "--color=16", "--info=inline-right", "--no-multi", "--border=rounded",
            "--prompt", invite, "--header", entete, "--header-first",
            "--bind", "enter:clear-query", "--bind", "esc:abort",
        ],
        input=texte, text=True,
    )
