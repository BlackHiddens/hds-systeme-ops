/*
 * hds_ops_fnc_reglages
 * Les réglages des modules, posés par-dessus les valeurs par défaut de
 * mes-parametres.sqf. Un mes-reglages.sqf dans la mission passe encore
 * par-dessus.
 */
hds_mod_options params ["_pc", "_pcAdmins", "_admins", "_debug", "_chefs", "_radios", "_medecins", "_ingenieurs", "_arsenaux", "_soins", "_postes", "_marqueur"];

hds_console_admins_seuls = _pcAdmins in [true, 1];
hds_administrateurs = _admins splitString " ,;""'[]";
hds_debug_choix = ["AUTO", true, false] param [_debug, "AUTO"];
sontdesconsolesdemission = +_pc;
if (_marqueur != "") then { hdsnombase = [_marqueur] };

// Les rôles sont des noms, les arsenaux et les soins des objets.
sontdesmanageurs  = +_chefs;
sontdesexpertcoms = +_radios;
sontdesmedecins   = +_medecins;
sontdesingenieurs = +_ingenieurs;
private _objets = { (_this apply { missionNamespace getVariable [_x, objNull] }) select { !isNull _x } };
sontdesarsenales    = _arsenaux call _objets;
sontdeslieudesoin   = _soins call _objets;
// Les postes radio : le PC de mission, plus les objets désignés.
sontdespostesdecommunications = +_pc;
{ sontdespostesdecommunications pushBackUnique _x } forEach (_postes call _objets);
