/*
 * hds_fnc_joueurRoles
 * ─────────────────────────────────────────────────────────────
 * Ce qu'un joueur reçoit selon son rôle : ses capacités et l'appel de
 * renfort dans son menu, et Zeus pour les administrateurs.
 *
 * Appelé à la connexion (initplayerlocal.sqf) et à chaque réapparition
 * (onplayerrespawn.sqf) : après une mort, le joueur est un nouveau
 * personnage, qui a perdu tout ce qu'on avait posé sur lui.
 * Tout ce qui est donné à un rôle se met ICI, et nulle part ailleurs.
 *
 * Chargé par mes-parametres.sqf.
 */

hds_fnc_joueurRoles = {
    if !(hasInterface) exitWith {};

    private _nom = vehicleVarName player;

    if (_nom in sontdesmedecins) then {
        player setUnitTrait ["Medic", true];
        if (aceestactive) then { player setVariable ["ace_medical_medicClass", 1, true]; };
    };

    if (_nom in sontdesingenieurs) then {
        player setUnitTrait ["engineer", true];
        player setUnitTrait ["explosiveSpecialist", true];
    };

    // Le chef est ingénieur et médecin.
    if (_nom in sontdesmanageurs) then {
        player setUnitTrait ["engineer", true];
        player setUnitTrait ["Medic", true];
        if (aceestactive) then { player setVariable ["ace_medical_medicClass", 1, true]; };
    };

    // Appel de renfort : chef de groupe et opérateur radio. Au départ, la
    // connexion et la réapparition passent toutes les deux ici : isNil
    // rend la vérification et la pose indivisibles, pour une seule action.
    private _titre = "<t color='#00aaff'>Appeler un renfort allié</t>";
    isNil {
        if ((actionIDs player) findIf { ((player actionParams _x) select 0) == _titre } < 0) then {
            player addAction [
                _titre,
                { call fnc_renfort_allie },
                nil, 1.6, false, true, "",
                "(player == leader group player || {vehicleVarName player in sontdesexpertcoms}) && {!isNil ""NbRenfortDispo""} && {NbRenfortDispo > 0}",
                10
            ];
        };
    };

    if (getPlayerUID player in hds_administrateurs) then {
        [player] remoteExec ["hds_fnc_zeusDonner", 2];
    };
};

// Côté serveur. Zeus est attaché à un personnage : après une mort, il reste
// sur le corps. On le rend au joueur à chaque arrivée et réapparition.
hds_fnc_zeusDonner = {
    params [["_joueur", objNull, [objNull]]];
    if (!isServer || {isNull _joueur}) exitWith {};

    // L'identifiant du nouveau personnage met un instant à arriver.
    private _fin = diag_tickTime + 30;
    waitUntil { sleep 1; getPlayerUID _joueur != "" || {diag_tickTime > _fin} };
    private _uid = getPlayerUID _joueur;
    if !(_uid in hds_administrateurs) exitWith {};
    sleep 3;
    // Déjà Zeus (rendu entre-temps, ou module posé dans l'éditeur).
    if !(isNull (getAssignedCuratorLogic _joueur)) exitWith {};

    // Un seul Zeus par administrateur, retrouvé d'une vie à l'autre.
    private _cle = format ["hds_zeus_%1", _uid];
    // isNil : arrivée et réapparition se suivent de près, un seul Zeus créé.
    isNil {
        if (isNull (missionNamespace getVariable [_cle, objNull])) then {
            private _module = (createGroup sideLogic) createUnit ["ModuleCurator_F", [0,0,0], [], 0, "NONE"];
            _module setVariable ["BIS_fnc_initModules_disableAutoActivation", false, true];
            _module setVariable ["Owner", _uid, true];
            missionNamespace setVariable [_cle, _module];
        };
    };
    private _zeus = missionNamespace getVariable _cle;

    unassignCurator _zeus;
    waitUntil { sleep 1; isNull (getAssignedCuratorUnit _zeus) };
    _zeus synchronizeObjectsAdd [_joueur];
    _joueur assignCurator _zeus;
    [format ["[HDS] Zeus assigné à %1", name _joueur]] remoteExecCall ["systemChat", _joueur];
};
