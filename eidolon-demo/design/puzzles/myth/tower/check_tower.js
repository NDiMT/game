// The page's rules against the solver's: random move strings through __game.simulate, the same strings through
// tower_trial.py (python3 tower_trial.py sig <file>), compared; the dead-end call against the solver's dead states;
// the solution played to the win through simulate and through the Λύση button.
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path'), { execFileSync } = require('child_process');
const DIR = __dirname;
function rnd(seed) { let s = seed >>> 0; return () => { s = (s * 1664525 + 1013904223) >>> 0; return s / 2 ** 32; }; }
(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 390, height: 844 } });
  const errs = []; page.on('pageerror', e => errs.push(String(e)));
  await page.goto('file://' + path.join(DIR, 'play_tower.html')); await page.waitForTimeout(300);
  const way = await page.evaluate(() => window.__game.way);
  const R = rnd(4122026), cases = [];
  for (let k = 0; k < 3000; k++) { const n = 5 + Math.floor(R() * 90); let m = ''; for (let j = 0; j < n; j++) m += 'UDLR'[Math.floor(R() * 4)]; cases.push(m); }
  for (let k = 0; k < 3000; k++) { const cut = Math.floor(R() * (way.length + 1)), n = Math.floor(R() * 40); let m = way.slice(0, cut); for (let j = 0; j < n; j++) m += 'UDLR'[Math.floor(R() * 4)]; cases.push(m); }
  const sigs = await page.evaluate(cs => cs.map(m => window.__game.simulate(m)), cases);
  const dead = await page.evaluate(cs => cs.map(m => window.__game.dead(m)), cases);
  fs.writeFileSync(path.join(DIR, 'cases.json'), JSON.stringify(cases));
  const mine = JSON.parse(execFileSync('python3', [path.join(DIR, 'tower_trial.py'), 'sig', path.join(DIR, 'cases.json')], { cwd: DIR, maxBuffer: 1 << 26 }).toString());
  const minedead = JSON.parse(execFileSync('python3', [path.join(DIR, 'tower_trial.py'), 'dead', path.join(DIR, 'cases.json')], { cwd: DIR, maxBuffer: 1 << 26 }).toString());
  let bad = 0, badDead = 0, wins = 0, nd = 0; const ex = [];
  cases.forEach((m, i) => { if (sigs[i] !== mine[i]) { bad++; if (ex.length < 3) ex.push([m, sigs[i], mine[i]]); } if (dead[i] !== minedead[i]) badDead++; if (sigs[i].startsWith('win')) wins++; if (minedead[i]) nd++; });
  console.log(`move strings: ${cases.length}, mismatches: ${bad}`, ex);
  console.log(`dead-end call: ${cases.length} strings (${nd} end dead by the solver), disagreements: ${badDead}; strings that win: ${wins}`);
  console.log(`simulate(the way, ${way.length} swipes) = ${await page.evaluate(w => window.__game.simulate(w), way)}`);
  await page.click('#solve');
  await page.waitForSelector('#msg:not([hidden]) h2', { timeout: 180000 });
  console.log(`played with the Λύση button -> "${await page.$eval('#msg h2', e => e.textContent)}" (${await page.$eval('#stats', e => e.textContent)})`);
  console.log('page errors:', errs.length, errs.slice(0, 3));
  await browser.close();
  fs.unlinkSync(path.join(DIR, 'cases.json'));
})();
