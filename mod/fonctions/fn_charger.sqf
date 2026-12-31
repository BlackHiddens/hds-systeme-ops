/*
 * hds_ops_fnc_charger
 * Charge le système une seule fois, quel que soit le module posé : il fait,
 * dans la mission de quelqu'un d'autre, ce qu'initserver.sqf fait dans la
 * mission HDS. Rend faux si la mission a déjà le système : les modules sont
 * alors ignorés. Serveur.
 */
if (!isNil "hds_ops_charge") exitWith { hds_ops_charge };

// Une mission qui a déjà le système le lancerait deux fois.
hds_ops_charge = !(fileExists "hdssystem\init-systeme.sqf");
if (!hds_ops_charge) exitWith {
    diag_log "[HDS][MOD] la mission contient deja HDS : modules ignores";
    ["Hidden System OPS : cette mission contient déjà le système, les modules sont ignorés."] remoteExec ["systemChat", 0];
    false
};

hds_reglages_module = hds_ops_fnc_reglages;
hds_chemin_scenario = ["", "hdssystem\init-scenario.sqf"] select (fileExists "hdssystem\init-scenario.sqf");

[] spawn {
    // Tous les modules de l'éditeur ont parlé : « PC de mission » et
    // « Paramètres » ont posé leurs réglages, s'ils sont là.
    waitUntil { missionNamespace getVariable ["BIS_fnc_init", false] || { time > 1 } };
    private _sansPc = isNil "hds_mod_pc";
    (missionNamespace getVariable ["hds_mod_pc", [[], false, ""]]) params ["_pc", "_pcAdmins", ["_adminsPc", ""]];
    (missionNamespace getVariable ["hds_mod_param", ["", 0, true, [], [], [], [], [], [], 0, [], ""]])
        params ["_admins", "_debug", "_camps", "_chefs", "_radios", "_medecins", "_ingenieurs", "_arsenaux", "_soins", "_appels", "_postes", "_marqueur"];
    if (_appels isEqualType "") then { _appels = parseNumber _appels };
    // Les administrateurs se notent sur le PC, sur « Paramètres », ou les deux.
    _admins = format ["%1,%2", _admins, _adminsPc];
    // Envoyé aussi aux joueurs.
    hds_mod_options = [_pc, _pcAdmins, _admins, _debug, _chefs, _radios, _medecins, _ingenieurs, _arsenaux, _soins, _postes, _marqueur];

    call compile preprocessFileLineNumbers "\z\hds_ops\addons\main\mes-parametres.sqf";

    // Le module l'emporte sur un fichier de réglages pour le PC.
    if !(_pc isEqualTo []) then {
        sontdesconsolesdemission = +_pc;
        { sontdespostesdecommunications pushBackUnique _x } forEach _pc;
    } else {
        if (!_sansPc) then {
            ["ALERTE", "MOD", "aucun objet relie au module HDS : pas de PC de mission"] call hds_fnc_log;
        };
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

    // La base : le PC, sauf si la mission a déjà son marqueur. Sans PC, le
    // chef des joueurs (hds_fnc_baseMarqueur).
    private _nom = hdsnombase select 0;
    if (!(_pc isEqualTo []) && { !(_nom in allMapMarkers) }) then {
        createMarker [_nom, getPosATL (_pc select 0)];
        _nom setMarkerTypeLocal "b_installation";
        _nom setMarkerColorLocal "ColorWEST";
        _nom setMarkerText "Base";
    };
    // Et la réapparition autour, si la mission n'a pas la sienne.
    [] spawn {
        call hds_fnc_baseMarqueur;
        if (allMapMarkers findIf { (toLower _x) find "respawn" == 0 } >= 0) exitWith {};
        private _joueurs = playableUnits + switchableUnits;
        private _camps = [west, east, independent] select {
            private _camp = _x;
            _joueurs findIf { side group _x == _camp } >= 0
        };
        if (_camps isEqualTo []) then { _camps = [west] };
        {
            private _nom = ["respawn_west", "respawn_east", "respawn_guerrila"] select ([west, east, independent] find _x);
            createMarker [_nom, (getMarkerPos (hdsnombase select 0)) getPos [6, random 360]];
            _nom setMarkerType "Empty";
        } forEach _camps;
        hds_ops_respawn = true;
        publicVariable "hds_ops_respawn";
    };

    private _systeme = [] execVM "\z\hds_ops\addons\main\hdssystem\init-systeme.sqf";

    // Chaque joueur, présent ou à venir.
    [hds_mod_options] remoteExec ["hds_ops_fnc_client", 0, "hds_ops_client"];

    // Les modules de mission attendent les fonctions.
    waitUntil { scriptDone _systeme };
    if (isNil "tache_scenario") then { tache_scenario = 0 };
    // Un scénario qui les règle lui-même garde la main.
    if (_appels > 0 && { isNil "NbRenfortDispo" }) then { [_appels, west] call fnc_renfort_init };
    hds_ops_pret = true;
};

true
