// La version mod de HDS Ops. Le reste de l'addon est copié depuis la
// mission par construire.js : ne rien recopier ici.
class CfgPatches {
    class hds_ops_main {
        name = "Hidden System OPS";
        author = "Hidden's";
        units[] = {
            "hds_ops_module", "hds_ops_parametres", "hds_ops_publique", "hds_ops_otage", "hds_ops_arreter", "hds_ops_detruire", "hds_ops_voler",
            "hds_ops_collecter", "hds_ops_pirater", "hds_ops_securiser", "hds_ops_rejoindre"
        };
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
            class parametres {};
            class tache {};
            class publique {};
            class charger {};
            class client {};
            class reglages {};
        };
    };
};

class CfgFactionClasses {
    class NO_CATEGORY;
    class hds_ops: NO_CATEGORY { displayName = "Hidden System OPS"; };
};

// Les modules posés dans l'éditeur (Systèmes > Modules > Hidden System OPS).
class CfgVehicles {
    class Logic;
    class Module_F: Logic {
        class ModuleDescription;
    };
    class hds_ops_module: Module_F {
        scope = 2;
        scopeCurator = 0;
        displayName = "PC de mission";
        category = "hds_ops";
        author = "Hidden's";
        function = "hds_ops_fnc_module";
        functionPriority = 1;
        isGlobal = 0;
        isTriggerActivated = 0;
        isDisposable = 0;

        class Arguments {
            class PcAdmins {
                displayName = "PC réservé aux administrateurs";
                description = "Sinon tout joueur peut lancer une mission.";
                typeName = "BOOL";
                defaultValue = 0;
            };
        };

        class ModuleDescription: ModuleDescription {
            description = "Relie ce module à l'objet qui servira de PC de mission. Son emplacement devient la base, sauf si la mission a déjà un marqueur hds_base_newhds.";
        };
    };

    // Qui est qui chez les alliés, et les réglages de la mission.
    class hds_ops_parametres: Module_F {
        scope = 2;
        scopeCurator = 0;
        displayName = "Paramètres";
        category = "hds_ops";
        author = "Hidden's";
        function = "hds_ops_fnc_parametres";
        functionPriority = 1;
        isGlobal = 0;
        isTriggerActivated = 0;
        isDisposable = 0;

        class Arguments {
            class Chefs {
                displayName = "Chefs d'équipe";
                description = "Noms de variable, par exemple chef_alpha_0. Le chef est aussi ingénieur et médecin.";
                typeName = "STRING";
                defaultValue = "";
            };
            class Radios {
                displayName = "Opérateurs radio (la com)";
                description = "Ils appellent les renforts alliés, comme les chefs de groupe.";
                typeName = "STRING";
                defaultValue = "";
            };
            class Medecins {
                displayName = "Médecins";
                description = "Noms de variable des joueurs, séparés par des virgules.";
                typeName = "STRING";
                defaultValue = "";
            };
            class Ingenieurs {
                displayName = "Ingénieurs (mécaniciens)";
                description = "Noms de variable des joueurs, séparés par des virgules.";
                typeName = "STRING";
                defaultValue = "";
            };
            class Appels {
                displayName = "Appels de renfort allié";
                description = "Combien de fois les joueurs peuvent en demander. 0 : aucun.";
                typeName = "NUMBER";
                defaultValue = 3;
            };
            class Postes {
                displayName = "Postes radio";
                description = "Noms d'objets où appeler un renfort allié. Le PC de mission en est déjà un.";
                typeName = "STRING";
                defaultValue = "";
            };
            class Arsenaux {
                displayName = "Objets arsenal";
                description = "Noms de variable des objets, séparés par des virgules.";
                typeName = "STRING";
                defaultValue = "";
            };
            class Soins {
                displayName = "Objets de soin";
                description = "Noms de variable des objets, séparés par des virgules.";
                typeName = "STRING";
                defaultValue = "";
            };
            class Base {
                displayName = "Marqueur de ta base";
                description = "Vide : la base est là où est le PC de mission.";
                typeName = "STRING";
                defaultValue = "";
            };
            class Administrateurs {
                displayName = "Administrateurs (UID Steam)";
                description = "Séparés par des virgules. Ils ont les outils admin et Zeus.";
                typeName = "STRING";
                defaultValue = "";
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
            description = "Un seul par mission. Nomme tes joueurs et objets dans l'éditeur (champ « Nom de variable »), puis écris ces noms ici, séparés par des virgules.";
        };
    };

    // Des missions au hasard qui s'enchaînent : le mode public.
    class hds_ops_publique: Module_F {
        scope = 2;
        scopeCurator = 0;
        displayName = "Mission publique";
        category = "hds_ops";
        author = "Hidden's";
        function = "hds_ops_fnc_publique";
        functionPriority = 5;
        isGlobal = 0;
        isTriggerActivated = 0;
        isDisposable = 0;

        class Arguments {
            class Nombre {
                displayName = "Nombre de missions";
                description = "Elles se suivent.";
                typeName = "NUMBER";
                defaultValue = 5;
            };
            class Taches {
                displayName = "Tâches par mission";
                typeName = "NUMBER";
                class values {
                    class v1 { name = "1"; value = 1; default = 1; };
                    class v2 { name = "2"; value = 2; };
                    class v3 { name = "3"; value = 3; };
                    class v4 { name = "4"; value = 4; };
                };
            };
            class Difficulte {
                displayName = "Difficulté";
                typeName = "NUMBER";
                class values {
                    class v1 { name = "1 (facile)"; value = 1; default = 1; };
                    class v2 { name = "2"; value = 2; };
                    class v3 { name = "3"; value = 3; };
                    class v4 { name = "4 (dur)"; value = 4; };
                };
            };
            class Rayon {
                displayName = "Taille de chaque mission (m)";
                typeName = "NUMBER";
                defaultValue = 500;
            };
            class Lieux {
                displayName = "Où ça se passe";
                typeName = "NUMBER";
                class values {
                    class v0 { name = "Villages et lieux-dits"; value = 0; default = 1; };
                    class v1 { name = "Villes et villages"; value = 1; };
                    class v2 { name = "Partout, bases comprises"; value = 2; };
                };
            };
            class Ici {
                displayName = "Première mission ici";
                description = "À l'endroit du module. Sinon au hasard.";
                typeName = "BOOL";
                defaultValue = 0;
            };
            class Faction {
                displayName = "Faction ennemie";
                description = "Vide : au hasard. Sinon son identifiant, par exemple rhs_faction_vdv.";
                typeName = "STRING";
                defaultValue = "";
            };
            class Civils {
                displayName = "Civils sur place";
                typeName = "BOOL";
                defaultValue = 1;
            };
            class Renforts {
                displayName = "Renforts ennemis";
                typeName = "BOOL";
                defaultValue = 1;
            };
            class Trafic {
                displayName = "Trafic et habitants autour des joueurs";
                typeName = "BOOL";
                defaultValue = 1;
            };
        };

        class ModuleDescription: ModuleDescription {
            description = "Des missions au hasard s'enchaînent. Avec un PC de mission, on peut nettoyer une mission bloquée.";
        };
    };

    // ─── Modules de mission ───
    // La base commune : où et quand. Sa place sur la carte est celle de la
    // mission.
    class hds_ops_tache: Module_F {
        scope = 1;
        scopeCurator = 0;
        category = "hds_ops";
        author = "Hidden's";
        function = "hds_ops_fnc_tache";
        functionPriority = 5;
        isGlobal = 0;
        isTriggerActivated = 0;
        isDisposable = 0;

        class Arguments {
            class Etape {
                displayName = "Étape";
                description = "Une étape commence quand les précédentes sont finies.";
                typeName = "NUMBER";
                class values {
                    class e1 { name = "1 (dès le début)"; value = 1; default = 1; };
                    class e2 { name = "2"; value = 2; };
                    class e3 { name = "3"; value = 3; };
                    class e4 { name = "4"; value = 4; };
                    class e5 { name = "5"; value = 5; };
                };
            };
            class Nom {
                displayName = "Nom affiché";
                description = "Vide : un nom par défaut.";
                typeName = "STRING";
                defaultValue = "";
            };
            class Rayon {
                displayName = "Rayon de la zone (m)";
                typeName = "NUMBER";
                defaultValue = 150;
            };
            class Ennemis {
                displayName = "Ennemis autour";
                description = "Mets « Aucun » si tu places les tiens.";
                typeName = "NUMBER";
                class values {
                    class aucun { name = "Aucun"; value = 0; };
                    class leger { name = "Léger"; value = 1; };
                    class moyen { name = "Moyen"; value = 2; default = 1; };
                    class fort { name = "Fort"; value = 3; };
                };
            };
            class Faction {
                displayName = "Faction ennemie";
                description = "Vide : CSAT. Sinon son identifiant, par exemple rhs_faction_vdv.";
                typeName = "STRING";
                defaultValue = "";
            };
            class Renforts {
                displayName = "Renforts ennemis";
                description = "Ils arrivent quelques minutes après que tu es repéré.";
                typeName = "BOOL";
                defaultValue = 0;
            };
        };

        class ModuleDescription: ModuleDescription {
            description = "Pose ce module là où la mission se passe.";
        };
    };

    // Les tâches qui ont un texte et une zone sur la carte.
    class hds_ops_tache_carte: hds_ops_tache {
        class Arguments: Arguments {
            class Texte {
                displayName = "Description";
                description = "Vide : un texte par défaut.";
                typeName = "STRING";
                defaultValue = "";
            };
            class Visible {
                displayName = "Zone visible sur la carte";
                typeName = "BOOL";
                defaultValue = 1;
            };
        };
    };

    class hds_ops_otage: hds_ops_tache_carte {
        scope = 2;
        displayName = "Libérer un otage";
        hds_type = "otage";
        class Arguments: Arguments {
            class Cible {
                displayName = "Otage : nom de variable";
                description = "Facultatif : tu peux aussi relier l'otage au module. Sans rien, il est créé.";
                typeName = "STRING";
                defaultValue = "";
            };
            class Combien {
                displayName = "Combien en créer";
                typeName = "NUMBER";
                defaultValue = 1;
            };
        };
        class ModuleDescription: ModuleDescription {
            description = "Relie ton otage, sinon il est créé près du module. À ramener à la base.";
        };
    };

    class hds_ops_arreter: hds_ops_tache_carte {
        scope = 2;
        displayName = "Arrêter une cible";
        hds_type = "arreter";
        class Arguments: Arguments {
            class Cible {
                displayName = "Cible : nom de variable";
                description = "Facultatif : tu peux aussi relier la cible au module. Sans rien, elle est créée avec ses gardes.";
                typeName = "STRING";
                defaultValue = "";
            };
        };
        class ModuleDescription: ModuleDescription {
            description = "Ses gardes sont les hommes de son groupe : elle se rend quand il en reste moins de deux. À ramener à la base.";
        };
    };

    class hds_ops_detruire: hds_ops_tache_carte {
        scope = 2;
        displayName = "Détruire";
        hds_type = "detruire";
        class Arguments: Arguments {
            class Cible {
                displayName = "Cible : nom de variable";
                description = "Facultatif : tu peux aussi relier les cibles au module. Sans rien, elles sont créées.";
                typeName = "STRING";
                defaultValue = "";
            };
            class Creer {
                displayName = "Sans cible, créer";
                typeName = "NUMBER";
                class values {
                    class caisse { name = "Une caisse"; value = 0; default = 1; };
                    class vehicule { name = "Un camion"; value = 1; };
                };
            };
            class Combien {
                displayName = "Combien en créer";
                typeName = "NUMBER";
                defaultValue = 1;
            };
        };
        class ModuleDescription: ModuleDescription {
            description = "Relie ce qu'il faut détruire, sinon le système le crée près du module.";
        };
    };

    class hds_ops_voler: hds_ops_tache {
        scope = 2;
        displayName = "Voler un véhicule";
        hds_type = "voler";
        class Arguments: Arguments {
            class Cible {
                displayName = "Véhicule : nom de variable";
                description = "Facultatif : tu peux aussi relier le véhicule au module. Sans rien, un camion est créé.";
                typeName = "STRING";
                defaultValue = "";
            };
            class Texte {
                displayName = "Description";
                description = "Vide : un texte par défaut.";
                typeName = "STRING";
                defaultValue = "";
            };
        };
        class ModuleDescription: ModuleDescription {
            description = "Relie le véhicule à voler, sinon un camion est créé près du module. À ramener à la base.";
        };
    };

    class hds_ops_collecter: hds_ops_tache_carte {
        scope = 2;
        displayName = "Récupérer des objets";
        hds_type = "collecter";
        class Arguments: Arguments {
            class Cible {
                displayName = "Objets : noms de variable";
                description = "Facultatif : tu peux aussi relier les objets au module. Sans rien, ils sont créés.";
                typeName = "STRING";
                defaultValue = "";
            };
            class Combien {
                displayName = "Combien en créer";
                typeName = "NUMBER";
                defaultValue = 1;
            };
        };
        class ModuleDescription: ModuleDescription {
            description = "Relie les objets à récupérer, sinon le système les crée près du module.";
        };
    };

    class hds_ops_pirater: hds_ops_tache_carte {
        scope = 2;
        displayName = "Pirater un ordinateur";
        hds_type = "pirater";
        class Arguments: Arguments {
            class Cible {
                displayName = "Ordinateur : nom de variable";
                description = "Facultatif : tu peux aussi relier l'objet au module. Sans rien, un ordinateur est créé.";
                typeName = "STRING";
                defaultValue = "";
            };
        };
        class ModuleDescription: ModuleDescription {
            description = "Relie l'objet à pirater, sinon un ordinateur est créé près du module.";
        };
    };

    class hds_ops_securiser: hds_ops_tache {
        scope = 2;
        displayName = "Sécuriser une zone";
        hds_type = "securiser";
        class ModuleDescription: ModuleDescription {
            description = "La zone autour du module doit être prise aux ennemis.";
        };
    };

    class hds_ops_rejoindre: hds_ops_tache_carte {
        scope = 2;
        displayName = "Rejoindre un point";
        hds_type = "rejoindre";
        class ModuleDescription: ModuleDescription {
            description = "Les joueurs doivent rejoindre le module.";
        };
    };
};

// La fenêtre « Outils admin », reprise de la mission.
#include "hdssystem\ui\hds-outils-admin.hpp"
