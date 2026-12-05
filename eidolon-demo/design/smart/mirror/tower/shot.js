// a phone screenshot: node shot.js <out.png> <moves> [whole] [stage]
const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const [out, moves, whole, stage] = process.argv.slice(2);
  const browser = await chromium.launch();
  const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2, reducedMotion: 'reduce' });
  const page = await ctx.newPage();
  const errs = []; page.on('pageerror', e => errs.push(String(e))); page.on('console', m => { if (m.type() === 'error') errs.push(m.text()); });
  await page.goto('file://' + path.join(__dirname, 'play_tower.html'));
  await page.waitForFunction(() => window.__view);
  await page.evaluate(async m => { await window.__view.play(m || ''); }, moves);
  if (whole === '1') await page.evaluate(() => { window.__view.whole = true; });
  await page.evaluate(() => { document.getElementById('note').hidden = true; });
  await page.waitForTimeout(600);
  if (stage === '1') await (await page.$('#stage')).screenshot({ path: out });
  else await page.screenshot({ path: out });
  if (errs.length) console.log('ERRORS', errs.join(' | '));
  await browser.close();
})();
