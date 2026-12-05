// node shot.js <out.png> [moves to play first] [whole 0|1] [element: page|stage] [scale]
const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const [out, moves, whole, el, sc] = process.argv.slice(2);
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: +(sc || 2) });
  const errs = []; page.on('pageerror', e => errs.push(String(e))); page.on('console', m => { if (m.type() === 'error') errs.push(m.text()); });
  await page.goto('file://' + path.join(__dirname, 'play_tower.html'));
  await page.waitForFunction(() => window.__game);
  await page.evaluate(async ([m, w]) => { const g = window.__game; g.speed = 0.02; if (m) await g.play(m); g.speed = 1; g.whole = w === '1'; }, [moves || '', whole || '0']);
  await page.waitForTimeout(1200);
  if (el === 'stage') await (await page.$('#stage')).screenshot({ path: out }); else await page.screenshot({ path: out });
  console.log(errs.length ? 'ERRORS ' + errs.join(' | ') : 'ok');
  await browser.close();
})();
