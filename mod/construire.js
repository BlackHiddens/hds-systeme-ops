// Fabrique le mod @hds_ops à partir des fichiers de la mission : la mission
// reste la seule source, le mod en est une copie aux chemins réécrits.
//   node mod/construire.js          (hemtt doit être dans le PATH)
// Résultat : mod/sortie/@hds_ops
const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

const racine = path.join(__dirname, '..');
const sortie = path.join(__dirname, 'sortie');
const projet = path.join(sortie, 'projet');
const addon = path.join(projet, 'addons', 'main');
const PREFIXE = '\\z\\hds_ops\\addons\\main\\';

// Ce qui part dans le mod. Les scénarios, archives et médias inutilisés
// restent dehors.
const pris = (f) =>
  f === 'mes-parametres.sqf' ||
  f.startsWith('engima/') ||
  f === 'hdssystem/images/tablette-hds.jpg' ||
  f === 'hdssystem/LICENSE' ||
  (f.startsWith('hdssystem/') && /\.(sqf|hpp)$/.test(f) &&
    !f.startsWith('hdssystem/_archive/') && f !== 'hdssystem/init-scenario.sqf');

// HEMTT refuse les calculs sans guillemets (x = safezoneX + ...), que le jeu
// accepte dans une mission : on remplace les macros et on les met entre
// guillemets, ce qui revient au même à l'écran.
function hppPourMod(texte) {
  const macros = {};
  const sans = texte.replace(/^#define[ \t]+(\w+)[ \t]+(.+?)[ \t\r]*$/gm, (_, nom, v) => { macros[nom] = v; return ''; });
  const developper = (v) => v.replace(/\b\w+\b/g, (n) => (Object.hasOwn(macros, n) ? developper(macros[n]) : n));
  return sans.replace(/^([ \t]*(?:x|y|w|h)[ \t]*=[ \t]*)([^;"]+);/gm, (_, debut, v) => {
    const e = developper(v.trim());
    return /^-?[\d.]+$/.test(e) ? `${debut}${e};` : `${debut}"${e}";`;
  });
}

function ecrire(cible, contenu) {
  fs.mkdirSync(path.dirname(cible), { recursive: true });
  fs.writeFileSync(cible, contenu);
}

fs.rmSync(sortie, { recursive: true, force: true });
const depot = execFileSync('git', ['ls-files', '-co', '--exclude-standard'], { cwd: racine })
  .toString().split('\n').filter((f) => f && fs.existsSync(path.join(racine, f)));

for (const f of depot.filter(pris)) {
  let contenu = fs.readFileSync(path.join(racine, f));
  if (/\.(sqf|hpp)$/i.test(f)) {
    // latin1 : un octet, un caractère. Rien n'est abîmé au passage.
    let texte = contenu.toString('latin1')
      // init-scenario.sqf reste celui de la mission de la personne.
      .replace(/(["'])(hdssystem|engima)\\(?!init-scenario\.sqf)/gi, (_, g, dossier) => g + PREFIXE + dossier + '\\');
    // Les .hpp de la mission sont en Windows-1252, le mod veut de l'UTF-8.
    if (/\.hpp$/i.test(f)) {
      texte = Buffer.from(hppPourMod(new TextDecoder('windows-1252').decode(Buffer.from(texte, 'latin1')))).toString('latin1');
    }
    contenu = Buffer.from(texte, 'latin1');
  }
  ecrire(path.join(addon, f), contenu);
}

// Les fichiers propres au mod, copiés tels quels : leurs chemins sans
// préfixe désignent exprès des fichiers de la mission de la personne.
ecrire(path.join(addon, 'config.cpp'), fs.readFileSync(path.join(__dirname, 'config.cpp')));
for (const f of fs.readdirSync(path.join(__dirname, 'fonctions'))) {
  ecrire(path.join(addon, 'fonctions_mod', f), fs.readFileSync(path.join(__dirname, 'fonctions', f)));
}
ecrire(path.join(addon, '$PBOPREFIX$'), PREFIXE.slice(1, -1));
ecrire(path.join(projet, '.hemtt', 'project.toml'),
  'name = "HDS Ops"\nprefix = "hds_ops"\nmainprefix = "z"\n\n[version]\nmajor = 0\nminor = 1\npatch = 0\nbuild = 0\ngit_hash = 0\n'
  // Le trafic d'Engima emploie une commande que HEMTT signale : code tiers,
  // on le laisse tel quel.
  + '\n[lints.sqf.banned_commands]\nenabled = false\n');

// Tout chemin du mod écrit dans un script doit exister dans le mod.
const presents = new Set();
(function lister(d) {
  for (const e of fs.readdirSync(d, { withFileTypes: true })) {
    const p = path.join(d, e.name);
    if (e.isDirectory()) lister(p); else presents.add(path.relative(addon, p).split(path.sep).join('\\').toLowerCase());
  }
})(addon);
const manquants = [];
for (const rel of presents) {
  if (!/\.(sqf|hpp|cpp)$/.test(rel) || rel.startsWith('engima\\')) continue;
  // Les commentaires citent des fichiers sans les charger.
  const texte = fs.readFileSync(path.join(addon, ...trouver(rel)), 'latin1')
    .replace(/\/\*[\s\S]*?\*\//g, '').replace(/^\s*\/\/.*$/gm, '');
  for (const m of texte.matchAll(/\\z\\hds_ops\\addons\\main\\([^"'<>]+?\.[a-z]{2,4})(?=["'<>])/gi)) {
    if (!presents.has(m[1].toLowerCase())) manquants.push(`${rel} -> ${m[1]}`);
  }
}
function trouver(rel) {
  // Le chemin réel, quelle que soit la casse.
  let d = addon;
  return rel.split('\\').map((nom) => {
    const vrai = fs.readdirSync(d).find((n) => n.toLowerCase() === nom);
    d = path.join(d, vrai);
    return vrai;
  });
}
if (manquants.length) {
  console.error('  ECHEC  fichiers cités mais absents du mod :\n    ' + [...new Set(manquants)].join('\n    '));
  process.exit(1);
}

try {
  execFileSync('hemtt', ['build', '--no-bin'], { cwd: projet, stdio: 'pipe' });
} catch (e) {
  console.error(String(e.stdout || '') + String(e.stderr || e.message));
  console.error('  ECHEC  hemtt ne construit pas le mod');
  process.exit(1);
}

const paquets = path.join(projet, '.hemttout', 'build', 'addons');
const mod = path.join(sortie, '@hds_ops');
for (const f of fs.readdirSync(paquets).filter((n) => n.endsWith('.pbo'))) {
  ecrire(path.join(mod, 'addons', f), fs.readFileSync(path.join(paquets, f)));
}
for (const f of ['mod.cpp', 'LISEZ-MOI.txt']) ecrire(path.join(mod, f), fs.readFileSync(path.join(__dirname, f)));
ecrire(path.join(mod, 'LICENSE'), fs.readFileSync(path.join(racine, 'LICENSE')));
console.log('  ok     mod construit : ' + path.relative(racine, mod));
