#!/bin/sh
# Clone les autres dépôts de Dramatoons dans l'espace de travail, et branche sur chacun, comme sur le workspace,
# les hooks de .githooks/ (format des messages de commit et des noms de branche, taille des fichiers chargés en entier, chemins visés par les règles). Les dossiers déjà présents ne sont pas reclonés.
set -e
cd "$(dirname "$0")"

clone() {
    if [ -d "$2" ]; then
        echo "$2 : déjà présent"
    else
        git clone "https://github.com/remi-leconte/$1.git" "$2"
    fi
}

clone dramatoons-api                api
clone dramatoons-front              front
clone dramatoons-browser-extension   extension
clone skeleton-reverse-proxy         proxy

# Dépôt privé : cloné seulement par un compte qui y a accès, sans demande d'identifiants sinon
GIT_TERMINAL_PROMPT=0 clone dramatoons-exploitation exploitation ||
    echo "exploitation : dépôt privé non cloné (accès requis : gh auth login puis gh auth setup-git, et relancer)"

# Chemin relatif à la racine de chaque dépôt
git config core.hooksPath .githooks
for dossier in api front extension proxy exploitation; do
    # exploitation/ manque quand le dépôt privé n'a pas pu être cloné
    if [ -d "$dossier" ]; then
        git -C "$dossier" config core.hooksPath ../.githooks
    fi
done
