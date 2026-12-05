// the canvas of each board at given moments: node sheet.js  -> sheet_<board>_<n>.png
const { chromium } = require('playwright');
const path = require('path');
const SHOTS = [[0, 0], [0, 5], [1, 0], [1, 9], [2, 0], [2, 5], [3, 0], [3, 3], [3, 4], [4, 0], [4, 3], [4, 8], [5, 0], [5, 9], [5, 15], [5, 18]];
(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  await page.goto('file://' + path.join(__dirname, 'play_thread.html'));
  await page.waitForFunction(() => window.__view);
  for (const [i, n] of SHOTS) {
    await page.evaluate(i => window.__view.pick(i), i);
    const way = await page.evaluate(i => window.__game.way(i), i);
    if (n) await page.evaluate(s => window.__view.play(s, 0.02), way.slice(0, n));
    await page.waitForTimeout(500);
    await (await page.$('#cv')).screenshot({ path: path.join(__dirname, `sh_${i}_${n}.png`) });
  }
  await browser.close();
})();
