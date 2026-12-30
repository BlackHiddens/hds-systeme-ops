params ["_NbRenfort"];

// Ajoute des appels de renfort à ceux qui restent.
NbRenfortDispo = (missionNamespace getVariable ["NbRenfortDispo", 0]) + _NbRenfort;
publicVariable "NbRenfortDispo";
