// a cross-floor effect as it happens (scratch): node moment.js <out.png> <moves before> <the move> <ms after>
const { chromium } = require('playwright'); const path = require('path');
(async () => {
  const [out, before, mv, ms] = process.argv.slice(2);
  const browser = await chromium.launch();
  const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const page = await ctx.newPage(); const errs = []; page.on('pageerror', e => errs.push(String(e)));
  await page.goto('file://' + path.join(__dirname, 'play_tower.html')); await page.waitForTimeout(400);
  await page.evaluate(m => { window.__game.jump(m); window.__game.snap(); }, before);
  await page.waitForTimeout(500);
  const K = { U: 'ArrowUp', D: 'ArrowDown', L: 'ArrowLeft', R: 'ArrowRight' };
  await page.keyboard.press(K[mv]); await page.waitForTimeout(+ms);
  await page.screenshot({ path: out });
  console.log('errors', errs, 'news:', await page.$eval('#news', e => e.textContent));
  await browser.close();
})();
