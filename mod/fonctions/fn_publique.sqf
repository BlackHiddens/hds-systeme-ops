/*
 * hds_ops_fnc_publique
 * Le module « Mission publique » : des missions au hasard s'enchaînent
 * seules (fnc_hds_missions), comme le mode public du générateur. Appelé par
 * le jeu, sur le serveur seulement.
 */
params [["_logic", objNull, [objNull]], "", ["_actif", true]];
if (!isServer || { !_actif } || { isNull _logic }) exitWith {};
if !(call hds_ops_fnc_charger) exitWith {};

_logic spawn {
    private _logic = _this;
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

    // La vie civile autour des joueurs, une seule fois. Un scénario posé
    // dans la mission la règle lui-même.
    if (["Trafic", true] call _coche && { hds_chemin_scenario == "" } && { isNil "hds_ops_trafic" }) then {
        hds_ops_trafic = true;
        [8, -1, true, 500, 500, 1200, 250] spawn fnc_hds_vie_civile;
    };

    // Sans faction indiquée, elle est tirée au hasard à chaque mission.
    private _faction = _logic getVariable ["Faction", ""];
    if (_faction == "") then { _faction = missionNamespace getVariable ["hds_mod_faction", ""] };
    private _ennemi = if (_faction == "") then { east } else { _faction };

    private _lieux = [
        ["NameVillage", "NameLocal"],
        ["NameCity", "NameVillage"],
        ["NameCity", "NameVillage", "NameLocal", "Name", "Strategic"]
    ] param [["Lieux", 0] call _chiffre, ["NameVillage", "NameLocal"]];

    private _position = [];
    if (["Ici", false] call _coche) then {
        _position = getPosATL _logic;
        _position set [2, 0];
    };

    [
        (["Rayon", 500] call _chiffre) max 100,
        _ennemi,
        (["Nombre", 5] call _chiffre) max 1,
        ["Difficulte", 1] call _chiffre,
        _lieux,
        ["Civils", true] call _coche,
        _faction == "",
        ((["Taches", 1] call _chiffre) max 1) min 4,
        _position,
        [],
        ["Renforts", true] call _coche,
        "auto"
    ] spawn fnc_hds_missions;
};
