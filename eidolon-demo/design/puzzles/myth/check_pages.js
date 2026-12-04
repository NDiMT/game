// Runs random move strings through both pages' simulate(), has the Python solvers compute the same, compares; plays
// each board's solution through simulate and through the page itself (the Λύση button) to the win card.
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path'), { execFileSync } = require('child_process');
const DIR = __dirname;
function rnd(seed) { let s = seed >>> 0; return () => { s = (s * 1664525 + 1013904223) >>> 0; return s / 2 ** 32; }; }
(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 390, height: 844 } });
  const errs = []; page.on('pageerror', e => errs.push(String(e)));
  const out = { cases: [], layouts: {}, faces: null }, solutions = {};
  const R = rnd(20261204);
  for (const name of ['veil', 'graeae']) {
    await page.goto('file://' + path.join(DIR, `play_${name}.html`)); await page.waitForTimeout(300);
    const info = await page.evaluate(() => ({ boards: window.__game.boards, sols: window.__game.solutions, layouts: window.__game.layouts, faces: window.__game.faces }));
    out.layouts[name] = info.layouts; if (info.faces) out.faces = info.faces; solutions[name] = info;
    const cases = [];
    info.boards.forEach((_, i) => {
      for (let k = 0; k < 1000; k++) {      // pure random strings
        const n = 3 + Math.floor(R() * 60); let m = ''; for (let j = 0; j < n; j++) m += 'UDLR'[Math.floor(R() * 4)];
        cases.push({ page: name, board: i, moves: m });
      }
      for (let k = 0; k < 800; k++) {      // a piece of the solution, then random (to reach deeper states)
        const sol = info.sols[i], cut = Math.floor(R() * (sol.length + 1)), n = Math.floor(R() * 30); let m = sol.slice(0, cut);
        for (let j = 0; j < n; j++) m += 'UDLR'[Math.floor(R() * 4)];
        cases.push({ page: name, board: i, moves: m });
      }
    });
    const sigs = await page.evaluate(cs => cs.map(c => window.__game.simulate(c.board, c.moves)), cases);
    cases.forEach((c, j) => { c.sig = sigs[j]; out.cases.push(c); });
    // each solution to the win through simulate
    for (let i = 0; i < info.boards.length; i++) {
      const s = await page.evaluate(([i, m]) => window.__game.simulate(i, m), [i, info.sols[i]]);
      console.log(`${name} ${info.boards[i]}: simulate(solution ${info.sols[i]}) = ${s} ${s === 'win ' + (info.sols[i].length - 1) ? 'OK' : 'FAIL'}`);
    }
    // and through the page itself: the Λύση button, to the win card
    for (let i = 0; i < info.boards.length; i++) {
      await page.waitForFunction(() => !document.getElementById('solve').disabled);
      await page.click('#board-' + (i + 1)); await page.waitForTimeout(300);
      const shown = await page.$eval('#stats b', e => e.textContent);
      if (shown !== info.boards[i]) console.log('  (board chip did not switch: ' + shown + ')');
      await page.click('#solve');
      await page.waitForSelector('#msg:not([hidden]) h2', { timeout: 60000 });
      const t = await page.$eval('#msg h2', e => e.textContent), st = await page.$eval('#stats', e => e.textContent);
      console.log(`${name} ${info.boards[i]}: played with the Λύση button -> "${t}" (${st})`);
      await page.evaluate(() => { document.getElementById('msg').hidden = true; });
      await page.waitForTimeout(800);
    }
  }
  fs.writeFileSync(path.join(DIR, 'cases.json'), JSON.stringify(out));
  console.log('page errors:', errs.length, errs.slice(0, 3));
  await browser.close();
  console.log(execFileSync('python3', [path.join(DIR, 'sig_check.py'), path.join(DIR, 'cases.json')], { cwd: DIR }).toString());
})();
