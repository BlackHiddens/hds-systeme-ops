/*
 * hds_ops_fnc_zeus
 * Le module Zeus « Générer une mission » : la fenêtre du PC de mission
 * s'ouvre avec cet endroit déjà choisi. Le module n'est local que chez le Zeus qui le
 * pose ; les autres machines ne font rien.
 */
params [["_logic", objNull, [objNull]]];
if (isNull _logic || { !local _logic } || { !hasInterface }) exitWith {};

private _pos = getPosATL _logic;
_pos set [2, 0];
deleteVehicle _logic;

[player, _pos] remoteExec ["hds_ops_fnc_zeusDemande", 2];
