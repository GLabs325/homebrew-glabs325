#!/usr/bin/env bash
# Réservé au workflow GitHub : enregistre et envoie les fichiers modifiés d'un dossier.
#
#   scripts/commit-updates.sh Casks
set -euo pipefail
cd "$(dirname "$0")/.."

folder="$1"
if git diff --quiet -- "$folder"; then
  echo "Aucun fichier modifié dans ${folder}."
  exit 0
fi

names="$(git diff --name-only -- "$folder" | xargs -n1 basename | sed 's/\.rb$//' | paste -sd, -)"
git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git commit -m "${folder} : mise à jour automatique (${names})" \
  -m "Version lue dans le fichier de mises à jour de l'app, empreinte calculée sur les fichiers publiés." -- "$folder"
git push
