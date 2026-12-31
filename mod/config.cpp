// La version mod de HDS Ops. Le reste de l'addon est copié depuis la
// mission par construire.js : ne rien recopier ici.
class CfgPatches {
    class hds_ops_main {
        name = "HDS Ops";
        author = "Hidden's";
        units[] = {"hds_ops_module"};
        weapons[] = {};
        requiredVersion = 2.18;
        requiredAddons[] = {"A3_Modules_F", "cba_main"};
    };
};

class CfgFunctions {
    class hds_ops {
        class mod {
            file = "\z\hds_ops\addons\main\fonctions_mod";
            class module {};
            class client {};
            class reglages {};
        };
    };
};

class CfgFactionClasses {
    class NO_CATEGORY;
    class hds_ops: NO_CATEGORY { displayName = "HDS Ops"; };
};

// Le module posé dans l'éditeur (Systèmes > Modules > HDS Ops).
class CfgVehicles {
    class Logic;
    class Module_F: Logic {
        class ModuleDescription;
    };
    class hds_ops_module: Module_F {
        scope = 2;
        scopeCurator = 0;
        displayName = "PC de mission HDS";
        category = "hds_ops";
        author = "Hidden's";
        function = "hds_ops_fnc_module";
        functionPriority = 1;
        isGlobal = 0;
        isTriggerActivated = 0;
        isDisposable = 0;

        class Arguments {
            class Administrateurs {
                displayName = "Administrateurs (UID Steam)";
                description = "Séparés par des virgules. Ils ont les outils admin et Zeus.";
                typeName = "STRING";
                defaultValue = "";
            };
            class PcAdmins {
                displayName = "PC réservé aux administrateurs";
                description = "Sinon tout joueur peut lancer une mission.";
                typeName = "BOOL";
                defaultValue = 0;
            };
            class Debug {
                displayName = "Mode debug";
                description = "Repères des ennemis et des objets sur la carte.";
                typeName = "NUMBER";
                class values {
                    class auto { name = "Auto (allumé chez toi)"; value = 0; default = 1; };
                    class oui { name = "Oui"; value = 1; };
                    class non { name = "Non"; value = 2; };
                };
            };
            class Camps {
                displayName = "Indépendants ennemis des joueurs";
                description = "Règle les camps comme dans la mission HDS.";
                typeName = "BOOL";
                defaultValue = 1;
            };
        };

        class ModuleDescription: ModuleDescription {
            description = "Relie ce module à l'objet qui servira de PC de mission. L'emplacement du PC devient la base.";
        };
    };
};

// La fenêtre « Outils admin », reprise de la mission.
#include "hdssystem\ui\hds-outils-admin.hpp"
