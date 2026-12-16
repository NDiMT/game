// the page's rules against the solver's: node check.js <play.html> <cases.json>
const { chromium } = require('playwright');
const fs = require('fs');
(async () => {
  const [page, file] = process.argv.slice(2);
  const cases = JSON.parse(fs.readFileSync(file));
  const br = await chromium.launch(); const pg = await br.newPage();
  await pg.goto('file://' + require('path').resolve(page));
  const bad = await pg.evaluate(cases => cases.filter(([i, m, want]) => window.__keep.simulate(i, m) !== want)
    .slice(0, 5).map(([i, m, want]) => [i, m, want, window.__keep.simulate(i, m)]), cases);
  console.log(cases.length, 'cases,', bad.length ? 'MISMATCH ' + JSON.stringify(bad) : '0 mismatches');
  await br.close();
})();
