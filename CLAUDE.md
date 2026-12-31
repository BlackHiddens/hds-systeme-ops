# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Projet

Mission Arma 3 en SQF (`NewHDS.Stratis`) : occupations IA, objectifs, tactiques, missions enchaînées, arsenaux, vie civile. Code et commentaires en français, textes joueur écrits en clair (pas de `stringtable.xml`). **Seul mod requis : CBA_A3** ; ACE, RHS, CUP… sont détectés par `CfgPatches` avec repli dans `hdssystem/compat/`. `me-lire.txt` est la documentation utilisateur, à tenir à jour. L'auteur préfère du simple, des libellés courts, et tutoie.

`mission.sqm` n'est pas suivi par git, exprès.

Le téléchargement GitHub (Download ZIP) ne doit contenir que l'utile : tout nouveau fichier qui ne sert pas à la mission ni à l'auteur sur son PC s'ajoute en `export-ignore` dans `.gitattributes`.

`architecture.md` donne la carte du projet à l'auteur et les points qui attendent son accord : la tenir à jour, et ne rien faire de ces points sans son feu vert.

## Démarrage

- Serveur : `initserver.sqf` (`#include mes-parametres.sqf`) → `hdssystem/init-systeme.sqf` (`#include` des `h-init.sqf` : factions, occupations, missions, tactiques, scenario) → `hdssystem/init-scenario.sqf`.
- Client : `initplayerlocal.sqf` et `onplayerrespawn.sqf` incluent aussi `mes-parametres.sqf`.

**Trois fichiers appartiennent à l'utilisateur** et se remplacent en entier : `mission.sqm`, `hdssystem/init-scenario.sqf`, `mes-reglages.sqf`. Aucun code du système ne doit y vivre. Tout nouveau réglage dans `mes-reglages.sqf` a une valeur par défaut dans `mes-parametres.sqf` (avant le `call compile`) et un champ dans le générateur (`PARAM_FIELDS`).

## Fonctions

Globales compilées par `compile preprocessFile` dans le `h-init.sqf` du module (serveur) ou dans `mes-parametres.sqf` (serveur et clients). Ajouter une fonction = créer le `.sqf` **et** sa ligne de chargement.

Ce qu'un joueur reçoit selon son rôle (capacités, actions posées sur lui) va dans `hds_fnc_joueurRoles` (`fonctions/joueur-roles.sqf`), appelée à la connexion **et** à chaque réapparition.

## Missions enchaînées (`fonctions/missions-aleatoires.sqf`)

- Chaque mission a sa fiche dans `hds_missions_actives` (serveur). Pas de compteur global partagé, pas de limite de temps.
- Un objectif (`modules/missions/objectif_*.sqf`) note ce qu'il crée dans `_suivi` (`taches`, `objets`, `marqueurs`) ; il est fini quand son script se termine, et ne rapporte un point véhicule que si ses tâches sont réussies. Un objectif sans tâche ne compte jamais.
- Le nettoyage (`fonctions/mission-nettoyer.sqf`) n'enlève que ce qui appartient à la mission : `_suivi` et les unités marquées par `hds_fnc_marquerZone`. **Toute unité créée pour une mission doit être marquée**, sinon elle reste.
- Un objectif pose ses éléments avec `fonctions/mission-placer.sqf` (dos au mur, sur une table, bord de route, près d'un bâtiment, sinon un campement), jamais au milieu de nulle part. La zone choisie sur le PC arrive dans `_suivi` sous la clé `zone`.
- La vie civile (`fonctions/vie-civile.sqf`) ne supprime que ce qu'elle a créé (`hds_civil_ambiance`).

## Version mod (`mod/`, essai)

`mod/construire.js` copie les scripts de la mission dans un addon et réécrit les chemins écrits entre guillemets (`"hdssystem\...`, `"engima\...`) : un chemin construit autrement casse le mod. `mod/fonctions/` remplace `initserver.sqf`, `initplayerlocal.sqf` et `onplayerrespawn.sqf` : un changement dans ces trois-là se reporte aussi là. Ne jamais copier la mission dans `mod/`. Les modules de mission (`fn_tache.sqf`) appellent les `fnc_scenario_*` : changer leurs paramètres se reporte là. Le mod se règle sans script : un nouveau réglage joueur s'ajoute aussi au module « Paramètres » (`config.cpp`, `fn_parametres.sqf`, `fn_reglages.sqf`).

## PC de mission

`ui/console-mission.sqf` (client, contrôles créés par `ctrlCreate`) envoie au serveur (`fonctions/console-serveur.sqf`), qui revérifie tout. Un « Lancer » crée une seule mission, décrite par sa liste de tâches `[type, emplacement]` ; plusieurs missions du PC peuvent tourner en même temps.

## Générateur

`generateur/generateur-hds-ops.html` : page autonome, livrée avec la mission et aussi publiée en ligne. Elle exporte ses fonctions (`module.exports`) et se teste sous Playwright. Ouverte en local (Chrome, Edge), elle écrit `mes-reglages.sqf` et `init-scenario.sqf` dans la mission, après copie de l'ancien dans `sauvegardes/`.

Son bouton « Wiki » est une version graphique écrite en HTML dans la page (`section#paneWiki`, styles `gw-*`) : des cartes, des couleurs, très peu de texte (vert : à l'utilisateur ; gris : système). Elle donne les mêmes faits que `wiki/*.md` : changer les deux ensemble.

Son bouton « Diagnostic » (`diagnostiquer`, `lireSqm`) lit un dossier de mission, `mission.sqm` binarisé compris. Ses règles décrivent le script : un nouveau fichier requis, un nouveau réglage ou un nouveau contrat (marqueur, nom de variable) se reporte dans `diagnostiquer`. Ne jamais y ajouter une règle qui ne correspond pas à un vrai comportement du code : une fausse alerte fait perdre confiance.

La case « journal » (`analyserJournal`) traduit les lignes écrites en jeu : un message `ERREUR`/`ALERTE` ajouté ou reformulé se reporte dans `DG_MESSAGES`, un nouveau `.sqf` dans `DG_SCRIPTS`.

## Vérifier

Pas de runtime Arma ici : ne jamais affirmer qu'un script « fonctionne » sans test en jeu. `sh controles/tout.sh` lance ce que GitHub lance à chaque changement (`.github/workflows/controles.yml`) : la page du générateur sous Playwright, la syntaxe de tous les `.sqf` avec HEMTT, et le diagnostic (messages reconnus, liste des scripts, pas de fausse alerte). Le lancer avant de pousser. Un contrôle en échec se corrige dans le code, pas en retirant la vérification.

## Ne pas modifier sans demande

`engima/` (code tiers), `hdssystem/_archive/`, `archive/`, fichiers média. `wiki/` contient les pages du wiki GitHub, que l'auteur colle à la main : courtes, au « vous », à tenir à jour avec `me-lire.txt`.
