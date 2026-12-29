params ["_pos_mission","_NomCible","_Taille"];

_rnum = str (call hds_fnc_numeroUnique);
private _suivi = _this param [3, createHashMapFromArray [["taches", []], ["objets", []], ["marqueurs", []]]];

_marqueurzonedecombat = [(_this select 0),(_this select 2),"colorOPFOR"] call fnc_objectif_creermarqueur;
_marqueurdemission = [((_marqueurzonedecombat call bis_fnc_randomPosTrigger)),(_this select 2),"colorOPFOR"] call fnc_objectif_creermarqueur;
(_suivi get "marqueurs") append [_marqueurzonedecombat, _marqueurdemission];

_marqueurzonedecombat setMarkerAlpha 0;
_marqueurdemission setMarkerAlpha var_mission_transparance_marqueur;

[_marqueurzonedecombat, 0] call hds_fnc_debugMarqueur;
[_marqueurdemission, var_mission_transparance_marqueur] call hds_fnc_debugMarqueur;

//création du véhicule
//if (surfaceType (_marqueurdemission call bis_fnc_randomPosTrigger) == "SurfWater") then {/*Cree le vehicule marin*/};
_ListeRoutes = ((_this select 0) nearRoads (_this select 2));
_PositionDuVehicule = [(_this select 0),(_this select 2),(_this select 2),2,0,30,0] call BIS_fnc_findSafePos;
// Dans l'eau, pas de camion et donc pas de tâche : on le ramène sur
// une route de la zone, à défaut en son centre.
if (surfaceIsWater _PositionDuVehicule) then {
  _PositionDuVehicule = if (_ListeRoutes isEqualTo []) then { _this select 0 } else { getPos (selectRandom _ListeRoutes) };
};
_VehiculeTable = ["O_Truck_03_device_F","O_Truck_03_repair_F","O_Truck_03_ammo_F","O_Truck_03_fuel_F"];
_VehiculeSelect = selectRandom _VehiculeTable;

_Vehicule = _VehiculeSelect createVehicle _PositionDuVehicule;  //Cible
(_suivi get "objets") pushBack _Vehicule;
_veh_nom = getText (configFile >> "cfgVehicles" >> (_VehiculeSelect) >> "displayName");
_nomvariable = format ["Vehicle%1",_rnum];
_Vehicule setVehicleVarName _nomvariable;// _VehiculeCible = _Vehicule;
missionNamespace setVariable [_nomvariable,_Vehicule];

//creation de la tache

_tache = "Tache_Detruire" + _rnum + str((_this select 0));
_tachetitre = (_this select 1);
_tacheDesc = format ["%1 est un élément de logistique prioritaire. détruisez-le",_NomCible];

// La tache est creee sans destination : c'est hds_fnc_debugTache
// qui pose le repere quand le mode debug est allume, et qui le
// retire dans la seconde s'il est decoche.
[true,[_tache],[_tacheDesc,_tachetitre],objnull,0,2,true,"destroy"] call BIS_fnc_taskCreate;
(_suivi get "taches") pushBack _tache;
[_tache, (_marqueurzonedecombat call BIS_fnc_randomPosTrigger)] call hds_fnc_debugTache;

waitUntil {!alive _Vehicule || [_tache] call BIS_fnc_taskCompleted };
[_tache,'SUCCEEDED',true] call BIS_fnc_taskSetState;

waitUntil{[_tache] call BIS_fnc_taskCompleted}; // Nettoage de la tache

deleteMarker _marqueurdemission;                                               //Supprime le marquer sur carte
deleteMarker _marqueurzonedecombat;

true
