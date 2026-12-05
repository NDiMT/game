// check play_tower.html against tower_trial.py: random move strings through window.__game.simulate compared with
// tower_sig.py (biased to long strings and to strings that start along the solution, so the upper tiers are reached),
// the solution's every prefix, the state and dead counts, and the solution played to the win through the Λύση button.
const { chromium } = require('playwright');
const { execFileSync } = require('child_process');
const path = require('path');
const DIR = __dirname;
const N = parseInt(process.argv[2] || '6000', 10);
(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 390, height: 844 } });
  const errs = []; page.on('pageerror', e => errs.push(String(e))); page.on('console', m => { if (m.type() === 'error') errs.push(m.text()); });
  await page.goto('file://' + path.join(DIR, 'play_tower.html'));
  await page.waitForFunction(() => window.__game);
  const way = await page.evaluate(() => window.__game.way());
  let seed = 4242; const rnd = () => (seed = (seed * 1103515245 + 12345) % 2147483648) / 2147483648;
  const cases = [];
  for (let c = 0; c < N; c++) {
    let m = '';
    if (c % 2) m = way.slice(0, Math.floor(rnd() * way.length));      // half of them leave the way somewhere
    const len = 1 + Math.floor(rnd() * 70);
    for (let k = 0; k < len; k++) m += 'RLDU'[Math.floor(rnd() * 4)];
    cases.push(m);
  }
  for (let k = 0; k <= way.length; k++) cases.push(way.slice(0, k));
  const js = await page.evaluate(cs => cs.map(m => window.__game.simulate(m)), cases);
  const py = JSON.parse(execFileSync('python3', ['-I', path.join(DIR, 'tower_sig.py')], { input: JSON.stringify(cases), maxBuffer: 1 << 28 }).toString());
  let mism = 0; const examples = [];
  cases.forEach((c, k) => { if (js[k] !== py.sigs[k]) { mism++; if (examples.length < 5) examples.push([c, js[k], py.sigs[k]]); } });
  const jsStats = await page.evaluate(() => window.__game.stats());
  const wins = js[cases.length - 1] === 'win ' + (way.length - 1);
  // the solution played through the button, to its end
  await page.click('#solve');
  await page.waitForFunction(() => !document.getElementById('msg').hidden, null, { timeout: 240000 });
  const msg = await page.locator('#msg').innerText();
  console.log(JSON.stringify({ cases: cases.length, mismatches: mism, examples, solutionWins: wins, wayMatches: way === py.way,
    states: [jsStats.states, py.states], dead: [jsStats.dead, py.dead], buttonEnd: msg.replace(/\s+/g, ' '), pageErrors: errs }, null, 1));
  await browser.close();
})();
