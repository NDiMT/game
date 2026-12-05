// check the tower page against the Python solver: node check_tower.js cases.json
const { chromium } = require('playwright'); const fs = require('fs'), path = require('path');
const data = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
const KEY = { U: 'ArrowUp', R: 'ArrowRight', D: 'ArrowDown', L: 'ArrowLeft' };
(async () => {
  const br = await chromium.launch(); const ctx = await br.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const page = await ctx.newPage(); const errors = [], failed = [];
  page.on('pageerror', e => errors.push(e.message)); page.on('requestfailed', r => failed.push(r.url()));
  page.on('console', m => { if (m.type() === 'error' && !/^Failed to load resource/.test(m.text())) errors.push(m.text()); });
  await page.route(/fonts\.(googleapis|gstatic)\.com/, r => r.abort());
  await page.goto('file://' + path.resolve('play_tower.html'), { waitUntil: 'domcontentloaded' }); await page.waitForFunction(() => window.__game);
  const same = await page.evaluate(([w, f]) => __game.way() === w && JSON.stringify(__game.floors()) === JSON.stringify(f), [data.way, data.floors]);
  const got = await page.evaluate(cs => cs.map(c => __game.simulate(c.m)), data.cases);
  const dead = await page.evaluate(cs => cs.map(c => __game.dead(c.m)), data.cases);
  let bad = 0, badDead = 0, wins = 0, deads = 0; const first = [];
  data.cases.forEach((c, i) => { if (got[i] !== c.want) { bad++; if (first.length < 3) first.push({ m: c.m, want: c.want, got: got[i] }); } if (dead[i] !== c.dead) badDead++; if (/^win/.test(c.want)) wins++; if (c.dead) deads++; });
  const simWin = await page.evaluate(w => __game.simulate(w), data.way);
  // the solution played through the page itself (Λύση), to the win card
  await page.click('#solve'); let playedWin = false;
  try { await page.waitForFunction(() => !document.getElementById('msg').hidden && /Πέρασε στο φως/.test(document.getElementById('msg').textContent), null, { timeout: 120000 }); playedWin = true; } catch (e) {}
  const moves = await page.evaluate(() => document.getElementById('stats').textContent);
  console.log(JSON.stringify({ sameTowerAsSolver: same, cases: data.cases.length, mismatches: bad, firstMismatches: first, deadFlagMismatches: badDead,
    casesThatWin: wins, casesDead: deads, solutionBySimulate: simWin, solutionPlayedThroughLysi: playedWin, statsAtEnd: moves,
    noHorizontalScroll: await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth), errors, failedRequestsOtherThanFonts: failed.filter(u => !/fonts\./.test(u)) }, null, 1));
  await br.close();
})();
