# À charger avec `source`. Lit un fichier de mises à jour (appcast Sparkle) sur l'entrée standard et affiche
# la dernière entrée stable : version, build, étiquette, système minimal.
latest_stable() {
  python3 -c '
import sys, xml.etree.ElementTree as ET
S = "{http://www.andymatuschak.org/xml-namespaces/sparkle}"
items = [item for item in ET.parse(sys.stdin).iter("item") if item.find(S + "channel") is None]
best = max(items, key=lambda item: int(item.findtext(S + "version")))
tag = best.find("enclosure").get("url").split("/updates/download/")[1].split("/")[0]
print(best.findtext(S + "shortVersionString"), best.findtext(S + "version"), tag, best.findtext(S + "minimumSystemVersion"))'
}
