/*
 * hds_fnc_joueurRoles
 * ─────────────────────────────────────────────────────────────
 * Ce qu'un joueur reçoit selon son rôle : ses capacités et l'appel de
 * renfort dans son menu.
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
};
