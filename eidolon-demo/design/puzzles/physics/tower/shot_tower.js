// phone-size screenshots of play_tower.html: the whole tower partway through the way (after the descent to floor 3),
// and the moment the voice of floor 4 sends its note down the stairs into floors 3 and 2
const { chromium } = require('playwright');
const path = require('path');
const KEY = { U: 'ArrowUp', R: 'ArrowRight', D: 'ArrowDown', L: 'ArrowLeft' };
(async () => {
  const browser = await chromium.launch();
  const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const page = await ctx.newPage();
  await page.goto('file://' + path.join(__dirname, 'play_tower.html'));
  await page.waitForFunction(() => window.__game && document.fonts.ready);
  await page.waitForTimeout(400);
  const way = await page.evaluate(() => window.__game.way());
  const play = async n => { for (const d of way.slice(0, n)) { await page.keyboard.press(KEY[d]); await page.waitForTimeout(40); await page.waitForFunction(() => !window.__game.busy(), null, { timeout: 8000 }); } };
  await play(21);
  await page.keyboard.press(KEY[way[21]]);      // strike 22: the voice of floor 4
  await page.waitForTimeout(1150);
  await page.screenshot({ path: path.join(__dirname, 'shot_tower_moment.png') });
  await page.waitForFunction(() => !window.__game.busy(), null, { timeout: 8000 });
  for (const d of way.slice(22, 26)) { await page.keyboard.press(KEY[d]); await page.waitForTimeout(40); await page.waitForFunction(() => !window.__game.busy(), null, { timeout: 8000 }); }
  await page.evaluate(() => window.__game.setWhole(true)); await page.waitForTimeout(900);
  await page.screenshot({ path: path.join(__dirname, 'shot_tower_whole.png') });
  console.log(await page.locator('#tier').innerText(), '|', await page.locator('#stats').innerText(), '|', await page.locator('#news').innerText());
  await browser.close();
})();
