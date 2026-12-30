params ["_Position","_NomCache","_Taille"];

_rnum = str (call hds_fnc_numeroUnique);
private _suivi = _this param [3, createHashMapFromArray [["taches", []], ["objets", []], ["marqueurs", []]]];

_marqueurzonedecombat = [(_this select 0),(_this select 2),"colorOPFOR"] call fnc_objectif_creermarqueur;
_marqueurdemission = [((_marqueurzonedecombat call bis_fnc_randomPosTrigger)),(_this select 2),"colorOPFOR"] call fnc_objectif_creermarqueur;
(_suivi get "marqueurs") append [_marqueurzonedecombat, _marqueurdemission];

_marqueurzonedecombat setMarkerAlpha 0;
_marqueurdemission setMarkerAlpha var_mission_transparance_marqueur;

[_marqueurzonedecombat, 0] call hds_fnc_debugMarqueur;
[_marqueurdemission, var_mission_transparance_marqueur] call hds_fnc_debugMarqueur;

_CacheTable = ["C_T_supplyCrate_F","C_IDAP_supplyCrate_F"];
_CacheSelectionner = selectRandom _CacheTable;

//création de la cache à détruire
_Cache = createVehicle [_CacheSelectionner, (_this select 0), [], 0, "CAN_COLLIDE"];
(_suivi get "objets") pushBack _Cache;

// Contre un mur, dans un bâtiment.
([_suivi, _this select 0, _this select 2] call hds_fnc_zoneObjet) params ["_zc", "_zr"];
[_Cache, _zc, _zr, -1, _suivi] call hds_fnc_poserAbrite;
_marqueurdemission setMarkerPos (_Cache getPos [random ((_this select 2) * 0.4), random 360]);

//creation de la tache
_tache = "TacheCache" + _rnum + str((_this select 0));
_tachetitre = (_this select 1);
_tacheDesc = format ["Détruire %1 se trouvant dans la zone d'opération",(_this select 1)];

// La tache est creee sans destination : c'est hds_fnc_debugTache
// qui pose le repere quand le mode debug est allume, et qui le
// retire dans la seconde s'il est decoche.
[true,[_tache],[_tacheDesc,_tachetitre],objnull,0,2,true,"box"] call BIS_fnc_taskCreate;
(_suivi get "taches") pushBack _tache;
[_tache, getPosATL _Cache] call hds_fnc_debugTache;
[_Cache, "Cache d'armes", _tache] call hds_fnc_debugElement;
//--------------------------------------------Condition de fin de mission-----------------------------------
//Attendre que la caisse soit complètement détruite
waitUntil { sleep 1; !alive _Cache || [_tache] call BIS_fnc_taskCompleted};

if (!alive _Cache) then {
  [_tache,'SUCCEEDED',true] call BIS_fnc_taskSetState;

};

deleteMarker _marqueurdemission;                                               //Supprime le marquer sur carte
deleteMarker _marqueurzonedecombat;


true
