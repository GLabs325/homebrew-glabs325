# À charger avec `source`. Contrôle de la signature Developer ID de GLabs325 et de la notarisation Apple (macOS requis).
TEAM_ID="AU29J2K98M"

require_signature() {
  local label="$1" file="$2"
  local requirement="anchor apple generic and certificate leaf[subject.OU] = \"${TEAM_ID}\" and notarized"
  if ! codesign --verify --strict --check-notarization -R="$requirement" "$file"; then
    echo "${label} : signature ou notarisation refusée, rien changé." >&2
    return 1
  fi
}
