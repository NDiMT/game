const { chromium } = require('playwright'); const path = require('path');
(async () => {
  const br = await chromium.launch(); const ctx = await br.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2, reducedMotion: 'reduce' });
  for (const [file, i, n, out] of [['play_ages.html', 1, 9, '_ages_l2.png'], ['play_ages.html', 0, 4, '_ages_l1.png'], ['play_quarry.html', 1, 3, '_q_l2.png']]) {
    const p = await ctx.newPage(); await p.goto('file://' + path.resolve(file)); await p.waitForFunction(() => window.__ui);
    await p.evaluate(i => window.__ui.load(i), i);
    const w = await p.evaluate(i => window.__game.way(i), i);
    for (const d of w.slice(0, n)) { await p.evaluate(d => window.__ui.move(d), d); await p.waitForFunction(() => !window.__ui.busy()); }
    await p.waitForTimeout(2300); const el = await p.$('#stage'); await el.screenshot({ path: out }); await p.close();
  }
  await br.close();
})();
