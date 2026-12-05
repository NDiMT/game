// node check_tower.js : random move strings through play_tower.html's simulate against tower_trial.py (tsig.py), the
// solution played to the win through the page's moves and its Λύση button, and the two phone screenshots
const { chromium } = require('playwright');
const { spawnSync } = require('child_process');
const path = require('path');
const url = 'file://' + path.resolve(__dirname, 'play_tower.html');
function rnd(seed) { let s = seed >>> 0; return () => ((s = (s * 1664525 + 1013904223) >>> 0) / 2 ** 32); }
(async () => {
  const browser = await chromium.launch();
  const ctx = await browser.newContext({ reducedMotion: 'reduce' });
  const page = await ctx.newPage(); const errors = [];
  page.on('pageerror', e => errors.push(String(e)));
  page.on('console', m => { if (m.type() === 'error' && !/fonts|ERR_/.test(m.text())) errors.push(m.text()); });
  await page.goto(url, { waitUntil: 'domcontentloaded' }); await page.waitForFunction(() => window.__game && window.__ui);
  const way = await page.evaluate(() => window.__game.way());
  // the cases: random strings (biased along the way, so they reach the upper tiers), and every prefix of the way
  const R = rnd(4122026), cases = [];
  for (let n = 0; n < 5200; n++) {
    let m = '';
    if (n % 2) { const k = Math.floor(R() * way.length); m = way.slice(0, k); }
    const len = 1 + Math.floor(R() * 40);
    for (let i = 0; i < len; i++) m += 'UDLR'[Math.floor(R() * 4)];
    cases.push(m);
  }
  for (let k = 1; k <= way.length; k++) cases.push(way.slice(0, k));
  const js = await page.evaluate(cs => cs.map(m => window.__game.simulate(m)), cases);
  const py = JSON.parse(spawnSync('python3', ['-I', path.join(__dirname, 'tsig.py')], { input: JSON.stringify(cases), maxBuffer: 1 << 26 }).stdout.toString());
  let bad = 0, wins = 0, tiers = new Set();
  cases.forEach((c, n) => { if (js[n] !== py[n]) { if (bad < 5) console.log('MISMATCH', c, js[n], py[n]); bad++; } if (js[n].startsWith('win')) wins++; });
  console.log(`tower: ${cases.length} cases, ${bad} mismatches, ${wins} end in the gate`);
  console.log('simulate(way):', await page.evaluate(w => window.__game.simulate(w), way), `(${way.length} swipes)`);
  for (const d of way) { await page.evaluate(d => window.__ui.move(d), d); await page.waitForFunction(() => !window.__ui.busy(), null, { timeout: 10000 }); }
  let card = await page.evaluate(() => { const m = document.getElementById('msg'); return m.hidden ? '' : m.textContent; });
  console.log('the way through the page\'s moves:', /Πέρασε στο φως/.test(card) ? 'win card shown' : 'NO WIN ' + card);
  await page.click('#msg button'); await page.click('#solve');
  await page.waitForFunction(() => !document.getElementById('msg').hidden, null, { timeout: 120000 });
  card = await page.textContent('#msg'); console.log('Λύση button:', /Πέρασε στο φως/.test(card) ? 'win card shown' : 'NO WIN');
  console.log('page errors:', errors.length ? errors : 'none');
  // the phone shots
  const ph = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const p2 = await ph.newPage(); await p2.goto(url, { waitUntil: 'domcontentloaded' }); await p2.waitForFunction(() => window.__ui);
  await p2.evaluate(() => document.fonts && document.fonts.ready);
  const go = async (moves) => { for (const d of moves) { await p2.evaluate(d => window.__ui.move(d), d); await p2.waitForFunction(() => !window.__ui.busy(), null, { timeout: 20000 }); } };
  const atWhole = +(process.argv[2] || 23), atMoment = +(process.argv[3] || 12), momentMs = +(process.argv[4] || 700);
  await go(way.slice(0, atMoment)); await p2.waitForTimeout(1600);
  await p2.evaluate(d => { window.__ui.move(d); }, way[atMoment]);      // the call, caught in flight
  await p2.waitForTimeout(momentMs);
  await p2.screenshot({ path: path.join(__dirname, 'shot_tower_moment.png') });
  await p2.waitForFunction(() => !window.__ui.busy(), null, { timeout: 20000 });
  await go(way.slice(atMoment + 1, atWhole));
  await p2.evaluate(() => window.__ui.whole(true)); await p2.waitForTimeout(2300);
  const sw = await p2.evaluate(() => document.documentElement.scrollWidth);
  await p2.screenshot({ path: path.join(__dirname, 'shot_tower_whole.png') });
  console.log(`shots: the moment at swipe ${atMoment + 1} (${way[atMoment]}), the whole after ${atWhole}; scrollWidth ${sw}`);
  await browser.close();
})();
