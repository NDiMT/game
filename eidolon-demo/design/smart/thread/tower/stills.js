// the way in whole-tower stills (the stage alone): node stills.js -> st_<n>.png
const { chromium } = require('playwright');
const path = require('path');
const AT = [0, 3, 8, 11, 14, 21, 23, 30, 36, 46];
(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  await page.goto('file://' + path.join(__dirname, 'play_tower.html'));
  await page.waitForFunction(() => window.__view);
  const way = await page.evaluate(() => window.__game.way());
  for (const n of AT) {
    await page.evaluate(() => window.__view.reset());
    await page.evaluate(() => { window.__view.whole = true; });
    if (n) await page.evaluate(s => window.__view.play(s, 0.02), way.slice(0, n === way.length ? n - 1 : n));
    await page.waitForTimeout(1300);
    await (await page.$('#stage')).screenshot({ path: path.join(__dirname, `st_${n}.png`) });
  }
  await browser.close();
})();
