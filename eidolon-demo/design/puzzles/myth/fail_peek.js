// pictures of the failures as a player meets them (scratch): the veil lost, and seen by a sister
const { chromium } = require('playwright'); const path = require('path');
(async () => {
  const browser = await chromium.launch();
  const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const page = await ctx.newPage();
  const K = { U: 'ArrowUp', D: 'ArrowDown', L: 'ArrowLeft', R: 'ArrowRight' };
  await page.goto('file://' + path.join(__dirname, 'play_veil.html')); await page.waitForTimeout(300);
  await page.click('#board-2'); await page.waitForTimeout(200);
  for (const d of 'RURD') { await page.keyboard.press(K[d]); await page.waitForTimeout(700); }
  await page.waitForTimeout(900);
  await (await page.$('#stage')).screenshot({ path: path.join(__dirname, 'fail_veil.png') });
  await page.goto('file://' + path.join(__dirname, 'play_graeae.html')); await page.waitForTimeout(300);
  await page.click('#board-2'); await page.waitForTimeout(200);
  for (const d of 'DRRR') { await page.keyboard.press(K[d]); await page.waitForTimeout(700); }
  await page.keyboard.press(K['D']); await page.waitForTimeout(650);
  await (await page.$('#stage')).screenshot({ path: path.join(__dirname, 'fail_graeae.png') });
  await browser.close();
})();
