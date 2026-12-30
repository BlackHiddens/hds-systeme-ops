
params ["_Position","_NomCible","_Taille"];

_rnum = str (call hds_fnc_numeroUnique);
private _suivi = _this param [3, createHashMapFromArray [["taches", []], ["objets", []], ["marqueurs", []]]];
_Localiter = nearestLocations [[0,0,0],["NameVillage","NameCity","NameLocal","Name","Strategic"],40000];

//zone globale de la missions
_marqueurzonedecombat = [(_this select 0),(_this select 2),"colorOPFOR"] call fnc_objectif_creermarqueur;
_marqueurlieudelivraison = [(locationposition (selectrandom _Localiter)),100,"colorBlufor"] call fnc_objectif_creermarqueur;
_marqueurlieuderecuperation = [((_marqueurzonedecombat call bis_fnc_randomPosTrigger)),(_this select 2),"colorOPFOR"] call fnc_objectif_creermarqueur;
(_suivi get "marqueurs") append [_marqueurzonedecombat, _marqueurlieudelivraison, _marqueurlieuderecuperation];

_marqueurzonedecombat setMarkerAlpha 0;
_marqueurlieuderecuperation setMarkerAlpha var_mission_transparance_marqueur;

[_marqueurzonedecombat, 0] call hds_fnc_debugMarqueur;
[_marqueurlieuderecuperation, var_mission_transparance_marqueur] call hds_fnc_debugMarqueur;

//configuration de la Cible
_Cible = [(_this select 0),0,(selectRandom ["I_Story_Officer_01_F"]),independent] call bis_fnc_spawnvehicle;
_GroupeCible = [(_this select 0),independent,5] call bis_fnc_spawnGroup;
(_suivi get "objets") append (units _GroupeCible);
(_suivi get "objets") pushBack (_Cible select 0);
(units _GroupeCible) join (_Cible select 0);
_GroupeCible = (_Cible select 2);
// La cible dos au mur, ses gardes aux autres places du bâtiment.
([_suivi, _this select 0, _this select 2] call hds_fnc_zoneObjet) params ["_zc", "_zr"];
[_Cible select 0, _zc, _zr, 0.6, _suivi] call hds_fnc_poserAbrite;
[(units _GroupeCible) - [_Cible select 0], _Cible select 0] call hds_fnc_poserAutour;
{ _x forceSpeed 0 } forEach (units _GroupeCible);
_marqueurlieuderecuperation setMarkerPos ((_Cible select 0) getPos [random ((_this select 2) * 0.4), random 360]);


//creation de la tache
_tache = "TacheLivrer" + _rnum;
_tachetitre = (_this select 1);
private _grille = mapGridPosition (getMarkerPos _marqueurlieudelivraison);
_tacheDesc = format ["Capturez la cible en éliminant ses gardes, puis conduisez-la dans la zone bleue (grille %1).", _grille];

// La tache est creee sans destination : c'est hds_fnc_debugTache
// qui pose le repere quand le mode debug est allume, et qui le
// retire dans la seconde s'il est decoche.
[true,[_tache],[_tacheDesc,_tachetitre],objnull,0,2,true,"interact"] call BIS_fnc_taskCreate;
(_suivi get "taches") pushBack _tache;
[_tache, getPosATL (_Cible select 0)] call hds_fnc_debugTache;
[_Cible select 0, "Cible à capturer", _tache] call hds_fnc_debugElement;


// Elle se bat tant que sa garde tient, puis lève les mains.
[_Cible select 0] call hds_fnc_captureAttendre;
if (alive (_Cible select 0)) then {
  [[west,"Base"], format ["La cible se rend. Conduisez-la dans la zone bleue, grille %1.", _grille]] remoteExec ["sideChat", 0];
};

waitUntil { sleep 1; [_marqueurlieudelivraison,(_Cible select 0)] call bis_fnc_intrigger or  !alive (_Cible select 0)};

if (!alive (_Cible select 0)) then {
  [_tache,'FAILED',true] call BIS_fnc_taskSetState;
};

if ([_marqueurlieudelivraison,(_Cible select 0)] call bis_fnc_intrigger) then {
  [_tache,'SUCCEEDED',true] call BIS_fnc_taskSetState;
};

waitUntil{ sleep 1; [_tache] call BIS_fnc_taskCompleted}; // Nettoage de la tache

deleteMarker _marqueurzonedecombat;                                               //Supprime le marquer sur carte
deleteMarker _marqueurlieuderecuperation;
deleteMarker _marqueurlieudelivraison;

true
