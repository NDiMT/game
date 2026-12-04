const { chromium } = require('playwright'); const fs = require('fs'), path = require('path');
const [pg, casesF, deadF] = process.argv.slice(2);
const cases = JSON.parse(fs.readFileSync(casesF)).cases, want = JSON.parse(fs.readFileSync(deadF));
(async () => {
  const br = await chromium.launch(); const page = await br.newPage(); await page.route(/fonts\./, r => r.abort());
  await page.goto('file://' + path.resolve(pg), { waitUntil: 'domcontentloaded' }); await page.waitForFunction(() => window.__game);
  const got = await page.evaluate(cs => cs.map(c => __game.dead(c.i, c.m)), cases);
  let bad = 0, nd = 0; got.forEach((g, n) => { if (g !== want[n]) bad++; if (want[n]) nd++; });
  console.log(JSON.stringify({ page: pg, cases: cases.length, deadInSolver: nd, mismatches: bad }));
  await br.close();
})();
