params ["_pos_mission","_NomCible","_Taille"];
_rnum = str (call hds_fnc_numeroUnique);
private _suivi = _this param [3, createHashMapFromArray [["taches", []], ["objets", []], ["marqueurs", []]]];

//La ZoneAttaque est une zone invisible pour placer aléatoirement le vrai marqueur visible

_marqueurzonedecombat = [(_this select 0),(_this select 2),"colorOPFOR"] call fnc_objectif_creermarqueur;
_marqueurdemission = [((_marqueurzonedecombat call bis_fnc_randomPosTrigger)),(_this select 2),"colorOPFOR"] call fnc_objectif_creermarqueur;
(_suivi get "marqueurs") append [_marqueurzonedecombat, _marqueurdemission];

_marqueurzonedecombat setMarkerAlpha 0;
_marqueurdemission setMarkerAlpha var_mission_transparance_marqueur;

[_marqueurzonedecombat, 0] call hds_fnc_debugMarqueur;
[_marqueurdemission, var_mission_transparance_marqueur] call hds_fnc_debugMarqueur;

_HommeTable = ["O_officer_F"];
_HommeSelectionner = selectRandom _HommeTable;

//création de l'homme à abattre
_groupe = createGroup east;
_HommeCible = _groupe createUnit [_HommeSelectionner, (_this select 0), [], 0, "NONE"]; //Cible
(_suivi get "objets") pushBack _HommeCible;
_HommeCible forceSpeed 0;

_nomvariable = ("hiddens_tuer" + _rnum);
_HommeCible setVehicleVarName _nomvariable;
missionNamespace setVariable [_nomvariable,_HommeCible];
publicVariable _nomvariable;


// Dos au mur, face à la pièce.
([_suivi, _this select 0, _this select 2] call hds_fnc_zoneObjet) params ["_zc", "_zr"];
[_HommeCible, _zc, _zr, 0.6, _suivi] call hds_fnc_poserAbrite;
_marqueurdemission setMarkerPos (_HommeCible getPos [random ((_this select 2) * 0.4), random 360]);

//creation de la tache
_tache = "Tache_tuer" + _rnum;
_tachetitre = (_this select 1);
_tacheDesc = format ["Eliminer %1 probablement présent dans la zone",_NomCible];
missionNamespace setVariable [_tache,_tache];
publicVariable _tache;

//Génération de la tache sur carte
// La tache est creee sans destination : c'est hds_fnc_debugTache
// qui pose le repere quand le mode debug est allume, et qui le
// retire dans la seconde s'il est decoche.
[true,[_tache],[_tacheDesc,_tachetitre],objnull,0,2,true,"kill"] call BIS_fnc_taskCreate;
(_suivi get "taches") pushBack _tache;
[_tache, getPosATL _HommeCible] call hds_fnc_debugTache;
[_HommeCible, "Cible", _tache] call hds_fnc_debugElement;

//Attente que la cible soit tuée
waitUntil { sleep 1; !alive _HommeCible};
[_tache,'SUCCEEDED',true] call BIS_fnc_taskSetState;                  //Complete la tache

waitUntil{ sleep 1; [_tache] call BIS_fnc_taskCompleted};

deleteMarker _marqueurdemission;                                               //Supprime le marquer sur carte
deleteMarker _marqueurzonedecombat;

true
