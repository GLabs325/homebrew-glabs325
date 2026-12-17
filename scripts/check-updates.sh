#!/usr/bin/env bash
# Cherche une nouvelle version publiée de Ramille ou de LocalePilot et met le cask à jour.
# Lancé deux fois par jour par .github/workflows/update-casks.yml ; utilisable à la main.
# Ne fait ni commit ni push. Nécessite curl et python3.
#
# Garde de sécurité : la version, le build et l'étiquette viennent de la même entrée stable du fichier de mises à jour
# (appcast Sparkle) et doivent concorder. Si le système minimal change, le script s'arrête en erreur
# sans rien modifier : le cask demande alors une relecture humaine.
set -euo pipefail
cd "$(dirname "$0")/.."

RAMILLE_APPCAST_URL="${RAMILLE_APPCAST_URL:-https://ramille.app/updates/appcast.xml}"
LOCALEPILOT_APPCAST_URL="${LOCALEPILOT_APPCAST_URL:-https://localepilot.app/updates/appcast.xml}"
status=0

macos_name() {
  case "$1" in
    11) echo bigsur ;; 12) echo monterey ;; 13) echo ventura ;; 14) echo sonoma ;;
    15) echo sequoia ;; 26) echo tahoe ;; *) echo "inconnu-$1" ;;
  esac
}

latest_stable() {
  python3 -c '
import sys, xml.etree.ElementTree as ET
S = "{http://www.andymatuschak.org/xml-namespaces/sparkle}"
items = [item for item in ET.parse(sys.stdin).iter("item") if item.find(S + "channel") is None]
best = max(items, key=lambda item: int(item.findtext(S + "version")))
tag = best.find("enclosure").get("url").split("/updates/download/")[1].split("/")[0]
print(best.findtext(S + "shortVersionString"), best.findtext(S + "version"), tag, best.findtext(S + "minimumSystemVersion"))'
}

check() {
  local app="$1" appcast_url="$2"
  local cask="Casks/${app}.rb" entry tag version build new current minimum minmac cask_mac expected

  entry="$(curl -fsSL "$appcast_url" | latest_stable)"
  read -r version build tag minimum <<< "$entry"
  if [ "$app" = "ramille" ]; then expected="v${version}-b${build}"; new="${version},${build}"; else expected="v${version}"; new="$version"; fi
  if ! [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && "$build" =~ ^[0-9]+$ ]] || [ "$tag" != "$expected" ]; then
    echo "${app} : fichier de mises à jour inattendu (version « ${version} », étiquette « ${tag} »), rien changé." >&2; status=1; return
  fi

  current="$(sed -nE 's/^  version "(.*)"/\1/p' "$cask" | head -1)"
  if [ "$new" = "$current" ]; then echo "${app} : à jour (${current})."; return; fi
  if [ "$(printf '%s\n%s\n' "$new" "$current" | sort -V | head -1)" = "$new" ]; then
    echo "${app} : la version annoncée (${new}) est plus ancienne que le cask (${current}), rien changé." >&2; status=1; return
  fi

  minmac="${minimum%%.*}"
  cask_mac="$(sed -nE 's/^  depends_on macos: :([a-z]+).*/\1/p' "$cask" | head -1)"
  if [ "$(macos_name "$minmac")" != "$cask_mac" ]; then
    echo "${app} : le système minimal annoncé (macOS ${minmac}) ne correspond plus au cask (:${cask_mac}). Relecture humaine nécessaire, cask inchangé." >&2
    status=1; return
  fi

  echo "${app} : nouvelle version ${current} -> ${new}, mise à jour du cask."
  if [ "$app" = "ramille" ]; then scripts/update-cask.sh ramille "$version" "$build"; else scripts/update-cask.sh localepilot "$version"; fi
}

check ramille "$RAMILLE_APPCAST_URL"
check localepilot "$LOCALEPILOT_APPCAST_URL"
exit "$status"
