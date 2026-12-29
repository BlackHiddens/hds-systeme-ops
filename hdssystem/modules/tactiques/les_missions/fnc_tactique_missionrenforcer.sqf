params ["_centre","_vehiculeTT","_Listegroupes"];
private _engin = _vehiculeTT select 0;
private _equipage = _vehiculeTT select 2;
private _aerien = _engin isKindOf "Air";
if(hdssysteme)then{[format["%1 : Transport exécute insertion sur point insert",hdstactiqueversion]] remoteexeccall ['systemChat',0]};
//Bouger afin de débarquer des troupes de renfort
// Un hélico sans place nette reste en vol stationnaire : terrain plat et
// dégagé, avec une aire invisible sur laquelle il se pose.
private _aire = objNull;
_pointintertion = ([(_this select 0),100,150,1,0,30,0] call BIS_fnc_findSafePos);
if (_aerien) then {
  _pointintertion = [_centre,100,350,15,0,0.2,0,[],[_centre,_centre]] call BIS_fnc_findSafePos;
  _aire = createVehicle ["Land_HelipadEmpty_F", _pointintertion, [], 0, "CAN_COLLIDE"];
};
_itineraire_insertion = ((_this select 1) select 2) addWaypoint [_pointintertion,10];
_itineraire_insertion setWaypointType 'TR UNLOAD';
//Une fois cela fait, rouler pour sortir de la zone d'opération
_pointextraction = ([(_this select 0),700,800,1,0,60,0] call BIS_fnc_findSafePos);
_itineraire_extraction = ((_this select 1) select 2) addWaypoint [_pointextraction,0];
_itineraire_extraction setWaypointType 'MOVE';

{[_x,(_this select 0)] call bis_fnc_taskAttack} foreach (_this select 2);

// Un hélico qui n'arrive pas à repartir est retiré au bout de 5 minutes.
private _rayon = [100,250] select _aerien;
private _fin = time + 300;
waituntil { sleep 1; !alive _engin || { _engin inArea [_pointextraction,_rayon,_rayon,0,false,-1] } || { _aerien && { time > _fin } } };
if(hdssysteme)then{[format["%1 : Transport exécute extraction vers point extrat",hdstactiqueversion]] remoteexeccall ['systemChat',0]};

{[_x,(_this select 0)] call bis_fnc_taskDefend} foreach (_this select 2);
//Une fois sortie du secteur  supprimer l'équipage et le véhicule si il est toujours en vie
// Jamais un véhicule pris par les joueurs.
if (alive _engin && { (crew _engin) findIf { isPlayer _x } < 0 } && { !_aerien || { driver _engin in units _equipage } }) then {
  {deletevehicle _x} foreach crew _engin;
  deleteVehicle _engin;
};
deleteVehicle _aire;

true
