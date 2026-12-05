// The page against the solver: every case's state after its moves (cases.json, from mirror_trial.py cases), then
// each board's proven solution played through the page's own controls to the win card.
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
(async () => {
  const cases = JSON.parse(fs.readFileSync(path.join(__dirname, 'cases.json')));
  const browser = await chromium.launch();
  const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2, reducedMotion: 'reduce' });
  const page = await ctx.newPage();
  const errs = []; page.on('pageerror', e => errs.push(String(e))); page.on('console', m => { if (m.type() === 'error') errs.push(m.text()); });
  await page.goto('file://' + path.join(__dirname, 'play_mirror.html'));
  await page.waitForFunction(() => window.__game && window.__view);
  const bad = await page.evaluate(cs => cs.map(([i, s, want]) => { const got = window.__game.simulate(i, s); return got === want ? null : [i, s, want, got]; }).filter(Boolean), cases);
  const perBoard = {}; cases.forEach(([i]) => { perBoard[i] = (perBoard[i] || 0) + 1; });
  console.log('cases', cases.length, 'per board', JSON.stringify(perBoard), 'mismatches', bad.length);
  bad.slice(0, 5).forEach(r => console.log('   ', JSON.stringify(r)));
  const n = await page.evaluate(() => window.__game.boards.length);
  for (let i = 0; i < n; i++) {
    await page.click('#board-' + (i + 1));
    const way = await page.evaluate(i => window.__game.way(i), i);
    const sim = await page.evaluate(([i, w]) => window.__game.simulate(i, w), [i, way]);
    await page.click('#solve');
    await page.waitForSelector('.msg:not([hidden]) h2', { timeout: 60000 });
    const card = await page.textContent('.msg h2'), stats = await page.textContent('#stats');
    console.log('board', i + 1, way.length, 'swipes: simulate ->', sim, '| played with Λύση ->', card.trim(), '|', stats.replace(/\s+/g, ' ').trim());
    await page.evaluate(() => { document.getElementById('msg').hidden = true; });
  }
  console.log(errs.length ? 'PAGE ERRORS ' + errs.join(' | ') : 'no page errors');
  await browser.close();
})();
