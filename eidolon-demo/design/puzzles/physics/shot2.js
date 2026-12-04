// review frames: a strike in mid-ripple (bronze board 1, move 2) and a chisel strike in mid-flight (board 3, move 1)
const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const browser = await chromium.launch();
  for (const [game, board, pre, waitMs, name] of [['bronze', 0, ['ArrowRight'], 380, 'bronze_ripple'], ['bronze', 0, ['ArrowRight'], 900, 'bronze_swing'],
      ['bronze', 1, ['ArrowRight', 'ArrowRight'], 420, 'bronze_held'], ['chisel', 2, [], 330, 'chisel_strike']]) {
    const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
    const page = await ctx.newPage();
    await page.goto('file://' + path.join(__dirname, `play_${game}.html`));
    await page.waitForFunction(() => window.__game); await page.waitForTimeout(300);
    await page.evaluate(i => window.__game.load(i), board); await page.waitForTimeout(100);
    for (const k of pre) { await page.keyboard.press(k); await page.waitForTimeout(50); await page.waitForFunction(() => !window.__game.busy()); }
    const strikeKey = game === 'bronze' ? 'ArrowUp' : 'ArrowDown';
    await page.keyboard.press(strikeKey); await page.waitForTimeout(waitMs);
    await page.locator('#stage').screenshot({ path: path.join(__dirname, 'review', name + '.png') });
    await ctx.close();
  }
  await browser.close();
})();
