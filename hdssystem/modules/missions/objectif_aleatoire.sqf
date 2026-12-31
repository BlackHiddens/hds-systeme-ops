/*
 * fnc_objectif_aleatoire
 * Lance un objectif et rend le handle de son script.
 *
 * 0 : <ARRAY>   centre
 * 1 : <NUMBER>  rayon
 * 2 :           faction
 * 3 : <STRING>  type, "" pour tirer au sort
 * 4 : <HASHMAP> fiche de suivi ("taches", "objets", "marqueurs")
 */
params [
    "_pos", "_taille", "_faction",
    ["_type", ""],
    ["_suivi", createHashMapFromArray [["taches", []], ["objets", []], ["marqueurs", []]]]
];

// « securiser » trois fois : la même pondération qu'avant.
if (_type isEqualTo "") then {
    _type = selectRandom [
        "communication", "otage", "logistique", "hvt", "renseignements", "piratage",
        "tenir", "cache", "arrestation", "securiser", "securiser", "securiser"
    ];
};

private _script = switch (_type) do {
    case "communication":  { [_pos, hds_txt_objectif_communication, _taille, _suivi] spawn fnc_objectif_communication };
    case "otage":          { [_pos, hds_txt_objectif_otage, _taille, _suivi] spawn fnc_objectif_otage };
    case "logistique":     { [_pos, hds_txt_objectif_logistique, _taille, _suivi] spawn fnc_objectif_logistique };
    case "hvt":            { [_pos, hds_txt_objectif_hvt, _taille, _suivi] spawn fnc_objectif_tuer };
    case "renseignements": { [_pos, hds_txt_objectif_infos, _taille, _suivi] spawn fnc_objectif_infos };
    case "piratage":       { [_pos, hds_txt_objectif_piratage, _taille, _suivi, _faction] spawn fnc_objectif_piratage };
    case "tenir":          { [_pos, hds_txt_objectif_structure, 200, 30, _faction, _suivi, _taille * 1.5] spawn fnc_objectif_capturerTenir };
    case "cache":          { [_pos, hds_txt_objectif_cache, _taille, _suivi] spawn fnc_objectif_cacheArmes };
    case "arrestation":    { [_pos, hds_txt_objectif_arrestation, _taille, _suivi] spawn fnc_objectif_apprehender };
    default                { [_pos, hds_txt_objectif_securiser, (_taille * 2), false, _suivi] spawn fnc_objectif_securiser };
};

_script
