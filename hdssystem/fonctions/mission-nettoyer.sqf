/*
 * hds_fnc_missionNettoyer
 * ─────────────────────────────────────────────────────────────
 * Efface UNE mission : ses tâches, ses marqueurs, ses cibles, puis les
 * ennemis et civils créés pour sa zone.
 *
 * Rien n'est supprimé « parce que c'est dans le rayon ». Il faut que la
 * mission l'ait créé. Ne sont donc jamais touchés : les joueurs et leur
 * groupe, leur camp, ce qui existait avant la mission, la vie civile
 * d'ambiance (elle se gère seule) et les autres missions en cours.
 *
 * 0 : <HASHMAP> la mission (voir missions-aleatoires.sqf)
 * À lancer avec call depuis un script ordonnancé.
 */

params ["_mission"];

private _lieu     = _mission get "pos";
private _rayon    = _mission get "rayon";
private _avant    = _mission get "avant";
private _marqueursAvant = _mission get "marqueursAvant";
private _base     = getMarkerPos (hdsnombase select 0);
private _groupes  = [];
private _supprimes = 0;

private _campJoueurs = west;
if !(allPlayers isEqualTo []) then {
    _campJoueurs = side (group (allPlayers select 0));
};

private _tientAUnJoueur = {
    params ["_o"];
    isPlayer _o
    || { (units (group _o)) findIf { isPlayer _x } >= 0 }
    || { (crew _o) findIf { isPlayer _x } >= 0 }
    || { alive (_o getVariable ["hds_escorte", objNull]) }
};

// ─── 1) Ce que les objectifs ont créé ───
{
    { [_x] call BIS_fnc_deleteTask } forEach (_x get "taches");
    { deleteMarker _x } forEach (_x get "marqueurs");

    {
        // Déjà disparu (mallette ramassée…) : rien à faire. Et un otage
        // ramené à la base y reste.
        if (
            !isNull _x
            && { _base isEqualTo [0,0,0] || { _x distance2D _base >= 150 } }
            && { !([_x] call _tientAUnJoueur) }
        ) then {
            if (_x isKindOf "Man") then {
                _groupes pushBackUnique (group _x);
                if (!isNull objectParent _x) then { (objectParent _x) deleteVehicleCrew _x } else { deleteVehicle _x };
            } else {
                private _v = _x;
                { _v deleteVehicleCrew _x } forEach (crew _v);
                deleteVehicle _v;
            };
            _supprimes = _supprimes + 1;
        };
    } forEach (_x get "objets");
} forEach (_mission get "objectifs");

// ─── 2) Ennemis et civils créés pour cette zone ───
private _autres = (hds_missions_actives select {
    (_x get "numero") != (_mission get "numero")
}) apply { _x get "pos" };

private _estDeCetteMission = {
    params ["_o"];
    if (isNull _o) exitWith { false };
    private _zone = _o getVariable ["hds_zone", []];
    if (_zone isEqualTo []) exitWith { false };
    if (_o in _avant) exitWith { false };
    if (_o getVariable ["hds_civil_ambiance", false]) exitWith { false };
    private _d = _zone distance2D _lieu;
    _d <= (_rayon * 2) && { _autres findIf { (_zone distance2D _x) <= _d } < 0 }
};

private _supprimable = {
    params ["_o"];
    !([_o] call _tientAUnJoueur) && { !(side (group _o) isEqualTo _campJoueurs) }
};

// Véhicules d'abord : épaves, ou équipage entièrement supprimable. Un
// véhicule intact et vide reste, un joueur l'a peut-être pris.
{
    private _v = _x;
    if (([_v] call _estDeCetteMission) && { !([_v] call _tientAUnJoueur) }) then {
        private _equipage = crew _v;
        private _libre = !(_equipage isEqualTo [])
            && { _equipage findIf { !([_x] call _supprimable) } < 0 };
        if (!alive _v || { _libre }) then {
            {
                _groupes pushBackUnique (group _x);
                _v deleteVehicleCrew _x;
            } forEach _equipage;
            deleteVehicle _v;
            _supprimes = _supprimes + 1;
        };
    };
} forEach vehicles;

{
    if (([_x] call _estDeCetteMission) && { [_x] call _supprimable }) then {
        _groupes pushBackUnique (group _x);
        if (!isNull objectParent _x) then { (objectParent _x) deleteVehicleCrew _x } else { deleteVehicle _x };
        _supprimes = _supprimes + 1;
    };
} forEach (allUnits + allDeadMen);

// ─── 3) Marqueurs d'occupation de la zone ───
{
    if (
        (_x select [0, 11]) == "hds_occups_"
        && { !(_x in _marqueursAvant) }
        && { (getMarkerPos _x) distance2D _lieu < 5 }
    ) then { deleteMarker _x };
} forEach allMapMarkers;

// ─── 4) Groupes vidés ───
sleep 1;
{
    if (!isNull _x && { (units _x) isEqualTo [] }) then { deleteGroup _x };
} forEach _groupes;

["INFO", "MISSIONS", format ["mission %1 nettoyee - %2 element(s) retire(s)", _mission get "numero", _supprimes]]
    call hds_fnc_log;

true
