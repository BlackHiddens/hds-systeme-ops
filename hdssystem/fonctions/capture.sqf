/*
 * Une cible à capturer (serveur).
 * ─────────────────────────────────────────────────────────────
 * Tant que sa garde tient, elle se bat. Quand il reste moins de trois
 * hommes debout dans son groupe (elle comprise), elle abandonne : plus
 * d'arme, les mains levées. Un joueur l'attache, elle rejoint son groupe
 * et le suit. Un homme inconscient compte comme tombé.
 *
 * Même chose avec ou sans ACE. Si ACE est là et qu'un joueur la menotte
 * à sa façon, notre action disparaît.
 *
 * Chargé par hdssystem\modules\missions\h-init.sqf.
 */

// Attend l'abandon (ou la mort) de la cible. Contexte ordonnancé.
// [cible] call hds_fnc_captureAttendre
hds_fnc_captureAttendre = {
    params ["_cible"];

    private _debout = { alive _x && { lifeState _x != "INCAPACITATED" } };
    while {
        alive _cible
        && { !(_cible getVariable ["ace_captives_isHandcuffed", false]) }
        && { lifeState _cible == "INCAPACITATED" || { (_debout count units group _cible) >= 3 } }
    } do {
        sleep 2;
    };
    if (!alive _cible || { _cible getVariable ["ace_captives_isHandcuffed", false] }) exitWith {};

    _cible setCaptive true;
    removeAllWeapons _cible;
    _cible disableAI "PATH";
    _cible disableAI "ANIM";
    [_cible, "AmovPercMstpSsurWnonDnon"] remoteExec ["switchMove", 0];

    private _icone = "\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_unbind_ca.paa";
    [
        _cible, "Attacher", _icone, _icone,
        "_this distance _target < 2 && { alive _target } && { !(_target getVariable ['hds_attache', false]) } && { !(_target getVariable ['ace_captives_isHandcuffed', false]) }",
        "_this distance _target < 2",
        {}, {},
        { [_target, _caller] remoteExec ["hds_fnc_captureAttacher", 2] },
        {}, [], 6, 0, true, false
    ] remoteExec ["BIS_fnc_holdActionAdd", 0, _cible];
};

// Sur le serveur, à la demande du joueur qui attache.
// [cible, joueur] call hds_fnc_captureAttacher
hds_fnc_captureAttacher = {
    params ["_cible", "_joueur"];
    if (!alive _cible || { _cible getVariable ["hds_attache", false] }) exitWith {};
    _cible setVariable ["hds_attache", true, true];

    // Elle peut de nouveau bouger, et suit son nouveau chef.
    { _cible enableAI _x } forEach ["ANIM", "PATH"];
    _cible forceSpeed -1;
    [_cible, ""] remoteExec ["switchMove", 0];
    [group _joueur, _joueur] remoteExec ["selectLeader", group _joueur];
    [_cible] join (group _joueur);
};
