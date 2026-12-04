// check a play page against the Python solver: node check_play.js <page.html> <cases.json> <shot.png>
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
const [page_, casesF, shot] = process.argv.slice(2);
const data = JSON.parse(fs.readFileSync(casesF, 'utf8'));
const KEY = { U: 'ArrowUp', R: 'ArrowRight', D: 'ArrowDown', L: 'ArrowLeft' };
(async () => {
  const browser = await chromium.launch();
  const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const page = await ctx.newPage();
  const errors = [];
  page.on('pageerror', e => errors.push('pageerror: ' + e.message));
  const failed = [];
  page.on('requestfailed', r => failed.push(r.url()));
  page.on('console', m => { if (m.type() === 'error' && !/^Failed to load resource/.test(m.text())) errors.push('console: ' + m.text()); });
  await page.route(/fonts\.(googleapis|gstatic)\.com/, r => r.abort());
  await page.goto('file://' + path.resolve(page_), { waitUntil: 'domcontentloaded' });
  await page.waitForFunction(() => window.__game);
  const g = await page.evaluate(() => ({ boards: __game.boards, rows: __game.rows, ways: __game.ways }));
  const sameBoards = JSON.stringify(g.rows) === JSON.stringify(data.rows) && JSON.stringify(g.ways) === JSON.stringify(data.ways);
  // every random case through the page's own rules
  const res = await page.evaluate(cases => cases.map(c => __game.simulate(c.i, c.m)), data.cases);
  const bad = [];
  data.cases.forEach((c, n) => { if (res[n] !== c.want) bad.push({ ...c, got: res[n] }); });
  const sims = await page.evaluate(ways => ways.map((w, i) => __game.simulate(i, w)), data.ways);
  const simWins = sims.map((s, i) => s === 'win ' + (data.ways[i].length - 1));
  // play every board's solution through the page itself (the Λύση button), to the win card
  const uiWins = [];
  for (let i = 0; i < data.ways.length; i++) {
    await page.click('#board-' + (i + 1));
    await page.click('#solve');
    let ok = false;
    try {
      await page.waitForFunction(() => !document.getElementById('msg').hidden && /Πέρασε στο φως/.test(document.getElementById('msg').textContent), null, { timeout: 60000 });
      ok = true;
    } catch (e) { ok = false; }
    uiWins.push(ok);
    await page.waitForFunction(() => !__game.busy(), null, { timeout: 20000 });
  }
  // and the proof board by hand (arrow keys), halfway, for the screenshot
  const last = data.ways.length - 1, way = data.ways[last], half = Math.floor(way.length / 2);
  await page.click('#board-' + (last + 1));
  for (const d of way.slice(0, half)) {
    await page.keyboard.press(KEY[d]);
    await page.waitForTimeout(60);
    await page.waitForFunction(() => !__game.busy(), null, { timeout: 20000 });
  }
  await page.waitForTimeout(400);
  const stateHalf = await page.evaluate(([w]) => __game.simulate(__game.boards.length - 1, w), [way.slice(0, half)]);
  const noHScroll = await page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth);
  await page.screenshot({ path: shot });
  console.log(JSON.stringify({ page: page_, boards: g.boards, sameBoardsAsSolver: sameBoards, cases: data.cases.length,
    mismatches: bad.length, firstMismatches: bad.slice(0, 5), solutionsWinBySimulate: simWins, solutionsWinByPlaying: uiWins,
    screenshot: shot, halfway: half + '/' + way.length + ' moves: ' + stateHalf, noHorizontalScrollAt390: noHScroll, errors, failedRequestsOtherThanFonts: failed.filter(u => !/fonts\.(googleapis|gstatic)/.test(u)) }, null, 1));
  await browser.close();
})();
