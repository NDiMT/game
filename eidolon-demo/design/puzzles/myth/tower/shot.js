// pictures of the sanctuary at phone size (scratch): node shot.js <out.png> <moves> [whole] [crop]
const { chromium } = require('playwright'); const path = require('path');
(async () => {
  const [out, moves, whole, crop] = process.argv.slice(2);
  const browser = await chromium.launch();
  const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const page = await ctx.newPage(); const errs = []; page.on('pageerror', e => errs.push(String(e)));
  await page.goto('file://' + path.join(__dirname, 'play_tower.html')); await page.waitForTimeout(400);
  await page.evaluate(([m, w]) => { window.__game.jump(m || ''); window.__game.whole(w === '1'); window.__game.snap(); }, [moves, whole]);
  await page.waitForTimeout(900);
  if (crop === '1') await (await page.$('#stage')).screenshot({ path: out }); else await page.screenshot({ path: out });
  console.log('errors', errs);
  await browser.close();
})();
