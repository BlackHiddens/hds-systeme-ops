#!/bin/sh
# Syntaxe de tous les scripts, et des missions écrites par le générateur
# (controles/sortie). HEMTT vérifie un mod : on lui en fabrique un jetable.
set -e
racine=$(cd "$(dirname "$0")/.." && pwd)
essai=$(mktemp -d)
trap 'rm -rf "$essai"' EXIT
mission="$essai/addons/hds"
mkdir -p "$essai/.hemtt" "$mission"
printf 'name = "hds"\nprefix = "hds"\nmainprefix = "z"\n\n[version]\nmajor = 1\nminor = 0\npatch = 0\nbuild = 0\ngit_hash = 0\n' > "$essai/.hemtt/project.toml"
printf 'z\\hds\\addons\\hds' > "$mission/\$PBOPREFIX\$"
printf 'class CfgPatches { class hds { units[] = {}; weapons[] = {}; requiredVersion = 2.18; requiredAddons[] = {}; }; };\n' > "$mission/config.cpp"

# Le code tiers (engima) et les archives ne sont pas vérifiés.
(cd "$racine" && git ls-files -co --exclude-standard -- '*.sqf' '*.hpp' '*.h' '*.inc' ':!engima' ':!archive' ':!hdssystem/_archive' | tar cf - -T -) | (cd "$mission" && tar xf -)
if [ -d "$racine/controles/sortie" ]; then cp -r "$racine/controles/sortie" "$mission/missions_generees"; fi

cd "$essai"
# Les conseils de style sont nombreux : on n'affiche tout qu'en cas d'erreur.
if hemtt check > rapport.txt 2>&1; then
  echo "  ok     syntaxe de tous les scripts"
else
  cat rapport.txt
  echo "  ECHEC  un script ne se charge pas : voir les lignes « error » ci-dessus"
  exit 1
fi
