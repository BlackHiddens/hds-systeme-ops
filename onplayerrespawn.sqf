#include "mes-parametres.sqf"

// Après une mort, le joueur est un nouveau personnage : on lui rend ses
// capacités et son appel de renfort.
waitUntil { !isNull player };
call hds_fnc_joueurRoles;
