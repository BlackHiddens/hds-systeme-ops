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

## Le téléchargement

« Code > Download ZIP » ne donne que l'utile : ce fichier, `CLAUDE.md`, le
dossier `wiki/` et les archives restent sur GitHub. La liste est dans
`.gitattributes`.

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
| 1 | Une trentaine d'attentes sans pause | Chacune est revérifiée dès que possible, et toutes partagent avec les autres scripts le petit temps de calcul que le serveur leur donne. | Une pause de 1 à 2 s dans chacune. Rien ne change pour les joueurs. | Petit |
| 2 | Aucun contrôle automatique | Les vérifications faites pendant le développement ne sont pas dans le dépôt. Un changement qui casse un fichier passe inaperçu. | Les ranger dans le dépôt, GitHub les lance à chaque changement. Ne remplace pas l'essai en jeu. | Moyen |
| 3 | Objectifs écrits deux fois (scénario et missions enchaînées) | Une correction est à faire deux fois, et on en oublie une. | Mettre les règles communes dans `fonctions/`, comme pour la capture et les objets. | Gros, petit à petit |
| 4 | Une tâche ratée rapporte un point véhicule | Les missions enchaînées comptent les tâches terminées, réussies ou non. | Ne compter que les réussites. C'est ta règle du jeu. | Petit |
