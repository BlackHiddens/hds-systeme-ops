params ["_Position","_NomZone","_TempsTenir","_Taille","_faction"];

_rnum = str (call hds_fnc_numeroUnique);
private _suivi = _this param [5, createHashMapFromArray [["taches", []], ["objets", []], ["marqueurs", []]]];

//Positionnement de la cible

// La zone à tenir : une maison s'il y en a une, sinon le centre.
// Les marqueurs sont posés DESSUS : ils étaient au centre du lieu,
// loin du bâtiment à tenir, et la tâche ne pouvait pas réussir.
// Choisi sur le PC : le bâtiment le plus proche du clic.
private _choix = _suivi getOrDefault ["zone", []];
// Au hasard : dans le cercle de la mission, à 200 m au plus d'abord.
private _portee = _this param [6, 200];
_maison = if (_choix isEqualTo []) then {
  [(_this select 0), _portee min 200] call hds_fnc_maisonAuHasard
} else {
  _choix call hds_fnc_maisonProche
};
// Sinon dans tout le cercle. Toujours rien : c'est un camp qu'il faudra
// tenir.
if (isNull _maison && { _choix isEqualTo [] }) then {
  _maison = [(_this select 0), _portee] call hds_fnc_maisonAuHasard;
};
_aTenir = if (isNull _maison) then {
  private _point = if (_choix isEqualTo []) then { _this select 0 } else { _choix select 0 };
  [_point, _suivi] call hds_fnc_campement;
  _point
} else { getpos _maison };

//--------------------------Création de marqueur----------------------------------
_marqueurzonedecombat = [_aTenir,(_this select 3),"colorOPFOR"] call fnc_objectif_creermarqueur;
_marqueurdemission = [_aTenir,(_this select 3),"colorOPFOR"] call fnc_objectif_creermarqueur;
(_suivi get "marqueurs") append [_marqueurzonedecombat, _marqueurdemission];

_marqueurzonedecombat setMarkerAlpha 0;
_marqueurdemission setMarkerAlpha var_mission_transparance_marqueur;

[_marqueurzonedecombat, 0] call hds_fnc_debugMarqueur;
[_marqueurdemission, var_mission_transparance_marqueur] call hds_fnc_debugMarqueur;
//--------------------------------------------------------------------------------

//Créatiion du trigger
_condition = format ["this"];
_quandactiver = "";
_quanddesactiver = "";

_declencheur = createtrigger ["emptydetector",_aTenir];
(_suivi get "objets") pushBack _declencheur;
_declencheur settriggerarea [(_this select 3),(_this select 3),0,false,30];
_declencheur settriggeractivation ["west","present",true];
_declencheur setTriggerStatements [_condition,_quandactiver,_quanddesactiver];

//-------------------------Création de la tache pour les joueurs------------------
_tache = "TacheCapturer" + _rnum + str(_this select 0);
_tachetitre = (_this select 1);
_tacheDesc = format ["%1 doit être capturé et tenu pendant %2 de secondes",_NomZone,(_this select 2)];

// La tache est creee sans destination : c'est hds_fnc_debugTache
// qui pose le repere quand le mode debug est allume, et qui le
// retire dans la seconde s'il est decoche.
[true,[_tache],[_tacheDesc,_tachetitre],objnull,0,2,true,"defend"] call BIS_fnc_taskCreate;
(_suivi get "taches") pushBack _tache;
[_tache, (_marqueurzonedecombat call BIS_fnc_randomPosTrigger)] call hds_fnc_debugTache;
//----------------------------------------------------------------------------------

//---------------------------Attente que la zone soit investi par le leader du groupe-------------------
while {(leader group (selectRandom Allplayers)) isequalto Objnull} do {
  sleep 10;
};

waitUntil { sleep 1; (allPlayers findIf { [_Declencheur,(getPos leader group _x)] call bis_fnc_intrigger }) > -1 };
//--------------------------------------------------------------------------------

//---Création du déclencheur de tenir la position une fois la position contrôlé---
[] spawn {
  ["AmbientTrack04b_F_Tacops"] remoteExec ["PlayMusic",0];
  sleep 75;
  ["EventTrack03a_F_Tacops"] remoteExec ["PlayMusic",0];
};

//-------------Génerer des attaquants supplémentaire--------------------------------
[(getpos _declencheur),3,(selectrandom [0,1,2,3]),250,(_this select 4),true] spawn fnc_tactique_contreattaque;

[[West,"Base"],"Des contacts ennemi sont en progression sur votre position"] remoteExec ["SideChat",0];

_Chrono = 0;
while {(_this select 2) != _Chrono} do {
  [format ["Temps à tenir : %1 sur %2",_Chrono,(_this select 2)]] remoteExec ["hint",0];
  _Chrono = (_Chrono + 1);
  sleep 1;
};

waitUntil {_Chrono == (_this select 2)};
//---------------------------------------------------------------------------------

//------------------Création du trigger de vérification
if ([_marqueurzonedecombat,leader group (selectRandom Allplayers)] call bis_fnc_intrigger) then {
  [_tache,'SUCCEEDED',true] call BIS_fnc_taskSetState;

  ["Félicitation"] remoteExec ["hint",0];
} else {[_tache,'FAILED',true] call BIS_fnc_taskSetState};

//Après la création du délencheur de vérification, le script attend 5 secondes (histoire de d'être sur que le déclencheur s'installer)
//puis accompli la tache si des blufor sont présent sinon c'est raté.

[_tache] call BIS_fnc_taskCompleted;
deleteMarker _marqueurzonedecombat;
deleteVehicle _declencheur;                                          //Supprime le marquer sur carte

true
