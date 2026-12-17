#!/usr/bin/env bash
# Cherche une nouvelle version publiée du CLI LocalePilot et met la formule à jour.
# Lancé deux fois par jour par .github/workflows/update-casks.yml ; utilisable à la main. Ne fait ni commit ni push.
#
# Le CLI porte la version de l'app, mais sa publication est approuvée à part : tant que ses trois archives
# ne sont pas en ligne, la formule garde l'ancienne version.
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/appcast.sh

APPCAST_URL="${LOCALEPILOT_APPCAST_URL:-https://localepilot.app/updates/appcast.xml}"
formula="Formula/localepilot-cli.rb"

entry="$(curl -fsSL "$APPCAST_URL" | latest_stable)"
read -r version _ tag _ <<< "$entry"
if ! [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || [ "$tag" != "v${version}" ]; then
  echo "localepilot-cli : fichier de mises à jour inattendu (version « ${version} », étiquette « ${tag} »), rien changé." >&2
  exit 1
fi

current="$(sed -nE 's/^  version "(.*)"/\1/p' "$formula" | head -1)"
if [ "$version" = "$current" ]; then echo "localepilot-cli : à jour (${current})."; exit 0; fi
if [ "$(printf '%s\n%s\n' "$version" "$current" | sort -V | head -1)" = "$version" ]; then
  echo "localepilot-cli : la version annoncée (${version}) est plus ancienne que la formule (${current}), rien changé." >&2
  exit 1
fi

for platform in macos-arm64 linux-x64 linux-arm64; do
  url="https://localepilot.app/updates/download/v${version}/localepilot-${version}-${platform}.tar.gz"
  code="$(curl -sIL --retry 3 -o /dev/null -w '%{http_code}' "$url" || true)"
  case "$code" in
    200) ;;
    404) echo "localepilot-cli : ${version} pas encore publié (${platform}), la formule reste en ${current}."; exit 0 ;;
    *) echo "localepilot-cli : réponse inattendue du site (code ${code}), rien changé." >&2; exit 1 ;;
  esac
done

echo "localepilot-cli : nouvelle version ${current} -> ${version}, mise à jour de la formule."
scripts/update-cli.sh "$version"
