/*
 * PC de mission, côté serveur.
 * Reçoit les demandes envoyées par hdssystem\ui\console-mission.sqf.
 * Tout est revérifié ici : la machine d'un joueur ne décide de rien.
 * Chargé par hdssystem\modules\missions\h-init.sqf.
 */

// Missions lancées depuis le PC pouvant tourner en même temps.
hds_console_missions_max = 5;

hds_fnc_consoleMessage = {
    params ["_joueur", "_texte"];
    [_texte] remoteExec ["hint", _joueur];
};

hds_fnc_consoleAutorise = {
    params [["_joueur", objNull, [objNull]]];
    if (isNull _joueur) exitWith { false };
    // La demande doit venir de la machine de ce joueur.
    if (isMultiplayer && { remoteExecutedOwner > 0 } && { remoteExecutedOwner != (owner _joueur) }) exitWith { false };

    private _ok = !(missionNamespace getVariable ["hds_console_admins_seuls", false])
        || { (getPlayerUID _joueur) in hds_administrateurs }
        || { !isNull (getAssignedCuratorLogic _joueur) }
        || { hasInterface && { local _joueur } };

    if (!_ok) then {
        [_joueur, "PC de mission réservé aux administrateurs."] call hds_fnc_consoleMessage;
    };
    _ok
};

// Le joueur ouvre le PC : on lui envoie les factions ennemies que ce
// serveur possède vraiment.
hds_fnc_consoleDonnees = {
    params ["_joueur"];
    if !([_joueur] call hds_fnc_consoleAutorise) exitWith {};
    if !(hds_factions_pret) exitWith {
        [_joueur, "Les factions sont encore en cours de chargement. Réessaie dans un instant."]
            call hds_fnc_consoleMessage;
    };

    private _factions = [];
    {
        _x params ["_id", "_nom", "_camp"];
        if (_camp in ["EAST", "INDEP"] && { !(([_id, "GARNISON"] call hds_fnc_factionGroupes) isEqualTo []) }) then {
            _factions pushBack [_nom, _id];
        };
    } forEach ([""] call hds_fnc_factionsListe);
    _factions sort true;

    private _enCours = hds_missions_actives apply {
        [
            format [
                "Mission %1, case %2%3",
                _x get "rang",
                mapGridPosition (_x get "pos"),
                [" (auto)", ""] select ((_x get "origine") == "console")
            ],
            _x get "numero"
        ]
    };

    [_factions, _enCours] remoteExec ["hds_fnc_consoleAfficher", _joueur];
};

hds_fnc_consoleLancer = {
    params ["_joueur", ["_reglages", [], [[]]]];
    if !([_joueur] call hds_fnc_consoleAutorise) exitWith {};
    if !(missionNamespace getVariable ["hds_prerequis_ok", true]) exitWith {
        [_joueur, "CBA_A3 est absent : impossible de lancer une mission."] call hds_fnc_consoleMessage;
    };

    _reglages params [
        ["_position",   [],    [[]]],
        ["_faction",    "",    [""]],
        ["_rayon",      700,   [0]],
        ["_difficulte", 2,     [0]],
        ["_civils",     true,  [true]],
        ["_renforts",   true,  [true]],
        ["_lieux",      [],    [[]]],
        ["_taches",     [],    [[]]]
    ];

    if ({ (_x get "origine") == "console" } count hds_missions_actives >= hds_console_missions_max) exitWith {
        [_joueur, format ["%1 missions du PC tournent déjà. Nettoies-en une.", hds_console_missions_max]]
            call hds_fnc_consoleMessage;
    };

    _rayon      = (_rayon max 100) min 2000;
    _difficulte = (_difficulte max 1) min 4;

    _lieux = _lieux arrayIntersect ["NameCity", "NameVillage", "NameLocal", "Name", "Strategic"];
    if (_lieux isEqualTo []) then { _lieux = ["NameCity", "NameVillage", "NameLocal"] };

    // Seulement une faction ennemie que ce serveur possède : une alliée
    // resterait sur la carte, le nettoyage épargne le camp des joueurs.
    if (_faction != "" && {
        (([""] call hds_fnc_factionsListe) findIf {
            (_x select 0) == _faction && { (_x select 2) in ["EAST", "INDEP"] }
        }) < 0
    }) exitWith {
        [_joueur, "Cette faction ennemie n'existe pas sur le serveur."] call hds_fnc_consoleMessage;
    };

    private _refus = "";
    if (_position isEqualTo []) then {
        if ((nearestLocations [[worldSize / 2, worldSize / 2, 0], _lieux, worldSize]) isEqualTo []) then {
            _refus = "Aucun lieu de ce type sur cette carte. Clique sur la carte.";
        };
    } else {
        if (surfaceIsWater _position) then { _refus = "Ce point est dans l'eau." };
        if (_position distance2D (getMarkerPos (hdsnombase select 0)) < (_rayon + 300)) then {
            _refus = "Trop près de la base.";
        };
        // Deux cercles ne se chevauchent pas.
        if (hds_missions_actives findIf { _position distance2D (_x get "pos") < (_rayon + (_x get "rayon")) } >= 0) then {
            _refus = "Trop près d'une mission en cours.";
        };
    };
    // Chaque tâche : [type, emplacement]. On ne garde que ce qu'on connaît.
    private _types = hds_console_objectifs apply { _x select 1 };
    private _liste = [];
    {
        _x params [["_type", "", [""]], ["_ou", [], [[]]]];
        if !(_type in _types) then { _type = "" };
        if (_refus == "" && { !(_ou isEqualTo []) }) then {
            if (
                _position isEqualTo []
                || { !(_type in hds_console_placables) }
                || { _ou distance2D _position > _rayon }
                || { surfaceIsWater _ou }
            ) then { _refus = "Un emplacement doit être dans le cercle de la mission, sur la terre ferme." };
        };
        _liste pushBack [_type, _ou];
    } forEach (_taches select [0, hds_console_taches_max]);
    if (_liste isEqualTo []) then { _liste = [["", []]] };
    if (_refus != "") exitWith { [_joueur, _refus] call hds_fnc_consoleMessage };

    private _ennemi = if (_faction isEqualTo "") then { east } else { _faction };

    [
        _rayon, _ennemi, 1, _difficulte, _lieux, _civils, _faction isEqualTo "",
        count _liste, _position, _liste, _renforts, "console"
    ] spawn fnc_hds_missions;

    [format ["%1 : %2 lance une mission", hdsversion, name _joueur]] remoteExecCall ["systemChat", 0];
};

// Déblocage manuel : supprime les tâches et nettoie le secteur. Une
// chaîne automatique passe alors à la mission suivante.
// _numero : la mission choisie dans la fenêtre ; -1 depuis l'action de
// l'objet, qui n'agit que s'il n'y a aucun doute sur la mission visée.
hds_fnc_consoleNettoyer = {
    params ["_joueur", ["_numero", -1, [0]]];
    if !([_joueur] call hds_fnc_consoleAutorise) exitWith {};
    if (hds_missions_actives isEqualTo []) exitWith {
        [_joueur, "Aucune mission en cours."] call hds_fnc_consoleMessage;
    };

    if (_numero < 0 && { count hds_missions_actives > 1 }) exitWith {
        [_joueur, "Plusieurs missions en cours : choisis celle à nettoyer."] call hds_fnc_consoleMessage;
        [_joueur] call hds_fnc_consoleDonnees;
    };

    private _i = if (_numero < 0) then { 0 } else {
        hds_missions_actives findIf { (_x get "numero") == _numero }
    };
    if (_i < 0) exitWith {
        [_joueur, "Cette mission est déjà terminée."] call hds_fnc_consoleMessage;
    };

    private _mission = hds_missions_actives select _i;
    _mission set ["debloquer", true];
    [format ["%1 : mission %2 nettoyée par %3", hdsversion, _mission get "rang", name _joueur]]
        remoteExecCall ["systemChat", 0];
};
