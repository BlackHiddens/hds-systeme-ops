params ["_Position","_NomZone","_Taille","_ModeFronts"];

_rnum = str (call hds_fnc_numeroUnique);
private _suivi = _this param [4, createHashMapFromArray [["taches", []], ["objets", []], ["marqueurs", []]]];

//Positionnement de la cible
//--------------------------Création de marqueur----------------------------------
_marqueurzonedecombat = [(_this select 0),(_this select 2),"colorOPFOR"] call fnc_objectif_creermarqueur;
(_suivi get "marqueurs") pushBack _marqueurzonedecombat;
_marqueurzonedecombat setMarkerAlpha var_mission_transparance_marqueur;
[_marqueurzonedecombat, var_mission_transparance_marqueur] call hds_fnc_debugMarqueur;

//--------------------------------------------------------------------------------

//Créatiion du trigger
_condition = format ["this"];
_quandactiver = "";
_quanddesactiver = "";

_declencheur = createtrigger ["emptydetector",(_this select 0)];
(_suivi get "objets") pushBack _declencheur;
_declencheur settriggerarea [(_this select 2),(_this select 2),0,false,30];
_declencheur settriggeractivation ["WEST SEIZED","present",true];
_declencheur setTriggerStatements [_condition,_quandactiver,_quanddesactiver];

//-------------------------Création de la tache pour les joueurs------------------
_tache = "TacheCapturer" + _rnum;
_tachetitre = (_this select 1);
_tacheDesc = "Capturer et sécuriser la zone";

// La tache est creee sans destination : c'est hds_fnc_debugTache
// qui pose le repere quand le mode debug est allume, et qui le
// retire dans la seconde s'il est decoche.
[true,[_tache],[_tacheDesc,_tachetitre],objnull,0,2,true,"attack"] call BIS_fnc_taskCreate;
(_suivi get "taches") pushBack _tache;
[_tache, (_marqueurzonedecombat call BIS_fnc_randomPosTrigger)] call hds_fnc_debugTache;
//----------------------------------------------------------------------------------

waitUntil { sleep 1; Triggeractivated _Declencheur};

//------------------Création du trigger de vérification
[_tache,'SUCCEEDED',true] call BIS_fnc_taskSetState;

[_tache] call BIS_fnc_taskCompleted;
deleteMarker _marqueurzonedecombat;
deleteVehicle _declencheur;                                          //Supprime le marquer sur carte

true
