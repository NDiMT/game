// review pictures: node shots.js <page> <out-prefix> "<board>:<moves>" ...
const { chromium } = require('playwright'); const path = require('path');
(async () => {
  const [pg, pre, ...specs] = process.argv.slice(2);
  const browser = await chromium.launch(); const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const page = await ctx.newPage(); page.on('pageerror', e => console.log('ERR', String(e)));
  await page.goto('file://' + path.resolve(pg), { waitUntil: 'domcontentloaded' }); await page.waitForFunction(() => window.__ui);
  const KEY = { U: 'ArrowUp', R: 'ArrowRight', D: 'ArrowDown', L: 'ArrowLeft' };
  for (const sp of specs) {
    const [b, mv] = sp.split(':');
    await page.waitForFunction(() => !window.__ui.busy()); await page.evaluate(i => window.__ui.pick(i), +b);
    for (const d of mv || '') { await page.keyboard.press(KEY[d]); await page.waitForFunction(() => !window.__ui.busy()); }
    await page.waitForTimeout(100);
    const el = await page.$('#stage'); await el.screenshot({ path: `${pre}_${b}_${mv || 'start'}.png` });
  }
  await browser.close();
})();
