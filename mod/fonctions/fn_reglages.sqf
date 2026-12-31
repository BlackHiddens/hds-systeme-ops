/*
 * hds_ops_fnc_reglages
 * Les réglages du module, posés par-dessus les valeurs par défaut de
 * mes-parametres.sqf. Un mes-reglages.sqf dans la mission passe encore
 * par-dessus.
 */
hds_mod_options params ["_pc", "_pcAdmins", "_admins", "_debug"];

hds_console_admins_seuls = _pcAdmins isEqualTo true || { _pcAdmins isEqualTo 1 };
hds_administrateurs = _admins splitString " ,;""'[]";
hds_debug_choix = ["AUTO", true, false] param [_debug, "AUTO"];
sontdesconsolesdemission = +_pc;
sontdespostesdecommunications = +_pc;
