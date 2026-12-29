/*
 * Petits outils partagés par les missions (serveur).
 * Chargé par hdssystem\modules\missions\h-init.sqf.
 */

// Numéro jamais réutilisé, pour les noms de tâches et de marqueurs.
// L'ancien « round (random 999) » pouvait retomber sur une tâche déjà
// terminée : la nouvelle passait alors pour faite dès sa création.
hds_fnc_numeroUnique = {
    private _n = 0;
    isNil {
        hds_numero = (missionNamespace getVariable ["hds_numero", 0]) + 1;
        _n = hds_numero;
        nil
    };
    _n
};

// Une maison avec au moins une place à l'intérieur, ou objNull.
// [centre, rayon] call hds_fnc_maisonAuHasard
hds_fnc_maisonAuHasard = {
    params ["_centre", "_rayon"];
    private _maisons = (nearestObjects [_centre, ["house"], _rayon]) select {
        !(([_x] call BIS_fnc_buildingPositions) isEqualTo [])
    };
    if (_maisons isEqualTo []) exitWith { objNull };
    selectRandom _maisons
};

// Marque ce qu'une occupation ou un renfort vient de créer, avec la
// zone pour laquelle il l'a fait. Le nettoyage d'une mission ne
// supprime que ce qui porte la marque de SA zone : rien de ce que tu as
// posé dans l'éditeur ou avec Zeus.
// [objet | groupe | tableau, position ou nom de marqueur]
hds_fnc_marquerZone = {
    params ["_cible", "_zone"];
    if (_zone isEqualType "") then { _zone = getMarkerPos _zone };
    private _liste = switch (true) do {
        case (_cible isEqualType grpNull): { units _cible };
        case (_cible isEqualType []):      { _cible };
        default { [_cible] + (crew _cible) };
    };
    {
        if (_x isEqualType objNull) then { _x setVariable ["hds_zone", +_zone] };
    } forEach _liste;
};
