params ["_Position","_Objets","_NomObjet","_Description","_Taille","_Visible"];

_Position = _this select 0; // Position de la mission
_Objets = _this select 1; // Cible de la mission
_NomObjet = _this select 2; // Nom de la cible
_Description = _this select 3; // Description de la mission
_Taille = _this select 4; // Taille du rayon de la zone de mission
_Visible = _this select 5; //true ou false pour rendre ou non visible la tache et la zone sur carte

_rnum = str (call hds_fnc_numeroUnique);

_Position = _Position;

//Création du marqueur de mission
_NomMarquer = format ["Collecter_%1",_rnum];
_MarkerZoneMarquer = createMarker [_NomMarquer,_Position];
_MarkerZoneMarquer setMarkerShape "Ellipse";
_MarkerZoneMarquer setMarkerSize [_Taille,_Taille];
_MarkerZoneMarquer setMarkerColor "colorOPFOR";
_MarkerZoneMarquer setMarkerBrush "SolidBorder";
if (_Visible isEqualTo false) then {_MarkerZoneMarquer setMarkerAlpha 0} else {_MarkerZoneMarquer setMarkerAlpha 0.3};

//Création de la tache
_Tache = format ["CollecterObjet%1",_rnum];
_TitreTache = format ["Collecter|%1",_NomObjet];
//Rend visible ou non la tache selon la choix effectué via la variable <_Visible>
if (_Visible isEqualTo false) then {
  [true,[_Tache],[_Description,_TitreTache],objNull,0,2,true,"intel"] call BIS_fnc_taskCreate;
} else {
  [true,[_Tache],[_Description,_TitreTache],(_NomMarquer call BIS_fnc_randomPosTrigger),0,2,true,"intel"] call BIS_fnc_taskCreate;
};
{ [_x, "À ramasser", _Tache] call hds_fnc_debugElement } forEach _Objets;
//Action « Récupérer » sur chaque objet, puis attente de la fin. Un objet
//détruit ou supprimé fait échouer la tâche.
[_Objets, _Tache, 1] call hds_fnc_objetsRamasser;
waitUntil{ sleep 1; [_Tache] call BIS_fnc_taskCompleted};
//Mode nettoyage activé
deleteMarker _NomMarquer;
sleep 5;
//[_tache] call BIS_fnc_deleteTask;
tache_scenario = tache_scenario + 1;
