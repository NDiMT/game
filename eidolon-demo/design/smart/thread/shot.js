// node shot.js <board index> <moves to play | whole> <out.png> [full]
const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const [bi, upto, out, full] = process.argv.slice(2);
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const errs = []; page.on('pageerror', e => errs.push(String(e))); page.on('console', m => { if (m.type() === 'error') errs.push(m.text()); });
  await page.goto('file://' + path.join(__dirname, 'play_thread.html'));
  await page.waitForFunction(() => window.__view);
  await page.evaluate(i => window.__view.pick(i), +bi);
  if (upto && upto !== 'start') {
    const way = await page.evaluate(i => window.__game.way(i), +bi);
    const n = upto === 'half' ? Math.floor(way.length / 2) : upto === 'all' ? way.length : +upto;
    const moves = /^[URDL]+$/.test(upto) ? upto : way.slice(0, n);
    await page.evaluate(s => window.__view.play(s, 0.05), moves);
  }
  await page.waitForTimeout(900);
  if (full) await page.screenshot({ path: out, fullPage: true });
  else { const el = await page.$('.wrap'); await page.screenshot({ path: out }); }
  if (errs.length) console.log('ERRORS', errs.join(' | '));
  await browser.close();
})();
