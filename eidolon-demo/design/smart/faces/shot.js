const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: +(process.env.DSF || 1) });
  const errs = []; page.on('pageerror', e => errs.push(String(e)));
  await page.goto('file://' + path.join(__dirname, 'play_faces.html'));
  await page.waitForFunction(() => window.__view);
  const n = await page.evaluate(() => window.__game.boards.length);
  for (let i = 0; i < n; i++) {
    await page.evaluate(i => window.__view.load(i), i); await page.waitForTimeout(300);
    await page.screenshot({ path: path.join(__dirname, `s${i + 1}_start.png`) });
    const way = await page.evaluate(i => document.querySelectorAll('#chips button')[i] && null, i);
    await page.click('#solve').catch(() => {});
    await page.waitForFunction(() => !document.getElementById('msg').hidden, null, { timeout: 60000 });
    const t = await page.evaluate(() => document.getElementById('msg').innerText);
    console.log(i + 1, t.replace(/\n/g, ' | ').slice(0, 80));
    await page.screenshot({ path: path.join(__dirname, `s${i + 1}_end.png`) });
  }
  console.log(errs.length ? 'ERRORS ' + errs.join(' | ') : 'no errors');
  await browser.close();
})();
