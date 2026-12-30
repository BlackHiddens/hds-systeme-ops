/*
 * Faire suivre un otage libéré ou une cible attachée (serveur).
 * ─────────────────────────────────────────────────────────────
 * Il suit UN joueur, sans entrer dans son groupe : le chef reste chef.
 * Il monte dans le véhicule de ce joueur s'il y a une place passager, et
 * en descend avec lui. Un autre joueur le reprend en le regardant
 * (« Suis-moi ») ; « Attends ici » le laisse sur place. Sans aucun mod.
 *
 * L'homme reste au serveur : c'est lui qui le fait marcher.
 * Chargé par hdssystem\modules\missions\h-init.sqf.
 */

// Libérer un otage : il se lève et suit celui qui l'a libéré.
// [homme, joueur, animation pour se lever] call hds_fnc_escorteLiberer
hds_fnc_escorteLiberer = {
    params ["_homme", "_joueur", "_anim"];
    if (!isServer || { !alive _homme } || { _homme getVariable ["hds_libere", false] }) exitWith {};
    _homme setVariable ["hds_libere", true, true];
    _homme setCaptive false;
    _homme playMove _anim;
    [_homme, _joueur] call hds_fnc_escorteSuivre;
};

// [homme, joueur] call hds_fnc_escorteSuivre
hds_fnc_escorteSuivre = {
    params ["_homme", "_joueur"];
    if (!isServer || { !alive _homme } || { !alive _joueur }) exitWith {};

    // Seul dans son groupe : aucun chef ne le rappelle.
    if (count units group _homme > 1) then {
        [_homme] joinSilent (createGroup [side group _homme, true]);
    };
    { _homme enableAI _x } forEach ["PATH", "MOVE", "ANIM"];
    // Il suit, il ne combat pas et ne se couche pas.
    { _homme disableAI _x } forEach ["AUTOCOMBAT", "AUTOTARGET", "TARGET", "SUPPRESSION"];
    _homme allowFleeing 0;
    _homme forceSpeed -1;
    _homme setUnitPos "UP";
    (group _homme) setBehaviour "AWARE";
    (group _homme) setSpeedMode "FULL";

    _homme setVariable ["hds_escorte", _joueur, true];
    [_homme] call hds_fnc_escorteActions;

    if (scriptDone (_homme getVariable ["hds_escorte_script", scriptNull])) then {
        _homme setVariable ["hds_escorte_script", [_homme] spawn hds_fnc_escorteBoucle];
    };

    "Il te suit. Regarde-le pour lui dire d'attendre." remoteExec ["hint", _joueur];
    ["INFO", "ESCORTE", format ["%1 suit %2", typeOf _homme, name _joueur]] call hds_fnc_log;
};

// Il reste où il est.
// [homme] call hds_fnc_escorteAttendre
hds_fnc_escorteAttendre = {
    params ["_homme"];
    if (!isServer) exitWith {};
    _homme setVariable ["hds_escorte", objNull, true];
    if (alive _homme && { isNull objectParent _homme }) then { doStop _homme };
};

// Les deux actions, posées une seule fois sur l'homme pour tous les
// joueurs, ceux qui arrivent après compris.
hds_fnc_escorteActions = {
    params ["_homme"];
    if (_homme getVariable ["hds_escorte_actions", false]) exitWith {};
    _homme setVariable ["hds_escorte_actions", true];

    [_homme, {
        if !(hasInterface) exitWith {};
        _this addAction [
            "<t color='#00aaff'>Suis-moi</t>",
            { [_this select 0, _this select 1] remoteExec ["hds_fnc_escorteSuivre", 2] },
            nil, 6, true, true, "",
            "alive _target && { isNull objectParent _this } && { (_target getVariable ['hds_escorte', objNull]) != _this }", 3
        ];
        _this addAction [
            "<t color='#ffb000'>Attends ici</t>",
            { [_this select 0] remoteExec ["hds_fnc_escorteAttendre", 2] },
            nil, 1.4, false, true, "",
            "alive _target && { (_target getVariable ['hds_escorte', objNull]) == _this }", 3
        ];
    }] remoteExec ["call", 0, _homme];
};

// Tant qu'il a quelqu'un à suivre.
hds_fnc_escorteBoucle = {
    params ["_homme"];
    private _vise = [0, 0, 0];

    while {
        alive _homme && { !isNull (_homme getVariable ["hds_escorte", objNull]) }
    } do {
        private _meneur = _homme getVariable ["hds_escorte", objNull];
        if (!alive _meneur) exitWith { [_homme] call hds_fnc_escorteAttendre };

        private _aBord = objectParent _homme;
        private _vehicule = objectParent _meneur;

        if (isNull _vehicule) then {
            if (isNull _aBord) then {
                if (_homme distance _meneur > 3) then {
                    // Un nouvel ordre seulement s'il le faut : répété
                    // chaque seconde, il hache sa marche.
                    if (_meneur distance _vise > 3 || { unitReady _homme }) then {
                        _vise = getPosATL _meneur;
                        _homme doMove _vise;
                    };
                } else {
                    if !(unitReady _homme) then { doStop _homme };
                };
            } else {
                // Le meneur est descendu : lui aussi, véhicule arrêté au sol.
                if (abs speed _aBord < 5 && { (getPos _aBord) select 2 < 2 }) then {
                    unassignVehicle _homme;
                    [_homme] orderGetIn false;
                    moveOut _homme;
                };
            };
        } else {
            if (isNull _aBord) then {
                if (_homme distance _vehicule < 15) then {
                    if (_vehicule emptyPositions "cargo" > 0) then {
                        _homme assignAsCargo _vehicule;
                        [_homme] orderGetIn true;
                        _homme moveInCargo _vehicule;
                    };
                } else {
                    _homme doMove (getPosATL _vehicule);
                };
            };
        };
        sleep 1;
    };
};
