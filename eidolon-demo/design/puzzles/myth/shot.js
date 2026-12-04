// a phone-size picture of a board after some moves (via __game.jump), the viewport only (scratch)
const { chromium } = require('playwright');
(async () => {
  const [pg, i, moves, out, crop] = process.argv.slice(2);
  const browser = await chromium.launch();
  const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const page = await ctx.newPage();
  const errs = []; page.on('pageerror', e => errs.push(String(e)));
  await page.goto('file://' + require('path').resolve(pg));
  await page.waitForTimeout(500);
  await page.evaluate(([i, m]) => window.__game.jump(+i, m), [i, moves || '']);
  await page.waitForTimeout(700);
  if (crop) { const el = await page.$('#stage'); await el.screenshot({ path: out }); }
  else await page.screenshot({ path: out });
  console.log('errors', errs);
  await browser.close();
})();
