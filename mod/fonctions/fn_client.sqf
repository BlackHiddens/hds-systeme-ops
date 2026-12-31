/*
 * hds_ops_fnc_client
 * Chez chaque joueur : ce qu'initplayerlocal.sqf et onplayerrespawn.sqf
 * font dans la mission HDS. Envoyé par le module, aussi aux retardataires.
 */
params [["_options", [], [[]]]];
if (!hasInterface) exitWith {};
hds_mod_options = _options;
hds_reglages_module = hds_ops_fnc_reglages;

[] spawn {
    waitUntil { !isNull player };

    // Chez l'hébergeur, le module vient déjà de tout charger.
    if (!isServer) then {
        call compile preprocessFileLineNumbers "\z\hds_ops\addons\main\mes-parametres.sqf";
        hds_mod_options params ["_pc"];
        if !(_pc isEqualTo []) then {
            sontdesconsolesdemission = +_pc;
            { sontdespostesdecommunications pushBackUnique _x } forEach _pc;
        };
    };

    call hds_fnc_joueurRoles;
    player addEventHandler ["Respawn", {
        params ["_unite", "_corps"];
        // Réapparu sur son corps : la mission n'a pas de point à elle, on le
        // ramène à la base.
        if (missionNamespace getVariable ["hds_ops_respawn", false]
            && { !isNull _corps } && { _unite distance _corps < 15 }) then {
            _unite setPosATL ((getMarkerPos (hdsnombase select 0)) getPos [6, random 360]);
        };
        [] spawn {
            waitUntil { sleep 0.5; !isNull player && { alive player } };
            call hds_fnc_joueurRoles;
        };
    }];

    [] execVM "\z\hds_ops\addons\main\hdssystem\debug-carte.sqf";
    { [_x] spawn fnc_hds_medical } forEach (sontdeslieudesoin select { !isNil "_x" && { !isNull _x } });
    [sontdesconsolesdemission] spawn hds_fnc_consoleInstaller;
    {
        [_x, "Appeler un renfort allié"] call fnc_EstUnTerminalRenfort;
    } forEach (sontdespostesdecommunications select { _x isEqualType objNull && { !isNull _x } });
    call hds_fnc_outilsAdminInit;

    sleep 3;
    hds_mod_options params ["_pc"];
    hint (["Hidden System OPS chargé : le PC de mission est prêt.", "Hidden System OPS chargé."] select (_pc isEqualTo []));
};
