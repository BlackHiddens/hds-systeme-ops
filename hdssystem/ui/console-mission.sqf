/*
 * PC de mission, côté joueur : les actions sur l'objet et la fenêtre.
 * La fenêtre est bâtie avec les contrôles de base du jeu, sans rien
 * ajouter à description.ext.
 * Chargé par mes-parametres.sqf (serveur et joueurs).
 */

// Ce qu'on peut placer soi-même, selon l'objectif choisi.
hds_console_placables = createHashMapFromArray [
    ["renseignements", "le document"],
    ["piratage",       "le terminal"],
    ["cache",          "la caisse"],
    ["otage",          "l'otage"],
    ["hvt",            "la cible"],
    ["arrestation",    "la cible"],
    ["communication",  "l'antenne"],
    ["logistique",     "le véhicule"],
    ["tenir",          "le bâtiment"]
];
// Rayon de la zone où tombe l'élément placé (m).
hds_rayon_objet = 50;

hds_fnc_consoleInstaller = {
    params [["_objets", []]];
    if !(hasInterface) exitWith {};
    waitUntil { !isNull player };

    {
        _x addAction [
            "<t color='#ffb000'>Générer une mission</t>",
            { [player] remoteExecCall ["hds_fnc_consoleDonnees", 2] },
            nil, 1.5, false, true, "", "true", 4
        ];

        // Visible des seuls administrateurs, comme dans le menu Échap.
        _x addAction [
            "<t color='#00aaff'>HDS — Outils admin</t>",
            { [] call hds_fnc_outilsAdmin },
            nil, 1.3, false, true, "",
            "(getPlayerUID player) in (missionNamespace getVariable ['hds_administrateurs', []]) || {isServer && hasInterface}",
            4
        ];

        // Maintenir la touche : on ne nettoie pas une mission par erreur.
        [
            _x,
            "Nettoyer la mission en cours",
            "\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_unbind_ca.paa",
            "\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_unbind_ca.paa",
            "_this distance _target < 4",
            "_this distance _target < 4",
            {}, {},
            { [_this select 1] remoteExecCall ["hds_fnc_consoleNettoyer", 2] },
            {}, [], 3, 1, false, false
        ] call BIS_fnc_holdActionAdd;
    } forEach (_objets select { _x isEqualType objNull && { !isNull _x } });
};

// La valeur choisie dans la liste numéro _i (ordre de création).
hds_fnc_consoleValeur = {
    params ["_d", "_i"];
    private _c = (_d getVariable "hds_combos") select _i;
    (_c getVariable "hds_valeurs") select (lbCurSel _c)
};

// Pose (ou retire) le lieu de la mission. [] : lieu au hasard.
hds_fnc_consoleLieu = {
    params ["_d", "_pos"];
    deleteMarkerLocal "hds_console_choix";
    _d setVariable ["hds_position", _pos];
    private _rayon = [_d, 1] call hds_fnc_consoleValeur;

    // L'élément placé n'a de sens que dans le cercle.
    private _objet = _d getVariable ["hds_objet", []];
    if (_pos isEqualTo [] || { !(_objet isEqualTo []) && { _objet distance2D _pos > _rayon } }) then {
        [_d, []] call hds_fnc_consoleObjet;
    };

    private _etat = _d getVariable "hds_etat";
    if (_pos isEqualTo []) exitWith {
        _etat ctrlSetText "Clique sur la carte pour choisir le lieu. Sans clic : au hasard.";
    };

    private _m = createMarkerLocal ["hds_console_choix", _pos];
    _m setMarkerShapeLocal "ELLIPSE";
    _m setMarkerSizeLocal [_rayon, _rayon];
    _m setMarkerColorLocal "ColorRed";
    _m setMarkerAlphaLocal 0.6;

    _etat ctrlSetText format ["Lieu choisi : %1", mapGridPosition _pos];
};

// Pose (ou retire) l'élément de l'objectif. [] : au hasard.
hds_fnc_consoleObjet = {
    params ["_d", "_pos"];
    deleteMarkerLocal "hds_console_objet";
    _d setVariable ["hds_objet", _pos];
    _d setVariable ["hds_placement", false];

    if !(_pos isEqualTo []) then {
        private _m = createMarkerLocal ["hds_console_objet", _pos];
        _m setMarkerShapeLocal "ELLIPSE";
        _m setMarkerSizeLocal [hds_rayon_objet, hds_rayon_objet];
        _m setMarkerColorLocal "ColorYellow";
        _m setMarkerAlphaLocal 0.9;
    };
    [_d] call hds_fnc_consoleBouton;
};

// Le bouton suit l'objectif : son libellé dit ce qu'on place.
hds_fnc_consoleBouton = {
    params ["_d"];
    private _bouton = _d getVariable "hds_placer";
    private _nom = hds_console_placables getOrDefault [[_d, 3] call hds_fnc_consoleValeur, ""];
    _bouton ctrlShow (_nom != "");
    _bouton ctrlSetText (switch (true) do {
        case (_d getVariable ["hds_placement", false]): { "Annuler" };
        case !((_d getVariable ["hds_objet", []]) isEqualTo []): { "Remettre au hasard" };
        default { format ["Placer %1", _nom] };
    });
};

// Clic sur le bouton « Placer… ».
hds_fnc_consolePlacer = {
    params ["_d"];
    private _etat = _d getVariable "hds_etat";

    if (_d getVariable ["hds_placement", false] || { !((_d getVariable ["hds_objet", []]) isEqualTo []) }) exitWith {
        [_d, []] call hds_fnc_consoleObjet;
        _etat ctrlSetText "Placement au hasard.";
    };

    private _lieu = _d getVariable ["hds_position", []];
    if (_lieu isEqualTo []) exitWith {
        _etat ctrlSetText "Choisis d'abord le lieu de la mission sur la carte.";
    };

    _d setVariable ["hds_placement", true];
    [_d] call hds_fnc_consoleBouton;
    _etat ctrlSetText "Clique dans le cercle rouge (molette pour zoomer).";

    // On zoome sur la mission : 50 m ne se voient pas de loin.
    private _carte = _d getVariable "hds_carte";
    private _zoom = ((([_d, 1] call hds_fnc_consoleValeur) * 3) / worldSize) min 0.8;
    _carte ctrlMapAnimAdd [0.4, _zoom, [_lieu select 0, _lieu select 1, 0]];
    ctrlMapAnimCommit _carte;
};

// Clic sur la carte : le lieu, ou l'élément si on est en train de le placer.
hds_fnc_consoleClic = {
    params ["_d", "_pos"];
    if !(_d getVariable ["hds_placement", false]) exitWith { [_d, _pos] call hds_fnc_consoleLieu };

    private _etat = _d getVariable "hds_etat";
    if (_pos distance2D (_d getVariable "hds_position") > ([_d, 1] call hds_fnc_consoleValeur)) exitWith {
        _etat ctrlSetText "C'est hors du cercle rouge.";
    };
    if (surfaceIsWater _pos) exitWith { _etat ctrlSetText "C'est dans l'eau." };

    [_d, _pos] call hds_fnc_consoleObjet;

    // Dire tout de suite s'il y a un bâtiment pour l'accueillir.
    private _dehors = ([_d, 3] call hds_fnc_consoleValeur) in ["communication", "logistique"];
    private _batiment = (nearestObjects [_pos, ["House"], hds_rayon_objet])
        findIf { !((_x buildingPos -1) isEqualTo []) } >= 0;
    _etat ctrlSetText (
        ["Aucun bâtiment ici : ce sera dans un petit camp.", "Emplacement choisi."] select (_dehors || _batiment)
    );
};

hds_fnc_consoleValider = {
    params ["_d"];
    private _v = (_d getVariable "hds_combos") apply {
        (_x getVariable "hds_valeurs") select (lbCurSel _x)
    };
    _v params ["_faction", "_rayon", "_difficulte", "_objectif", "_nbTaches", "_civils", "_renforts", "_nbMissions", "_lieux"];

    [player, [
        _d getVariable ["hds_position", []],
        _faction, _rayon, _difficulte, _objectif, _nbTaches, _civils, _renforts, _nbMissions, _lieux,
        _d getVariable ["hds_objet", []]
    ]] remoteExecCall ["hds_fnc_consoleLancer", 2];

    _d closeDisplay 1;
};

hds_fnc_consoleAfficher = {
    params [["_factions", []], ["_enCours", []]];
    if !(hasInterface) exitWith {};

    private _d = (findDisplay 46) createDisplay "RscDisplayEmpty";
    if (isNull _d) exitWith {};

    private _w = safeZoneW * 0.72;
    private _h = safeZoneH * 0.66;
    private _x0 = safeZoneX + (safeZoneW - _w) / 2;
    private _y0 = safeZoneY + (safeZoneH - _h) / 2;
    private _ligne = safeZoneH * 0.032;
    private _marge = safeZoneW * 0.006;
    private _wPanneau = _w * 0.38;
    private _wCarte = _w - _wPanneau;

    private _fnCtrl = {
        params ["_classe", "_pos", ["_texte", ""]];
        private _c = _d ctrlCreate [_classe, -1];
        _c ctrlSetPosition _pos;
        if (_texte != "") then { _c ctrlSetText _texte };
        _c ctrlCommit 0;
        _c
    };

    private _fond = ["RscText", [_x0, _y0, _w, _h]] call _fnCtrl;
    _fond ctrlSetBackgroundColor [0.07, 0.08, 0.09, 0.96];

    private _titre = ["RscText", [_x0, _y0, _w, _ligne * 1.3], "PC de mission"] call _fnCtrl;
    _titre ctrlSetBackgroundColor [0.55, 0.37, 0.05, 1];

    private _haut = _y0 + _ligne * 1.3 + _marge;

    // ─── Carte ───
    private _carte = ["RscMapControl", [
        _x0 + _marge, _haut,
        _wCarte - 2 * _marge, _y0 + _h - _haut - _ligne - 2 * _marge
    ]] call _fnCtrl;

    private _etat = ["RscText", [_x0 + _marge, _y0 + _h - _ligne - _marge, _wCarte - 2 * _marge, _ligne]] call _fnCtrl;
    _d setVariable ["hds_etat", _etat];
    _d setVariable ["hds_carte", _carte];

    // ─── Réglages ───
    private _px = _x0 + _wCarte;
    private _py = _haut;
    private _combos = [];

    private _fnReglage = {
        params ["_libelle", "_choix", "_defaut"];
        ["RscText", [_px, _py, _wPanneau * 0.42, _ligne], _libelle] call _fnCtrl;
        private _c = ["RscCombo", [_px + _wPanneau * 0.42, _py, _wPanneau * 0.55, _ligne]] call _fnCtrl;
        { _c lbAdd (_x select 0) } forEach _choix;
        _c setVariable ["hds_valeurs", _choix apply { _x select 1 }];
        _c lbSetCurSel _defaut;
        _combos pushBack _c;
        _py = _py + _ligne * 1.3;
        _c
    };

    // L'ordre compte : hds_fnc_consoleValider les relit dans cet ordre.
    ["Ennemi", [["Au hasard", ""]] + _factions, 0] call _fnReglage;
    private _comboRayon = ["Rayon", [["100 m", 100], ["200 m", 200], ["300 m", 300], ["500 m", 500], ["700 m", 700], ["1000 m", 1000], ["1500 m", 1500]], 4] call _fnReglage;
    ["Difficulté", [["Faible", 1], ["Normale", 2], ["Forte", 3], ["Très forte", 4]], 1] call _fnReglage;
    private _comboObjectif = ["Objectif", [
        ["Au hasard", ""],
        ["Libérer un otage", "otage"],
        ["Éliminer une cible", "hvt"],
        ["Détruire une cache d'armes", "cache"],
        ["Détruire la logistique", "logistique"],
        ["Couper les communications", "communication"],
        ["Récupérer des renseignements", "renseignements"],
        ["Pirater un terminal", "piratage"],
        ["Arrêter une cible", "arrestation"],
        ["Capturer et tenir", "tenir"],
        ["Sécuriser la zone", "securiser"]
    ], 0] call _fnReglage;

    // « Placer… » : visible seulement si l'objectif a quelque chose à placer.
    private _placer = ["RscButton", [_px + _wPanneau * 0.42, _py, _wPanneau * 0.55, _ligne], "Placer"] call _fnCtrl;
    _d setVariable ["hds_placer", _placer];
    _py = _py + _ligne * 1.3;

    ["Nb d'objectifs", [["1", 1], ["2", 2], ["3", 3], ["4", 4]], 0] call _fnReglage;
    ["Civils", [["Oui", true], ["Non", false]], 0] call _fnReglage;
    ["Renforts ennemis", [["Oui", true], ["Non", false]], 0] call _fnReglage;
    ["Missions à la suite", [["1", 1], ["2", 2], ["3", 3], ["5", 5], ["10", 10]], 0] call _fnReglage;
    ["Lieux au hasard", [
        ["Villes et villages", ["NameCity", "NameVillage"]],
        ["Villes, villages, lieux-dits", ["NameCity", "NameVillage", "NameLocal"]],
        ["Bases militaires", ["Strategic"]],
        ["Partout", ["NameCity", "NameVillage", "NameLocal", "Name", "Strategic"]]
    ], 1] call _fnReglage;

    _d setVariable ["hds_combos", _combos];

    // ─── Missions en cours : on choisit laquelle nettoyer ───
    if !(_enCours isEqualTo []) then {
        ["RscText", [_px, _py, _wPanneau * 0.42, _ligne], "En cours"] call _fnCtrl;
        private _liste = ["RscCombo", [_px + _wPanneau * 0.42, _py, _wPanneau * 0.55, _ligne]] call _fnCtrl;
        { _liste lbAdd (_x select 0) } forEach _enCours;
        _liste setVariable ["hds_valeurs", _enCours apply { _x select 1 }];
        _liste lbSetCurSel 0;
        _d setVariable ["hds_liste", _liste];
        _py = _py + _ligne * 1.3;

        private _nettoyer = ["RscButton", [_px + _wPanneau * 0.42, _py, _wPanneau * 0.55, _ligne], "Nettoyer"] call _fnCtrl;
        _nettoyer ctrlAddEventHandler ["ButtonClick", {
            private _d = ctrlParent (_this select 0);
            private _liste = _d getVariable "hds_liste";
            private _numero = (_liste getVariable "hds_valeurs") select (lbCurSel _liste);
            [player, _numero] remoteExecCall ["hds_fnc_consoleNettoyer", 2];
            _d closeDisplay 1;
        }];
    };

    // ─── Boutons ───
    private _yb = _y0 + _h - _ligne * 1.4 - _marge;
    private _wb = (_wPanneau - 4 * _marge) / 3;

    private _lancer = ["RscButton", [_px, _yb, _wb, _ligne * 1.4], "Lancer"] call _fnCtrl;
    private _hasard = ["RscButton", [_px + _wb + _marge, _yb, _wb, _ligne * 1.4], "Au hasard"] call _fnCtrl;
    private _fermer = ["RscButton", [_px + 2 * (_wb + _marge), _yb, _wb, _ligne * 1.4], "Fermer"] call _fnCtrl;

    _lancer ctrlAddEventHandler ["ButtonClick", { [ctrlParent (_this select 0)] call hds_fnc_consoleValider }];
    _hasard ctrlAddEventHandler ["ButtonClick", { [ctrlParent (_this select 0), []] call hds_fnc_consoleLieu }];
    _fermer ctrlAddEventHandler ["ButtonClick", { (ctrlParent (_this select 0)) closeDisplay 2 }];

    // Un clic choisit le lieu ; un glissement déplace seulement la carte.
    _carte ctrlAddEventHandler ["MouseButtonDown", {
        params ["_ctrl", "_bouton", "_mx", "_my"];
        _ctrl setVariable ["hds_clic", [_mx, _my]];
    }];
    _carte ctrlAddEventHandler ["MouseButtonUp", {
        params ["_ctrl", "_bouton", "_mx", "_my"];
        private _debut = _ctrl getVariable ["hds_clic", []];
        if (_bouton == 0 && { !(_debut isEqualTo []) } && { (_debut distance2D [_mx, _my]) < 0.01 }) then {
            [ctrlParent _ctrl, _ctrl ctrlMapScreenToWorld [_mx, _my]] call hds_fnc_consoleClic;
        };
    }];

    // Le cercle suit le rayon choisi.
    _comboRayon ctrlAddEventHandler ["LBSelChanged", {
        private _d = ctrlParent (_this select 0);
        [_d, _d getVariable ["hds_position", []]] call hds_fnc_consoleLieu;
    }];

    _placer ctrlAddEventHandler ["ButtonClick", { [ctrlParent (_this select 0)] call hds_fnc_consolePlacer }];

    // Changer d'objectif annule ce qu'on avait placé.
    _comboObjectif ctrlAddEventHandler ["LBSelChanged", {
        [ctrlParent (_this select 0), []] call hds_fnc_consoleObjet;
    }];

    _d displayAddEventHandler ["Unload", {
        deleteMarkerLocal "hds_console_choix";
        deleteMarkerLocal "hds_console_objet";
    }];

    [_d, []] call hds_fnc_consoleLieu;

    _carte ctrlMapAnimAdd [0, 0.8, [worldSize / 2, worldSize / 2, 0]];
    ctrlMapAnimCommit _carte;
};
