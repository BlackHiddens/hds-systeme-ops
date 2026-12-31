/*
 * hds_ops_fnc_module
 * Le module « PC de mission HDS » posé dans l'éditeur. Il fait, dans la
 * mission de quelqu'un d'autre, ce qu'initserver.sqf fait dans la mission
 * HDS. Appelé par le jeu, sur le serveur seulement.
 */
params [["_logic", objNull, [objNull]], "", ["_actif", true]];
if (!isServer || { !_actif } || { isNull _logic }) exitWith {};

// Un seul module compte.
if (!isNil "hds_mod_options") exitWith {
    diag_log "[HDS][MOD] second module ignore";
};

// Une mission qui a déjà le système le lancerait deux fois.
if (fileExists "hdssystem\init-systeme.sqf") exitWith {
    diag_log "[HDS][MOD] la mission contient deja HDS : module ignore";
    ["HDS Ops : cette mission contient déjà le système, le module est ignoré."] remoteExec ["systemChat", 0];
};

// Les objets reliés au module deviennent le PC de mission.
private _pc = (synchronizedObjects _logic) select {
    !(_x isKindOf "Logic") && { !(_x isKindOf "EmptyDetector") }
};
hds_mod_options = [
    _pc,
    _logic getVariable ["PcAdmins", false],
    _logic getVariable ["Administrateurs", ""],
    _logic getVariable ["Debug", 0],
    _logic getVariable ["Camps", true]
];
hds_reglages_module = hds_ops_fnc_reglages;
hds_chemin_scenario = ["", "hdssystem\init-scenario.sqf"] select (fileExists "hdssystem\init-scenario.sqf");

[] spawn {
    call compile preprocessFileLineNumbers "\z\hds_ops\addons\main\mes-parametres.sqf";
    hds_mod_options params ["_pc", "", "", "", "_camps"];

    // Le module l'emporte sur un fichier de réglages pour le PC.
    if !(_pc isEqualTo []) then {
        sontdesconsolesdemission = +_pc;
        sontdespostesdecommunications = +_pc;
    } else {
        ["ALERTE", "MOD", "aucun objet relie au module HDS : pas de PC de mission"] call hds_fnc_log;
    };
    // Un nom d'objet qui n'existe pas dans cette mission est ignoré.
    sontdesarsenales = sontdesarsenales select { !isNil "_x" && { !isNull _x } };

    enableDynamicSimulationSystem true;
    "Group" setDynamicSimulationDistance 1500;
    "Vehicle" setDynamicSimulationDistance 1500;
    "EmptyVehicle" setDynamicSimulationDistance 50;

    if (_camps isEqualTo true || { _camps isEqualTo 1 }) then {
        independent setFriend [east, 1];
        east setFriend [independent, 1];
        west setFriend [east, 0];
        east setFriend [west, 0];
        independent setFriend [west, 0];
        west setFriend [independent, 0];
    };

    // La base : le PC, sauf si la mission a déjà son marqueur.
    private _nom = hdsnombase select 0;
    if (!(_pc isEqualTo []) && { !(_nom in allMapMarkers) }) then {
        createMarker [_nom, getPosATL (_pc select 0)];
        _nom setMarkerTypeLocal "b_installation";
        _nom setMarkerColorLocal "ColorWEST";
        _nom setMarkerText "Base";
    };
    [] spawn { call hds_fnc_baseMarqueur };

    [] execVM "\z\hds_ops\addons\main\hdssystem\init-systeme.sqf";

    // Chaque joueur, présent ou à venir.
    [hds_mod_options] remoteExec ["hds_ops_fnc_client", 0, "hds_ops_client"];
};
