// check the two play pages against the Python solvers: random move strings through window.__game.simulate, compared
// with sig.py; each board's solution played to the win; the boards' reachable and dead state counts; screenshots.
const { chromium } = require('playwright');
const { execFileSync } = require('child_process');
const path = require('path');
const DIR = __dirname;
const N = parseInt(process.argv[2] || '3000', 10);
(async () => {
  const browser = await chromium.launch();
  let total = 0, bad = 0; const report = [];
  for (const game of ['bronze', 'chisel']) {
    const page = await browser.newPage();
    const errs = []; page.on('pageerror', e => errs.push(String(e))); page.on('console', m => { if (m.type() === 'error') errs.push(m.text()); });
    await page.goto('file://' + path.join(DIR, `play_${game}.html`));
    await page.waitForFunction(() => window.__game);
    const nb = await page.evaluate(() => window.__game.boards.length);
    // random strings, biased to long ones so the deep states are reached
    let seed = 12345; const rnd = () => (seed = (seed * 1103515245 + 12345) % 2147483648) / 2147483648;
    const cases = [];
    for (let c = 0; c < N; c++) {
      const i = c % nb, len = 1 + Math.floor(rnd() * 40); let m = '';
      for (let k = 0; k < len; k++) m += 'RLDU'[Math.floor(rnd() * 4)];
      cases.push([game, i, m]);
    }
    const ways = await page.evaluate(() => window.__game.ways);
    ways.forEach((w, i) => { cases.push([game, i, w]); for (let k = 0; k <= w.length; k++) cases.push([game, i, w.slice(0, k)]); });
    const js = await page.evaluate(cs => cs.map(([g, i, m]) => window.__game.simulate(i, m)), cases);
    const py = JSON.parse(execFileSync('python3', ['-I', path.join(DIR, 'sig.py')], { input: JSON.stringify(cases), maxBuffer: 1 << 28 }).toString());
    let mism = 0; const examples = [];
    cases.forEach((c, k) => { if (js[k] !== py.sigs[k]) { mism++; if (examples.length < 5) examples.push([c, js[k], py.sigs[k]]); } });
    const wins = ways.map((w, i) => js[cases.findIndex(c => c[1] === i && c[2] === w)] === 'win ' + (w.length - 1));
    const jsStats = await page.evaluate(n => Array.from({ length: n }, (_, i) => window.__game.stats(i)), nb);
    const statOk = jsStats.every((s, i) => s.states === py.stats[game][i].states && s.dead === py.stats[game][i].dead);
    const wayOk = ways.every((w, i) => w === py.stats[game][i].way);
    total += cases.length; bad += mism;
    report.push({ game, cases: cases.length, mismatches: mism, examples, solutionsWin: wins, statesAndDeadMatch: statOk, jsStats,
      solverWaysMatch: wayOk, pageErrors: errs });
    await page.close();
  }
  console.log(JSON.stringify(report, null, 1));
  console.log('TOTAL cases', total, 'mismatches', bad);
  await browser.close();
})();
