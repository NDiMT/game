// quick look: load a page at phone size, report console errors, screenshot each board (scratch)
const { chromium } = require('playwright');
(async () => {
  const [page_, out, moves] = process.argv.slice(2);
  const browser = await chromium.launch();
  const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const page = await ctx.newPage();
  const errs = [];
  page.on('console', m => { if (m.type() === 'error') errs.push(m.text()); });
  page.on('pageerror', e => errs.push(String(e)));
  await page.goto('file://' + require('path').resolve(page_));
  await page.waitForTimeout(600);
  const n = await page.evaluate(() => window.__game.boards.length);
  for (let i = 0; i < n; i++) {
    await page.click('#board-' + (i + 1));
    await page.waitForTimeout(300);
    if (moves) {
      const way = moves.split(',')[i] || '';
      const map = { U: 'ArrowUp', D: 'ArrowDown', L: 'ArrowLeft', R: 'ArrowRight' };
      for (const d of way) { await page.keyboard.press(map[d]); await page.waitForTimeout(900); }
    }
    await page.screenshot({ path: `${out}_${i}.png`, fullPage: true });
  }
  const sw = await page.evaluate(() => document.documentElement.scrollWidth);
  console.log('errors', errs.length, errs.slice(0, 5), 'scrollWidth', sw);
  await browser.close();
})();
