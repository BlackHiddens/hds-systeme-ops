#!/bin/sh
# Les contrôles que GitHub lance à chaque changement. À la main :
#   cd controles && npm ci && npx playwright install chromium && sh tout.sh
# Il faut aussi hemtt (github.com/BrettMayson/HEMTT) dans le PATH.
# Ils ne remplacent pas l'essai en jeu.
cd "$(dirname "$0")" || exit 1
rm -rf sortie
echec=0
for controle in "node generateur.js" "sh scripts.sh" "node diagnostic.js" "node ../mod/construire.js"; do
  echo
  echo "=== $controle"
  $controle || echec=1
done
exit $echec
