// node check.js <page.html> <quarry|ages> <cases per board> <screenshot.png>
// Random move strings through the page's window.__game.simulate against the Python solver (sig.py), every board's
// solution played through the page's own controls to the win card, and a phone screenshot of the proof board halfway.
const { chromium } = require('playwright');
const { spawnSync } = require('child_process');
const path = require('path');
const [page_, game, perBoard, shot, shotAt] = process.argv.slice(2);
const url = 'file://' + path.resolve(page_);
const SIG = path.join(__dirname, 'sig.py');

function rnd(seed) { let s = seed >>> 0; return () => ((s = (s * 1664525 + 1013904223) >>> 0) / 2 ** 32); }

(async () => {
  const browser = await chromium.launch();
  const ctx = await browser.newContext({ reducedMotion: 'reduce' });
  const page = await ctx.newPage();
  const errors = [];
  page.on('pageerror', e => errors.push(String(e)));
  page.on('console', m => { if (m.type() === 'error' && !/fonts|ERR_/.test(m.text())) errors.push(m.text()); });
  await page.goto(url, { waitUntil: 'domcontentloaded' });
  await page.waitForFunction(() => window.__game && window.__ui);
  const boards = await page.evaluate(() => window.__game.boards);
  const ways = await page.evaluate(() => window.__game.boards.map((b, i) => window.__game.way(i)));
  // the cases: random strings, and every prefix of every solution
  const R = rnd(20261204), cases = [];
  boards.forEach((_, i) => {
    for (let n = 0; n < +perBoard; n++) {
      const len = 1 + Math.floor(R() * 45); let m = '';
      for (let k = 0; k < len; k++) m += 'UDLR'[Math.floor(R() * 4)];
      cases.push([i, m]);
    }
    for (let k = 1; k <= ways[i].length; k++) cases.push([i, ways[i].slice(0, k)]);
  });
  const js = await page.evaluate(cs => cs.map(([i, m]) => window.__game.simulate(i, m)), cases);
  const py = JSON.parse(spawnSync('python3', ['-I', SIG], { input: JSON.stringify({ game, cases }), maxBuffer: 1 << 26 }).stdout.toString());
  let bad = 0; const wins = { js: 0 };
  cases.forEach((c, n) => { if (js[n] !== py[n]) { if (bad < 5) console.log('MISMATCH', c, js[n], py[n]); bad++; } if (js[n].startsWith('win')) wins.js++; });
  console.log(`${game}: ${cases.length} cases, ${bad} mismatches, ${wins.js} of them end in the gate`);
  // each solution, by simulate and through the page's own controls (reduced motion) to the win card
  for (let i = 0; i < boards.length; i++) {
    const s = await page.evaluate(([i, w]) => window.__game.simulate(i, w), [i, ways[i]]);
    await page.evaluate(i => window.__ui.load(i), i);
    for (const d of ways[i]) {
      await page.evaluate(d => window.__ui.move(d), d);
      await page.waitForFunction(() => !window.__ui.busy(), null, { timeout: 10000 });
    }
    const card = await page.evaluate(() => { const m = document.getElementById('msg'); return m.hidden ? '' : m.textContent; });
    console.log(`  board ${i + 1} «${boards[i]}»: ${ways[i].length} swipes, simulate: ${s}, played: ${/Πέρασε στο φως/.test(card) ? 'win card shown' : 'NO WIN: ' + card}`);
  }
  console.log('page errors:', errors.length ? errors : 'none');
  // the phone shot: the proof board halfway through its solution
  const ph = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2, reducedMotion: 'reduce' });
  const p2 = await ph.newPage();
  await p2.goto(url, { waitUntil: 'domcontentloaded' });
  await p2.waitForFunction(() => window.__game && window.__ui);
  await p2.evaluate(() => document.fonts && document.fonts.ready);
  const last = boards.length - 1, half = ways[last].slice(0, shotAt ? +shotAt : Math.floor(ways[last].length / 2));
  await p2.evaluate(i => window.__ui.load(i), last);
  for (const d of half) { await p2.evaluate(d => window.__ui.move(d), d); await p2.waitForFunction(() => !window.__ui.busy(), null, { timeout: 10000 }); }
  await p2.waitForTimeout(2400);
  const sw = await p2.evaluate(() => document.documentElement.scrollWidth);
  await p2.screenshot({ path: shot });
  console.log(`screenshot ${shot}: board «${boards[last]}» after ${half.length} of ${ways[last].length} swipes (${half}); page width 390, scrollWidth ${sw}`);
  await browser.close();
})();
