/*
 * hds_ops_fnc_zeusInit
 * Dans toute mission : « Générer une mission » doit être proposé à chaque
 * Zeus, même sans module posé dans l'éditeur et même à un Zeus créé en cours
 * de partie.
 * Serveur.
 */
if (!isServer) exitWith {};

// Zeus ne propose que les addons activés. CBA les active tous au démarrage,
// mais pas toujours en aperçu solo depuis l'éditeur (comme le fait ACE).
if (!isMultiplayer && { !isNull (findDisplay 313) }) then {
    activateAddons (("true" configClasses (configFile >> "CfgPatches")) apply { configName _x });
};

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
