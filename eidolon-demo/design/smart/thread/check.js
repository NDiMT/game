// the page's rules against the solver's, on every case in cases.json; each solution played to the win in the page;
// the screenshots: node check.js
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
(async () => {
  const cases = JSON.parse(fs.readFileSync(path.join(__dirname, 'cases.json')));
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const errs = []; page.on('pageerror', e => errs.push(String(e))); page.on('console', m => { if (m.type() === 'error') errs.push(m.text()); });
  await page.goto('file://' + path.join(__dirname, 'play_thread.html'));
  await page.waitForFunction(() => window.__game && window.__view);
  let total = 0, bad = 0;
  for (let i = 0; i < cases.boards.length; i++) {
    const res = await page.evaluate(([i, cs]) => cs.map(([s, want]) => { const got = window.__game.simulate(i, s); return got === want ? null : [s, want, got]; }).filter(Boolean), [i, cases.boards[i]]);
    total += cases.boards[i].length; bad += res.length;
    console.log('board', i + 1, cases.boards[i].length, 'cases,', res.length, 'mismatches'); res.slice(0, 3).forEach(r => console.log('   ', r));
  }
  for (const [rows, cs] of cases.cover) {
    const res = await page.evaluate(([rows, cs]) => cs.map(([s, want]) => { const got = window.__game.simulateRows(rows, s); return got === want ? null : [s, want, got]; }).filter(Boolean), [rows, cs]);
    total += cs.length; bad += res.length;
    console.log('rules board', rows.join('/'), cs.length, 'cases,', res.length, 'mismatches'); res.slice(0, 3).forEach(r => console.log('   ', r));
  }
  console.log('TOTAL', total, 'cases,', bad, 'mismatches');
  // each solution, played in the page as a player would (the moves animated, fast), must end on the win card
  const n = await page.evaluate(() => window.__game.boards.length);
  for (let i = 0; i < n; i++) {
    await page.evaluate(i => window.__view.pick(i), i);
    const way = await page.evaluate(i => window.__game.way(i), i);
    await page.evaluate(s => window.__view.play(s, 0.03), way);
    await page.waitForTimeout(400);
    const won = await page.evaluate(() => window.__view.won());
    const card = await page.evaluate(() => document.getElementById('msg').innerText.replace(/\s+/g, ' ').trim());
    console.log('board', i + 1, 'solution', way.length, 'moves played:', won ? 'WIN' : 'NO WIN', '|', card);
  }
  // the page itself played at random (animated, fast): its state after each string must be the solver's
  let uiN = 0, uiBad = 0;
  for (let i = 0; i < n; i++) {
    for (const [str, want] of cases.boards[i].slice(0, 40)) {
      if (/^(win|caught|fell)/.test(want)) continue;
      await page.evaluate(i => window.__view.pick(i), i);
      await page.evaluate(s => window.__view.play(s, 0.01), str.slice(0, 30));
      const got = await page.evaluate(() => window.__view.state()), w2 = await page.evaluate(([i, s]) => window.__game.simulate(i, s), [i, str.slice(0, 30)]);
      uiN++; if (got !== w2) { uiBad++; if (uiBad < 4) console.log('   UI', i, str.slice(0, 30), w2, got); }
    }
  }
  console.log('played in the page:', uiN, 'strings,', uiBad, 'different from the rules');
  // the proof board halfway through its solution, and at its start (for a painting)
  const last = n - 1, way = await page.evaluate(i => window.__game.way(i), last);
  await page.evaluate(i => window.__view.pick(i), last);
  await page.evaluate(s => window.__view.play(s, 0.03), way.slice(0, Math.floor(way.length / 2)));
  await page.waitForTimeout(900);
  await page.screenshot({ path: path.join(__dirname, 'shot_thread.png') });
  await page.evaluate(i => window.__view.pick(i), last);
  await page.waitForTimeout(900);
  await page.screenshot({ path: path.join(__dirname, 'shot_whole.png') });
  const sw = await page.evaluate(() => [document.documentElement.scrollWidth, window.innerWidth]);
  console.log('page width', sw[0], 'viewport', sw[1], sw[0] > sw[1] ? 'HORIZONTAL SCROLL' : 'no horizontal scroll');
  console.log(errs.length ? 'PAGE ERRORS ' + errs.join(' | ') : 'no page errors');
  await browser.close();
})();
