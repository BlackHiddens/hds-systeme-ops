/*
 * hds_ops_fnc_module
 * Le module « PC de mission » posé dans l'éditeur. Appelé par le jeu, sur le
 * serveur seulement.
 */
params [["_logic", objNull, [objNull]], "", ["_actif", true]];
if (!isServer || { !_actif } || { isNull _logic }) exitWith {};

// Un seul module PC compte.
if (!isNil "hds_mod_pc") exitWith {
    diag_log "[HDS][MOD] second module ignore";
};

// Les objets reliés au module deviennent le PC de mission.
private _pc = (synchronizedObjects _logic) select {
    !(_x isKindOf "Logic") && { !(_x isKindOf "EmptyDetector") }
};
hds_mod_pc = [_pc, _logic getVariable ["PcAdmins", false], _logic getVariable ["Administrateurs", ""]];
call hds_ops_fnc_charger;
