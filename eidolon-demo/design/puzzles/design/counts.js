const { chromium } = require('playwright'); const path = require('path');
(async () => {
  const browser = await chromium.launch(); const page = await browser.newPage();
  for (const f of ['play_lamp.html', 'play_sunwise.html']) {
    await page.goto('file://' + path.resolve(f), { waitUntil: 'domcontentloaded' }); await page.waitForFunction(() => window.__game);
    console.log(f, JSON.stringify(await page.evaluate(() => window.__game.boards.map((n, i) => [n, ...window.__game.counts(i)]))));
  }
  await browser.close();
})();
