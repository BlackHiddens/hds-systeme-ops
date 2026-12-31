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
_Piratobj = createVehicle [_ObjetPiratable, (_this select 0), [], 0, "CAN_COLLIDE"];
(_suivi get "objets") pushBack _Piratobj;
_veh_nom = getText (configFile >> "cfgVehicles" >> (_ObjetPiratable) >> "displayName");
_nomvariable = ("hiddens_pirate" + _rnum);
_Piratobj setVehicleVarName _nomvariable;
missionNamespace setVariable [_nomvariable,_Piratobj];
publicVariable _nomvariable;

// Contre un mur, dans un bâtiment.
([_suivi, _this select 0, _this select 2] call hds_fnc_zoneObjet) params ["_zc", "_zr"];
[_Piratobj, _zc, _zr, -1, _suivi] call hds_fnc_poserAbrite;
(_suivi get "objets") append ([_Piratobj, _this param [4, east]] call hds_fnc_poserGardes);
// Sur une grande zone, il faut un indice qu'on voit de loin.
private _antenne = [_Piratobj, objNull, _suivi] call hds_fnc_poserAntenne;
_marqueurdemission setMarkerPos (_Piratobj getPos [random ((_this select 2) * 0.4), random 360]);

//creation de la tache
_tache = "Tache_pirate" + _rnum;
_tachemarquer = format ["%1",_veh_nom];
_tachetitre = (_this select 1);
_tacheDesc = format ["Téléchargez les données de %1 dans la zone hostile.",_veh_nom];
_tacheDesc = _tacheDesc + (_antenne call hds_fnc_phraseRepere);

// La tache est creee sans destination : c'est hds_fnc_debugTache
// qui pose le repere quand le mode debug est allume, et qui le
// retire dans la seconde s'il est decoche.
[true,[_tache],[_tacheDesc,_tachetitre],objnull,0,2,true,"download"] call BIS_fnc_taskCreate;
(_suivi get "taches") pushBack _tache;
[_tache, getPosATL _Piratobj] call hds_fnc_debugTache;
[_Piratobj, "Ordinateur", _tache] call hds_fnc_debugElement;


//création de l'add action pour récupérer mes données
_Icone = "\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_hack_ca.paa";
[_Piratobj,"Récupérer",_Icone,_Icone,"_this distance _target < 3 && { damage _target < 1 }","_this distance _target < 3 && { damage _target < 1 }",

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


// Terminée par le piratage, ou perdue avec l'objet (détruit ou supprimé).
waitUntil {
    sleep 2;
    _Piratobj call hds_fnc_objetPerdu || { [_tache] call BIS_fnc_taskCompleted }
};
if !([_tache] call BIS_fnc_taskCompleted) then { [_tache,'FAILED',true] call BIS_fnc_taskSetState; };
deleteVehicle _antenne;                                                       //Plus rien à chercher ici

deleteMarker _marqueurdemission;                                               //Supprime le marquer sur carte
deleteMarker _marqueurzonedecombat;

true
