// the two screenshots the brief asks for: the last board halfway through its solution, and at its start
const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const browser = await chromium.launch();
  const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2, reducedMotion: 'reduce' });
  const page = await ctx.newPage();
  await page.goto('file://' + path.join(__dirname, 'play_mirror.html'));
  await page.waitForFunction(() => window.__view);
  const last = await page.evaluate(() => window.__game.boards.length - 1);
  const way = await page.evaluate(i => window.__game.way(i), last);
  await page.evaluate(i => window.__view.load(i), last);
  await page.waitForTimeout(300);
  await page.screenshot({ path: path.join(__dirname, 'shot_whole.png') });
  const half = way.slice(0, 12);
  await page.evaluate(async s => { await window.__view.play(s); }, half);
  await page.waitForTimeout(2900);      // let the note fade
  await page.screenshot({ path: path.join(__dirname, 'shot_mirror.png') });
  await page.evaluate(async s => { await window.__view.play(s); }, way.slice(12));
  await page.waitForTimeout(400);
  await page.screenshot({ path: path.join(__dirname, 'shot_win.png') });
  console.log('halfway after', half.length, 'of', way.length, 'moves:', half);
  await browser.close();
})();
