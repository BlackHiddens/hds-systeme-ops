/*
 * Objets à ramasser ou à pirater (serveur).
 * ─────────────────────────────────────────────────────────────
 * Un objet détruit ou supprimé fait échouer la tâche. Sert aux étapes du
 * scénario et aux missions enchaînées : la règle n'est écrite qu'ici.
 *
 * Chargé par hdssystem\modules\missions\h-init.sqf.
 */

// Vrai si l'objet n'existe plus ou est détruit.
// objet call hds_fnc_objetPerdu
hds_fnc_objetPerdu = { isNull _this || { damage _this >= 1 } };

// Ramassage : pose l'action « Récupérer » et attend la fin. Réussi quand
// tout est ramassé, échec dès qu'un objet est perdu. Contexte ordonnancé.
// [objets, tache, duree] call hds_fnc_objetsRamasser
hds_fnc_objetsRamasser = {
    params ["_objets", "_tache", ["_duree", 1]];

    private _icone = "\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_hack_ca.paa";
    {
        [
            _x, "Récupérer", _icone, _icone,
            "_this distance _target < 2 && { damage _target < 1 } && { !(_target getVariable ['hds_ramasse', false]) }",
            "_this distance _target < 2 && { damage _target < 1 }",
            {}, {},
            {
                _target setVariable ["hds_ramasse_par", name _caller, true];
                _target setVariable ["hds_ramasse", true, true];
            },
            {}, [], _duree, 0, true, false
        ] remoteExec ["BIS_fnc_holdActionAdd", 0, _x];
    } forEach _objets;

    private _restants = +_objets;
    private _perdu = false;
    waitUntil {
        sleep 1;
        // C'est le serveur qui retire ce qui a été ramassé : ce qui
        // disparaît autrement est donc bien perdu.
        private _pris = _restants select { !isNull _x && { _x getVariable ["hds_ramasse", false] } };
        _restants = _restants - _pris;
        // Tout le monde sait qui l'a pris : sinon, pour les autres,
        // l'objet a juste disparu.
        {
            private _qui = _x getVariable ["hds_ramasse_par", "?"];
            private _nom = getText (configOf _x >> "displayName");
            [[west, "Base"], format ["%1 a récupéré : %2.", _qui, _nom]] remoteExec ["sideChat", 0];
            ["INFO", "MISSIONS", format ["%1 ramasse par %2", typeOf _x, _qui]] call hds_fnc_log;
            deleteVehicle _x;
        } forEach _pris;
        _perdu = (_restants findIf { _x call hds_fnc_objetPerdu }) > -1;
        _perdu || { _restants isEqualTo [] } || { [_tache] call BIS_fnc_taskCompleted }
    };
    if !([_tache] call BIS_fnc_taskCompleted) then {
        if (_perdu) then {
            [[west, "Base"], "Un objet de mission a été détruit ou perdu."] remoteExec ["sideChat", 0];
            ["INFO", "MISSIONS", "objet de mission detruit ou perdu"] call hds_fnc_log;
        };
        [_tache, ["SUCCEEDED", "FAILED"] select _perdu, true] call BIS_fnc_taskSetState;
    };
};
