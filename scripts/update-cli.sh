#!/usr/bin/env bash
# Met à jour la version et les trois empreintes de la formule du CLI LocalePilot.
#
#   scripts/update-cli.sh 1.1.1
#
# Chaque archive doit contenir exactement deux fichiers ordinaires : localepilot et EULA.txt.
# Le binaire macOS doit porter la signature de GLabs325 et être notarisé. Les archives Linux ne sont pas signées :
# leur empreinte est seulement calculée. Aucun binaire n'est exécuté. Ne fait ni commit ni push.
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/signature.sh

version="${1:-}"
if ! [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Usage : scripts/update-cli.sh <version>" >&2
  exit 2
fi

formula="Formula/localepilot-cli.rb"
base="https://localepilot.app/updates/download/v${version}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

for platform in macos-arm64 linux-x64 linux-arm64; do
  echo "Téléchargement de ${base}/localepilot-${version}-${platform}.tar.gz"
  curl -fsSL "${base}/localepilot-${version}-${platform}.tar.gz" -o "${tmp}/${platform}.tar.gz"
  members="$(tar -tzf "${tmp}/${platform}.tar.gz" | LC_ALL=C sort)"
  types="$(tar -tvzf "${tmp}/${platform}.tar.gz" | cut -c1 | sort -u)"
  if [ "$members" != $'EULA.txt\nlocalepilot' ] || [ "$types" != "-" ]; then
    echo "localepilot-cli : contenu inattendu dans l'archive ${platform}, rien changé." >&2
    exit 1
  fi
done

tar -xOzf "${tmp}/macos-arm64.tar.gz" localepilot > "${tmp}/localepilot"
require_signature localepilot-cli "${tmp}/localepilot"

python3 - "$formula" "$version" "$tmp" > "${tmp}/formula.rb" <<'PYTHON'
import hashlib, pathlib, re, sys

formula, version, folder = pathlib.Path(sys.argv[1]), sys.argv[2], pathlib.Path(sys.argv[3])


def replace_once(pattern, replacement, text):
    text, count = re.subn(pattern, replacement, text, flags=re.M)
    if count != 1:
        sys.exit(f"localepilot-cli : formule inattendue ({pattern}), rien changé.")
    return text


text = replace_once(r'^  version ".*"$', f'  version "{version}"', formula.read_text(encoding="utf-8"))
for platform in ("macos-arm64", "linux-x64", "linux-arm64"):
    digest = hashlib.sha256((folder / f"{platform}.tar.gz").read_bytes()).hexdigest()
    url = f"https://localepilot.app/updates/download/v{version}/localepilot-{version}-{platform}.tar.gz"
    text = replace_once(
        rf'^( +)url ".*-{platform}\.tar\.gz"\n +sha256 ".*"$',
        rf'\g<1>url "{url}"\n\g<1>sha256 "{digest}"',
        text,
    )
sys.stdout.buffer.write(text.encode("utf-8"))
PYTHON
ruby -c "${tmp}/formula.rb" >/dev/null
cat "${tmp}/formula.rb" > "$formula"

echo "version ${version}"
git --no-pager diff --stat -- "$formula" || true
echo "Relire 'git diff', puis valider."
