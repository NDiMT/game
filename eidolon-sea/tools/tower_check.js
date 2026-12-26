// the drowned house plays itself in a phone's browser: node tower_check.js <url#2auto> <shots dir> [w] [h] [dpr] [seconds] : errors, how far it came, the pace
const { chromium } = require('playwright'); const fs = require('fs');
(async () => {
  const [url, dir, w, h, dpr, sec] = process.argv.slice(2); fs.mkdirSync(dir, { recursive: true });
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const c = await b.newContext({ viewport: { width: +w || 216, height: +h || 468 }, deviceScaleFactor: +dpr || 1, hasTouch: true, isMobile: true, ignoreHTTPSErrors: true }); const p = await c.newPage();
  let bad = 0, end = false, n = 0, lost = 0; const t0 = Date.now(), T = () => ((Date.now() - t0) / 1000).toFixed(0);
  p.on('console', m => { const t = m.text(); if (/error|not found|failed|INVALID_|back buffers|incomplete/i.test(t)) { bad++; if (bad < 6) console.log(T(), 'BAD', t.slice(0, 260)); } if (/^SEA (trial|lost|end|pace)/.test(t)) console.log(T(), t); if (/^SEA lost/.test(t)) lost++; if (/^SEA end/.test(t)) end = true; });
  p.on('pageerror', e => { bad++; console.log('PAGE', String(e).slice(0, 200)); }); await p.goto(url);
  const shot = () => p.screenshot({ path: `${dir}/${String(n++).padStart(2, '0')}.png`, timeout: 30000 }).catch(() => {});
  while (!end && Date.now() - t0 < (+sec || 240) * 1000) { await p.waitForTimeout(6000); await shot(); } if (end) { await p.waitForTimeout(7000); await shot(); await p.waitForTimeout(6000); await shot(); }
  console.log(T(), 'end', end, 'lost', lost, 'bad', bad); await b.close();
})();
