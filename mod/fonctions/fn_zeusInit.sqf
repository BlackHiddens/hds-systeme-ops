/*
 * hds_ops_fnc_zeusInit
 * Dans toute mission : « Générer une mission » doit être proposé à chaque
 * Zeus, même sans module posé dans l'éditeur et même à un Zeus créé en cours
 * de partie.
 * Serveur.
 */
if (!isServer) exitWith {};

[] spawn {
    while { true } do {
        {
            if (((curatorAddons _x) apply { toLower _x }) find "hds_ops_main" < 0) then {
                _x addCuratorAddons ["hds_ops_main"];
            };
        } forEach allCurators;
        sleep 10;
    };
};
