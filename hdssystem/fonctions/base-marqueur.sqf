/*
 * hds_fnc_baseMarqueur
 * ─────────────────────────────────────────────────────────────
 * Rend le chef de référence, et crée sur lui le marqueur de base
 * (hdsnombase) s'il manque dans mission.sqm. Sans marqueur, getMarkerPos
 * rend [0,0,0] : un otage ramené ne compte jamais, et une mission peut
 * tomber sur la base.
 *
 * Le chef : le premier de sontdesmanageurs placé sur la carte, sinon un
 * chef de groupe jouable. Il vient de mission.sqm, donc il est là dès le
 * lancement, avant toute connexion.
 *
 * Côté serveur, depuis un script ordonnancé (spawn, execVM) : si aucun
 * emplacement jouable n'est occupé, elle attend le premier joueur.
 */
private _trouverChef = {
    private _candidats = (sontdesmanageurs select { _x isEqualType "" })
        apply { missionNamespace getVariable [_x, objNull] };
    _candidats = _candidats select { !isNull _x };
    if (_candidats isEqualTo []) then {
        // playableUnits en multijoueur, switchableUnits en aperçu éditeur.
        // Un headless client compte dans allPlayers sans être un joueur.
        private _jouables = (playableUnits + switchableUnits + allPlayers) - entities "HeadlessClient_F";
        _candidats = _jouables select { leader group _x == _x };
        if (_candidats isEqualTo []) then { _candidats = _jouables };
    };
    _candidats = _candidats select { (getPosATL _x) distance2D [0, 0, 0] > 5 };
    _candidats param [0, objNull]
};

private _chef = call _trouverChef;
if (isNull _chef) then {
    waitUntil { sleep 0.5; _chef = call _trouverChef; !isNull _chef };
};

private _nom = hdsnombase select 0;

// isNil : deux scripts ne peuvent pas créer le marqueur en même temps.
isNil {
    if !(_nom in allMapMarkers) then {
        createMarker [_nom, getPosATL _chef];
        _nom setMarkerTypeLocal "b_installation";
        _nom setMarkerColorLocal "ColorWEST";
        _nom setMarkerText "Base";
        ["ALERTE", "BASE", format ["marqueur '%1' absent de mission.sqm : cree sur %2", _nom, name _chef]] call hds_fnc_log;
    };
};

_chef
