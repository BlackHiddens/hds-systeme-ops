/*
 * hds_ops_fnc_tache
 * Un module de mission (otage, détruire, voler…) : sa place est l'endroit de
 * la mission. Ce qu'on lui relie, ou nomme, devient la cible ; sinon le
 * système la crée. Les étapes 2, 3… attendent que les précédentes soient
 * finies. La tâche elle-même est celle des missions scénarisées
 * (hdssystem\modules\scenario). Serveur.
 */
params [["_logic", objNull, [objNull]], "", ["_actif", true]];
if (!isServer || { !_actif } || { isNull _logic }) exitWith {};
if !(call hds_ops_fnc_charger) exitWith {};

private _etape = _logic getVariable ["Etape", 1];
if (_etape isEqualType "") then { _etape = parseNumber _etape };
// Toutes les étapes sont notées avant que la première ne commence.
if (isNil "hds_ops_etapes") then { hds_ops_etapes = [] };
hds_ops_etapes pushBack _etape;

[_logic, getText (configOf _logic >> "hds_type"), _etape] spawn {
    params ["_logic", "_type", "_etape"];
    waitUntil { sleep 1; missionNamespace getVariable ["hds_ops_pret", false] };

    // Un réglage chiffré, que l'éditeur rende un nombre ou un texte.
    private _chiffre = {
        params ["_nom", "_defaut"];
        private _v = _logic getVariable [_nom, _defaut];
        if (_v isEqualType "") then { parseNumber _v } else { _v }
    };
    private _coche = {
        params ["_nom", "_defaut"];
        (_logic getVariable [_nom, _defaut]) in [true, 1]
    };

    // ─── Les cibles désignées : reliées au module, ou nommées ───
    private _cibles = (synchronizedObjects _logic) select {
        !(_x isKindOf "Logic") && { !(_x isKindOf "EmptyDetector") }
    };
    {
        private _objet = missionNamespace getVariable [_x, objNull];
        if (_objet isEqualType objNull && { !isNull _objet }) then {
            _cibles pushBackUnique _objet;
        } else {
            ["ALERTE", "MOD", format ["module %1 : aucun objet nomme '%2'", _type, _x]] call hds_fnc_log;
        };
    } forEach ((_logic getVariable ["Cible", ""]) splitString " ,;""'[]");

    switch (_type) do {
        case "otage";
        case "arreter": { _cibles = _cibles select { _x isKindOf "CAManBase" } };
        case "detruire";
        case "voler": {
            // Un équipage relié désigne son véhicule.
            _cibles = _cibles apply { vehicle _x };
            _cibles = _cibles arrayIntersect _cibles;
            if (_type == "voler") then { _cibles = _cibles select { !(_x isKindOf "CAManBase") } };
        };
    };
    // Un otage attend son étape sans bouger.
    if (_type == "otage") then {
        { _x setCaptive true; _x disableAI "PATH" } forEach _cibles;
    };

    waitUntil { sleep 2; (hds_ops_etapes findIf { _x < _etape }) < 0 };
    waitUntil { sleep 1; (hdsnombase select 0) in allMapMarkers };

    private _centre = getPosATL _logic;
    _centre set [2, 0];
    private _rayon = (["Rayon", 150] call _chiffre) max 25;

    // ─── Les ennemis, avant ce qu'on pose au milieu d'eux ───
    private _faction = _logic getVariable ["Faction", ""];
    if (_faction == "") then { _faction = missionNamespace getVariable ["hds_mod_faction", ""] };
    private _ennemi = if (_faction == "") then { east } else { _faction };
    private _force = ["Ennemis", 2] call _chiffre;
    if (_force > 0) then {
        if (isNil "hds_ops_zones") then { hds_ops_zones = [] };
        // Une zone déjà tenue par un autre module n'est pas occupée deux fois.
        if (hds_ops_zones findIf { _centre distance2D (_x select 0) < (_x select 1) } < 0) then {
            hds_ops_zones pushBack [_centre, _rayon];
            private _occupation = [_centre, _force, _ennemi, _rayon, false] spawn fnc_hds_occupations;
            waitUntil { sleep 1; scriptDone _occupation };
            if (["Renforts", false] call _coche) then {
                [_centre, (_rayon * 2) max 600, _ennemi] spawn fnc_tactique_init;
            };
        };
    };

    // ─── Rien de désigné : le système le crée ───
    private _genre = switch (_type) do {
        case "otage":     { "otage" };
        case "arreter":   { "cible" };
        case "detruire":  { ["caisse", "vehicule"] select (["Creer", 0] call _chiffre) };
        case "voler":     { "vehicule" };
        case "collecter": { "caisse" };
        case "pirater":   { "ordinateur" };
        default           { "" };
    };
    if (_genre != "" && { _cibles isEqualTo [] }) then {
        // « Ennemis : aucun » : pas de gardes non plus, tu places les tiens.
        private _gardes = if (_force > 0) then { _ennemi } else { false };
        _cibles = [_genre, _centre, hds_rayon_objet, ["Combien", 1] call _chiffre, _gardes] call fnc_scenario_creer;
    };
    // « Voler » a besoin d'un nom de variable, comme dans l'éditeur.
    {
        if (vehicleVarName _x == "") then {
            private _variable = format ["hds_cible_%1", call hds_fnc_numeroUnique];
            _x setVehicleVarName _variable;
            missionNamespace setVariable [_variable, _x, true];
        };
    } forEach _cibles;

    if (_genre != "" && { _cibles isEqualTo [] }) then {
        ["ALERTE", "MOD", format ["module %1 : rien a creer ici, etape passee", _type]] call hds_fnc_log;
    } else {
        ([
            ["otage",     ["otage",       "Libérez l'otage et ramenez-le à la base."]],
            ["arreter",   ["la cible",    "Capturez la cible et ramenez-la à la base."]],
            ["detruire",  ["la cible",    "Trouvez et détruisez la cible."]],
            ["voler",     ["le véhicule", "Prenez le véhicule et ramenez-le à la base."]],
            ["collecter", ["le matériel", "Récupérez ce qui est signalé."]],
            ["pirater",   ["le terminal", "Piratez l'ordinateur."]],
            ["securiser", ["la zone",     ""]],
            ["rejoindre", ["le point",    "Rejoignez le point."]]
        ] select { (_x select 0) == _type }) select 0 select 1 params ["_nomDefaut", "_texteDefaut"];

        private _nom = _logic getVariable ["Nom", ""];
        if (_nom == "") then { _nom = _nomDefaut };
        private _texte = _logic getVariable ["Texte", ""];
        if (_texte == "") then { _texte = _texteDefaut };
        private _visible = ["Visible", true] call _coche;
        private _base = getMarkerPos (hdsnombase select 0);
        if (_type == "otage") then { { _x enableAI "PATH" } forEach _cibles };

        // spawn : les variables de ces scripts ne débordent pas ici.
        private _tache = switch (_type) do {
            case "otage":     { [_centre, _base, _cibles, _nom, _texte, _rayon, _visible] spawn fnc_scenario_otage };
            case "arreter":   { [_centre, _base, _cibles select 0, _nom, _texte, _rayon, _visible] spawn fnc_scenario_apprehender };
            case "detruire":  { [_centre, _cibles, _nom, _texte, _rayon, _visible] spawn fnc_scenario_detruire };
            case "voler":     { [_base, _cibles select 0, _nom, _texte] spawn fnc_scenario_voler };
            case "collecter": { [_centre, _cibles, _nom, _texte, _rayon, _visible] spawn fnc_scenario_collecter };
            case "pirater":   { [_centre, _cibles select 0, _nom, _texte, _rayon, _visible] spawn fnc_scenario_telecharger };
            case "securiser": { [_centre, _nom, _rayon] spawn fnc_scenario_securiser };
            case "rejoindre": { [_centre, _nom, _texte, _rayon, _visible] spawn fnc_scenario_rejoindre };
        };
        waitUntil { sleep 2; scriptDone _tache };
    };

    hds_ops_etapes deleteAt (hds_ops_etapes find _etape);
};
