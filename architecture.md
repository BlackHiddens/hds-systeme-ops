# Ton architecture

## Où est quoi

| Tu veux changer… | C'est ici |
|---|---|
| ta mission | `hdssystem/init-scenario.sqf` (écrit par le générateur) |
| tes réglages | `mes-reglages.sqf` |
| les objets et les joueurs sur la carte | `mission.sqm` (l'éditeur) |
| une tâche de scénario | `hdssystem/modules/scenario/` (un fichier par tâche) |
| une mission enchaînée (PC de mission) | `hdssystem/modules/missions/` (`objectif_*.sqf`) |
| une règle utilisée à plusieurs endroits | `hdssystem/fonctions/` |
| les ennemis et les civils installés | `hdssystem/modules/occupations/` |
| les renforts et contre-attaques | `hdssystem/modules/tactiques/` |
| l'écran du PC de mission | `hdssystem/ui/` |
| le générateur | `generateur/generateur-hds-ops.html` |
| les contrôles automatiques | `controles/` |

## Le téléchargement

« Code > Download ZIP » ne donne que l'utile : ce fichier, `CLAUDE.md`,
`controles/`, le dossier `wiki/` et les archives restent sur GitHub. La liste
est dans `.gitattributes`.

## Les contrôles

À chaque changement, GitHub vérifie la syntaxe des scripts, le générateur et
le diagnostic (onglet « Actions » : coche verte ou croix rouge). Une coche
verte ne dit pas que la mission marche en jeu.

## Au démarrage

`initserver.sqf` → `hdssystem/init-systeme.sqf` (charge les modules) → `hdssystem/init-scenario.sqf` (ta mission).

## Ajouter une chose

1. Créer le fichier `.sqf` dans le bon dossier.
2. Ajouter sa ligne de chargement : dans le `h-init.sqf` du module, ou dans
   `mes-parametres.sqf` si les joueurs en ont besoin aussi.
3. Une nouvelle tâche de scénario s'ajoute aussi au générateur.

## Cette organisation

On la garde : un dossier par sujet, une ligne de chargement par fichier, tes
fichiers à part. Arma a une méthode officielle (`CfgFunctions`) qui charge les
fonctions sans ligne à écrire ; y passer obligerait à tout déplacer, pour peu
de gain.

## À valider (rien n'est fait sans ton accord)

| | Sujet | Pourquoi | Ce qu'on ferait | Taille |
|---|---|---|---|---|
| 3 | Objectifs écrits deux fois (scénario et missions enchaînées) | Une correction est à faire deux fois, et on en oublie une. | Mettre les règles communes dans `fonctions/`, comme pour la capture et les objets. | Gros, petit à petit |
| 4 | Une tâche ratée rapporte un point véhicule | Les missions enchaînées comptent les tâches terminées, réussies ou non. | Ne compter que les réussites. C'est ta règle du jeu. | Petit |
| 5 | « Tenir une zone » se juge sur un joueur tiré au sort | À la fin du temps, le script regarde le chef de groupe d'un joueur pris au hasard : la zone peut être tenue et la tâche échouer. | Réussir si n'importe quel joueur est dans la zone. | Petit |
