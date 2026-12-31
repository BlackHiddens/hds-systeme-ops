# Dépannage

Commencez par le bouton **Diagnostic** du [générateur](https://claude.ai/artifact/BrrYeF6fkgeWMrUgdY3SXa) : il lit le dossier de votre mission et dit ce qui manque.

| Ce que vous voyez | À vérifier |
|---|---|
| Aucune mission ne se lance | **CBA_A3** est activé, sur le serveur et chez les joueurs |
| Un joueur n'a pas ses capacités | Son nom de variable dans l'éditeur, écrit **entre guillemets** dans `mes-reglages.sqf` |
| Un arsenal, un lieu de soins ou le PC ne fait rien | Le nom de l'objet, écrit **sans guillemets** |
| Un otage ramené ne valide pas la mission | Le marqueur de base porte bien le nom écrit dans `hdsnombase` |
| Une mission ne se termine pas | Sur le PC : **Nettoyer la mission en cours** |
| Une autre faction que celle demandée apparaît | Son mod n'est pas chargé : le script prend une faction du même camp |
| Pas de console de debug en jeu | Mettez votre UID Steam dans `enableDebugConsole` (fichier `description.ext`) |

## Voir ce qui se passe

- **En jeu :** Échap → Options → Options des addons → **HDS** (mode debug, journal, civils, trafic).
- **Mode debug :** la carte montre les ennemis, et un repère nommé sur chaque chose à trouver (document, otage, cible…).
- **Copier le journal :** Échap → **HDS — Outils admin** (administrateurs).
- **Le comprendre :** collez-le dans le générateur, bouton **Diagnostic**.

Retour à l'[accueil](Home).
