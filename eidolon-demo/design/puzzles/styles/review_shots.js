// review frames: node review_shots.js <page> <out.png> <board index> <moves> [ms into the last move]
const { chromium } = require('playwright'); const path = require('path');
const [pg, out, bi, moves, partial] = process.argv.slice(2);
const KEY = { U: 'ArrowUp', R: 'ArrowRight', D: 'ArrowDown', L: 'ArrowLeft' };
(async () => {
  const br = await chromium.launch(); const ctx = await br.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const page = await ctx.newPage(); await page.route(/fonts\./, r => r.abort());
  await page.goto('file://' + path.resolve(pg), { waitUntil: 'domcontentloaded' }); await page.waitForFunction(() => window.__game);
  await page.click('#board-' + (+bi + 1));
  const ms = moves || '';
  for (let i = 0; i < ms.length; i++) {
    await page.keyboard.press(KEY[ms[i]]);
    if (i === ms.length - 1 && partial) { await page.waitForTimeout(+partial); break; }
    await page.waitForTimeout(40); await page.waitForFunction(() => !__game.busy());
  }
  if (!partial) await page.waitForTimeout(300);
  const box = await page.locator('#stage').boundingBox();
  await page.screenshot({ path: out, clip: { x: box.x, y: box.y, width: box.width, height: box.height + 60 } });
  await br.close();
})();
