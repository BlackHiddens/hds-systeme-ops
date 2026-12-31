/*
 * hds_ops_fnc_parametres
 * Le module « Paramètres » : qui est qui chez les alliés, et les réglages de
 * la mission. Il fait, pour le mod, le travail de mes-reglages.sqf. Appelé
 * par le jeu, sur le serveur seulement.
 */
params [["_logic", objNull, [objNull]], "", ["_actif", true]];
if (!isServer || { !_actif } || { isNull _logic }) exitWith {};

// Un seul module compte.
if (!isNil "hds_mod_param") exitWith {
    diag_log "[HDS][MOD] second module Parametres ignore";
};

// Des noms de variable séparés par des virgules.
private _noms = { (_logic getVariable [_this, ""]) splitString " ,;""'[]" };
hds_mod_param = [
    _logic getVariable ["Administrateurs", ""],
    _logic getVariable ["Debug", 0],
    _logic getVariable ["Camps", true],
    "Chefs" call _noms,
    "Radios" call _noms,
    "Medecins" call _noms,
    "Ingenieurs" call _noms,
    "Arsenaux" call _noms,
    "Soins" call _noms,
    _logic getVariable ["Appels", 3],
    "Postes" call _noms,
    _logic getVariable ["Base", ""]
];
// La faction des modules de mission laissés sur « Par défaut ».
hds_mod_faction = _logic getVariable ["Faction", ""];
call hds_ops_fnc_charger;
