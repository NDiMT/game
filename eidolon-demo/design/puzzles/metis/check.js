const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
(async () => {
  const cases = JSON.parse(fs.readFileSync(path.join(__dirname, 'cases.json')));
  const browser = await chromium.launch();
  for (const tid of Object.keys(cases)) {
    const page = await browser.newPage();
    const errs = []; page.on('pageerror', e => errs.push(String(e)));
    await page.goto('file://' + path.join(__dirname, 'play_' + tid + '.html'));
    await page.waitForFunction(() => window.__tower);
    const res = await page.evaluate(cs => cs.map(([s, want]) => { const got = window.__tower.simulate(s); return got === want ? null : [s, want, got]; }).filter(Boolean), cases[tid]);
    console.log(tid, cases[tid].length, 'cases,', res.length, 'mismatches', errs.length ? 'ERRORS ' + errs.join(' | ') : '');
    res.slice(0, 3).forEach(r => console.log('   ', r));
    await page.close();
  }
  await browser.close();
})();
