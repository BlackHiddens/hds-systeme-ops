params ["_pos_mission","_NomCible","_Taille"];

_rnum = str (call hds_fnc_numeroUnique);
private _suivi = _this param [3, createHashMapFromArray [["taches", []], ["objets", []], ["marqueurs", []]]];

//La ZoneAttaque est une zone invisible pour placer le vrai marqueur visible

_marqueurzonedecombat = [(_this select 0),(_this select 2),"colorOPFOR"] call fnc_objectif_creermarqueur;
_marqueurdemission = [((_marqueurzonedecombat call bis_fnc_randomPosTrigger)),(_this select 2),"colorOPFOR"] call fnc_objectif_creermarqueur;
(_suivi get "marqueurs") append [_marqueurzonedecombat, _marqueurdemission];

_marqueurzonedecombat setMarkerAlpha 0;
_marqueurdemission setMarkerAlpha var_mission_transparance_marqueur;

[_marqueurzonedecombat, 0] call hds_fnc_debugMarqueur;
[_marqueurdemission, var_mission_transparance_marqueur] call hds_fnc_debugMarqueur;

_HommeTable = ["I_Survivor_F","C_man_pilot_F","C_IDAP_Pilot_01_F","I_pilot_F","B_Helipilot_F","B_Survivor_F","B_Pilot_F"];
_HommeSelectionner = selectRandom _HommeTable;


//création de l'homme à sauver
_groupe = createGroup blufor;
_HommeOtage = _groupe createUnit [_HommeSelectionner,_marqueurdemission call BIS_fnc_randomPosTrigger, [],((_this select 2) - 100), "NONE"]; //Cible
_HommeOtage setcaptive true;
_HommeOtage switchmove "Acts_AidlPsitMstpSsurWnonDnon01";

//Positionnement de la cible
//--------Début des vérifications-----------------
// Dans une maison s'il y en a une, sinon la cible reste dehors.
_maison = [getpos _HommeOtage, (_this select 2)] call hds_fnc_maisonAuHasard;
if !(isNull _maison) then { _HommeOtage setPos (selectRandom ([_maison] call BIS_fnc_buildingPositions)) };
(_suivi get "objets") pushBack _HommeOtage;

//Ajout de l'addAction à l'otage
_Icone = "\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_unbind_ca.paa";
[_HommeOtage,"Libérer",_Icone,_Icone,"_this distance _target < 2","_this distance _target < 2",
  {},
  {},
  {[group _caller,_caller] remoteExec ["selectLeader", groupOwner group _caller];
  _target playmove "Acts_AidlPsitMstpSsurWnonDnon_out";
  _target setCaptive false;
  [_target] join (group _caller);
    },
{},[],6,0,true,false] remoteExec ["BIS_fnc_holdActionAdd",0,_HommeOtage];

//creation de la tache
_tache = "TacheOtage" + _rnum + str((_this select 0));
_tachetitre = (_this select 1);
_tacheDesc = format ["Extraire %1 actuellement captif sur zone",_NomCible];

// La tache est creee sans destination : c'est hds_fnc_debugTache
// qui pose le repere quand le mode debug est allume, et qui le
// retire dans la seconde s'il est decoche.
[true,[_tache],[_tacheDesc,_tachetitre],objnull,0,2,true,"help"] call BIS_fnc_taskCreate;
(_suivi get "taches") pushBack _tache;
[_tache, (_marqueurzonedecombat call BIS_fnc_randomPosTrigger)] call hds_fnc_debugTache;

waituntil {_HommeOtage inArea [(getMarkerPos (hdsnombase select 0)),100,100,0,false] || !alive _HommeOtage || [_tache] call BIS_fnc_taskCompleted};

if (!alive _HommeOtage) then {[_tache,'FAILED',true] call BIS_fnc_taskSetState;};
if (_HommeOtage inArea [(getMarkerPos (hdsnombase select 0)),100,100,0,false]) then {[_tache,'SUCCEEDED',true] call BIS_fnc_taskSetState;};

[_HommeOtage] join grpNull;

deleteMarker _marqueurdemission;                                               //Supprime le marquer sur carte
deleteMarker _marqueurzonedecombat;

true
