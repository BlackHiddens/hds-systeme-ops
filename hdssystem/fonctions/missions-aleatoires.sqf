/*
 * fnc_hds_missions
 * ─────────────────────────────────────────────────────────────
 * Enchaîne des missions : pour chacune, une occupation ennemie sur un
 * lieu, des renforts, éventuellement des civils, et une ou plusieurs
 * tâches. Quand les tâches sont faites : pause, nettoyage, suivante.
 *
 * Une mission attend ses tâches SANS limite de temps. Si l'une d'elles
 * ne peut plus être finie, on débloque à la main depuis le PC
 * (« Nettoyer la mission en cours »).
 *
 * 0 : <NUMBER>             rayon d'action de la mission (m)
 * 1 : <NUMBER|STRING|SIDE> faction ennemie — 0..7, un id
 *                          ("rhs_faction_vdv") ou east / "AUTO"
 * 2 : <NUMBER>             nombre de missions à enchaîner
 * 3 : <NUMBER>             difficulté : densité des occupations
 * 4 : <ARRAY>              types de localisation où chercher un lieu
 * 5 : <BOOL>               population civile sur place ?
 * 6 : <BOOL>               faction tirée au sort ? (ignore le 1)
 * 7 : <NUMBER>             nombre de tâches par mission
 * --- facultatifs, utilisés par le PC de mission ---
 * 8 : <ARRAY>              position de la première mission ([] : au hasard)
 * 9 : <ARRAY>              tâches décrites : [[type, emplacement], ...]
 *                          type "" et emplacement [] : au hasard. Liste
 *                          vide : <7> tâches au hasard
 * 10: <BOOL>               renforts ennemis ?
 * 11: <STRING>             origine : "auto" ou "console"
 *
 * À lancer avec spawn :
 *   [700, 0, 2, 1, ["NameCity","NameLocal","NameVillage"], true, false, 3]
 *     spawn fnc_hds_missions;
 */

if (!isServer) exitWith {};

params [
    ["_rayon",            700],
    ["_faction",          east],
    ["_nbMissions",       1],
    ["_difficulte",       1],
    ["_typeLocalisation", ["NameCity", "NameLocal", "NameVillage"]],
    ["_civils",           true],
    ["_factionAleatoire", false],
    ["_nbTaches",         1],
    ["_positionChoisie",  []],
    ["_taches",           []],
    ["_renforts",         true],
    ["_origine",          "auto"]
];

if (!canSuspend) exitWith {
    ["ERREUR", "MISSIONS", "fnc_hds_missions doit etre lancee avec spawn, pas call"] call hds_fnc_log;
};

// pointdevehicule est normalement posé par fnc_scenario_init, mais une
// mission écrite à la main peut s'en passer.
if (isNil "pointdevehicule") then { pointdevehicule = 0; publicVariable "pointdevehicule"; };

if (_taches isEqualTo []) then {
    for "_i" from 1 to _nbTaches do { _taches pushBack ["", []] };
};

// ─── Lieux candidats ───
private _localisations = nearestLocations [
    [worldSize / 2, worldSize / 2, 0],
    _typeLocalisation,
    worldSize
];

// Pas de mission sur la base. Son marqueur doit exister avant ce calcul.
if !((hdsnombase select 0) in allMapMarkers) then { call hds_fnc_baseMarqueur };
private _base = getMarkerPos (hdsnombase select 0);
private _loinDeLaBase = _localisations select {
    (locationPosition _x) distance2D _base > (_rayon + 300)
};
if !(_loinDeLaBase isEqualTo []) then { _localisations = _loinDeLaBase };

if (_localisations isEqualTo [] && { _positionChoisie isEqualTo [] }) exitWith {
    ["ALERTE", "MISSIONS", format [
        "aucune localisation de type %1 sur %2 - aucune mission generee",
        _typeLocalisation, worldName
    ]] call hds_fnc_log;
};

["INFO", "MISSIONS", format [
    "%1 mission(s) a enchainer, %2 tache(s) chacune, rayon %3 m, %4 lieu(x) candidat(s)",
    _nbMissions, count _taches, _rayon, count _localisations
]] call hds_fnc_log;

private _restantes = _nbMissions;
private _premiere  = true;

while { _restantes > 0 } do {

    // Au démarrage, on laisse la partie s'installer. Depuis le PC, un
    // joueur attend : la mission est inscrite tout de suite.
    if (_origine != "console") then {
        waitUntil { sleep 1; !(allPlayers isEqualTo []) };
        sleep 10;
    };

    // La position choisie sert à la première mission ; les suivantes
    // tirent un lieu, sauf s'il n'y en a aucun du type demandé.
    private _lieu = [];
    if (!(_positionChoisie isEqualTo []) && { _premiere || { _localisations isEqualTo [] } }) then {
        _lieu = [_positionChoisie select 0, _positionChoisie select 1, 0];
    } else {
        // De préférence à l'écart des missions déjà en cours.
        private _libres = _localisations select {
            private _p = locationPosition _x;
            hds_missions_actives findIf { _p distance2D (_x get "pos") < (_rayon + (_x get "rayon")) } < 0
        };
        if (_libres isEqualTo []) then { _libres = _localisations };
        _lieu = locationPosition (selectRandom _libres);
    };
    // Comme le lieu, les emplacements choisis ne servent qu'à la première.
    private _placer = _premiere;
    _premiere = false;

    private _ennemi = _faction;
    if (_factionAleatoire) then { _ennemi = selectRandom HFactionennemi; };

    // La fiche de CETTE mission. Plusieurs peuvent tourner en même
    // temps sans se marcher dessus.
    // « Mission 1, 2, 3… » : pour s'y retrouver au moment de nettoyer.
    hds_mission_rang = (missionNamespace getVariable ["hds_mission_rang", 0]) + 1;
    private _mission = createHashMapFromArray [
        ["numero",         call hds_fnc_numeroUnique],
        ["origine",        _origine],
        ["rang",           hds_mission_rang],
        ["pos",            _lieu],
        ["rayon",          _rayon],
        ["debloquer",      false],
        ["avant",          allUnits + allDeadMen + vehicles],
        ["marqueursAvant", +allMapMarkers],
        ["objectifs",      []],
        ["scripts",        []],
        ["declencheurs",   []]
    ];
    hds_missions_actives pushBack _mission;

    ["INFO", "MISSIONS", format [
        "mission %1 sur [%2,%3] - faction %4 - %5 restante(s)",
        _mission get "numero", round (_lieu select 0), round (_lieu select 1), _ennemi, _restantes
    ]] call hds_fnc_log;

    // ─── Occupation ───
    // On attend qu'elle soit en place avant de créer les tâches : une
    // zone encore vide compterait comme « sécurisée ».
    private _occupation = [_lieu, _difficulte, _ennemi, _rayon, false] spawn fnc_hds_occupations;
    waitUntil { sleep 1; scriptDone _occupation };

    // ─── Renforts ennemis ───
    // Lancés ici, et non par fnc_tactique_plannification, pour pouvoir
    // les arrêter quand la mission se termine.
    if (_renforts) then {
        for "_i" from 1 to ((round random (_difficulte + 1)) max 1) do {
            (_mission get "scripts") pushBack (
                [_lieu, (_rayon * 2) max 600, _ennemi, _mission get "declencheurs"] spawn fnc_tactique_init
            );
        };
    };

    // ─── Civils ───
    // Permanents : ce sont ceux de la mission, la vie civile d'ambiance
    // ne doit pas les balayer parce que les joueurs sont encore loin.
    private _scriptCivils = scriptNull;
    if (_civils && { missionNamespace getVariable ["hds_civils_actifs", true] }) then {
        _scriptCivils = [_lieu, -1, _rayon, "", false, -1, true] spawn fnc_occupations_civil_init;
    };

    if (boutiqueactive) then {
        comptedemissions = (_rayon / 3) * _difficulte;
    };

    // ─── Tâches ───
    {
        _x params [["_type", ""], ["_ou", []]];
        if (_mission get "debloquer") exitWith {};
        sleep 5;

        private _suivi = createHashMapFromArray [["taches", []], ["objets", []], ["marqueurs", []], ["faction", _ennemi]];
        if (_placer && { !(_ou isEqualTo []) }) then {
            _suivi set ["zone", [[_ou select 0, _ou select 1, 0], hds_rayon_objet]];
        };

        // Si l'objectif n'a pas pu créer sa tâche, on retombe sur
        // « sécuriser », qui ne dépend de rien. Un objectif sans tâche ne
        // doit jamais compter comme réussi.
        {
            private _script = [_lieu, _rayon / 1.5, _ennemi, _x, _suivi] call fnc_objectif_aleatoire;
            _suivi set ["script", _script];
            waitUntil { sleep 0.5; scriptDone _script || { !((_suivi get "taches") isEqualTo []) } };
            if !((_suivi get "taches") isEqualTo []) exitWith {
                (_mission get "objectifs") pushBack _suivi;
            };
            ["ALERTE", "MISSIONS", format ["objectif '%1' sans tache - remplace", _x]] call hds_fnc_log;
        } forEach [_type, "securiser"];
    } forEach _taches;

    // ─── Simulation dynamique sur ce qui vient d'être posé ───
    {
        (group _x) enableDynamicSimulation true;
    } forEach (allUnits inAreaArray [_lieu, _rayon, _rayon, 0, false, 100]);
    // Pas ce qui est figé exprès (table, document) : la simulation
    // dynamique le réveillerait.
    {
        _x enableDynamicSimulation true;
    } forEach ((vehicles inAreaArray [_lieu, _rayon, _rayon, 0, false, 100]) select { simulationEnabled _x });

    // ─── Attendre les tâches ───
    waitUntil {
        sleep 2;
        (_mission get "debloquer")
        || { (_mission get "objectifs") findIf { !scriptDone (_x get "script") } < 0 }
    };

    // Seules les tâches réussies comptent : ratée, perdue ou abandonnée,
    // elle ne rapporte rien.
    private _total = count (_mission get "objectifs");
    private _faites = {
        (_x get "taches") findIf { ([_x] call BIS_fnc_taskState) != "SUCCEEDED" } < 0
    } count (_mission get "objectifs");

    { terminate (_x get "script") } forEach (_mission get "objectifs");
    { terminate _x } forEach (_mission get "scripts");
    { deleteVehicle _x } forEach (_mission get "declencheurs");

    if (_mission get "debloquer") then {
        // Les tâches disparaissent tout de suite.
        {
            { [_x] call BIS_fnc_deleteTask } forEach (_x get "taches");
        } forEach (_mission get "objectifs");
        ["INFO", "MISSIONS", format ["mission %1 debloquee a la main", _mission get "numero"]] call hds_fnc_log;
    } else {
        ["INFO", "MISSIONS", format ["mission %1 terminee", _mission get "numero"]] call hds_fnc_log;
    };

    // ─── Récompense : les tâches réussies ───
    if (_faites > 0) then {
        pointdevehicule = pointdevehicule + _faites;
        publicVariable "pointdevehicule";
    };
    if (_total > 0) then {
        [format ["%1 : %2 tâche(s) réussie(s) sur %3, %2 point(s) de véhicule ajouté(s)", hdsversion, _faites, _total]]
            remoteExecCall ["systemChat", 0];
    };

    _restantes = _restantes - 1;

    // ─── Pause, que le déblocage manuel écourte ───
    if !(_mission get "debloquer") then {
        if (_restantes > 0) then {
            private _fin = time + 200 + round (random 400);
            waitUntil { sleep 1; time >= _fin || { _mission get "debloquer" } };
        } else {
            // Dernière mission : on ne fait pas disparaître le secteur
            // sous les yeux des joueurs (10 minutes au plus).
            private _fin = time + 600;
            waitUntil {
                sleep 5;
                time >= _fin
                || { _mission get "debloquer" }
                || { allPlayers findIf { (_x distance2D _lieu) < (_rayon max 500) } < 0 }
            };
        };
    };

    // ─── Nettoyage ───
    waitUntil { sleep 1; scriptDone _scriptCivils };
    [_mission] call hds_fnc_missionNettoyer;

    private _i = hds_missions_actives findIf { (_x get "numero") == (_mission get "numero") };
    if (_i >= 0) then { hds_missions_actives deleteAt _i };
};

["INFO", "MISSIONS", "chaine de missions terminee"] call hds_fnc_log;

true

/* Types de localisation acceptés en paramètre 4
 *   "NameVillage"  village
 *   "NameCity"     ville
 *   "Name"         endroit commun
 *   "NameLocal"    endroit particulier
 *   "Strategic"    base militaire
 */
