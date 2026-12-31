// ═══════════════════════════════════════════════════════════
// HDS Paramètres — NewHDS (Stratis)
// © 2026 Hidden's (BlackHiddens) — licence APL-SA, voir hdssystem\LICENSE
// Prérequis mod : CBA_A3 uniquement. Tout le reste est optionnel
// et détecté à chaud (voir « Détection addons » plus bas).
// ═══════════════════════════════════════════════════════════

hdsversion  = "newhds.stratis";
// ═══════════════════════════════════════════════════════════
// TES RÉGLAGES SONT DANS mes-reglages.sqf, PAS ICI.
// Les lignes ci-dessous ne sont qu'un filet : si l'une manque dans ton
// fichier (copier-coller incomplet, fichier absent), le système démarre
// quand même avec ces valeurs.
// ═══════════════════════════════════════════════════════════
hdsnombase      = ["hds_base_newhds"];
hds_debug_choix = "AUTO";

sontdesmanageurs  = [];
sontdesexpertcoms = [];
sontdesmedecins   = [];
sontdesingenieurs = [];
sontdespilotes    = [];
sontdescontractor = [];

sontdeslieudesoin             = [];
sontdesarsenales              = [];
sontdespostesdecommunications = [];
sontdesconsolesdemission      = nil;

hds_administrateurs      = ["76561198024919122"];
hds_console_admins_seuls = false;

// Version mod : les réglages du module. Dans la mission HDS, rien.
call (missionNamespace getVariable ["hds_reglages_module", {}]);

// call compile et non #include : une faute de frappe dans tes réglages
// ne fait tomber qu'eux, pas tout le système. En mod, le fichier est
// facultatif.
if (isNil "hds_reglages_module" || { fileExists "mes-reglages.sqf" }) then {
    call compile preprocessFileLineNumbers "mes-reglages.sqf";
};

// PC de mission : à défaut, le poste de communication.
if (isNil "sontdesconsolesdemission") then { sontdesconsolesdemission = +sontdespostesdecommunications };

// ─── Mode debug ───
// Il allume les traces dans le RPT, les messages en chat, les cercles
// de zone et les marqueurs d'ennemis : tout ce qui ne doit pas se voir
// en ligne. En "AUTO", allumé quand la machine qui héberge est aussi
// celle où l'on joue, éteint sur serveur dédié. Le réglage CBA « Mode
// debug » passe par-dessus en cours de partie.
hdssysteme = if (hds_debug_choix isEqualType true) then {
    hds_debug_choix
} else {
    isServer && hasInterface
};

// Opacite des formes que le mode debug allume : cercles de secteur,
// zones de combat. A 1 elles noircissent la carte et cachent le
// terrain ; 0.15 laisse lire ce qu'il y a dessous. Ne s'applique qu'aux
// marqueurs que le debug rend visibles : celui qu'une mission demande
// pour elle-meme garde l'opacite qu'elle a choisie.
hds_debug_alpha = 0.15;

// ─── Listes héritées, lues par aucun chemin actif ───
sontdesappuismanageurs  = [];
sontdesappuisexpertcoms = [];
sontdesappuismedicals   = [];
sontdesappuisingenieurs = [];
sontdesappuispilotes    = [];
sontdesappuiscontractor = [];

lelieuestunvehicule = false;
estunravitaillement = [[0, 0, 0], 10];

// ─── Options ───
boutiqueactive            = false;
modehardactive            = false;
sauvegarderlesequipements = false;

// ─── Détection addons (soft dependencies) ───
// Aucun de ces mods n'est requis : chaque fonctionnalité qui en dépend
// a un repli vanilla/CBA dans hdssystem\compat\h-compat.sqf.
cbaestactive  = isClass (configFile >> "CfgPatches" >> "cba_main");
aceestactive  = isClass (configFile >> "CfgPatches" >> "ace_main");
opforactive   = isClass (configFile >> "CfgPatches" >> "po_main");
afrfactive    = isClass (configFile >> "CfgPatches" >> "rhs_main");
usafactive    = isClass (configFile >> "CfgPatches" >> "rhsusf_main");
// GREF et SAF manquaient : ils étaient chargés, contribuaient au registre
// (d'où 205 factions trouvées) mais n'apparaissaient nulle part.
grefactive    = isClass (configFile >> "CfgPatches" >> "rhsgref_main");
safactive     = isClass (configFile >> "CfgPatches" >> "rhssaf_main");
foxforactive  = isClass (configFile >> "CfgPatches" >> "FFCamoPack_Common");
cosactive     = isClass (configFile >> "CfgPatches" >> "COS_equips");
rdsactive     = isClass (configFile >> "CfgPatches" >> "rds_A2_Civilians");
numbactive    = isClass (configFile >> "CfgPatches" >> "Project_Numb_3");

prix = [0,0,0,0,0,0,0,0,0,0,0];

// ─── Localisation (textes d'interface) ───
//
// Il n'y a pas de stringtable.xml dans cette mission, et les deux
// fichiers qui définissaient ces 46 variables par « localize » —
// hdssystem\init-serveur.sqf et init-client.sqf — ne sont appelés par
// rien. Les textes sont donc écrits ici, en clair. Le jour où une
// stringtable arrive, c'est cette liste qu'on remplace.
hds_txt_fonctions_arsenal_libinteraction = "Accéder à la boutique";
hds_txt_fonctions_medical_santestable    = "Santé stabilisée.";

// Noms des objectifs, lus par fnc_objectif_aleatoire — donc par
// fnc_hds_missions. Sans eux, la première variable indéfinie avortait
// fnc_objectif_aleatoire et aucune tâche n'était créée : la mission
// attendait alors indéfiniment des tâches qui ne viendraient jamais.
hds_txt_objectif_communication = "Interrompre les communications";
hds_txt_objectif_otage         = "Libérer un otage";
hds_txt_objectif_logistique    = "Détruire la logistique";
hds_txt_objectif_hvt           = "Éliminer une cible de valeur";
hds_txt_objectif_infos         = "Récupérer des renseignements";
hds_txt_objectif_piratage      = "Pirater un terminal";
hds_txt_objectif_structure     = "Capturer et tenir une structure";
hds_txt_objectif_cache         = "Détruire une cache d'armes";
hds_txt_objectif_arrestation   = "Procéder à une arrestation";
hds_txt_objectif_securiser     = "Sécuriser le secteur";

// ─── Tours de guet ───
// Dans un secteur d'occupation, ces bâtiments-là reçoivent au moins un
// homme, quoi qu'en dise le ratio de garnison : une tour vide ne sert
// à rien. Les autres bâtiments ne changent pas.
//
// Classes vanilla vérifiées dans les archives du jeu. Les tours des
// mods et des cartes tierces sont reconnues à la mesure (haute et
// étroite, avec une place en hauteur), donc cette liste n'a pas à être
// exhaustive — elle sert à nommer les cas sûrs. Ajoute-s-y ce que la
// mesure raterait.
hds_miradors_classes = [
    "Land_Cargo_Patrol_V1_F", "Land_Cargo_Patrol_V2_F",
    "Land_Cargo_Patrol_V3_F", "Land_Cargo_Patrol_V4_F",
    "Land_Cargo_Tower_V1_F",  "Land_Cargo_Tower_V2_F",
    "Land_Cargo_Tower_V3_F",  "Land_Cargo_Tower_V4_F",
    "Land_Cargo_Tower_V1_No1_F", "Land_Cargo_Tower_V1_No2_F",
    "Land_Cargo_Tower_V1_No3_F", "Land_Cargo_Tower_V1_No4_F",
    "Land_Cargo_Tower_V1_No5_F", "Land_Cargo_Tower_V1_No6_F",
    "Land_Cargo_Tower_V1_No7_F",
    "Land_TTowerBig_1_F", "Land_TTowerBig_2_F"
];

// ─── Journal d'exécution (en premier : tout le reste peut y écrire) ───
#include "hdssystem\modules\journal\h-init.sqf"

// ─── Couche de compatibilité ───
#include "hdssystem\compat\h-compat.sqf"

// ─── Mode debug réversible ───
// Avant les réglages : leur script de changement appelle
// hds_fnc_debugAppliquer, qui doit donc exister d'abord.
#include "hdssystem\debug-mode.sqf"

// ─── Réglages en jeu (menu CBA) ───
// Après le journal, dont ces réglages se servent pour signaler une
// erreur. Des deux côtés : le menu doit exister chez les clients.
#include "hdssystem\modules\reglages\h-init.sqf"

// ─── Fonctions HDS (fichiers) ───
fnc_hds_ajoutaction            = compile preprocessFile "hdssystem\fonctions\ajouteraction.sqf";
fnc_hds_arsenaux               = compile preprocessFile "hdssystem\fonctions\arsenaux.sqf";
fnc_hds_medical                = compile preprocessFile "hdssystem\fonctions\lieumedical.sqf";

// PC de mission : la fenêtre en jeu qui génère une mission à la demande.
call compile preprocessFileLineNumbers "hdssystem\ui\console-mission.sqf";

// Capacités et actions selon le rôle, à la connexion et à la réapparition.
call compile preprocessFileLineNumbers "hdssystem\fonctions\joueur-roles.sqf";

// Marqueur de base créé sur le chef quand mission.sqm n'en a pas.
hds_fnc_baseMarqueur           = compile preprocessFile "hdssystem\fonctions\base-marqueur.sqf";

// Circuit de patrouille sur les routes d'une zone, pour les
// equipes embarquees. Rend faux si la zone est sans route.
hds_fnc_circuitRoutier         = compile preprocessFile "hdssystem\fonctions\circuit-routier.sqf";

// Poste un homme dans chaque tour de guet d'un secteur.
hds_fnc_miradors               = compile preprocessFile "hdssystem\fonctions\miradors.sqf";

// Voitures civiles vides garees le long des rues d'une agglomeration.
hds_fnc_voituresGarees         = compile preprocessFile "hdssystem\fonctions\voitures-garees.sqf";

// Trafic routier civil : le script d'Engima, recupere dans
// l'historique du depot. Il tient ses vehicules dans le voisinage
// immediat des joueurs, ce que mon remplacement ne savait pas faire.
// Seul son ConfigAndStart.sqf a ete adapte, pour prendre ses classes
// dans le registre de factions.
fnc_engima_traffic             = compile preprocessFile "engima\traffic\init.sqf";

// ─── Renforts alliés : la partie CLIENT ───
// Ces trois fonctions tournent sur le client (carte, actions, chat).
// Elles étaient compilées dans modules\occupations\h-init.sqf, qui n'est
// chargé que par le serveur via init-systeme.sqf : elles n'existaient
// donc sur aucun client, alors que c'est précisément là qu'on les
// appelle. Ici, mes-parametres.sqf est inclus des deux côtés.
fnc_renfort_allie        = compile preprocessFile "hdssystem\modules\occupations\h-renfortallie\h-RenfortAllie.sqf";
fnc_generer_groupe       = compile preprocessFile "hdssystem\modules\occupations\h-renfortallie\recrueperso.sqf";
fnc_EstUnTerminalRenfort = compile preprocessFile "hdssystem\modules\occupations\h-renfortallie\h-AjouterActionRenfort.sqf";

// ─── Réception de l'export du registre (côté client) ───
// Le serveur construit le JSON, le client le met dans son presse-papier.
hds_fnc_factionsExportRecoit = compile preprocessFile "hdssystem\modules\factions\fncs\export-recoit.sqf";

/*
 * NOTE — rôles effectivement lus
 * sontdesmanageurs, sontdesmedecins, sontdesingenieurs et
 * sontdesexpertcoms sont lus par hds_fnc_joueurRoles.
 * sontdespilotes et sontdescontractor ne sont lus par rien pour
 * l'instant. Ils sont renseignés quand même : la donnée est juste, elle
 * servira le jour où ces rôles auront quelque chose à recevoir.
 */

/*
 * NOTE — fnc_hds_boutique
 * hdssystem\fonctions\arsenaux.sqf pose une action qui l'appelle, mais
 * la fonction n'existe nulle part dans cette version. Le piège est
 * dormant : il faut boutiqueactive ET ACE pour l'atteindre, et il
 * n'éclaterait qu'au moment où un joueur déclenche l'action, pas au
 * chargement. Le stub ci-dessous le rend inoffensif et dit pourquoi.
 */

// ─── Fonctions stub (modules non déployés dans cette version) ───
fnc_hds_boutique          = { hint "La boutique n'est pas déployée dans cette version."; };
fnc_fnc_informations      = { params ["_texte"]; hint _texte; };
fnc_hds_ravitaillement    = { };
fnc_hds_saveequipement    = { };
fnc_hds_creerequipages    = { };
fnc_hds_peuposerattelle   = { };
fnc_hds_pointreapparition = { };
fnc_hds_soustitre         = { };
