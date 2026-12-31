/*
 * Créer ce qu'une tâche demande, au lieu de le poser dans l'éditeur.
 * ─────────────────────────────────────────────────────────────
 * Le générateur l'appelle pour les étapes où tu as coché « Créer pour
 * moi ». La place est choisie comme pour les missions enchaînées : dos
 * au mur dans un bâtiment, sur une table, au bord d'une route, et sinon
 * près d'une tente. Côté serveur.
 *
 *   [genre, position, rayon, combien, faction, gardes] call fnc_scenario_creer
 *
 * « faction » : celle du campement et des gardes. « gardes » : false pour
 * qu'un ordinateur n'en ait pas.
 *
 * genre : "otage", "caisse", "ordinateur", "cible" (avec ses gardes) ou
 * "vehicule". Rend le tableau de ce qui a été créé.
 */
params ["_genre", "_centre", ["_rayon", 50], ["_nombre", 1], ["_faction", east], ["_gardes", true]];

// Le campement et les gardes se choisissent dans le registre des factions.
if (!hds_factions_pret && { canSuspend }) then { waitUntil { hds_factions_pret } };

// Les tentes y sont notées. Rien ne nettoie une tâche de scénario.
private _suivi = createHashMapFromArray [["objets", []], ["faction", _faction]];
private _crees = [];

for "_i" from 1 to (_nombre max 1) do {
    private _objet = switch (_genre) do {
        case "otage": {
            private _homme = (createGroup [west, true]) createUnit [
                selectRandom ["C_IDAP_Pilot_01_F", "C_man_pilot_F", "B_Survivor_F"], _centre, [], 0, "NONE"
            ];
            removeAllWeapons _homme;
            _homme setCaptive true;
            [_homme, _centre, _rayon, 0.45, _suivi] call hds_fnc_poserAbrite;
            _homme
        };
        case "caisse": {
            private _caisse = createVehicle [
                selectRandom ["C_T_supplyCrate_F", "C_IDAP_supplyCrate_F"], _centre, [], 0, "CAN_COLLIDE"
            ];
            [_caisse, _centre, _rayon, -1, _suivi] call hds_fnc_poserAbrite;
            _caisse
        };
        case "ordinateur": {
            private _ordinateur = createVehicle ["Land_Laptop_unfolded_F", _centre, [], 0, "CAN_COLLIDE"];
            private _table = [_ordinateur, _centre, _rayon, _suivi] call hds_fnc_poserSurTable;
            // Un repère qu'on voit de loin, retiré par « Télécharger ».
            _ordinateur setVariable ["hds_antenne", [_ordinateur, _table, _suivi] call hds_fnc_poserAntenne];
            if (_gardes) then { [_ordinateur, _faction] call hds_fnc_poserGardes };
            _ordinateur
        };
        case "cible": {
            private _groupe = createGroup [east, true];
            private _chef = _groupe createUnit ["O_officer_F", _centre, [], 0, "NONE"];
            private _gardes = [];
            for "_g" from 1 to 4 do {
                _gardes pushBack (_groupe createUnit ["O_Soldier_F", _centre, [], 5, "NONE"]);
            };
            [_chef, _centre, _rayon, 0.6, _suivi] call hds_fnc_poserAbrite;
            [_gardes, _chef] call hds_fnc_poserAutour;
            // Les gardes tiennent leur place. La cible reste libre : elle
            // devra suivre les joueurs une fois capturée.
            { _x disableAI "PATH" } forEach _gardes;
            _chef
        };
        case "vehicule": {
            ["O_Truck_02_transport_F", _centre, _rayon, _suivi] call hds_fnc_poserVehicule
        };
        default { objNull };
    };

    // Un nom de variable, comme s'il venait de l'éditeur : « Voler un
    // véhicule » s'en sert dans la condition de son déclencheur.
    if !(isNull _objet) then {
        private _nom = format ["hds_cree_%1", call hds_fnc_numeroUnique];
        _objet setVehicleVarName _nom;
        missionNamespace setVariable [_nom, _objet, true];
        _crees pushBack _objet;
    };
};

["INFO", "SCENARIO", format ["cree : %1 x %2 pres de %3", count _crees, _genre, _centre]] call hds_fnc_log;
_crees
