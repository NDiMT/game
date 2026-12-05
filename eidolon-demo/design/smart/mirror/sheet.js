// each board's canvas at its start and at its decisive moment, for the boards sheet
const { chromium } = require('playwright');
const path = require('path');
const MOMENT = [3, 9, 12, 9, 15];      // moves into each solution: the state just before its idea pays off
(async () => {
  const browser = await chromium.launch();
  const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2, reducedMotion: 'reduce' });
  const page = await ctx.newPage();
  await page.goto('file://' + path.join(__dirname, 'play_mirror.html'));
  await page.waitForFunction(() => window.__view);
  const n = await page.evaluate(() => window.__game.boards.length);
  for (let i = 0; i < n; i++) {
    const way = await page.evaluate(i => window.__game.way(i), i);
    await page.evaluate(i => window.__view.load(i), i); await page.waitForTimeout(200);
    await (await page.$('#cv')).screenshot({ path: path.join(__dirname, `sh_${i}_a.png`) });
    await page.evaluate(async s => { await window.__view.play(s); }, way.slice(0, MOMENT[i]));
    await page.evaluate(() => { document.getElementById('note').hidden = true; }); await page.waitForTimeout(350);
    await (await page.$('#cv')).screenshot({ path: path.join(__dirname, `sh_${i}_b.png`) });
  }
  await browser.close();
})();
