// node shot.js <board 0-2> <out.png> [w h scale]: the page at a board's start
const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const [ti, out, w, h, sc] = process.argv.slice(2);
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: +(w || 390), height: +(h || 844) }, deviceScaleFactor: +(sc || 2) });
  const errs = []; page.on('pageerror', e => errs.push(String(e)));
  await page.goto('file://' + path.join(__dirname, 'play_oracle.html'));
  await page.waitForFunction(() => window.__game);
  await page.evaluate(t => window.__game.load(t), +ti);
  await page.waitForTimeout(600);
  await page.screenshot({ path: out });
  console.log(errs.length ? 'ERRORS ' + errs.join(' | ') : 'ok');
  await browser.close();
})();
