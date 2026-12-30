/*
 * Une cible à capturer (serveur).
 * ─────────────────────────────────────────────────────────────
 * Tant que sa garde tient, elle se bat. Quand il reste moins de deux
 * gardes debout, elle abandonne : plus d'arme, les mains levées, et les
 * gardes encore en vie se rendent avec elle. Un joueur l'attache, elle
 * rejoint son groupe et le suit. Un homme inconscient compte comme tombé ;
 * s'il se rend, il lève les mains à son réveil.
 *
 * Même chose avec ou sans ACE. Si ACE est là et qu'un joueur la menotte
 * à sa façon, notre action disparaît.
 *
 * Chargé par hdssystem\modules\missions\h-init.sqf.
 */

// Un homme se rend : plus d'arme ni de grenade, il reste sur place et lève
// les mains.
// [homme] call hds_fnc_captureRendre
hds_fnc_captureRendre = {
    params ["_homme"];
    _homme setCaptive true;
    removeAllWeapons _homme;
    { _homme removeMagazine _x } forEach magazines _homme;
    _homme disableAI "PATH";
    _homme spawn hds_fnc_captureMains;
};

// Le geste : debout et à pied, il monte les bras, puis garde la pose.
// homme spawn hds_fnc_captureMains
hds_fnc_captureMains = {
    private _homme = _this;
    private _anim = "AmovPercMstpSsurWnonDnon";
    // Faux dès qu'il est mort, attaché ou menotté : on ne le touche plus.
    private _libre = {
        alive _homme
        && { !(_homme getVariable ["hds_attache", false]) }
        && { !(_homme getVariable ["ace_captives_isHandcuffed", false]) }
    };

    waitUntil { sleep 0.5; !(call _libre) || { lifeState _homme != "INCAPACITATED" } };
    if !(call _libre) exitWith {};
    if (!isNull objectParent _homme) then { moveOut _homme };
    _homme setUnitPos "UP";
    sleep 0.5;

    // playMoveNow enchaîne le mouvement ; disableAI "ANIM" le bloquerait,
    // il vient donc après.
    [_homme, _anim] remoteExec ["playMoveNow", 0];
    private _limite = time + 5;
    waitUntil { sleep 0.1; animationState _homme == _anim || { time > _limite } || { !(call _libre) } };
    if (!(call _libre) || { lifeState _homme == "INCAPACITATED" }) exitWith {};
    // Le geste n'a pas pris : la pose d'un coup.
    if (animationState _homme != _anim) then { [_homme, _anim] remoteExec ["switchMove", 0] };
    _homme disableAI "ANIM";
};

// Attend l'abandon (ou la mort) de la cible. Contexte ordonnancé.
// [cible] call hds_fnc_captureAttendre
hds_fnc_captureAttendre = {
    params ["_cible"];

    private _debout = { alive _x && { lifeState _x != "INCAPACITATED" } };
    while {
        alive _cible
        && { !(_cible getVariable ["ace_captives_isHandcuffed", false]) }
        && { (_debout count (units group _cible - [_cible])) >= 2 }
    } do {
        sleep 2;
    };
    if (!alive _cible) exitWith {};

    // Ses gardes baissent les armes avec elle.
    { if (alive _x) then { [_x] call hds_fnc_captureRendre } } forEach (units group _cible - [_cible]);
    if (_cible getVariable ["ace_captives_isHandcuffed", false]) exitWith {};
    [_cible] call hds_fnc_captureRendre;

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
    _cible setUnitPos "AUTO";
    [_cible, ""] remoteExec ["switchMove", 0];
    [group _joueur, _joueur] remoteExec ["selectLeader", group _joueur];
    [_cible] join (group _joueur);
};
