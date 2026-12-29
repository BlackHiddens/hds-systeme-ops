#include "mes-parametres.sqf"

// ─── Rôle du joueur : capacités et appel de renfort ───
// Repris à chaque réapparition par onplayerrespawn.sqf.
[] spawn {
    waitUntil { !isNull player && { player == player } };
    call hds_fnc_joueurRoles;
};

// ─── Debug carte (marqueurs ennemis locaux + positions en chat) ───
[] execVM "hdssystem\debug-carte.sqf";

// ─── Lieux de soin (boucle locale par joueur) ───
{ [_x] spawn fnc_hds_medical; } forEach sontdeslieudesoin;

// ─── Postes de communication (action ajoutée localement) ───
[sontdespostesdecommunications] spawn fnc_hds_poste_de_communication;

// ─── PC de mission (générer / nettoyer une mission) ───
[sontdesconsolesdemission] spawn hds_fnc_consoleInstaller;

// ─── Appel de renfort allié depuis le PC ───
// L'action posée sur un objet reste après une mort. Celle du chef et de
// l'opérateur radio est dans hds_fnc_joueurRoles. L'arsenal n'en a pas.
[] spawn {
    waitUntil { !isNull player && { player == player } };

    {
        [_x, "Appeler un renfort allié"] call fnc_EstUnTerminalRenfort;
    } forEach (sontdespostesdecommunications select { _x isEqualType objNull && { !isNull _x } });
};

// ─── Outils admin : fenêtre de copie du journal et du registre ───
// Les trois actions de molette d'avant sont parties dans une fenêtre,
// ouverte depuis le menu Échap. Voir hds_fnc_outilsAdminInit.
[] spawn {
    waitUntil { !isNull player && { player == player } };
    call hds_fnc_outilsAdminInit;
};

// ─── Message de bienvenue ───
// Le rappel d'accès ne s'affiche que pour qui en a l'usage : inutile
// d'annoncer les outils admin à toute la partie.
[] spawn {
    sleep 3;

    private _liste = missionNamespace getVariable ["hds_administrateurs", []];
    private _admin = ((getPlayerUID player) in _liste) || { isServer && hasInterface };

    private _txt = "<t size='1.2' color='#00aaff'><b>NewHDS | Stratis</b></t><br/><t size='0.9'>Système chargé.";
    if (_admin) then {
        _txt = _txt + "<br/>Admin : Échap → « HDS — Outils admin ».";
    };
    _txt = _txt + "</t>";

    hint parseText _txt;
};
