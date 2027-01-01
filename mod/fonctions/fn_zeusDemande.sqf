/*
 * hds_ops_fnc_zeusDemande
 * Serveur. Charge le système si aucun module n'était posé dans la mission,
 * puis fait ouvrir la fenêtre chez le Zeus.
 */
params [["_joueur", objNull, [objNull]], ["_pos", [], [[]]]];
if (!isServer || { isNull _joueur }) exitWith {};
if (isMultiplayer && { remoteExecutedOwner > 0 } && { remoteExecutedOwner != (owner _joueur) }) exitWith {};
if (isNull (getAssignedCuratorLogic _joueur)) exitWith {};

// Une mission qui a déjà le système (le sien, ou celui du mod) le garde.
if (isNil "hds_fnc_consoleDonnees") then {
    ["Hidden System OPS : chargement, la fenêtre va s'ouvrir."] remoteExec ["hint", _joueur];
    call hds_ops_fnc_charger;
};

[_joueur, _pos] spawn {
    params ["_joueur", "_pos"];
    waitUntil {
        sleep 1;
        !isNil "hds_fnc_consoleDonnees"
        && { missionNamespace getVariable ["hds_factions_pret", false] }
        && { !(missionNamespace getVariable ["hds_ops_charge", false])
             || { missionNamespace getVariable ["hds_ops_pret", false] } }
    };
    [_pos] remoteExec ["hds_ops_fnc_zeusOuvrir", _joueur];
};
