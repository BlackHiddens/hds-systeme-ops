Private ["_pos_mission","_nom_box","_Taille"];

_rnum = str (call hds_fnc_numeroUnique);
private _suivi = _this param [3, createHashMapFromArray [["taches", []], ["objets", []], ["marqueurs", []]]];

_marqueurzonedecombat = [(_this select 0),(_this select 2),"colorOPFOR"] call fnc_objectif_creermarqueur;
_marqueurdemission = [((_marqueurzonedecombat call bis_fnc_randomPosTrigger)),(_this select 2),"colorOPFOR"] call fnc_objectif_creermarqueur;
(_suivi get "marqueurs") append [_marqueurzonedecombat, _marqueurdemission];

_marqueurzonedecombat setMarkerAlpha 0;
_marqueurdemission setMarkerAlpha var_mission_transparance_marqueur;

[_marqueurzonedecombat, 0] call hds_fnc_debugMarqueur;
[_marqueurdemission, var_mission_transparance_marqueur] call hds_fnc_debugMarqueur;

_pirateTable = ["Land_DataTerminal_01_F"];
_ObjetPiratable = selectRandom _pirateTable;



//création du terminal
_Piratobj = createVehicle [_ObjetPiratable,_marqueurdemission call BIS_fnc_randomPosTrigger, [], 0, "CAN_COLLIDE"];
_veh_nom = getText (configFile >> "cfgVehicles" >> (_ObjetPiratable) >> "displayName");
_nomvariable = ("hiddens_pirate" + _rnum);
_Piratobj setVehicleVarName _nomvariable;
missionNamespace setVariable [_nomvariable,_Piratobj];
publicVariable _nomvariable;

//Positionnement de la cible
//--------Début des vérifications-----------------
// Dans une maison s'il y en a une, sinon la cible reste dehors.
_maison = [getpos _Piratobj, (_this select 2)] call hds_fnc_maisonAuHasard;
if !(isNull _maison) then { _Piratobj setPos (selectRandom ([_maison] call BIS_fnc_buildingPositions)) };
(_suivi get "objets") pushBack _Piratobj;

//creation de la tache
_tache = "Tache_pirate" + _rnum;
_tachemarquer = format ["%1",_veh_nom];
_tachetitre = (_this select 1);
_tacheDesc = format ["Telecharger les donnée de %1 dans la zone hostile",_veh_nom];

// La tache est creee sans destination : c'est hds_fnc_debugTache
// qui pose le repere quand le mode debug est allume, et qui le
// retire dans la seconde s'il est decoche.
[true,[_tache],[_tacheDesc,_tachetitre],objnull,0,2,true,"download"] call BIS_fnc_taskCreate;
(_suivi get "taches") pushBack _tache;
[_tache, (_marqueurzonedecombat call BIS_fnc_randomPosTrigger)] call hds_fnc_debugTache;


//création de l'add action pour récupérer mes données
_Icone = "\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_hack_ca.paa";
[_Piratobj,"Récupérer",_Icone,_Icone,"_this distance _target < 3","_this distance _target < 3",

{
  [_target,1] call BIS_fnc_dataTerminalAnimate;
  _caller switchMove "Acts_TerminalOpen";
},
{},
{_caller SwitchMove "";
[(_arguments select 0),'SUCCEEDED',true] call BIS_fnc_taskSetState;
},
{[_target,0] call BIS_fnc_dataTerminalAnimate;
_caller switchMove "";
},
[_tache],
60,0,true,false] remoteExec ["BIS_fnc_holdActionAdd",0,_Piratobj];


waitUntil {[_tache] call BIS_fnc_taskCompleted};

deleteMarker _marqueurdemission;                                               //Supprime le marquer sur carte
deleteMarker _marqueurzonedecombat;

true
