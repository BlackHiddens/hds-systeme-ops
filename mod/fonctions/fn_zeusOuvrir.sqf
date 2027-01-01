/*
 * hds_ops_fnc_zeusOuvrir
 * Chez le Zeus : demande la fenêtre du PC, avec l'endroit du module.
 */
params [["_pos", [], [[]]]];
if (!hasInterface) exitWith {};

_pos spawn {
    // Au premier chargement, ce joueur reçoit encore les fonctions.
    waitUntil { sleep 0.5; !isNil "hds_fnc_consoleAfficher" };
    hds_console_depart = +_this;
    [player] remoteExecCall ["hds_fnc_consoleDonnees", 2];
};
