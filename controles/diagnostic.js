// Le diagnostic du générateur suit-il le code ? Il doit reconnaître chaque
// message du script, lister tous ses fichiers, ne rien signaler à tort et
// voir les fautes connues. Lancer generateur.js avant (dossier sortie/).
const fs = require('fs'), path = require('path'), { execSync } = require('child_process');

const RACINE = path.join(__dirname, '..');
let echecs = 0;
const verifier = (ok, quoi, detail) => {
  console.log((ok ? '  ok     ' : '  ECHEC  ') + quoi + (ok || detail === undefined ? '' : ' : ' + JSON.stringify(detail)));
  if (!ok) echecs++;
};

// Les fonctions de la page, sans navigateur.
const html = fs.readFileSync(path.join(RACINE, 'generateur', 'generateur-hds-ops.html'), 'utf8');
const [code] = html.match(/<script>([\s\S]*)<\/script>/)[1].split("if (typeof module !== 'undefined') {");
const g = new Function(code + '\nreturn { lireSqm, diagnostiquer, analyserSqf, analyserJournal, DG_MESSAGES, DG_SCRIPTS, generateParams, lireReglages };')();

const depot = execSync('git ls-files -co --exclude-standard', { cwd: RACINE }).toString().split('\n').filter((f) => f && fs.existsSync(path.join(RACINE, f)));
const lire = (f, encodage = 'utf8') => fs.readFileSync(path.join(RACINE, f), encodage);

// ─── Messages du script et liste des fichiers ───
const scripts = depot.filter((f) => f.endsWith('.sqf') && !/_archive|^archive\/|^controles\//.test(f));
const src = scripts.filter((f) => !f.endsWith('journal/fncs/log.sqf')).map((f) => lire(f)).join('\n').replace(/""/g, "'");
const remplir = (s) => s.replace(/%\d/g, 'xx');
const NIVEAUX = ['ERREUR', 'ALERTE', 'INFO', 'DEBUG']; // les listes de niveaux ne sont pas des messages
const GENERIQUES = ['Exception attrapee : %1'];        // « erreur du script » est la bonne réponse
const messages = [...src.matchAll(/\[\s*["'](ERREUR|ALERTE)["'],\s*([\w"']+),\s*(?:format\s*\[\s*)?["']((?:[^"\n]|'(?!\]))*?)["']\s*(?:,|\]|\r?\n)/g)]
  .filter(([, , , m]) => !NIVEAUX.includes(m) && !GENERIQUES.includes(m));
const inconnus = messages.filter(([, niveau, source, message]) => {
  const point = g.analyserJournal(`[HDS][${niveau}][${source.replace(/["']/g, '')}][HOST][10:00:00][t=5] ${remplir(message)}`).points[0];
  return point && /^(Erreur|Alerte) du script/.test(point.titre);
}).map((m) => m[3]);
verifier(messages.length > 0 && inconnus.length === 0, `les ${messages.length} messages d’erreur du script sont expliqués (DG_MESSAGES)`, inconnus);

const chaines = [/"([^"\n]*)"/g, /'([^'\n]*)'/g].flatMap((re) => [...src.matchAll(re)].map((x) => remplir(x[1]))).filter((c) => c.length >= 6);
const orphelines = g.DG_MESSAGES.filter(([re]) => !chaines.some((c) => re.test(c.replace(/^\[HDS\](\[\w+\])?\s*/, '')))).map(([re]) => String(re));
verifier(orphelines.length === 0, 'aucune règle du journal sans message dans le code', orphelines);

const noms = new Set(scripts.map((f) => path.basename(f, '.sqf').toLowerCase()).filter((n) => !['common', 'debug', 'functions', 'init'].includes(n)));
const manquants = [...noms].filter((n) => !g.DG_SCRIPTS.has(n)), enTrop = [...g.DG_SCRIPTS].filter((n) => !noms.has(n));
verifier(!manquants.length && !enTrop.length, 'la liste des scripts suit le dépôt (DG_SCRIPTS)', { manquants, enTrop });

const journal = g.analyserJournal('===== RAPPORT HDS =====\nmods      : aucun detecte\n=======================\n[HDS][ERREUR][SYSTEME][HOST][21:00:00][t=0] CBA_A3 est absent : la mission n\'est pas lancee.');
verifier(journal.points.some((p) => /CBA_A3/.test(p.titre)), 'un journal sans CBA le dit', journal.points.map((p) => p.titre));
verifier(!g.analyserJournal('bonjour, ça plante').reconnu, 'un texte quelconque n’est pas pris pour un journal');

// ─── Lecture de mission.sqm, en clair et binarisé ───
const texte = new Uint8Array(fs.readFileSync(path.join(__dirname, 'donnees', 'exemple.sqm')));
const binaire = new Uint8Array(fs.readFileSync(path.join(__dirname, 'donnees', 'exemple-binarise.sqm')));
const carte = g.lireSqm(texte);
verifier(carte.objets.filter((o) => o.jouable).length === 4, 'la carte d’exemple a ses 4 joueurs');
verifier(JSON.stringify(carte) === JSON.stringify(g.lireSqm(binaire)), 'la version binarisée se lit pareil');

// ─── Missions : saines et cassées ───
const chemins = depot.filter((f) => !/^(archive|generateur|outils|wiki|controles|\.github)\//.test(f));
const textes = {};
chemins.filter((f) => /\.(sqf|hpp|ext|h|inc)$/i.test(f)).forEach((f) => { textes[f.toLowerCase()] = lire(f); });
const mission = () => ({ nom: 'NewHDS.Stratis', chemins: chemins.map((f) => f.toLowerCase()), textes: { ...textes }, sqm: binaire });
const points = (m) => g.diagnostiquer(m).points;
const titres = (m) => points(m).filter((p) => p.niveau === 'rouge').map((p) => p.titre);

verifier(titres(mission()).length === 0, 'la mission du dépôt n’a rien de rouge', titres(mission()));
const fautes = Object.entries(textes).filter(([f]) => !f.includes('_archive')).map(([f, t]) => [f, g.analyserSqf(t).erreur]).filter((x) => x[1]);
verifier(fautes.length === 0, 'aucune fausse faute d’écriture dans le dépôt', fautes);

const sortie = path.join(__dirname, 'sortie');
const generees = fs.existsSync(sortie) ? fs.readdirSync(sortie) : [];
const aTort = generees.flatMap((f) => {
  const m = mission();
  m.textes['hdssystem/init-scenario.sqf'] = fs.readFileSync(path.join(sortie, f), 'utf8');
  return points(m).filter((p) => /Faute|inconnue|hors de la carte/.test(p.titre)).map((p) => [f, p.titre, p.detail]);
});
verifier(generees.length > 0 && aTort.length === 0, `les ${generees.length} missions du générateur passent le diagnostic`, aTort);

const voit = (quoi, casser, attendus) => {
  const m = mission();
  casser(m);
  const vus = titres(m);
  verifier(attendus.every((re) => vus.some((t) => re.test(t))), 'il voit : ' + quoi, vus);
};
voit('des réglages et un scénario faux', (m) => {
  m.textes['hdssystem/init-scenario.sqf'] = '[[99000,500,0], 1, 6, 300, false] spawn fnc_hds_ocupations;\n';
  m.textes['mes-reglages.sqf'] = 'hdsnombase = ["hds_base_marqueur"];\nsontdesarsenales = [arsenal_alpha_9, "arsenal_alpha_0"];\nsontdesmanageurs = ["Chef_Alpha_0"];\nhds_console_admins_seuls = true;\nhds_administrateurs = [];\n';
}, [/guillemets/, /majuscules/, /pas sur la carte/, /aucun/, /Fonction inconnue/, /hors de la carte/]);
voit('un crochet et un guillemet oubliés', (m) => {
  m.textes['mes-reglages.sqf'] = 'sontdesarsenales = [arsenal_alpha_0;\n';
  m.textes['hdssystem/init-scenario.sqf'] = 'hint "oups;\n';
}, [/Faute d’écriture dans mes-reglages/, /Faute d’écriture dans .*init-scenario/]);
voit('une copie incomplète', (m) => {
  m.chemins = m.chemins.filter((c) => !c.startsWith('engima/') && c !== 'onplayerrespawn.sqf');
  delete m.textes['onplayerrespawn.sqf'];
}, [/engima/, /fichier manque/]);
voit('un module effacé', (m) => {
  m.chemins = m.chemins.filter((c) => c !== 'hdssystem/modules/missions/objectif_otage.sqf');
  delete m.textes['hdssystem/modules/missions/objectif_otage.sqf'];
}, [/fichier manque/]);
for (const [nom, sqm] of [['abîmée', new TextEncoder().encode('class Mission { class Entities {')], ['tronquée', binaire.slice(0, 600)]]) {
  const m = mission();
  m.sqm = sqm;
  verifier(points(m).some((p) => /lire mission\.sqm/.test(p.titre)), `une carte ${nom} est signalée sans planter`);
}

process.exit(echecs ? 1 : 0);
