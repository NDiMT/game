// the pictures: shot_whole.png (the whole tower at its start, the phone's screen), frame.png (the stage alone, whole
// view, mid-solution) and the stills for boards.jpg (st_<k>.png, the stage in the whole view after k moves)
const { chromium } = require('playwright');
const path = require('path');
const STILLS = [0, 6, 11, 18, 25, 34, 35, 38];
(async () => {
  const browser = await chromium.launch();
  const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2, reducedMotion: 'reduce' });
  const page = await ctx.newPage();
  const errs = []; page.on('pageerror', e => errs.push(String(e)));
  await page.goto('file://' + path.join(__dirname, 'play_tower.html'));
  await page.waitForFunction(() => window.__view);
  const way = await page.evaluate(() => window.__game.way());
  const hideNote = () => page.evaluate(() => { document.getElementById('note').hidden = true; });
  await page.evaluate(() => { window.__view.whole = true; }); await hideNote(); await page.waitForTimeout(500);
  await page.screenshot({ path: path.join(__dirname, 'shot_whole.png') });
  let done = 0;
  for (const k of STILLS) {
    await page.evaluate(async s => { await window.__view.play(s); }, way.slice(done, k)); done = k;
    await page.evaluate(() => { window.__view.whole = true; }); await hideNote(); await page.waitForTimeout(450);
    await (await page.$('#stage')).screenshot({ path: path.join(__dirname, `st_${k}.png`) });
    if (k === 25) await (await page.$('#stage')).screenshot({ path: path.join(__dirname, 'frame.png') });
  }
  if (errs.length) console.log('ERRORS', errs.join(' | '));
  await browser.close();
})();
