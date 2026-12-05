// screenshots of the page at phone size: node shot.js <out.png> <board index> <moves> [whole]
const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const [out, bi, moves] = process.argv.slice(2);
  const browser = await chromium.launch();
  const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2, reducedMotion: 'reduce' });
  const page = await ctx.newPage();
  const errs = []; page.on('pageerror', e => errs.push(String(e))); page.on('console', m => { if (m.type() === 'error') errs.push(m.text()); });
  await page.goto('file://' + path.join(__dirname, 'play_mirror.html'));
  await page.waitForFunction(() => window.__view);
  await page.evaluate(async ([bi, moves]) => { window.__view.load(+bi); await window.__view.play(moves || ''); }, [bi, moves]);
  await page.waitForTimeout(400);
  await page.screenshot({ path: out, fullPage: !!process.argv[5] });
  if (errs.length) console.log('ERRORS', errs.join(' | '));
  await browser.close();
})();
