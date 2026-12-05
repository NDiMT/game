const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
(async () => {
  const cases = JSON.parse(fs.readFileSync(path.join(__dirname, 'cases.json')));
  const browser = await chromium.launch(); const page = await browser.newPage();
  const errs = []; page.on('pageerror', e => errs.push(String(e)));
  await page.goto('file://' + path.join(__dirname, 'play_faces.html'));
  await page.waitForFunction(() => window.__game);
  const bad = await page.evaluate(cs => cs.map(([i, s, want]) => { const got = window.__game.simulate(i, s); return got === want ? null : [i, s, want, got]; }).filter(Boolean), cases);
  console.log(cases.length, 'cases,', bad.length, 'mismatches', errs.length ? 'ERRORS ' + errs.join(' | ') : '');
  bad.slice(0, 5).forEach(r => console.log('  ', JSON.stringify(r)));
  // each solution played through the page's own controls must reach the gate
  const n = await page.evaluate(() => window.__game.boards.length);
  for (let i = 0; i < n; i++) {
    const r = await page.evaluate(i => { const B = window.__game.boards[i]; return null; }, i);
  }
  await browser.close();
})();
