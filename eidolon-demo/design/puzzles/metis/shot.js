const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const [tid, upto, out, scale] = process.argv.slice(2);
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 430, height: 1100 }, deviceScaleFactor: +(scale || 1) });
  page.on('pageerror', e => console.log('ERR', String(e)));
  await page.goto('file://' + path.join(__dirname, 'play_' + tid + '.html'));
  await page.waitForFunction(() => window.__tower);
  await page.addStyleTag({ content: '*{transition:none!important}' });
  const way = await page.evaluate(() => window.__tower.way());
  const n = upto === 'whole' ? 0 : +upto;
  if (n) await page.evaluate(s => window.__view.play(s), way.slice(0, n));
  if (upto === 'whole') await page.evaluate(() => { window.__view.whole = true; });
  await page.waitForTimeout(1200);
  const el = await page.$('#stage');
  await el.screenshot({ path: out });
  await browser.close();
})();
