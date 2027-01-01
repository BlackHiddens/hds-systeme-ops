// La version mod de HDS Ops. Le reste de l'addon est copié depuis la
// mission par construire.js : ne rien recopier ici.
class CfgPatches {
    class hds_ops_main {
        name = "Hidden System OPS";
        author = "Hidden's";
        units[] = {
            "hds_ops_module", "hds_ops_parametres", "hds_ops_publique", "hds_ops_otage", "hds_ops_arreter", "hds_ops_detruire", "hds_ops_voler",
            "hds_ops_collecter", "hds_ops_pirater", "hds_ops_securiser", "hds_ops_rejoindre",
            "hds_ops_zeus"
        };
        weapons[] = {};
        requiredVersion = 2.18;
        requiredAddons[] = {"3DEN", "A3_Modules_F", "cba_main"};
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
            class listeFactions {};
            class charger {};
            class client {};
            class reglages {};
            class zeus {};
            class zeusDemande {};
            class zeusOuvrir {};
            class zeusInit { postInit = 1; };
        };
    };
};

class CfgFactionClasses {
    class NO_CATEGORY;
    class hds_ops: NO_CATEGORY { displayName = "Hidden System OPS"; };
};

// La liste des factions installées, mods compris, pour les modules.
class Cfg3DEN {
    class Attributes {
        class Combo;
        class hds_ops_faction: Combo {
            attributeLoad = "[_this controlsGroupCtrl 100, _value] call hds_ops_fnc_listeFactions";
            attributeSave = "private _liste = _this controlsGroupCtrl 100; _liste lbData (lbCurSel _liste)";
        };
    };
};

// Les réglages communs des modules de mission, écrits en entier dans chaque
// module (sans héritage).
#define A_ETAPE \
    class Etape: Combo { \
        property = "hds_ops_etape"; \
        displayName = "Étape"; \
        tooltip = "Une étape commence quand les précédentes sont finies."; \
        typeName = "NUMBER"; \
        defaultValue = "1"; \
        class Values { \
            class v0 { name = "1 (dès le début)"; value = 1; }; \
            class v1 { name = "2"; value = 2; }; \
            class v2 { name = "3"; value = 3; }; \
            class v3 { name = "4"; value = 4; }; \
            class v4 { name = "5"; value = 5; }; \
        }; \
    };
#define A_FACTION \
    class Faction: Default { \
        property = "hds_ops_faction_tache"; \
        control = "hds_ops_faction"; \
        displayName = "Faction ennemie"; \
        tooltip = "Par défaut : celle du module Paramètres, sinon CSAT."; \
        typeName = "STRING"; \
        defaultValue = "''"; \
    };
#define A_ENNEMIS \
    class Ennemis: Combo { \
        property = "hds_ops_ennemis"; \
        displayName = "Ennemis autour"; \
        tooltip = "Mets « Aucun » si tu places les tiens."; \
        typeName = "NUMBER"; \
        defaultValue = "2"; \
        class Values { \
            class v0 { name = "Aucun"; value = 0; }; \
            class v1 { name = "Léger"; value = 1; }; \
            class v2 { name = "Moyen"; value = 2; }; \
            class v3 { name = "Fort"; value = 3; }; \
        }; \
    };
#define A_RENFORTS \
    class Renforts: Checkbox { \
        property = "hds_ops_renforts"; \
        displayName = "Renforts ennemis"; \
        tooltip = "Ils arrivent quelques minutes après que tu es repéré."; \
        typeName = "BOOL"; \
        defaultValue = "false"; \
    };
#define A_NOM \
    class Nom: Edit { \
        property = "hds_ops_nom"; \
        displayName = "Nom affiché"; \
        tooltip = "Vide : un nom par défaut."; \
        typeName = "STRING"; \
        defaultValue = "''"; \
    };
#define A_RAYON \
    class Rayon: Edit { \
        property = "hds_ops_rayon"; \
        displayName = "Rayon de la zone (m)"; \
        typeName = "NUMBER"; \
        defaultValue = "150"; \
    };
#define A_TEXTE \
    class Texte: Edit { \
        property = "hds_ops_texte"; \
        displayName = "Description"; \
        tooltip = "Vide : un texte par défaut."; \
        typeName = "STRING"; \
        defaultValue = "''"; \
    };
#define A_VISIBLE \
    class Visible: Checkbox { \
        property = "hds_ops_visible"; \
        displayName = "Zone visible sur la carte"; \
        typeName = "BOOL"; \
        defaultValue = "true"; \
    };

// Les modules posés dans l'éditeur (Systèmes > Modules > Hidden System OPS).
class CfgVehicles {
    class Logic;
    class Module_F: Logic {
        class AttributesBase {
            class Default;
            class Edit;
            class Combo;
            class Checkbox;
            class ModuleDescription;
        };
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
            class Administrateurs {
                displayName = "Administrateurs (UID Steam)";
                description = "Ton numéro Steam. Plusieurs : séparés par des virgules. Outils admin et Zeus.";
                typeName = "STRING";
                defaultValue = "";
            };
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

        class Attributes: AttributesBase {
            class Administrateurs: Edit {
                property = "hds_ops_param_admins";
                displayName = "Administrateurs (UID Steam)";
                tooltip = "Ton numéro Steam. Plusieurs : séparés par des virgules. Outils admin et Zeus.";
                typeName = "STRING";
                defaultValue = "''";
            };
            class Faction: Default {
                property = "hds_ops_param_faction";
                control = "hds_ops_faction";
                displayName = "Faction ennemie par défaut";
                tooltip = "Pour les modules de mission laissés sur « Par défaut ».";
                typeName = "STRING";
                defaultValue = "''";
            };
            class Chefs: Edit {
                property = "hds_ops_param_chefs";
                displayName = "Chefs d'équipe";
                tooltip = "Noms de variable, par exemple chef_alpha_0. Le chef est aussi ingénieur et médecin.";
                typeName = "STRING";
                defaultValue = "''";
            };
            class Radios: Edit {
                property = "hds_ops_param_radios";
                displayName = "Opérateurs radio (la com)";
                tooltip = "Ils appellent les renforts alliés, comme les chefs de groupe.";
                typeName = "STRING";
                defaultValue = "''";
            };
            class Medecins: Edit {
                property = "hds_ops_param_medecins";
                displayName = "Médecins";
                tooltip = "Noms de variable, séparés par des virgules.";
                typeName = "STRING";
                defaultValue = "''";
            };
            class Ingenieurs: Edit {
                property = "hds_ops_param_ingenieurs";
                displayName = "Ingénieurs (mécaniciens)";
                tooltip = "Noms de variable, séparés par des virgules.";
                typeName = "STRING";
                defaultValue = "''";
            };
            class Appels: Edit {
                property = "hds_ops_param_appels";
                displayName = "Appels de renfort allié";
                tooltip = "Combien de fois les joueurs peuvent en demander. 0 : aucun.";
                typeName = "NUMBER";
                defaultValue = "3";
            };
            class Postes: Edit {
                property = "hds_ops_param_postes";
                displayName = "Postes radio";
                tooltip = "Noms d'objets où appeler un renfort allié. Le PC de mission en est déjà un.";
                typeName = "STRING";
                defaultValue = "''";
            };
            class Arsenaux: Edit {
                property = "hds_ops_param_arsenaux";
                displayName = "Objets arsenal";
                tooltip = "Noms de variable, séparés par des virgules.";
                typeName = "STRING";
                defaultValue = "''";
            };
            class Soins: Edit {
                property = "hds_ops_param_soins";
                displayName = "Objets de soin";
                tooltip = "Noms de variable, séparés par des virgules.";
                typeName = "STRING";
                defaultValue = "''";
            };
            class Base: Edit {
                property = "hds_ops_param_base";
                displayName = "Marqueur de ta base";
                tooltip = "Vide : la base est là où est le PC de mission.";
                typeName = "STRING";
                defaultValue = "''";
            };
            class Debug: Combo {
                property = "hds_ops_param_debug";
                displayName = "Mode debug";
                tooltip = "Repères des ennemis et des objets sur la carte.";
                typeName = "NUMBER";
                defaultValue = "0";
                class Values {
                    class v0 { name = "Auto (allumé chez toi)"; value = 0; };
                    class v1 { name = "Oui"; value = 1; };
                    class v2 { name = "Non"; value = 2; };
                };
            };
            class Camps: Checkbox {
                property = "hds_ops_param_camps";
                displayName = "Indépendants ennemis des joueurs";
                tooltip = "Règle les camps comme dans la mission HDS.";
                typeName = "BOOL";
                defaultValue = "true";
            };
            class ModuleDescription: ModuleDescription {};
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

        class Attributes: AttributesBase {
            class Nombre: Edit {
                property = "hds_ops_pub_nombre";
                displayName = "Nombre de missions";
                tooltip = "Elles se suivent.";
                typeName = "NUMBER";
                defaultValue = "5";
            };
            class Faction: Default {
                property = "hds_ops_pub_faction";
                control = "hds_ops_faction";
                displayName = "Faction ennemie";
                tooltip = "Par défaut : celle du module Paramètres, sinon au hasard.";
                typeName = "STRING";
                defaultValue = "''";
            };
            class Taches: Combo {
                property = "hds_ops_pub_taches";
                displayName = "Tâches par mission";
                typeName = "NUMBER";
                defaultValue = "1";
                class Values {
                    class v0 { name = "1"; value = 1; };
                    class v1 { name = "2"; value = 2; };
                    class v2 { name = "3"; value = 3; };
                    class v3 { name = "4"; value = 4; };
                };
            };
            class Difficulte: Combo {
                property = "hds_ops_pub_difficulte";
                displayName = "Difficulté";
                typeName = "NUMBER";
                defaultValue = "1";
                class Values {
                    class v0 { name = "1 (facile)"; value = 1; };
                    class v1 { name = "2"; value = 2; };
                    class v2 { name = "3"; value = 3; };
                    class v3 { name = "4 (dur)"; value = 4; };
                };
            };
            class Rayon: Edit {
                property = "hds_ops_pub_rayon";
                displayName = "Taille de chaque mission (m)";
                typeName = "NUMBER";
                defaultValue = "500";
            };
            class Lieux: Combo {
                property = "hds_ops_pub_lieux";
                displayName = "Où ça se passe";
                typeName = "NUMBER";
                defaultValue = "0";
                class Values {
                    class v0 { name = "Villages et lieux-dits"; value = 0; };
                    class v1 { name = "Villes et villages"; value = 1; };
                    class v2 { name = "Partout, bases comprises"; value = 2; };
                };
            };
            class Ici: Checkbox {
                property = "hds_ops_pub_ici";
                displayName = "Première mission ici";
                tooltip = "À l'endroit du module. Sinon au hasard.";
                typeName = "BOOL";
                defaultValue = "false";
            };
            class Civils: Checkbox {
                property = "hds_ops_pub_civils";
                displayName = "Civils sur place";
                typeName = "BOOL";
                defaultValue = "true";
            };
            class Renforts: Checkbox {
                property = "hds_ops_pub_renforts";
                displayName = "Renforts ennemis";
                typeName = "BOOL";
                defaultValue = "true";
            };
            class Trafic: Checkbox {
                property = "hds_ops_pub_trafic";
                displayName = "Trafic et habitants autour des joueurs";
                typeName = "BOOL";
                defaultValue = "true";
            };
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = "Des missions au hasard s'enchaînent. Avec un PC de mission, on peut nettoyer une mission bloquée.";
        };
    };

    // Dans Zeus seulement : ouvre la fenêtre du PC à l'endroit du module.
    class hds_ops_zeus: Module_F {
        scope = 1;
        scopeCurator = 2;
        displayName = "Générer une mission";
        category = "hds_ops";
        author = "Hidden's";
        function = "hds_ops_fnc_zeus";
        isGlobal = 1;
        isTriggerActivated = 0;
        isDisposable = 0;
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
    };

    class hds_ops_otage: hds_ops_tache {
        scope = 2;
        displayName = "Libérer un otage";
        hds_type = "otage";
        class Attributes: AttributesBase {
            A_ETAPE
            A_FACTION
            A_ENNEMIS
            class Cible: Edit {
                property = "hds_ops_otage_cible";
                displayName = "Otage : nom de variable";
                tooltip = "Facultatif : tu peux aussi relier l'otage au module. Sans rien, il est créé.";
                typeName = "STRING";
                defaultValue = "''";
            };
            class Combien: Edit {
                property = "hds_ops_otage_combien";
                displayName = "Combien en créer";
                typeName = "NUMBER";
                defaultValue = "1";
            };
            A_NOM
            A_RAYON
            A_RENFORTS
            A_TEXTE
            A_VISIBLE
            class ModuleDescription: ModuleDescription {};
        };
        class ModuleDescription: ModuleDescription {
            description = "Relie ton otage, sinon il est créé près du module. À ramener à la base.";
        };
    };

    class hds_ops_arreter: hds_ops_tache {
        scope = 2;
        displayName = "Arrêter une cible";
        hds_type = "arreter";
        class Attributes: AttributesBase {
            A_ETAPE
            A_FACTION
            A_ENNEMIS
            class Cible: Edit {
                property = "hds_ops_arreter_cible";
                displayName = "Cible : nom de variable";
                tooltip = "Facultatif : tu peux aussi relier la cible au module. Sans rien, elle est créée avec ses gardes.";
                typeName = "STRING";
                defaultValue = "''";
            };
            A_NOM
            A_RAYON
            A_RENFORTS
            A_TEXTE
            A_VISIBLE
            class ModuleDescription: ModuleDescription {};
        };
        class ModuleDescription: ModuleDescription {
            description = "Ses gardes sont les hommes de son groupe : elle se rend quand il en reste moins de deux. À ramener à la base.";
        };
    };

    class hds_ops_detruire: hds_ops_tache {
        scope = 2;
        displayName = "Détruire";
        hds_type = "detruire";
        class Attributes: AttributesBase {
            A_ETAPE
            A_FACTION
            A_ENNEMIS
            class Cible: Edit {
                property = "hds_ops_detruire_cible";
                displayName = "Cible : nom de variable";
                tooltip = "Facultatif : tu peux aussi relier les cibles au module. Sans rien, elles sont créées.";
                typeName = "STRING";
                defaultValue = "''";
            };
            class Creer: Combo {
                property = "hds_ops_detruire_creer";
                displayName = "Sans cible, créer";
                typeName = "NUMBER";
                defaultValue = "0";
                class Values {
                    class v0 { name = "Une caisse"; value = 0; };
                    class v1 { name = "Un camion"; value = 1; };
                };
            };
            class Combien: Edit {
                property = "hds_ops_detruire_combien";
                displayName = "Combien en créer";
                typeName = "NUMBER";
                defaultValue = "1";
            };
            A_NOM
            A_RAYON
            A_RENFORTS
            A_TEXTE
            A_VISIBLE
            class ModuleDescription: ModuleDescription {};
        };
        class ModuleDescription: ModuleDescription {
            description = "Relie ce qu'il faut détruire, sinon le système le crée près du module.";
        };
    };

    class hds_ops_voler: hds_ops_tache {
        scope = 2;
        displayName = "Voler un véhicule";
        hds_type = "voler";
        class Attributes: AttributesBase {
            A_ETAPE
            A_FACTION
            A_ENNEMIS
            class Cible: Edit {
                property = "hds_ops_voler_cible";
                displayName = "Véhicule : nom de variable";
                tooltip = "Facultatif : tu peux aussi relier le véhicule au module. Sans rien, un camion est créé.";
                typeName = "STRING";
                defaultValue = "''";
            };
            A_NOM
            A_RAYON
            A_RENFORTS
            A_TEXTE
            class ModuleDescription: ModuleDescription {};
        };
        class ModuleDescription: ModuleDescription {
            description = "Relie le véhicule à voler, sinon un camion est créé près du module. À ramener à la base.";
        };
    };

    class hds_ops_collecter: hds_ops_tache {
        scope = 2;
        displayName = "Récupérer des objets";
        hds_type = "collecter";
        class Attributes: AttributesBase {
            A_ETAPE
            A_FACTION
            A_ENNEMIS
            class Cible: Edit {
                property = "hds_ops_collecter_cible";
                displayName = "Objets : noms de variable";
                tooltip = "Facultatif : tu peux aussi relier les objets au module. Sans rien, ils sont créés.";
                typeName = "STRING";
                defaultValue = "''";
            };
            class Combien: Edit {
                property = "hds_ops_collecter_combien";
                displayName = "Combien en créer";
                typeName = "NUMBER";
                defaultValue = "1";
            };
            A_NOM
            A_RAYON
            A_RENFORTS
            A_TEXTE
            A_VISIBLE
            class ModuleDescription: ModuleDescription {};
        };
        class ModuleDescription: ModuleDescription {
            description = "Relie les objets à récupérer, sinon le système les crée près du module.";
        };
    };

    class hds_ops_pirater: hds_ops_tache {
        scope = 2;
        displayName = "Pirater un ordinateur";
        hds_type = "pirater";
        class Attributes: AttributesBase {
            A_ETAPE
            A_FACTION
            A_ENNEMIS
            class Cible: Edit {
                property = "hds_ops_pirater_cible";
                displayName = "Ordinateur : nom de variable";
                tooltip = "Facultatif : tu peux aussi relier l'objet au module. Sans rien, un ordinateur est créé.";
                typeName = "STRING";
                defaultValue = "''";
            };
            A_NOM
            A_RAYON
            A_RENFORTS
            A_TEXTE
            A_VISIBLE
            class ModuleDescription: ModuleDescription {};
        };
        class ModuleDescription: ModuleDescription {
            description = "Relie l'objet à pirater, sinon un ordinateur est créé près du module.";
        };
    };

    class hds_ops_securiser: hds_ops_tache {
        scope = 2;
        displayName = "Sécuriser une zone";
        hds_type = "securiser";
        class Attributes: AttributesBase {
            A_ETAPE
            A_FACTION
            A_ENNEMIS
            A_NOM
            A_RAYON
            A_RENFORTS
            class ModuleDescription: ModuleDescription {};
        };
        class ModuleDescription: ModuleDescription {
            description = "La zone autour du module doit être prise aux ennemis.";
        };
    };

    class hds_ops_rejoindre: hds_ops_tache {
        scope = 2;
        displayName = "Rejoindre un point";
        hds_type = "rejoindre";
        class Attributes: AttributesBase {
            A_ETAPE
            A_FACTION
            A_ENNEMIS
            A_NOM
            A_RAYON
            A_RENFORTS
            A_TEXTE
            A_VISIBLE
            class ModuleDescription: ModuleDescription {};
        };
        class ModuleDescription: ModuleDescription {
            description = "Les joueurs doivent rejoindre le module.";
        };
    };
};

// La fenêtre « Outils admin », reprise de la mission.
#include "hdssystem\ui\hds-outils-admin.hpp"
