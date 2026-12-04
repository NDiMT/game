// Checks a play page against the Python solver: random move strings through window.__game.simulate compared with
// check_sigs.py; every board's solution to the win (by simulate and by the page's own Λύση button); a phone-size
// screenshot of the last board halfway through its solution.
// usage: node check_play.js <page.html> <lamp|sun> <cases> <shot.png>
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path'), { execFileSync } = require('child_process');
(async () => {
  const [page_, idea, nCases, shot] = process.argv.slice(2);
  const browser = await chromium.launch();
  const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const page = await ctx.newPage();
  const errors = [];
  page.on('pageerror', e => errors.push(String(e)));
  page.on('console', m => { if (m.type() === 'error' && !/fonts\.g/.test(m.text()) && !/ERR_/.test(m.text())) errors.push(m.text()); });
  await page.goto('file://' + path.resolve(page_), { waitUntil: 'domcontentloaded' });
  await page.waitForFunction(() => window.__game && window.__ui);
  const { boards, ways } = await page.evaluate(() => ({ boards: window.__game.boards, ways: window.__game.ways }));
  // random move strings, a third of them starting with a part of the solution so they reach deeper states
  let seed = 12345; const rnd = () => (seed = (seed * 1103515245 + 12345) % 2147483648) / 2147483648;
  const cases = [];
  for (let c = 0; c < +nCases; c++) {
    const i = c % boards.length, len = 1 + Math.floor(rnd() * 40);
    let m = rnd() < 0.35 ? ways[i].slice(0, Math.floor(rnd() * ways[i].length)) : '';
    while (m.length < len) m += 'URDL'[Math.floor(rnd() * 4)];
    cases.push([i, m]);
  }
  const js = await page.evaluate(cs => cs.map(([i, m]) => window.__game.simulate(i, m)), cases);
  const tmp = path.join(path.dirname(path.resolve(page_)), '.cases_' + idea + '.json');
  fs.writeFileSync(tmp, JSON.stringify({ idea, cases }));
  const py = JSON.parse(execFileSync('python3', ['-I', path.join(__dirname, 'check_sigs.py'), tmp]).toString());
  fs.unlinkSync(tmp);
  let mism = 0; const kinds = {};
  js.forEach((s, k) => { const kd = s.split(' ')[0].match(/^[a-z]+$/) ? s.split(' ')[0] : 'state'; kinds[kd] = (kinds[kd] || 0) + 1;
    if (s !== py[k]) { if (mism < 5) console.log('MISMATCH', cases[k], 'page:', s, 'solver:', py[k]); mism++; } });
  console.log(`random cases: ${cases.length}, mismatches: ${mism}, endings: ${JSON.stringify(kinds)}`);
  // the solutions
  for (let i = 0; i < boards.length; i++) {
    const s = await page.evaluate(([i, w]) => window.__game.simulate(i, w), [i, ways[i]]);
    const pyS = JSON.parse((() => { fs.writeFileSync(tmp, JSON.stringify({ idea, cases: [[i, ways[i]]] })); const o = execFileSync('python3', ['-I', path.join(__dirname, 'check_sigs.py'), tmp]).toString(); fs.unlinkSync(tmp); return o; })())[0];
    await page.waitForFunction(() => !window.__ui.busy());
    await page.evaluate(i => window.__ui.pick(i), i);
    await page.click('#solve');
    await page.waitForFunction(() => window.__ui.won(), null, { timeout: 60000 });
    await page.waitForFunction(() => !window.__ui.busy());
    const mv = await page.evaluate(() => window.__ui.moves());
    console.log(`board ${i + 1} "${boards[i]}": solution ${ways[i]} (${ways[i].length}) -> page simulate "${s}", solver "${pyS}", played by Λύση: won in ${mv} moves`);
  }
  // the screenshot: the last board, halfway through its solution, played by the arrow keys
  const last = boards.length - 1, half = Math.floor(ways[last].length / 2);
  await page.waitForFunction(() => !window.__ui.busy());
  await page.evaluate(i => window.__ui.pick(i), last);
  const KEY = { U: 'ArrowUp', R: 'ArrowRight', D: 'ArrowDown', L: 'ArrowLeft' };
  for (const d of ways[last].slice(0, half)) {
    await page.keyboard.press(KEY[d]);
    await page.waitForFunction(() => !window.__ui.busy());
  }
  await page.waitForTimeout(150);
  const scrollW = await page.evaluate(() => document.documentElement.scrollWidth);
  await page.screenshot({ path: shot });
  console.log(`screenshot: ${shot} (board ${last + 1} after ${half} of ${ways[last].length} moves, page moves ${await page.evaluate(() => window.__ui.moves())}); page scrollWidth ${scrollW} at 390 px`);
  console.log('page errors:', errors.length ? errors : 'none');
  await browser.close();
})().catch(e => { console.error(e); process.exit(1); });
