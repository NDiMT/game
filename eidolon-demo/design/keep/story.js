const { chromium } = require('playwright');
(async () => {
  const br = await chromium.launch(); const pg = await br.newPage({ viewport: { width: 400, height: 900 }, deviceScaleFactor: 2 });
  await pg.goto('file:///home/user/game/eidolon-demo/design/keep/play.html'); await pg.waitForTimeout(400);
  const K = { U: 'ArrowUp', R: 'ArrowRight', D: 'ArrowDown', L: 'ArrowLeft' };
  async function run(i, cuts, tag) {
    await pg.evaluate(i => window.__view.load(i), i); await pg.waitForTimeout(200);
    const way = await pg.evaluate(i => window.__keep.boards[i].way, i);
    await (await pg.$('.stage')).screenshot({ path: `${tag}0.png` });
    let n = 0;
    for (const d of way) {
      await pg.keyboard.press(K[d]); await pg.waitForTimeout(1700); n++;
      if (cuts.includes(n)) await (await pg.$('.stage')).screenshot({ path: `${tag}${n}.png` });
    }
  }
  await run(0, [2, 3], 'a');      // the look: kept at 2, out at 3
  await run(1, [3, 6], 'b');      // the statue: kept at 3, set on the plate at 6
  await br.close();
})();
