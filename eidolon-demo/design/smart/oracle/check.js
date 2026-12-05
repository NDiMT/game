// The page against the solver: every case of cases.json (oracle_trial.py) through window.__game, each board's solution
// played to the gate, the book's lock-in-threes driven through the page itself, and the two pictures.
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
const same = (a, b) => JSON.stringify(a) === JSON.stringify(b);
(async () => {
  const cases = JSON.parse(fs.readFileSync(path.join(__dirname, 'cases.json')));
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const errs = []; page.on('pageerror', e => errs.push(String(e))); page.on('console', m => { if (m.type() === 'error') errs.push(m.text()); });
  await page.goto('file://' + path.join(__dirname, 'play_oracle.html'));
  await page.waitForFunction(() => window.__game);
  // 1. the cases
  const res = await page.evaluate(cs => cs.map(c => {
    if (c.kind === 'walk') return window.__game.simulate(c.t, c.moves);
    return JSON.parse(window.__game.check(c.t, JSON.stringify({ entries: c.entries, locked: c.locked })));
  }), cases);
  let bad = 0; const kinds = {};
  cases.forEach((c, k) => {
    kinds[c.kind] = (kinds[c.kind] || 0) + 1;
    if (!same(res[k], c.want)) { bad++; if (bad < 5) console.log('MISMATCH', JSON.stringify(c), JSON.stringify(res[k])); }
  });
  const wrong1 = cases.filter(c => c.kind === 'wrong1');
  const rejected = wrong1.every((c, k) => !c.want.complete);
  console.log(`cases ${cases.length} (${Object.entries(kinds).map(([a, b]) => b + ' ' + a).join(', ')}): ${bad} mismatches; wrong-in-one-place all rejected: ${rejected}`);
  // 2. the lock in threes, through the page's own book (setEntry), against check()
  for (let ti = 0; ti < 3; ti++) {
    const out = await page.evaluate(async ti => {
      const g = window.__game; g.speed = 0.01; g.load(ti);
      const t = g.tableaux[ti], n = t.statues.length, log = [];
      const order = [...Array(n).keys()].reverse();      // name them from the last, one by one, one wrong first
      const wrongP = t.persons.find(p => p !== t.answer[order[0]][0]);
      g.setEntry(order[0], wrongP, t.answer[order[0]][1]); await new Promise(r => setTimeout(r, 30));
      log.push([g.state().locked.length, g.state().lines]);
      for (const i of order) { g.setEntry(i, ...t.answer[i]); await new Promise(r => setTimeout(r, 30)); log.push([g.state().locked.length, g.state().lines]); }
      return { log, gate: g.state().gate };
    }, ti);
    const n = out.log.length - 1, want = [[0, 0]];
    for (let k = 1; k <= n; k++) want.push([Math.floor(k / 3) * 3, Math.floor(k / 3)]);
    console.log(`board ${ti + 1}: book named one by one (one wrong first), locked/lines after each:`, JSON.stringify(out.log), same(out.log, want) ? 'as the rule says' : 'NOT AS THE RULE SAYS ' + JSON.stringify(want));
  }
  // 3. each board's solution, walked and written, to the gate
  for (let ti = 0; ti < 3; ti++) {
    const st = await page.evaluate(async ti => { const g = window.__game; g.speed = 0.02; g.load(ti); await g.playSolution(); await new Promise(r => setTimeout(r, 200)); return g.state(); }, ti);
    console.log(`board ${ti + 1}: solution played: locked ${st.locked.length}, gate ${st.gate}, through the gate: ${st.won}`);
  }
  // 3b. by hand: a swipe (a drag on the stage) and an arrow key take her beside statue 2 of board 1; Enter reads it
  await page.evaluate(() => { const g = window.__game; g.speed = 1; g.load(0); });
  const box = await (await page.$('#cv')).boundingBox();
  await page.mouse.move(box.x + box.width * 0.5, box.y + box.height * 0.7); await page.mouse.down();
  await page.mouse.move(box.x + box.width * 0.5 + 40, box.y + box.height * 0.7 - 20, { steps: 4 }); await page.mouse.up();      // ↗: up the board
  await page.waitForTimeout(400);
  const afterSwipe = await page.evaluate(() => window.__game.state().h);
  await page.evaluate(() => window.__game.load(0)); await page.keyboard.press('ArrowUp'); await page.waitForTimeout(400);
  const afterKey = await page.evaluate(() => window.__game.state().h);
  await page.keyboard.press('Enter'); await page.waitForTimeout(300);
  const cardTitle = await page.evaluate(() => { const c = document.getElementById('card'); return c.hidden ? null : c.querySelector('h3').textContent; });
  console.log(`by hand: a swipe ↗ took her to ${afterSwipe}, the key ↑ to ${afterKey}; Enter opened: ${cardTitle}`);
  await page.keyboard.press('Escape');
  // 4. the pictures: the last board at its start, and halfway through its solution
  await page.evaluate(() => { const g = window.__game; g.speed = 1; g.load(2); window.scrollTo(0, 0); });
  await page.waitForTimeout(500);
  await page.screenshot({ path: path.join(__dirname, 'shot_whole.png') });
  await page.evaluate(async () => { const g = window.__game; g.speed = 0.05; await g.playSolution(4); g.closeCard(); window.scrollTo(0, 0); });
  await page.waitForTimeout(500);
  await page.screenshot({ path: path.join(__dirname, 'shot_oracle.png') });
  console.log(errs.length ? 'PAGE ERRORS ' + errs.join(' | ') : 'no page errors');
  await browser.close();
})();
