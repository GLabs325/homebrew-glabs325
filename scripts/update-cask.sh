#!/usr/bin/env bash
# Met à jour le numéro de version et l'empreinte d'un cask après une nouvelle release.
#
#   scripts/update-cask.sh ramille 1.0.1 1000123    (version puis numéro de build : le tag est v1.0.1-b1000123)
#   scripts/update-cask.sh localepilot 1.0.1        (le tag est v1.0.1)
#
# Le script télécharge le DMG publié, calcule son empreinte SHA-256 et réécrit les lignes `version` et `sha256`
# du cask. Il ne fait ni commit ni push : relire `git diff`, puis valider.
# Le DMG doit porter la signature Developer ID de GLabs325 et être notarisé par Apple, sinon le cask reste inchangé
# (macOS requis). Il n'est jamais ouvert ni monté ; il est supprimé après le calcul.
set -euo pipefail

TEAM_ID="AU29J2K98M"
cd "$(dirname "$0")/.."

app="${1:-}"
version="${2:-}"
build="${3:-}"
if [ -z "$app" ] || [ -z "$version" ]; then
  echo "Usage : scripts/update-cask.sh ramille <version> <build> | localepilot <version>" >&2
  exit 2
fi

case "$app" in
  ramille)
    [ -n "$build" ] || { echo "Ramille : le numéro de build est obligatoire (tag v<version>-b<build>)." >&2; exit 2; }
    base="https://ramille.app/updates/download"
    tag="v${version}-b${build}"
    file="Ramille-${version}.dmg"
    cask="Casks/ramille.rb"
    newversion="${version},${build}"
    ;;
  localepilot)
    base="https://localepilot.app/updates/download"
    tag="v${version}"
    file="LocalePilot-${version}-macos.dmg"
    cask="Casks/localepilot.rb"
    newversion="${version}"
    ;;
  *)
    echo "App inconnue : ${app} (ramille ou localepilot)." >&2
    exit 2
    ;;
esac

base="${base}/${tag}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

echo "Téléchargement de ${base}/${file}"
curl -fsSL "${base}/${file}" -o "${tmp}/app.dmg"
requirement="anchor apple generic and certificate leaf[subject.OU] = \"${TEAM_ID}\" and notarized"
if ! codesign --verify --strict --check-notarization -R="$requirement" "${tmp}/app.dmg"; then
  echo "${app} : signature ou notarisation refusée, cask inchangé." >&2
  exit 1
fi
sha="$(shasum -a 256 "${tmp}/app.dmg" | cut -d' ' -f1)"

sed -E "s/^  version \".*\"/  version \"${newversion}\"/; s/^  sha256 \".*\"/  sha256 \"${sha}\"/" "$cask" > "${tmp}/cask.rb"
cat "${tmp}/cask.rb" > "$cask"
if command -v ruby >/dev/null 2>&1; then ruby -c "$cask" >/dev/null; fi

echo "version ${newversion}"
echo "sha256  ${sha}"
git --no-pager diff --stat -- "$cask" || true
echo "Relire 'git diff', puis : git commit -am \"${app} ${newversion}\" && git push"
