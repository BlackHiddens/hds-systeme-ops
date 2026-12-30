params ["_centre","_NomCible","_Taille"];

_rnum = str (call hds_fnc_numeroUnique);
private _suivi = _this param [3, createHashMapFromArray [["taches", []], ["objets", []], ["marqueurs", []]]];

_marqueurzonedecombat = [(_this select 0),(_this select 2),"colorOPFOR"] call fnc_objectif_creermarqueur;
_marqueurdemission = [((_marqueurzonedecombat call bis_fnc_randomPosTrigger)),(_this select 2),"colorOPFOR"] call fnc_objectif_creermarqueur;
(_suivi get "marqueurs") append [_marqueurzonedecombat, _marqueurdemission];

_marqueurzonedecombat setMarkerAlpha 0;
_marqueurdemission setMarkerAlpha var_mission_transparance_marqueur;

[_marqueurzonedecombat, 0] call hds_fnc_debugMarqueur;
[_marqueurdemission, var_mission_transparance_marqueur] call hds_fnc_debugMarqueur;
_TourTable = ["Land_TTowerSmall_2_F","Land_Communication_F","Land_TTowerSmall_1_F"];
_TourSelect = selectRandom _TourTable;

//[_marqueurdemission,2,(_this select 2),1,0,20,0] call BIS_fnc_findSafePos
//création de l'homme à abattre
// Sur un terrain plat et dégagé, près d'un bâtiment s'il y en a un.
(([_suivi, _this select 0, _this select 2] call hds_fnc_zoneObjet) call hds_fnc_presDunBatiment) params ["_zc", "_zr"];
_Tour = createVehicle [_TourSelect, [_zc, _zr, 8] call hds_fnc_placeDehors, [], 0, "CAN_COLLIDE"];  //Cible
[_Tour, _suivi] call hds_fnc_campSiIsole;
_marqueurdemission setMarkerPos (_Tour getPos [random ((_this select 2) * 0.4), random 360]);
(_suivi get "objets") pushBack _Tour;
_veh_nom = getText (configFile >> "cfgVehicles" >> (_TourSelect) >> "displayName");
_nomvariable = format ["Tour%1",_rnum];
_Tour setdammage 0.50;
//[vip2,getmarkerpos _marqueurdemission,_GrandeurZone] call CBA_fnc_taskPatrol; // L'officier patrouille avec ses gardes

//creation de la tache
_tache = "Tache_Hacker" + _rnum + str(_this select 0);
_tachetitre = (_this select 1);
_tacheDesc = format ["%1 doit être détruit",_NomCible];

// La tache est creee sans destination : c'est hds_fnc_debugTache
// qui pose le repere quand le mode debug est allume, et qui le
// retire dans la seconde s'il est decoche.
[true,[_tache],[_tacheDesc,_tachetitre],objnull,0,2,true,"destroy"] call BIS_fnc_taskCreate;
(_suivi get "taches") pushBack _tache;
[_tache, getPosATL _Tour] call hds_fnc_debugTache;
[_Tour, "Antenne", _tache] call hds_fnc_debugElement;
//_Connexion = ("Identifiant_" + _rnum);
//Connexion setVehicleVarName _Connexion;
//[_tache,_Tour] call fnc_piratage;
_UnDesJoueur = selectRandom allPlayers;

While {alive _Tour} do {
  if !(allPlayers isEqualTo []) then {
    [format ["Capteur de distance %1",(leader selectRandom allplayers) distance _Tour]] remoteExec ["hintSilent",0];
  };
  sleep 5;
};

  waitUntil { sleep 1; !alive _Tour};
  [_tache,'SUCCEEDED',true] call BIS_fnc_taskSetState;


  waitUntil{ sleep 1; [_tache] call BIS_fnc_taskCompleted}; // Nettoage de la tache


  deleteMarker _marqueurdemission;
  deleteMarker _marqueurzonedecombat;

  true
