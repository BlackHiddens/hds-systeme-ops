/*
 * Où poser ce qu'une mission demande (serveur).
 * ─────────────────────────────────────────────────────────────
 * Au hasard, oui, mais jamais au milieu de nulle part : un otage est
 * dans un bâtiment, un document sur une table, un camion au bord d'une
 * route. Sans bâtiment, on monte un petit camp autour de l'élément. La
 * zone vient du PC de mission quand on l'y a choisie, sinon c'est celle
 * de la mission.
 *
 * Chargé par hdssystem\modules\missions\h-init.sqf.
 */

// [suivi, centre, rayon] call hds_fnc_zoneObjet  →  [centre, rayon]
hds_fnc_zoneObjet = {
    params ["_suivi", "_centre", "_rayon"];
    _suivi getOrDefault ["zone", [_centre, _rayon]]
};

// La maison la plus proche où l'on peut entrer, ou objNull.
hds_fnc_maisonProche = {
    params ["_centre", "_rayon"];
    private _maisons = (nearestObjects [_centre, ["House"], _rayon]) select {
        !((_x buildingPos -1) isEqualTo [])
    };
    _maisons param [0, objNull]
};

// Ce qui a déjà été posé : deux tâches ne prennent pas la même place.
hds_objets_poses = [];

// Premier obstacle entre deux points (ASL) : [point, normale, …] ou [].
hds_fnc_toucher = {
    params ["_de", "_vers"];
    private _r = lineIntersectsSurfaces [_de, _vers, objNull, objNull, true, 1, "GEOM", "NONE"];
    _r param [0, []]
};

// Le mur plein le plus proche d'un point du sol : [pointDuMur, direction
// vers la pièce], ou []. Il doit être là à hauteur de genou ET de
// poitrine : on ne s'adosse ni à une porte ni à une fenêtre.
hds_fnc_murProche = {
    params ["_p"];
    private _meilleur = [];
    private _proche = 3;

    for "_cap" from 0 to 315 step 45 do {
        private _vers = [3 * sin _cap, 3 * cos _cap, 0];
        private _touches = [0.4, 1.3] apply {
            private _de = _p vectorAdd [0, 0, _x];
            [_de, _de vectorAdd _vers] call hds_fnc_toucher
        };

        if (_touches findIf { _x isEqualTo [] } < 0) then {
            private _pointBas = _touches select 0 select 0;
            private _normale  = _touches select 0 select 1;
            private _dBas  = (_p vectorAdd [0, 0, 0.4]) vectorDistance _pointBas;
            private _dHaut = (_p vectorAdd [0, 0, 1.3]) vectorDistance (_touches select 1 select 0);

            // Même plan à 25 cm près, et vertical.
            if (abs (_dBas - _dHaut) < 0.25 && { abs (_normale select 2) < 0.5 } && { _dBas < _proche }) then {
                _proche = _dBas;
                _meilleur = [
                    [_pointBas select 0, _pointBas select 1, _p select 2],
                    (_normale select 0) atan2 (_normale select 1)
                ];
            };
        };
    };
    _meilleur
};

// Une place sous un toit : [positionASL, direction] adossée à un mur si
// possible, ou [] s'il n'y a aucun intérieur dans la zone.
// [centre, rayon, distance au mur] call hds_fnc_placeDedans
hds_fnc_placeDedans = {
    params ["_centre", "_rayon", ["_ecart", 0.5]];

    private _maisons = (nearestObjects [_centre, ["House"], _rayon]) select {
        alive _x && { !((_x buildingPos -1) isEqualTo []) }
    };
    _maisons = _maisons call BIS_fnc_arrayShuffle;

    private _adossee = [];
    private _secours = [];
    {
        {
            private _p = AGLToASL _x;
            private _sol = [_p vectorAdd [0, 0, 0.5], _p vectorAdd [0, 0, -1.5]] call hds_fnc_toucher;
            if !(_sol isEqualTo []) then { _p = _sol select 0 };

            // Sous un toit (ni balcon ni terrasse), et personne déjà là.
            if (
                !(([_p vectorAdd [0, 0, 0.3], _p vectorAdd [0, 0, 6]] call hds_fnc_toucher) isEqualTo [])
                && { (nearestObjects [ASLToAGL _p, ["CAManBase", "ReammoBox_F"], 1]) isEqualTo [] }
                && { hds_objets_poses findIf { !isNull _x && { _x distance (ASLToAGL _p) < 1.5 } } < 0 }
            ) then {
                private _mur = [_p] call hds_fnc_murProche;
                if (_mur isEqualTo []) then {
                    if (_secours isEqualTo []) then { _secours = [_p, random 360] };
                } else {
                    _mur params ["_point", "_cap"];
                    _adossee = [_point vectorAdd [_ecart * sin _cap, _ecart * cos _cap, 0], _cap];
                };
            };
            if !(_adossee isEqualTo []) exitWith {};
        } forEach ((_x buildingPos -1) call BIS_fnc_arrayShuffle);

        if !(_adossee isEqualTo []) exitWith {};
    } forEach (_maisons select [0, 12]);

    [_adossee, _secours] select (_adossee isEqualTo [])
};

// Un terrain plat, dégagé et hors des routes.
// [centre, rayon, place libre autour (m)] call hds_fnc_placeDehors
hds_fnc_placeDehors = {
    params ["_centre", "_rayon", ["_libre", 3]];
    private _pos = [];
    for "_i" from 1 to 10 do {
        private _p = [_centre, 0, _rayon, _libre, 0, 0.25, 0, [], [[-1, -1], [-1, -1]]]
            call BIS_fnc_findSafePos;
        if ((_p select 0) >= 0 && { !(isOnRoad _p) }) exitWith { _pos = [_p select 0, _p select 1, 0] };
    };
    if (_pos isEqualTo []) then { _pos = [_centre select 0, _centre select 1, 0] };
    _pos
};

// Une armée, ou des irréguliers ? Sans mot « rebelle » dans son nom et avec
// des blindés ou des aéronefs, c'est une armée.
// id de faction call hds_fnc_factionArmee
hds_fnc_factionArmee = {
    private _nom = toLower (_this + " " + getText (configFile >> "CfgFactionClasses" >> _this >> "displayName"));
    private _irreguliers = ["_g_f", "ind_c_f", "ind_l_f", "_gue", "guer", "rebel", "insurg", "militia",
        "milice", "bandit", "loot", "napa", "chdkz", "isis", "ists", "boko", "taliban", "partisan", "fia"];
    if (_irreguliers findIf { _x in _nom } >= 0) exitWith { false };

    private _veh = (hds_factions getOrDefault [_this, createHashMap]) getOrDefault ["veh", createHashMap];
    ["MECANISE", "BLINDE", "HELICO_TRANSPORT", "HELICO_ARME", "AVION"]
        findIf { !((_veh getOrDefault [_x, []]) isEqualTo []) } >= 0
};

// Un campement à l'image de ceux qui l'occupent, noté dans la mission pour
// partir avec elle. Une armée s'installe : filet, sacs de sable, groupe
// électrogène, camion. Des irréguliers font sommaire : tente, feu, caisse,
// pick-up. Le véhicule est celui de la faction, ou il n'y en a pas.
// [position, suivi, avec un véhicule] call hds_fnc_campement  →  tente
hds_fnc_campement = {
    params ["_pos", "_suivi", ["_avecVehicule", true]];
    ([_suivi getOrDefault ["faction", east]] call hds_fnc_factionResoudre) params ["_id", "_camp"];
    private _armee = _id call hds_fnc_factionArmee;
    private _centre = [_pos select 0, _pos select 1, 0];
    private _cap = random 360;

    // Un élément autour de la tente : [classes, distance, angle].
    private _poser = {
        params ["_classes", "_distance", "_angle"];
        private _classe = (_classes select { isClass (configFile >> "CfgVehicles" >> _x) }) param [0, ""];
        if (_classe == "") exitWith { objNull };
        private _p = _centre getPos [_distance, _cap + _angle];
        private _o = createVehicle [_classe, [_p select 0, _p select 1, 0], [], 0, "CAN_COLLIDE"];
        _o setDir (_cap + _angle);
        _o setPosATL [_p select 0, _p select 1, 0];
        (_suivi get "objets") pushBack _o;
        _o
    };

    // La tente au centre : ce qu'on protège est posé à 2,5 m d'elle.
    private _tente = [["Land_TentDome_F", "Land_TentA_F"], 0, 0] call _poser;

    if (_armee) then {
        private _filet = ["CamoNet_OPFOR_open_F", "CamoNet_BLUFOR_open_F", "CamoNet_INDP_open_F"]
            select (([east, west, independent] find _camp) max 0);
        [[_filet], 0, 0] call _poser;
        { [["Land_BagFence_Long_F"], 7, _x] call _poser } forEach [0, 90, 270];
        [["Land_TentA_F"], 5, 60] call _poser;
        [["Land_PortableGenerator_01_F"], 5, 135] call _poser;
        [["Land_Pallet_MilBoxes_F", "Land_PaperBox_closed_F"], 5.5, 225] call _poser;
        [["Land_MetalBarrel_F"], 5, 250] call _poser;
    } else {
        [["Land_Campfire_F"], 4.5, 90] call _poser;
        [["Land_Sleeping_bag_F"], 4, 270] call _poser;
        [["Land_WoodenBox_F", "Land_Pallet_F"], 4.5, 160] call _poser;
        [["Land_CanisterFuel_F"], 4, 200] call _poser;
    };

    if (_avecVehicule) then {
        private _parRole = (hds_factions getOrDefault [_id, createHashMap]) getOrDefault ["veh", createHashMap];
        private _classes = [];
        {
            if (_classes isEqualTo []) then { _classes = _parRole getOrDefault [_x, []] };
        } forEach ([["LEGER", "ARME"], ["CAMION", "LEGER"]] select _armee);
        if !(_classes isEqualTo []) then {
            private _vehicule = createVehicle [selectRandom _classes, _centre getPos [12, _cap + 180], [], 0, "NONE"];
            _vehicule setDir (_cap + 90);
            (_suivi get "objets") pushBack _vehicule;
        };
    };

    _tente
};

// Un repère qu'on voit de loin : une antenne sur le toit au-dessus de
// l'objet, ou à côté s'il n'a rien au-dessus. Un drapeau rouge si le jeu
// n'a pas d'antenne. Rend le repère, ou objNull.
// [objet, sa table, suivi] call hds_fnc_poserAntenne
hds_fnc_poserAntenne = {
    params ["_objet", "_table", "_suivi"];
    private _classes = ["Land_SatelliteAntenna_01_F", "OmniDirectionalAntenna_01_black_F", "Flag_Red_F"]
        select { isClass (configFile >> "CfgVehicles" >> _x) };
    if (_classes isEqualTo []) exitWith { objNull };

    // Le toit : la première surface rencontrée en descendant du ciel.
    private _p = getPosASL _objet;
    private _toit = lineIntersectsSurfaces [
        _p vectorAdd [0, 0, 40], _p vectorAdd [0, 0, 0.6], _objet, _table, true, 1, "GEOM", "NONE"
    ];
    private _pos = if (_toit isEqualTo []) then {
        AGLToASL (_objet getPos [3, random 360])
    } else {
        _toit select 0 select 0
    };

    private _antenne = createVehicle [_classes select 0, ASLToAGL _pos, [], 0, "CAN_COLLIDE"];
    // Figée pour qu'elle reste sur le toit ; un drapeau doit flotter.
    if !(_antenne isKindOf "FlagCarrier") then { _antenne enableSimulationGlobal false };
    _antenne allowDamage false;
    _antenne setPosASL _pos;
    _antenne setVectorUp [0, 0, 1];
    (_suivi get "objets") pushBack _antenne;
    _antenne
};

// Ce que la tâche dit du repère, ou rien s'il n'y en a pas.
// repere call hds_fnc_phraseRepere
hds_fnc_phraseRepere = {
    if (isNull _this) exitWith { "" };
    [" Une antenne signale l'endroit.", " Un drapeau rouge signale l'endroit."] select (_this isKindOf "FlagCarrier")
};

// Pour ce qui reste dehors : autour d'un bâtiment s'il y en a un, plutôt
// qu'en plein champ.  →  [centre, rayon]
hds_fnc_presDunBatiment = {
    params ["_centre", "_rayon"];
    // Une zone choisie sur le PC est déjà petite : on n'en sort pas.
    if (_rayon <= hds_rayon_objet) exitWith { [_centre, _rayon] };
    private _maison = [_centre, _rayon] call hds_fnc_maisonAuHasard;
    if (isNull _maison) exitWith { [_centre, _rayon] };
    [getPos _maison, 40]
};

// Ce qui est resté dehors sans bâtiment alentour : un camp à côté.
// [objet, suivi] call hds_fnc_campSiIsole
hds_fnc_campSiIsole = {
    params ["_objet", "_suivi"];
    private _voisins = (nearestObjects [_objet, ["House"], 60]) select {
        _x != _objet && { !((_x buildingPos -1) isEqualTo []) }
    };
    if (_voisins isEqualTo []) then {
        [_objet getPos [14, random 360], _suivi, false] call hds_fnc_campement;
    };
};

// Une personne ou un objet : dos au mur dans un bâtiment, sinon dans un
// petit camp. Sans distance au mur, elle se déduit de l'encombrement.
// [objet, centre, rayon, distance au mur, suivi] call hds_fnc_poserAbrite
hds_fnc_poserAbrite = {
    params ["_objet", "_centre", "_rayon", ["_ecart", -1], "_suivi"];
    hds_objets_poses pushBack _objet;

    if (_ecart < 0) then {
        private _boite = boundingBoxReal _objet;
        _ecart = ((((_boite select 1 select 1) - (_boite select 0 select 1)) / 2) + 0.05) max 0.3 min 1.2;
    };

    private _place = [_centre, _rayon, _ecart] call hds_fnc_placeDedans;
    // Rien dans la zone : une maison un peu plus loin vaut mieux qu'un
    // campement à côté d'elle. On élargit par paliers, jusqu'à 150 m au
    // moins, une fois et demie le rayon pour une grande zone.
    {
        if (_place isEqualTo [] && { _x > _rayon }) then {
            _place = [_centre, _x, _ecart] call hds_fnc_placeDedans;
        };
    } forEach [100, (_rayon * 1.5) max 150];
    if (_place isEqualTo []) exitWith {
        ["INFO", "MISSIONS", format ["aucun interieur pres de %1 : campement", _centre]] call hds_fnc_log;
        private _tente = [[_centre, _rayon, 8] call hds_fnc_placeDehors, _suivi] call hds_fnc_campement;
        // Dos à la tente.
        private _cap = random 360;
        _objet setDir _cap;
        _objet setPosATL (_tente getPos [2.5, _cap]);
        false
    };

    _place params ["_pos", "_cap"];
    _objet setDir _cap;
    _objet setPosASL _pos;
    true
};

// Un petit objet posé sur une table. Rend la table, à supprimer avec la
// mission.
// [objet, centre, rayon, suivi] call hds_fnc_poserSurTable
hds_fnc_poserSurTable = {
    params ["_objet", "_centre", "_rayon", "_suivi"];

    private _classes = ["Land_WoodenTable_small_F", "Land_CampingTable_small_F", "Land_CampingTable_F"]
        select { isClass (configFile >> "CfgVehicles" >> _x) };
    private _table = createVehicle [_classes select 0, _centre, [], 0, "CAN_COLLIDE"];

    [_table, _centre, _rayon, -1, _suivi] call hds_fnc_poserAbrite;
    _table enableSimulationGlobal false;

    // Le dessus de la table, mesuré là où elle est.
    private _p = getPosASL _table;
    private _dessus = lineIntersectsSurfaces [
        _p vectorAdd [0, 0, 1.3], _p vectorAdd [0, 0, -0.5], _objet, objNull, true, 1, "GEOM", "NONE"
    ];
    private _z = if (_dessus isEqualTo []) then { (_p select 2) + 0.8 } else { _dessus select 0 select 0 select 2 };

    // Figé, pour qu'il ne glisse pas et ne traverse pas la table.
    _objet enableSimulationGlobal false;
    _objet setDir (getDir _table);
    _objet setPosASL [_p select 0, _p select 1, _z];

    _table
};

// Deux gardes près de ce qu'il faut protéger, qui tiennent leur place.
// [objet, faction] call hds_fnc_poserGardes  →  gardes
hds_fnc_poserGardes = {
    params ["_objet", ["_faction", east]];
    private _cfg = [_faction, "PATROUILLE"] call hds_fnc_factionGroupe;
    private _classes = (("true" configClasses _cfg) apply { getText (_x >> "vehicle") })
        select { _x isKindOf "CAManBase" };
    if (_classes isEqualTo []) exitWith { [] };

    ([_faction] call hds_fnc_factionResoudre) params ["", "_camp"];
    private _groupe = createGroup [_camp, true];
    for "_i" from 1 to 2 do {
        _groupe createUnit [selectRandom _classes, getPosATL _objet, [], 0, "NONE"];
    };
    private _gardes = units _groupe;
    [_gardes, _objet] call hds_fnc_poserAutour;
    { _x disableAI "PATH" } forEach _gardes;
    _gardes
};

// Des hommes autour d'un autre : aux autres places de son bâtiment, ou en
// cercle s'il est dehors. Chacun la sienne.
// [hommes, celui qu'on entoure] call hds_fnc_poserAutour
hds_fnc_poserAutour = {
    params ["_hommes", "_cible"];

    private _places = [];
    private _maisons = (nearestObjects [_cible, ["House"], 12]) select {
        !((_x buildingPos -1) isEqualTo [])
    };
    if !(_maisons isEqualTo []) then {
        _places = (((_maisons select 0) buildingPos -1) select { _cible distance _x > 1.5 })
            call BIS_fnc_arrayShuffle;
    };

    {
        if (_forEachIndex < count _places) then {
            _x setPosATL (_places select _forEachIndex);
        } else {
            _x setPosATL (_cible getPos [3 + random 4, _forEachIndex * 72]);
        };
    } forEach _hommes;
};

// Un véhicule garé au bord d'une route de la zone, sinon près d'un
// bâtiment ou d'un camp.
// [classe, centre, rayon, suivi] call hds_fnc_poserVehicule  →  véhicule
hds_fnc_poserVehicule = {
    params ["_classe", "_centre", "_rayon", "_suivi"];

    // Ni chemin piéton ni pont.
    private _routes = (_centre nearRoads _rayon) select {
        private _info = getRoadInfo _x;
        !(_info select 2) && { !(_info select 8) }
    };

    private _pos = [];
    private _cap = random 360;
    if (_routes isEqualTo []) then {
        ([_centre, _rayon] call hds_fnc_presDunBatiment) params ["_c", "_r"];
        _pos = [_c, _r, 8] call hds_fnc_placeDehors;
    } else {
        private _route = selectRandom _routes;
        private _info = getRoadInfo _route;
        _cap = (_info select 6) getDir (_info select 7);
        // Sur le bas-côté, dans l'axe de la route.
        _pos = _route getPos [((_info select 1) / 2) + 2, _cap + 90];
    };

    private _vehicule = createVehicle [_classe, _pos, [], 0, "NONE"];
    _vehicule setDir _cap;
    if (_routes isEqualTo []) then { [_vehicule, _suivi] call hds_fnc_campSiIsole };
    _vehicule
};
