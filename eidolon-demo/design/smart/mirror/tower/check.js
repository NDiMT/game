// The tower page against its solver: every case's state after its moves (cases.json, from tower_trial.py cases), then
// the proven solution played through the page's own Λύση button to the win card, and the page's width at 390 px.
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
(async () => {
  const cases = JSON.parse(fs.readFileSync(path.join(__dirname, 'cases.json')));
  const browser = await chromium.launch();
  const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2, reducedMotion: 'reduce' });
  const page = await ctx.newPage();
  const errs = []; page.on('pageerror', e => errs.push(String(e))); page.on('console', m => { if (m.type() === 'error') errs.push(m.text()); });
  await page.goto('file://' + path.join(__dirname, 'play_tower.html'));
  await page.waitForFunction(() => window.__game && window.__view);
  const bad = await page.evaluate(cs => cs.map(([s, want]) => { const got = window.__game.simulate(s); return got === want ? null : [s, want, got]; }).filter(Boolean), cases);
  const wins = cases.filter(c => c[1].startsWith('win')).length;
  console.log('cases', cases.length, '(of them ending in a win:', wins + ')', 'mismatches', bad.length);
  bad.slice(0, 5).forEach(r => console.log('   ', JSON.stringify(r)));
  const way = await page.evaluate(() => window.__game.way());
  console.log('simulate(solution) ->', await page.evaluate(w => window.__game.simulate(w), way));
  await page.click('#solve');
  await page.waitForSelector('.msg:not([hidden]) h2', { timeout: 120000 });
  console.log('played with Λύση ->', (await page.textContent('.msg h2')).trim(), '|', (await page.textContent('#stats')).replace(/\s+/g, ' ').trim());
  console.log('page width at 390:', await page.evaluate(() => document.documentElement.scrollWidth));
  console.log(errs.length ? 'PAGE ERRORS ' + errs.join(' | ') : 'no page errors');
  await browser.close();
})();
