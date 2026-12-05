// node shot.js <moves to play | 'half' | 'start'> <out.png> [whole] [stage]
const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const [upto, out, whole, stage] = process.argv.slice(2);
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const errs = []; page.on('pageerror', e => errs.push(String(e))); page.on('console', m => { if (m.type() === 'error') errs.push(m.text()); });
  await page.goto('file://' + path.join(__dirname, 'play_tower.html'));
  await page.waitForFunction(() => window.__view);
  const way = await page.evaluate(() => window.__game.way());
  const moves = upto === 'start' ? '' : upto === 'half' ? way.slice(0, Math.floor(way.length / 2)) : /^\d+$/.test(upto) ? way.slice(0, +upto) : upto;
  if (moves) await page.evaluate(s => window.__view.play(s, 0.03), moves);
  if (whole === 'whole') await page.evaluate(() => { window.__view.whole = true; });
  await page.waitForTimeout(1400);
  if (stage === 'stage') await (await page.$('#stage')).screenshot({ path: out }); else await page.screenshot({ path: out });
  if (errs.length) console.log('ERRORS', errs.join(' | '));
  await browser.close();
})();
