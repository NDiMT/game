const { chromium } = require('playwright'); const path = require('path');
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 });
  for (const f of ['index', 'game_thread', 'game_faces', 'game_mirror', 'game_oracle']) {
    const errs = []; p.removeAllListeners('pageerror'); p.on('pageerror', e => errs.push(String(e)));
    await p.goto('file://' + path.join(__dirname, 'out_t', f + '.html')); await p.waitForTimeout(800);
    const w = await p.evaluate(() => document.documentElement.scrollWidth);
    const g = await p.evaluate(() => !!window.__game);
    console.log(f, 'scrollWidth', w, 'game', g, errs.length ? 'ERR ' + errs.join('|') : 'ok');
    if (f === 'index') { await p.screenshot({ path: path.join(__dirname, 'tidx_top.png') }); await p.screenshot({ path: path.join(__dirname, 'tidx_full.png'), fullPage: true }); }
  }
  await b.close();
})();
