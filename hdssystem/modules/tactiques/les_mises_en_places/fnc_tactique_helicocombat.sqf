/*
  fnc_tactique_helicocombat
  dépèche un hélicoptère (Recommandé) ou autre véhicule de combat selon la faction sur zone
  Tous les factions n'ont pas forcement d'hélicoptère de combat

  <positions> position central où le véhicule interviendra
  <string> le nom de la classe de l'hélicoptère
  <numérique> taille du secteur d'intervension
  <side> faction de l'équipage du véhicule choisi

  exemple : [[0,0,0],"O_Heli_Attack_02_dynamicLoadout_F",500,east] spawn fnc_tactique_helicocombat;

  retourne : true (quand tous les odres ont été donnée)
*/

params ["_centre","_vehicule","_taille","_camps"];

if (_centre isEqualType "") then { _centre = getMarkerPos _centre; };

//Création du véhicules
_levehicule = [
  ([(_this select 0),((_this select 2)+800),((_this select 2)+1000)] call BIS_fnc_findSafePos),
  0,
  (_this select 1),
  (_this select 3)
] call bis_fnc_spawnvehicle;
[_levehicule select 0, _this select 0] call hds_fnc_marquerZone;
[_levehicule select 2, _this select 0] call hds_fnc_marquerZone;

//Mission donnée au pilote de l'hélico d'attaque deplacement dans la zone + patrouille
private _engin = _levehicule select 0;
private _pilotes = _levehicule select 2;
[_pilotes,_centre] call BIS_fnc_taskAttack;

// Patrouille dès qu'il est sur le secteur, 3 minutes au plus. L'attendre à 50 m
// du point le laissait en vol stationnaire quand il attaquait de plus loin.
private _fin = time + 180;
waituntil { sleep 1; !alive _engin || { _engin inArea [_centre,_taille,_taille,0,false,-1] } || { time > _fin } };
[_pilotes] call CBA_fnc_clearWaypoints;
private _rayon = (_taille / 2) max 200;
{
  private _point = _pilotes addWaypoint [_centre getPos [_rayon,_x], 0];
  _point setWaypointCompletionRadius 150;
} forEach [0,90,180,270];
private _boucle = _pilotes addWaypoint [_centre getPos [_rayon,0], 0];
_boucle setWaypointType "CYCLE";
_boucle setWaypointCompletionRadius 150;

true
