#!/bin/sh
# Clone les dépôts de code de Dramatoons dans l'espace de travail, et branche sur chacun, comme sur le workspace,
# le hook commit-msg de .githooks/ (format des messages de commit). Les dossiers déjà présents ne sont pas reclonés.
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

# Chemin relatif à la racine de chaque dépôt
git config core.hooksPath .githooks
for dossier in api front extension; do
    git -C "$dossier" config core.hooksPath ../.githooks
done
