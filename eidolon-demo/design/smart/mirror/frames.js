// frames of a move in motion: node frames.js <board> <moves before> <the move> <prefix>
const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const [bi, pre, mv, pfx] = process.argv.slice(2);
  const browser = await chromium.launch();
  const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 });
  const page = await ctx.newPage();
  await page.goto('file://' + path.join(__dirname, 'play_mirror.html'));
  await page.waitForFunction(() => window.__view);
  await page.evaluate(async ([bi, pre]) => { window.__view.load(+bi); await window.__view.play(pre); }, [bi, pre]);
  const el = await page.$('#cv');
  page.keyboard.press({ U: 'ArrowUp', R: 'ArrowRight', D: 'ArrowDown', L: 'ArrowLeft' }[mv]);
  for (let k = 0; k < 6; k++) { await page.waitForTimeout(150); await el.screenshot({ path: `${pfx}${k}.png` }); }
  await browser.close();
})();
