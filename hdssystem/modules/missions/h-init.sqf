fnc_objectif_communication = compile preprocessFile "hdssystem\modules\missions\objectif_communication.sqf";
fnc_objectif_otage = compile preprocessFile "hdssystem\modules\missions\objectif_otage.sqf";
fnc_objectif_logistique = compile preprocessFile "hdssystem\modules\missions\objectif_logistique.sqf";
fnc_objectif_tuer = compile preprocessFile "hdssystem\modules\missions\objectif_tuer.sqf";
fnc_objectif_infos = compile preprocessFile "hdssystem\modules\missions\objectif_infos.sqf";
fnc_objectif_piratage = compile preprocessFile "hdssystem\modules\missions\objectif_piratage.sqf";
fnc_objectif_capturerTenir = compile preprocessFile "hdssystem\modules\missions\objectif_capturerTenir.sqf";
fnc_objectif_cacheArmes = compile preprocessFile "hdssystem\modules\missions\objectif_cachearmes.sqf";
fnc_objectif_apprehender = compile preprocessFile "hdssystem\modules\missions\objectif_apprehender.sqf";
fnc_objectif_securiser = compile preprocessFile "hdssystem\modules\missions\objectif_securiser.sqf";

fnc_objectif_aleatoire = compile preprocessFile "hdssystem\modules\missions\objectif_aleatoire.sqf";

// Chaîne de missions aléatoires. Le corps dormait dans
// hdssystem\fonctions\fonctions\ops-missions.sqf sans nom, alors que le
// générateur web émettait déjà « spawn fnc_hds_missions ». La version
// corrigée est remontée dans hdssystem\fonctions\, comme les autres
// fonctions vivantes.
fnc_hds_missions = compile preprocessFile "hdssystem\fonctions\missions-aleatoires.sqf";
hds_fnc_missionNettoyer = compile preprocessFile "hdssystem\fonctions\mission-nettoyer.sqf";
call compile preprocessFile "hdssystem\fonctions\mission-outils.sqf";
call compile preprocessFile "hdssystem\fonctions\mission-placer.sqf";
call compile preprocessFile "hdssystem\fonctions\capture.sqf";
call compile preprocessFile "hdssystem\fonctions\escorte.sqf";
call compile preprocessFile "hdssystem\fonctions\objets.sqf";
call compile preprocessFile "hdssystem\fonctions\console-serveur.sqf";
hds_missions_actives = [];
fnc_objectif_ambiance = compile preprocessFile "hdssystem\modules\missions\marqueur_ambiance.sqf";
fnc_objectif_liste_batimentsetplaces = compile preprocessFile "hdssystem\modules\missions\objectif_liste_place_dans_batiment.sqf";
fnc_objectif_creermarqueur = compile preprocessFile "hdssystem\modules\missions\divers\fnc_mission_creermarqueur.sqf";

var_mission_transparance_marqueur = 0.2;
var_mission_style_marqueur = "SolidBorder";
var_mission_forme_marqueur = "Rectangle";

/* publicVariable "var_mission_transparance_marqueur";
publicVariable "var_mission_style_marqueur";
publicVariable "var_mission_forme_marqueur"; */
