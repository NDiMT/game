// the veil page's dead-end call against the solver's dead states, on the same move strings as the main check (scratch)
const { chromium } = require('playwright'); const fs = require('fs'), path = require('path'), { execFileSync } = require('child_process');
(async () => {
  const data = JSON.parse(fs.readFileSync(path.join(__dirname, 'cases.json')));
  const cases = data.cases.filter(c => c.page === 'veil' && !c.sig.startsWith('win'));
  const browser = await chromium.launch(); const page = await browser.newPage();
  await page.goto('file://' + path.join(__dirname, 'play_veil.html')); await page.waitForTimeout(300);
  const dead = await page.evaluate(cs => cs.map(c => window.__game.dead(c.board, c.moves)), cases);
  fs.writeFileSync(path.join(__dirname, 'dead_cases.json'), JSON.stringify(cases.map((c, i) => ({ board: c.board, sig: c.sig, dead: dead[i] }))));
  await browser.close();
  console.log(execFileSync('python3', ['-c', `
import json, veil_trial as V
cs = json.load(open('dead_cases.json')); bad = 0; nd = 0
an = [V.analyse(b) for b in V.BOARDS]
for c in cs:
    a = an[c['board']]
    st = next(s for s in a['dist'] if (f"{s[0][0]},{s[0][1]} {1 if s[1] else 0} " + ('-' if s[1] else 'lost' if s[2] == 'lost' else f"{s[2][0]},{s[2][1]}")) == c['sig'])
    d = st not in a['good']; nd += d
    bad += d != c['dead']
print(f'veil dead-end call: {len(cs)} states checked, {nd} dead, {bad} disagreements with the solver')
`], { cwd: __dirname }).toString());
})();
