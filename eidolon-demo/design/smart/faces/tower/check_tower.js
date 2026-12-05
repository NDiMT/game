const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
(async () => {
  const cases = JSON.parse(fs.readFileSync(path.join(__dirname, 'cases_tower.json')));
  const browser = await chromium.launch(); const page = await browser.newPage({ viewport: { width: 390, height: 844 } });
  const errs = []; page.on('pageerror', e => errs.push(String(e)));
  await page.goto('file://' + path.join(__dirname, 'play_tower.html'));
  await page.waitForFunction(() => window.__game && window.__view);
  const bad = await page.evaluate(cs => cs.map(([s, want]) => { const got = window.__game.simulate(s); return got === want ? null : [s, want, got]; }).filter(Boolean), cases);
  console.log(cases.length, 'cases,', bad.length, 'mismatches', errs.length ? 'ERRORS ' + errs.join(' | ') : '');
  bad.slice(0, 5).forEach(r => console.log('  ', JSON.stringify(r)));
  const sw = await page.evaluate(() => document.documentElement.scrollWidth);
  console.log('scrollWidth', sw);
  await page.click('#solve');
  await page.waitForFunction(() => !document.getElementById('msg').hidden, null, { timeout: 180000 });
  console.log('solution:', (await page.evaluate(() => document.getElementById('msg').innerText)).replace(/\n+/g, ' | '));
  console.log(errs.length ? 'ERRORS ' + errs.join(' | ') : 'no page errors');
  await browser.close();
})();
