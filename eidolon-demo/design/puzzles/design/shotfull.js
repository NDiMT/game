// a full phone-size picture of the page after some moves: node shotfull.js <page> <out.png> <board> <moves>
const { chromium } = require('playwright'); const path = require('path');
(async () => {
  const [pg, out, b, mv] = process.argv.slice(2);
  const browser = await chromium.launch(); const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const page = await ctx.newPage();
  await page.goto('file://' + path.resolve(pg), { waitUntil: 'domcontentloaded' }); await page.waitForFunction(() => window.__ui);
  await page.evaluate(i => window.__ui.pick(i), +b);
  const KEY = { U: 'ArrowUp', R: 'ArrowRight', D: 'ArrowDown', L: 'ArrowLeft' };
  for (const d of mv || '') { await page.keyboard.press(KEY[d]); await page.waitForFunction(() => !window.__ui.busy()); }
  await page.waitForTimeout(100); await page.screenshot({ path: out }); await browser.close();
})();
