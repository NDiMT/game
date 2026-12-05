// Checks play_tower.html against the solver (tower_trial.py): random move strings through window.__game.simulate
// compared with `tower_trial.py --sigs`; the page's own count of states and dead states; the solution played to the
// gate by the page's Λύση button; and the two phone screenshots (390x844 at scale 2):
//   shot_tower_whole.png   the whole tower ("Όλος ο πύργος"), partway through the way
//   shot_tower_moment.png  a cross-floor effect as it happens: the beacon sent up from tier II climbing to tier III
// usage: node check_tower.js [cases=6000]
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path'), { execFileSync } = require('child_process');
const HERE = __dirname, PAGE = path.join(HERE, 'play_tower.html');
(async () => {
  const nCases = +(process.argv[2] || 6000);
  const browser = await chromium.launch();
  const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const page = await ctx.newPage();
  const errors = [];
  page.on('pageerror', e => errors.push(String(e)));
  page.on('console', m => { if (m.type() === 'error' && !/fonts\.g/.test(m.text()) && !/ERR_/.test(m.text())) errors.push(m.text()); });
  await page.goto('file://' + PAGE, { waitUntil: 'domcontentloaded' });
  await page.waitForFunction(() => window.__game && window.__ui);
  const way = await page.evaluate(() => window.__game.way);

  // random move strings; a third start with a part of the way so they reach the deeper floors
  let seed = 20261204; const rnd = () => (seed = (seed * 1103515245 + 12345) % 2147483648) / 2147483648;
  const cases = [];
  for (let c = 0; c < nCases; c++) {
    const len = 1 + Math.floor(rnd() * 60);
    let m = rnd() < 0.4 ? way.slice(0, Math.floor(rnd() * way.length)) : '';
    while (m.length < len) m += 'URDL'[Math.floor(rnd() * 4)];
    cases.push(m);
  }
  cases.push(way);
  const js = await page.evaluate(cs => cs.map(m => window.__game.simulate(m)), cases);
  const tmp = path.join(HERE, '.cases.json');
  fs.writeFileSync(tmp, JSON.stringify(cases));
  const py = JSON.parse(execFileSync('python3', ['-I', path.join(HERE, 'tower_trial.py'), '--sigs', tmp], { maxBuffer: 1 << 26 }).toString());
  fs.unlinkSync(tmp);
  let mism = 0; const kinds = {}, floorsReached = new Set();
  js.forEach((s, k) => {
    const kd = /^(win|drown) /.test(s) ? s.split(' ')[0] : 'state'; kinds[kd] = (kinds[kd] || 0) + 1;
    if (kd === 'state') floorsReached.add(s.split(' ')[0]);
    if (s !== py[k]) { if (mism < 5) console.log('MISMATCH', JSON.stringify(cases[k]), 'page:', s, 'solver:', py[k]); mism++; }
  });
  console.log(`random move strings: ${cases.length}, mismatches: ${mism}, endings: ${JSON.stringify(kinds)}, distinct end places: ${floorsReached.size}`);
  const [states, dead] = await page.evaluate(() => window.__game.counts());
  console.log(`page's own survey: ${states} states, ${dead} dead`);
  console.log(`the way (${way.length}): page "${js[js.length - 1]}", solver "${py[py.length - 1]}"`);

  // the solution by the Λύση button, a little faster than a person sees it
  await page.evaluate(() => window.__ui.slow(0.35));
  await page.click('#solve');
  await page.waitForFunction(() => window.__ui.won(), null, { timeout: 180000 });
  await page.waitForFunction(() => !window.__ui.busy());
  console.log(`played by Λύση: won in ${await page.evaluate(() => window.__ui.moves())} moves`);

  const KEY = { U: 'ArrowUp', R: 'ArrowRight', D: 'ArrowDown', L: 'ArrowLeft' };
  async function playTo(n) {      // from the start, the first n swipes of the way by the arrow keys, quickly
    await page.click('#restart');
    await page.evaluate(() => window.__ui.slow(0.05));
    for (const d of way.slice(0, n)) { await page.keyboard.press(KEY[d]); await page.waitForFunction(() => !window.__ui.busy()); }
    await page.evaluate(() => window.__ui.slow(1));
    await page.waitForTimeout(500);
  }
  // the whole tower, after 27 swipes (back up on tier III, the beacon laid across it from below)
  await page.evaluate(() => window.__ui.whole(false));
  await playTo(27);
  await page.evaluate(() => window.__ui.whole(true));
  await page.evaluate(() => document.activeElement && document.activeElement.blur());
  await page.waitForTimeout(900);
  await page.screenshot({ path: path.join(HERE, 'shot_tower_whole.png') });
  console.log(`shot_tower_whole.png: after 27 of ${way.length} swipes; line under the board: "${await page.evaluate(() => document.getElementById('stats').textContent)}"`);
  await page.evaluate(() => window.__ui.whole(false));
  await page.waitForTimeout(600);
  // the moment: swipe 25, the mirror on II turned from beside it: the beacon climbs the shaft to III
  await playTo(24);
  await page.evaluate(() => window.__ui.slow(3));
  await page.evaluate(() => document.activeElement && document.activeElement.blur());
  await page.keyboard.press(KEY[way[24]]);
  await page.waitForTimeout(2300);
  await page.screenshot({ path: path.join(HERE, 'shot_tower_moment.png') });
  console.log(`shot_tower_moment.png: during swipe 25 (${way[24]}); toast "${await page.evaluate(() => window.__ui.toast())}", line "${await page.evaluate(() => window.__ui.note())}"`);
  await page.waitForFunction(() => !window.__ui.busy(), null, { timeout: 30000 });
  const scrollW = await page.evaluate(() => document.documentElement.scrollWidth);
  console.log(`page scrollWidth at 390 px: ${scrollW}`);
  console.log('page errors:', errors.length ? errors : 'none');
  await browser.close();
})().catch(e => { console.error(e); process.exit(1); });
