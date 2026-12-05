// The way in whole-tower stills: the stage alone, whole view, after the given number of the way's actions.
const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const cuts = JSON.parse(process.argv[2]);
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const errs = []; page.on('pageerror', e => errs.push(String(e)));
  await page.goto('file://' + path.join(__dirname, 'play_tower.html'));
  await page.waitForFunction(() => window.__game);
  for (const [n, out, whole] of cuts) {
    await page.evaluate(async n => { const g = window.__game; g.speed = 0.02; await g.playSolution(n); g.speed = 1; }, n);
    await page.evaluate(w => { window.__game.whole = w; }, whole !== false);
    await page.addStyleTag({ content: '.note,.flr,.reads{display:none!important}' });
    await page.waitForTimeout(1300);
    await (await page.$('#stage')).screenshot({ path: path.join(__dirname, out) });
    console.log(out, JSON.stringify(await page.evaluate(() => window.__game.state())));
  }
  console.log(errs.length ? 'ERRORS ' + errs.join(' | ') : 'ok');
  await browser.close();
})();
