/*
 * hds_ops_fnc_listeFactions
 * Remplit la liste « Faction » d'un module dans l'éditeur : les factions
 * ennemies possibles (OPFOR et indépendants) qui ont de l'infanterie, mods
 * compris.
 *
 *   [liste, valeur enregistrée] call hds_ops_fnc_listeFactions
 */
params ["_liste", ["_choix", ""]];

// Parcourir tous les véhicules du jeu : une fois suffit.
private _factions = uiNamespace getVariable "hds_ops_factions";
if (isNil "_factions") then {
    private _vues = [];
    {
        _vues pushBackUnique (getText (_x >> "faction"));
    } forEach ("getNumber (_x >> 'scope') == 2 && { getNumber (_x >> 'side') in [0, 2] } && { configName _x isKindOf 'CAManBase' }"
        configClasses (configFile >> "CfgVehicles"));
    _factions = (_vues select { isClass (configFile >> "CfgFactionClasses" >> _x) }) apply {
        private _cfg = configFile >> "CfgFactionClasses" >> _x;
        private _camp = ["OPFOR", "Indépendant"] select (getNumber (_cfg >> "side") == 2);
        [format ["%1 (%2)", getText (_cfg >> "displayName"), _camp], _x]
    };
    _factions sort true;
    uiNamespace setVariable ["hds_ops_factions", _factions];
};

lbClear _liste;
_liste lbSetData [_liste lbAdd "Par défaut", ""];
{
    _x params ["_nom", "_id"];
    _liste lbSetData [_liste lbAdd _nom, _id];
} forEach _factions;

// Une faction d'un mod absent reste choisie, au lieu d'être effacée.
if (_choix != "" && { _factions findIf { (_x select 1) == _choix } < 0 }) then {
    _liste lbSetData [_liste lbAdd format ["%1 (mod absent)", _choix], _choix];
};
for "_i" from 0 to (lbSize _liste - 1) do {
    if ((_liste lbData _i) == _choix) exitWith { _liste lbSetCurSel _i };
};
