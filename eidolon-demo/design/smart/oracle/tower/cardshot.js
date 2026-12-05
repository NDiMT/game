const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const [n, id, out] = process.argv.slice(2);
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const errs = []; page.on('pageerror', e => errs.push(String(e)));
  await page.goto('file://' + path.join(__dirname, 'play_tower.html'));
  await page.waitForFunction(() => window.__game);
  await page.evaluate(async n => { const g = window.__game; g.speed = 0.02; await g.playSolution(+n); g.speed = 1; }, n);
  await page.evaluate(id => window.__game.read(id), id);
  await page.waitForTimeout(500);
  await page.screenshot({ path: path.join(__dirname, out) });
  console.log(errs.length ? 'ERRORS ' + errs.join(' | ') : 'ok');
  await browser.close();
})();
