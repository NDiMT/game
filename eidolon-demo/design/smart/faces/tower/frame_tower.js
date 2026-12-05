const { chromium } = require('playwright'); const path = require('path');
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  await p.goto('file://' + path.join(__dirname, 'play_tower.html')); await p.waitForFunction(() => window.__view);
  await p.evaluate(() => { window.__view.whole = true; }); await p.waitForTimeout(900);
  await p.screenshot({ path: path.join(__dirname, 'shot_whole.png') });
  const way = await p.evaluate(() => window.__game.way());
  await p.evaluate(s => window.__view.play(s), way.slice(0, 30)); await p.waitForTimeout(900);
  await p.evaluate(() => { window.__view.whole = true; }); await p.waitForTimeout(900);
  await (await p.$('#stage')).screenshot({ path: path.join(__dirname, 'frame.png') });
  await b.close();
})();
