const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const errs = []; page.on('pageerror', e => errs.push(String(e)));
  await page.goto('file://' + path.join(__dirname, 'play_oracle.html'));
  await page.waitForFunction(() => window.__game);
  const specs = JSON.parse(process.argv[2]);
  let k = 0;
  for (const [ti, i] of specs) {
    await page.evaluate(t => window.__game.load(t), ti);
    await page.evaluate(i => window.__game.read(i), i);
    await page.waitForTimeout(300);
    const el = await page.$('#card');
    await el.screenshot({ path: path.join(__dirname, `card_${ti}_${i}.png`) });
  }
  console.log(errs.length ? 'ERRORS ' + errs.join(' | ') : 'ok');
  await browser.close();
})();
