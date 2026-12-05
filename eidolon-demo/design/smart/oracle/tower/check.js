// The page against the solver: every move string of cases.json (tower_trial.py) through window.__game.simulate, the
// solution played to the win through «Λύση», no horizontal scroll at 390 px, and the pictures.
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
(async () => {
  const cases = JSON.parse(fs.readFileSync(path.join(__dirname, 'cases.json')));
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const errs = []; page.on('pageerror', e => errs.push(String(e))); page.on('console', m => { if (m.type() === 'error') errs.push(m.text()); });
  await page.goto('file://' + path.join(__dirname, 'play_tower.html'));
  await page.waitForFunction(() => window.__game);
  const res = await page.evaluate(cs => cs.map(([m, want]) => { const got = window.__game.simulate(m); return got === want ? null : [m, want, got]; }).filter(Boolean), cases);
  console.log(`cases ${cases.length} (${cases.filter(c => c[1] === 'win').length} reach the top): ${res.length} mismatches`);
  res.slice(0, 3).forEach(r => console.log('  ', JSON.stringify(r)));
  const sw = await page.evaluate(() => document.documentElement.scrollWidth);
  console.log(`page width at 390 px: ${sw} (no horizontal scroll: ${sw <= 390})`);
  await page.screenshot({ path: path.join(__dirname, 'shot_follow.png') });
  await page.evaluate(() => { window.__game.whole = true; });
  await page.waitForTimeout(900);
  await page.screenshot({ path: path.join(__dirname, 'shot_whole.png') });
  // the solution through «Λύση», to the win
  const st = await page.evaluate(async () => { const g = window.__game; g.whole = false; g.speed = 0.03; await g.playSolution(); await new Promise(r => setTimeout(r, 300)); return g.state(); });
  console.log(`solution played: locked floors ${st.locked.join(',')}, won ${st.won}, looks seen ${st.looked.join(',')}`);
  // the frame: the whole view, mid-solution (after the 2nd floor's goddess named and back on the 1st floor)
  await page.evaluate(async () => { const g = window.__game; g.reset(); g.speed = 0.02; const w = g.way, cut = w.indexOf('W', w.indexOf('W', w.indexOf('W', w.indexOf('W') + 1) + 1) + 1) + 1;
    for (const a of w.slice(0, cut)) { if (a === 'W') continue; await g.play(a); } });
  console.log(errs.length ? 'PAGE ERRORS ' + errs.join(' | ') : 'no page errors');
  await browser.close();
})();
