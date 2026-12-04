const { chromium } = require('playwright'); const path = require('path');
(async () => {
  const browser = await chromium.launch();
  for (const game of ['bronze', 'chisel']) {
    const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2, hasTouch: false });
    const page = await ctx.newPage();
    await page.goto('file://' + path.join(__dirname, `play_${game}.html`)); await page.waitForFunction(() => window.__game);
    const sw = await page.evaluate(() => [document.documentElement.scrollWidth, document.body.scrollWidth]);
    // a swipe down-right on the stage is a step right (board x+1)
    const box = await page.locator('#stage').boundingBox();
    const cx = box.x + box.width / 2, cy = box.y + box.height / 2;
    await page.mouse.move(cx, cy); await page.mouse.down(); await page.mouse.move(cx + 40, cy + 20, { steps: 4 }); await page.mouse.up();
    await page.waitForTimeout(100); await page.waitForFunction(() => !window.__game.busy());
    const st = await page.locator('#stats').innerText();
    // the Λύση button plays board 1 to its win card
    await page.evaluate(() => window.__game.load(0)); await page.click('#solve');
    await page.waitForSelector('#msg:not([hidden])', { timeout: 20000 });
    const card = await page.locator('#msg h2').innerText();
    console.log(game, 'scrollWidth', sw, '| after a swipe ↘:', st, '| Λύση ->', card);
    await ctx.close();
  }
  await browser.close();
})();
