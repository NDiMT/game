const { chromium } = require('playwright'); const path = require('path');
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: +(process.env.DSF || 1) });
  await p.goto('file://' + path.join(__dirname, 'play_tower.html')); await p.waitForFunction(() => window.__view);
  const way = await p.evaluate(() => window.__game.way());
  const snap = async (name, whole) => { await p.evaluate(w => { window.__view.whole = w; }, whole); await p.waitForTimeout(900); await (await p.$('#stage')).screenshot({ path: path.join(__dirname, name) }); };
  await snap('w_start.png', true); await p.screenshot({ path: path.join(__dirname, 'shot_whole_raw.png') });
  await snap('f_start.png', false);
  let done = 0;
  for (const [n, name] of [[4, 'f04'], [19, 'f19'], [23, 'f23'], [26, 'f26'], [31, 'f31'], [43, 'f43']]) {
    await p.evaluate(s => window.__view.play(s), way.slice(done, n)); done = n; await p.waitForTimeout(600);
    await snap(name + '.png', false);
    if (n === 31) await snap('w31.png', true);
  }
  await b.close();
})();
