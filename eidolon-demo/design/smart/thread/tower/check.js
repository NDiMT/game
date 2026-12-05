// the page's rules against the solver's on every case in cases.json; the solution played to the win in the page; random
// strings played with the page's animations; no horizontal scroll; the pictures: node check.js
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
(async () => {
  const cases = JSON.parse(fs.readFileSync(path.join(__dirname, 'cases.json')));
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const errs = []; page.on('pageerror', e => errs.push(String(e))); page.on('console', m => { if (m.type() === 'error') errs.push(m.text()); });
  await page.goto('file://' + path.join(__dirname, 'play_tower.html'));
  await page.waitForFunction(() => window.__game && window.__view);
  const bad = await page.evaluate(cs => cs.map(([s, want]) => { const got = window.__game.simulate(0, s); return got === want ? null : [s, want, got]; }).filter(Boolean), cases);
  console.log('rules:', cases.length, 'move strings,', bad.length, 'mismatches'); bad.slice(0, 3).forEach(r => console.log('   ', r));
  // the solution, played as a player would (animated, fast)
  const way = await page.evaluate(() => window.__game.way());
  await page.evaluate(s => window.__view.play(s, 0.03), way);
  await page.waitForTimeout(500);
  const won = await page.evaluate(() => window.__view.won()), card = await page.evaluate(() => document.getElementById('msg').innerText.replace(/\s+/g, ' ').trim());
  console.log('the solution,', way.length, 'moves, played in the page:', won ? 'WIN' : 'NO WIN', '|', card);
  // random strings with the animations: the page's state after each must be the rules'
  let n = 0, apart = 0;
  for (const [s, want] of cases.slice(0, 160)) {
    if (/^(win|caught|fell)/.test(want)) continue;
    await page.evaluate(() => window.__view.reset());
    const str = s.slice(0, 40);
    await page.evaluate(x => window.__view.play(x, 0.01), str);
    const got = await page.evaluate(() => window.__view.state()), w2 = await page.evaluate(x => window.__game.simulate(0, x), str);
    n++; if (got !== w2) { apart++; if (apart < 4) console.log('   UI', str, w2, got); }
  }
  console.log('played in the page with its animations:', n, 'strings,', apart, 'apart from the rules');
  const sw = await page.evaluate(() => [document.documentElement.scrollWidth, window.innerWidth]);
  console.log('page width', sw[0], 'viewport', sw[1], sw[0] > sw[1] ? 'HORIZONTAL SCROLL' : 'no horizontal scroll');
  // the pictures: the whole tower at its start; the stage alone, whole view, mid-solution
  await page.evaluate(() => window.__view.reset());
  await page.evaluate(() => { window.__view.whole = true; });
  await page.waitForTimeout(1200);
  await page.screenshot({ path: path.join(__dirname, 'shot_whole.png') });
  await page.evaluate(s => window.__view.play(s, 0.02), way.slice(0, 15));
  await page.waitForTimeout(1500);
  await (await page.$('#stage')).screenshot({ path: path.join(__dirname, 'frame.png') });
  console.log(errs.length ? 'PAGE ERRORS ' + errs.join(' | ') : 'no page errors');
  await browser.close();
})();
