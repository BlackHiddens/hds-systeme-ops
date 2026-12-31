Private ["_pos_mission","_nom_infos","_Taille"];

_rnum = str (call hds_fnc_numeroUnique);
private _suivi = _this param [3, createHashMapFromArray [["taches", []], ["objets", []], ["marqueurs", []]]];

_marqueurzonedecombat = [(_this select 0),(_this select 2),"colorOPFOR"] call fnc_objectif_creermarqueur;
_marqueurdemission = [((_marqueurzonedecombat call bis_fnc_randomPosTrigger)),(_this select 2),"colorOPFOR"] call fnc_objectif_creermarqueur;
(_suivi get "marqueurs") append [_marqueurzonedecombat, _marqueurdemission];

_marqueurzonedecombat setMarkerAlpha 0;
_marqueurdemission setMarkerAlpha var_mission_transparance_marqueur;

[_marqueurzonedecombat, 0] call hds_fnc_debugMarqueur;
[_marqueurdemission, var_mission_transparance_marqueur] call hds_fnc_debugMarqueur;

// De petits objets, qui tiennent sur une table. La tâche nomme celui
// qu'on a vraiment posé.
_infosselectionner = selectRandom ["Land_PlasticCase_01_small_F", "Land_Suitcase_F"];

//création de l'information
_intelobj = createVehicle [_infosselectionner, (_this select 0), [], 0, "CAN_COLLIDE"];
(_suivi get "objets") pushBack _intelobj;
_veh_nom = getText (configFile >> "cfgVehicles" >> (_infosselectionner) >> "displayName");
_nomvariable = ("hiddens_infos" + _rnum);
_intelobj setVehicleVarName _nomvariable;
missionNamespace setVariable [_nomvariable,_intelobj];
publicVariable _nomvariable;



// Sur une table, contre un mur.
([_suivi, _this select 0, _this select 2] call hds_fnc_zoneObjet) params ["_zc", "_zr"];
private _table = [_intelobj, _zc, _zr, _suivi] call hds_fnc_poserSurTable;
(_suivi get "objets") pushBack _table;
// Sur une grande zone, il faut un indice qu'on voit de loin.
private _antenne = [_intelobj, _table, _suivi] call hds_fnc_poserAntenne;
_marqueurdemission setMarkerPos (_intelobj getPos [random ((_this select 2) * 0.4), random 360]);


//creation de la tache
_tache = "Tache_infos" + _rnum;
_tachetitre = (_this select 1);
_tacheDesc = format ["Cherchez les documents dans la zone d'opération. Ils sont dans cet objet, posé sur une table : %1.",_veh_nom];
if !(isNull _antenne) then {
  _tacheDesc = _tacheDesc + ([" Une antenne signale l'endroit.", " Un drapeau rouge signale l'endroit."] select (_antenne isKindOf "FlagCarrier"));
};

// La tache est creee sans destination : c'est hds_fnc_debugTache
// qui pose le repere quand le mode debug est allume, et qui le
// retire dans la seconde s'il est decoche.
[true,[_tache],[_tacheDesc,_tachetitre],objnull,0,2,true,"intel"] call BIS_fnc_taskCreate;
(_suivi get "taches") pushBack _tache;
[_tache, getPosATL _intelobj] call hds_fnc_debugTache;
[_intelobj, "Document", _tache] call hds_fnc_debugElement;
// Ramasser l'objet ; détruit ou supprimé, la tâche échoue.
[[_intelobj], _tache, 3] call hds_fnc_objetsRamasser;
deleteVehicle _antenne;                                                       //Plus rien à chercher ici
deleteMarker _marqueurdemission;                                               //Supprime le marquer sur carte
deleteMarker _marqueurzonedecombat;


true
