const { chromium } = require('playwright'); const path = require('path');
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  await p.goto('file://' + path.join(__dirname, 'play_faces.html')); await p.waitForFunction(() => window.__view);
  const i = +(process.argv[2] || 3);
  await p.evaluate(i => window.__view.load(i), i); await p.waitForTimeout(400);
  await p.screenshot({ path: path.join(__dirname, 'shot_whole.png') });
  await (await p.$('#stage')).screenshot({ path: path.join(__dirname, 'frame.png') });
  await b.close();
})();
