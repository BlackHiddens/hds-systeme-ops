params ["_centre","_nomclassgroupe","_distanceApproche","_camps","_vehiculeTT","_nombredegroupe"];

// _centre peut être un nom de marqueur (string) ou une position [x,y,z]
if (_centre isEqualType "") then {
    _centre = getMarkerPos _centre;
};

//véhicule
private _custom_distance_approche = _distanceApproche;
if (_vehiculeTT iskindof "Air") then {
    _custom_distance_approche = _custom_distance_approche * 3;
} else {
    _custom_distance_approche = _custom_distance_approche * 1.5;
};

private _PositionDeDepart = ([_centre, _custom_distance_approche, (_custom_distance_approche * 1.5), 5, 0, 20] call BIS_fnc_findSafePos);
private _Listederoute = _PositionDeDepart nearroads 200;
private _tentative = 0;

// Un véhicule au sol part d'une route ; un hélico s'en passe.
while { _Listederoute isEqualTo [] && { _tentative < 6 } && { !(_vehiculeTT isKindOf "Air") } } do {
    _PositionDeDepart = ([_centre, _distanceApproche, (_distanceApproche * 2), 5, 0, 20] call BIS_fnc_findSafePos);
    _Listederoute = _PositionDeDepart nearroads 200;
    _tentative = _tentative + 1;
};

// Si des routes trouvées, partir depuis une route aléatoire
if !(_Listederoute isEqualTo []) then {
    _PositionDeDepart = getpos (selectrandom _Listederoute);
};
// Sinon on garde _PositionDeDepart issu de BIS_fnc_findSafePos (pas de route proche)

private _vehicule = [
    _PositionDeDepart,
    0,
    _vehiculeTT,
    _camps
] call bis_fnc_spawnvehicle;
[_vehicule select 0, _centre] call hds_fnc_marquerZone;
[_vehicule select 2, _centre] call hds_fnc_marquerZone;

//le groupe de combat
private _liste_groupes = [];

for "_i" from 1 to _nombredegroupe do {
    private _groupedecombat = [
        ([_centre, _custom_distance_approche, (_custom_distance_approche * 1.5), 1, 0, 60] call BIS_fnc_findSafePos),
        _camps,
        _nomclassgroupe
    ] call bis_fnc_spawngroup;
    [_groupedecombat, _centre] call hds_fnc_marquerZone;
    _groupedecombat deleteGroupWhenEmpty true;
    {_x moveInCargo (_vehicule select 0)} foreach units _groupedecombat;
    // Ceux qui n'ont pas trouvé de place sont retirés.
    private _embarques = (units _groupedecombat) select { _x in (_vehicule select 0) };
    { deleteVehicle _x } forEach ((units _groupedecombat) - _embarques);
    if !(_embarques isEqualTo []) then { _liste_groupes pushBack _groupedecombat };
};

[_centre, _vehicule, _liste_groupes] spawn fnc_tactique_missionrenforcer;
