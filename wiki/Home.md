# Le hiddens-système-opération (hds-ops)

Ce projet est un Framework de développement ArmA3. Il permet d’éditer et de développer des missions complexes et scénarisées en un temps record. Grâce à cela, il est possible de se concentrer sur les détails du scénario et non sur la technique et les limites du possible. Passez plus de temps sur l'ambiance de mission, ce sera plus simple.

De plus, les éditeurs oublient souvent quelques petits détails, comme celui de paramétrer les factions ou encore de désactiver les IA des slots. Ce Framework paramètre à votre place.

hds-ops fonctionne en synergie avec les sous-projets ci-dessous appelés **modules** :

- **hds-tactique** : commande les troupes d'IA et déclenche des évènements (renfort terrestre, appui aérien si la faction le permet).
- **hds-missions** : crée des missions automatiques de toutes pièces, sans avoir besoin d'éditer votre mission.
- **hds-occupations** : occupe une zone, du civil au personnel dangereux.
- **hds-scenario** : permet d'écrire un scénario très détaillé, étape par étape.

***

# Comment ça marche

Au lancement, la mission fait quatre choses, dans cet ordre :

| # | Fichier | Ce qu'il fait | À vous ? |
|:-:|---|---|:-:|
| 1 | `initserver.sqf` | Démarre tout | non |
| 2 | `mes-reglages.sqf` | Donne les noms de vos joueurs et de vos objets | **oui** |
| 3 | `hdssystem` | Le système : ennemis, civils, missions, renforts | non |
| 4 | `hdssystem\init-scenario.sqf` | Déroule votre mission, ligne par ligne | **oui** |

Chaque joueur reçoit, à son arrivée et après une mort, les capacités et les menus de son rôle.

Vous ne modifiez donc que **deux fichiers**, en plus de votre carte (`mission.sqm`) : avec le générateur, ou à la main.

## Lire une ligne de mission

Une ligne, c'est : les réglages entre crochets, puis ce que vous voulez.

```sqf
[[4506.92,5729.59,0], 1, 6, 500, false] spawn fnc_hds_occupations;
// [où, difficulté, faction, rayon, zone visible sur la carte]
```

| Pour avoir | La ligne se termine par |
|---|---|
| des missions automatiques | `fnc_hds_missions` |
| des ennemis dans une zone | `fnc_hds_occupations` |
| un ennemi qui réagit s'il vous repère | `fnc_tactique_plannification` |
| une contre-attaque | `fnc_tactique_contreattaque` |
| une tâche à accomplir | `fnc_scenario_otage` (ou `_detruire`, `_collecter`, `_securiser`, `_voler`…) |

# 1. Installer

Il faut **CBA_A3**, et rien d'autre. ACE3, RHS, CUP… sont facultatifs : le script les détecte tout seul.

1. Sur GitHub : bouton vert **Code**, puis **Download ZIP**.
2. Copiez dans le dossier de votre mission (à côté de `mission.sqm`) :
   - les dossiers `hdssystem`, `engima` et `generateur` ;
   - les fichiers `description.ext`, `initserver.sqf`, `initplayerlocal.sqf`, `onplayerrespawn.sqf`, `mes-parametres.sqf` et `mes-reglages.sqf`.
3. Si votre mission a déjà certains de ces fichiers, ajoutez leur contenu au lieu de les remplacer.
4. Pour une mise à jour, gardez vos `mes-reglages.sqf` et `hdssystem\init-scenario.sqf` : ne les écrasez pas.

Dans l'éditeur :

- posez un marqueur nommé `hds_base_newhds` sur votre base (s'il manque, il est créé au lancement là où le chef est placé) ;
- mettez les joueurs en **BLUFOR** ;
- donnez un nom de variable à vos joueurs et à vos objets (arsenal, soins, PC).

# 2. Régler : vos joueurs et vos objets

Tout est dans **`mes-reglages.sqf`**, à la racine de la mission.

```sqf
// Marqueur de ta base
hdsnombase = ["hds_base_newhds"];

// Objets posés dans l'éditeur (noms de variables, sans guillemets)
sontdesarsenales              = [arsenal_alpha_0,arsenal_alpha_1];
sontdeslieudesoin             = [soins_alpha_0];
sontdespostesdecommunications = [console_alpha_0];
sontdesconsolesdemission      = [console_alpha_0];

// Joueurs (entre guillemets)
sontdesmanageurs  = ["chef_alpha_0"];
sontdesexpertcoms = ["grenadier_alpha_0"];
sontdesmedecins   = [];
sontdesingenieurs = [];
sontdespilotes    = [];
sontdescontractor = [];

// Administrateurs (UID Steam) : mettez le vôtre
hds_administrateurs = ["76561198000000000"];

// PC de mission réservé aux administrateurs ?
hds_console_admins_seuls = false;

// Mode debug : "AUTO" (allumé chez vous, éteint sur serveur dédié), true ou false
hds_debug_choix = "AUTO";
```

| Liste | Ce que le joueur reçoit |
|---|---|
| `sontdesmanageurs` | Chef : ingénieur, médecin, appel de renfort |
| `sontdesexpertcoms` | Opérateur radio : appel de renfort |
| `sontdesmedecins` | Médecin |
| `sontdesingenieurs` | Ingénieur et démineur |
| `sontdespilotes`, `sontdescontractor` | Rien pour l'instant |
| `hds_administrateurs` | Outils admin et Zeus, rendu après une mort |

# 3. Écrire la mission

## Avec le générateur (le plus simple)

Double-cliquez sur `generateur\generateur-hds-ops.html` et ouvrez-le avec **Chrome** ou **Edge**.

1. **Ouvrir ma mission** : choisissez le dossier qui contient `mes-reglages.sqf`.
2. Remplissez les formulaires (l'onglet **Joueurs** règle `mes-reglages.sqf`).
3. **Enregistrer** : le fichier de l'onglet affiché est écrit. L'ancien est copié dans `sauvegardes\`.

Avec un autre navigateur, ou avec la [version en ligne](https://claude.ai/artifact/BrrYeF6fkgeWMrUgdY3SXa), copiez le code et collez-le dans le fichier.

**Sur la carte** (scénario privé) : importez le registre du serveur, puis cliquez pour ajouter une étape ou glissez une épingle pour la déplacer.

**Créer pour moi** (par étape, ou « Tout créer pour moi ») : le script crée les otages, les caisses, l'ordinateur, la cible et ses gardes, ou le véhicule. Rien à poser dans l'éditeur. Sinon, posez-les et nommez-les vous-même, comme avant.

## Vérifier sa mission

Le bouton **Diagnostic** du générateur lit le dossier de votre mission et dit ce qui manque et quoi faire : fichiers du script, joueurs, noms de variables, marqueur de base, fautes d'écriture. Rien n'est envoyé.

## À la main

Le scénario s'écrit dans **`hdssystem\init-scenario.sqf`**. C'est votre journal de bord : il déroule votre mission. Remplacez tout son contenu.

**Exemple d'une mission publique** (5 missions à la suite, faction au hasard, civils) :

```sqf
//initialisation du contexte de mission
[8, -1, true, 500, 500, 1200, 250] spawn fnc_hds_vie_civile;   // civils et trafic
[3, west] call fnc_renfort_init;       // [nombre d'appels de renfort, camp]
[0, 0, 10] call fnc_scenario_init;

//[rayon, faction, nombre de missions, difficulté, types de lieux, civils, faction au hasard, nombre de tâches]
[500, 0, 5, 1, ["NameVillage","NameLocal"], true, true, 1] spawn fnc_hds_missions;
```

**Exemple d'un scénario privé** (une zone ennemie, des otages à ramener, puis une contre-attaque) :

```sqf
//initialisation du contexte de mission
[8, -1, true, 500, 500, 1200, 250] spawn fnc_hds_vie_civile;
[3, west] call fnc_renfort_init;
[0, 0, 10] call fnc_scenario_init;

//la zone est surveillée, puis occupée
[[4506.92,5729.59,0], 500, 6, 3, 5] spawn fnc_tactique_plannification;
[[4506.92,5729.59,0], 1, 6, 500, false] spawn fnc_hds_occupations;

//mission d'extraction : otage_0 et otage_1 sont posés dans l'éditeur
[[4506.92,5729.59,0], [4847.85,4598.72,0], [otage_0,otage_1], "Pilotes de l'IDAP", "Trouver et libérer les pilotes de l'IDAP", 50, false] spawn fnc_scenario_otage;

//on attend la fin de la tâche
waituntil {tache_scenario >= 1};

//contre-attaque ennemie
[[4502.1,5681.85,0], 2, 5, 700, 6, false] spawn fnc_tactique_contreattaque;
```

Les positions de ces exemples sont sur Stratis : mettez les vôtres.

**Factions :** `0` CSAT, `1` AAF, `3` FIA, `4` Boko Haram, `5` Russes, `6` Afghans, `7` État islamique (`4`, `6`, `7` demandent Project OPFOR, `5` demande RHS). Vous pouvez aussi écrire le nom d'une faction installée, par exemple `"rhs_faction_vdv"`.

# En jeu : le PC de mission

Sur l'objet listé dans `sontdesconsolesdemission` :

| Action | Ce qu'elle fait |
|---|---|
| **Générer une mission** | Ouvre la carte : lieu, ennemi, rayon, difficulté, puis les tâches (4 au plus), chacune avec son emplacement si vous voulez. Jusqu'à 5 missions en même temps. |
| **Nettoyer la mission en cours** | Débloque une mission qui ne peut plus être finie. |
| **HDS — Outils admin** | Pour les administrateurs. |

L'appel de **renfort allié** se fait sur le poste de communication, ou depuis le menu du chef de groupe et de l'opérateur radio.

***

Un souci ? Voir [Dépannage](Depannage).
