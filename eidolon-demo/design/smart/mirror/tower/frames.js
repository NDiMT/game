// frames of one move in motion: node frames.js <moves before> <the move> <prefix> [n] [gap ms]
const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const [pre, mv, pfx, n, gap] = process.argv.slice(2);
  const browser = await chromium.launch();
  const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 });
  const page = await ctx.newPage();
  const errs = []; page.on('pageerror', e => errs.push(String(e)));
  await page.goto('file://' + path.join(__dirname, 'play_tower.html'));
  await page.waitForFunction(() => window.__view);
  await page.evaluate(async p => { await window.__view.play(p); }, pre);
  await page.waitForTimeout(700);
  const el = await page.$('#stage');
  page.keyboard.press({ U: 'ArrowUp', R: 'ArrowRight', D: 'ArrowDown', L: 'ArrowLeft' }[mv]);
  for (let k = 0; k < (+n || 6); k++) { await page.waitForTimeout(+gap || 170); await el.screenshot({ path: `${pfx}${k}.png` }); }
  if (errs.length) console.log('ERRORS', errs.join(' | '));
  await browser.close();
})();
