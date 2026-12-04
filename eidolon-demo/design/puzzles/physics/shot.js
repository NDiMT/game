// phone-size screenshots: the proof board halfway through its solution (shot_<idea>.png), and review frames
const { chromium } = require('playwright');
const path = require('path');
const KEY = { U: 'ArrowUp', R: 'ArrowRight', D: 'ArrowDown', L: 'ArrowLeft' };
(async () => {
  const browser = await chromium.launch();
  for (const game of ['bronze', 'chisel']) {
    const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
    const page = await ctx.newPage();
    await page.goto('file://' + path.join(__dirname, `play_${game}.html`));
    await page.waitForFunction(() => window.__game && document.fonts.ready);
    await page.waitForTimeout(400);
    const n = await page.evaluate(() => window.__game.boards.length);
    for (let i = 0; i < n; i++) {      // each board at its start, for review
      await page.evaluate(i => window.__game.load(i), i); await page.waitForTimeout(150);
      await page.locator('#stage').screenshot({ path: path.join(__dirname, 'review', `${game}_${i + 1}_start.png`) });
    }
    const last = n - 1, way = await page.evaluate(i => window.__game.ways[i], last), half = Math.floor(way.length / 2);
    await page.evaluate(i => window.__game.load(i), last); await page.waitForTimeout(150);
    for (const d of way.slice(0, half)) {
      await page.keyboard.press(KEY[d]); await page.waitForTimeout(60);
      await page.waitForFunction(() => !window.__game.busy(), null, { timeout: 5000 });
    }
    await page.waitForTimeout(200);
    await page.screenshot({ path: path.join(__dirname, `shot_${game}.png`) });
    console.log(game, 'stats:', await page.locator('#stats').innerText());
    // a frame in the middle of the next move's effect, for review
    await page.keyboard.press(KEY[way[half]]); await page.waitForTimeout(game === 'bronze' ? 420 : 300);
    await page.locator('#stage').screenshot({ path: path.join(__dirname, 'review', `${game}_mid_effect.png`) });
    await page.waitForFunction(() => !window.__game.busy(), null, { timeout: 5000 });
    // a lost state on the chisel's second board, for review: strike the 4 beside her
    if (game === 'chisel') {
      await page.evaluate(() => window.__game.load(1)); await page.waitForTimeout(100);
      for (const d of "L") { await page.keyboard.press(KEY[d]); await page.waitForFunction(() => !window.__game.busy()); }
      await page.waitForTimeout(150);
      await page.screenshot({ path: path.join(__dirname, 'review', 'chisel_lost.png') });
      console.log('lost stats:', await page.locator('#stats').innerText());
    }
    await ctx.close();
  }
  await browser.close();
})();
