// La page du générateur, dans un vrai navigateur : elle s'ouvre sans erreur,
// chaque tâche produit une mission complète et la carte réagit au clic.
// Les missions produites vont dans sortie/, relues par les autres contrôles.
const fs = require('fs'), path = require('path'), { pathToFileURL } = require('url');
const { chromium } = require('playwright');

const RACINE = path.join(__dirname, '..');
const PAGE = pathToFileURL(path.join(RACINE, 'generateur', 'generateur-hds-ops.html')).href;
const SORTIE = path.join(__dirname, 'sortie');
let echecs = 0;
const verifier = (ok, quoi, detail) => {
  console.log((ok ? '  ok     ' : '  ECHEC  ') + quoi + (ok || detail === undefined ? '' : ' : ' + JSON.stringify(detail)));
  if (!ok) echecs++;
};

(async () => {
  const navigateur = await chromium.launch();
  const erreurs = [];
  const ouvrir = async () => {
    const contexte = await navigateur.newContext({ viewport: { width: 1280, height: 900 } });
    const p = await contexte.newPage();
    p.on('pageerror', (e) => erreurs.push(e.message));
    await p.route(/^https?:/, (r) => r.abort()); // la page doit marcher sans réseau
    await p.goto(PAGE);
    return p;
  };

  let p = await ouvrir();
  for (const [bouton, volet] of [['#wikiBtn', '#paneWiki'], ['#diagBtn', '#paneDiag']]) {
    await p.click(bouton);
    verifier(await p.isVisible(volet), `le bouton ${bouton} ouvre ${volet}`);
    await p.click(bouton);
  }

  // Une mission par tâche, les champs obligatoires remplis avec des essais.
  const { restes, fichiers } = await p.evaluate(() => {
    const essais = ['obj_1, obj_2', 'obj_1', '[1234, 5678, 0]', 'marqueur_1', 'Texte', 'true', '2'];
    const enErreur = (etat, etape, champ) => generate(etat).issues.find((i) => i.id === etape.id && i.level === 'error' && (!champ || i.k === champ));
    const remplir = (etat, etape) => {
      for (let tour = 0; tour < 40; tour++) {
        const erreur = enErreur(etat, etape);
        if (!erreur) return null;
        const avant = etape.v[erreur.k];
        if (!essais.some((e) => { etape.v[erreur.k] = e; return !enErreur(etat, etape, erreur.k); })) { etape.v[erreur.k] = avant; return erreur; }
      }
      return { msg: 'trop de tours' };
    };
    const tout = defaultState(), restes = [], fichiers = {};
    Object.keys(STEPS).forEach((type) => {
      const seul = defaultState(), etape = newStep(seul, type);
      seul.steps.push(etape);
      const reste = remplir(seul, etape);
      if (reste) restes.push([type, reste.k, reste.msg]);
      fichiers[type] = generate(seul).code;
      const copie = newStep(tout, type);
      copie.v = JSON.parse(JSON.stringify(etape.v));
      copie.wait = true;
      tout.steps.push(copie);
    });
    fichiers.tout = generate(tout).code;
    fichiers.reglages = generateParams(defaultState().params).code;
    ['public', 'prive'].forEach((n) => { fichiers['modele_' + n] = generate(preset(n)).code; });
    return { restes, fichiers };
  });
  verifier(restes.length === 0, `les ${Object.keys(fichiers).length} missions se génèrent sans champ en erreur`, restes);
  fs.rmSync(SORTIE, { recursive: true, force: true });
  fs.mkdirSync(SORTIE);
  for (const [nom, code] of Object.entries(fichiers)) fs.writeFileSync(path.join(SORTIE, nom + '.sqf'), code);

  // mes-reglages.sqf lu puis réécrit par le générateur : mêmes valeurs.
  const reglages = fs.readFileSync(path.join(RACINE, 'mes-reglages.sqf'), 'utf8');
  const reecrit = await p.evaluate((t) => generateParams(lireReglages(t).params).code, reglages);
  const lignes = (t) => t.split('\n').map((l) => l.split('//')[0].replace(/\s+/g, '')).filter(Boolean).join('\n');
  verifier(lignes(reecrit) === lignes(reglages), 'mes-reglages.sqf survit à un passage par le générateur', lignes(reecrit));

  // La carte : importer un registre, cliquer, glisser.
  const lettres = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
  let relief = '';
  for (let y = 0; y < 64; y++) for (let x = 0; x < 64; x++) { const d = Math.hypot(x - 32, y - 32) / 30; relief += lettres[d > 1 ? 0 : Math.max(1, Math.round((1 - d) * 62))]; }
  const registre = { carte: 'Stratis', factions: [{ id: 'OPF_F', nom: 'CSAT', camp: 'EAST', g: ['a'], v: [] }],
    terrain: { g: 64, taille: 8192, hmax: 300, h: relief, lieux: [{ n: 'Agia Marina', t: 'NameVillage', x: 3000, y: 5700, r: 200 }], marqueurs: [{ n: 'hds_base_newhds', x: 2000, y: 2000 }], objets: [] } };
  p = await ouvrir();
  await p.click('#modePrive');
  await p.click('#regH');
  await p.fill('#regBox', JSON.stringify(registre));
  await p.click('#regImport');
  const etapes = () => p.evaluate(() => Object.values(localStorage).map((v) => { try { return JSON.parse(v); } catch (e) { return null; } }).find((v) => v && v.steps).steps.map((s) => [s.type, s.v.centre]));
  const point = async (x, y) => { // coordonnées du terrain vers l'écran
    await p.locator('#plan svg').scrollIntoViewIfNeeded();
    const r = await p.locator('#plan svg').boundingBox();
    return [r.x + (x / 8192) * r.width, r.y + (1 - y / 8192) * r.height];
  };
  let q = await point(3000, 4000);
  await p.mouse.click(...q);
  await p.locator('.plan-chip', { hasText: 'Libérer des otages' }).click();
  const apresClic = await etapes();
  verifier(apresClic.length > 0 && apresClic.at(-1)[0] === 'otage', 'un clic sur la carte ajoute une étape', apresClic);
  q = await point(3000, 4000);
  const fin = await point(5000, 3000);
  await p.mouse.move(...q);
  await p.mouse.down();
  await p.mouse.move(...fin, { steps: 8 });
  await p.mouse.up();
  const apresGlisser = await etapes();
  verifier(apresGlisser.length === apresClic.length && JSON.stringify(apresGlisser.at(-1)) !== JSON.stringify(apresClic.at(-1)), 'glisser une épingle déplace l’étape', apresGlisser.at(-1));

  verifier(erreurs.length === 0, 'aucune erreur dans la page', erreurs);
  await navigateur.close();
  process.exit(echecs ? 1 : 0);
})().catch((e) => { console.error(e); process.exit(1); });
