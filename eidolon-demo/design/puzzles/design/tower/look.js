// review pictures: node look.js <out.png> <n swipes of the way> [whole]
const { chromium } = require('playwright'); const path = require('path');
(async () => {
  const [out, n, whole] = process.argv.slice(2);
  const browser = await chromium.launch(); const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const page = await ctx.newPage(); const errs = [];
  page.on('pageerror', e => errs.push(String(e)));
  await page.goto('file://' + path.join(__dirname, 'play_tower.html'));
  await page.waitForFunction(() => window.__game && window.__ui);
  const way = await page.evaluate(() => window.__game.way);
  const KEY = { U: 'ArrowUp', R: 'ArrowRight', D: 'ArrowDown', L: 'ArrowLeft' };
  await page.evaluate(() => window.__ui.slow(0.05));
  for (const d of (/^\d+$/.test(n) ? way.slice(0, +n) : n)) { await page.keyboard.press(KEY[d]); await page.waitForFunction(() => !window.__ui.busy() || !document.getElementById('msg').hidden); }
  await page.evaluate(() => window.__ui.slow(1));
  if (whole) { await page.evaluate(() => window.__ui.whole(true)); }
  await page.waitForTimeout(900);
  await page.screenshot({ path: out });
  console.log('errors', errs, 'note', await page.evaluate(() => window.__ui.note()));
  await browser.close();
})();
