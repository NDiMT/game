// plays the built page with real touches, as someone who does only what it shows: node page_check.js <url> <shots dir> [w] [h] [dpr]
const { chromium } = require('playwright'); const fs = require('fs');
(async () => {
  const [url, dir, w, h, dpr] = process.argv.slice(2); fs.mkdirSync(dir, { recursive: true }); const vp = { width: +w || 216, height: +h || 468 };
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const c = await b.newContext({ viewport: vp, deviceScaleFactor: +dpr || 1, hasTouch: true, isMobile: vp.width < vp.height, ignoreHTTPSErrors: true }); const p = await c.newPage(), cdp = await c.newCDPSession(p);
  let bad = 0, end = false, ready = false, hint = ['-', '', 0, 0], n = 0; const t0 = Date.now(), T = () => ((Date.now() - t0) / 1000).toFixed(0);
  p.on('console', m => { const t = m.text(); if (/error|not found|failed|INVALID_|back buffers|incomplete/i.test(t)) { bad++; console.log(T(), 'BAD', t.slice(0, 260)); } if (/^SEA/.test(t)) console.log(T(), t); if (/^SEA ready/.test(t)) ready = true; if (/^SEA end/.test(t)) end = true; const q = t.match(/^SEA hint (\S+) \| (.*?) \| ([\d.-]+) ([\d.-]+)/); if (q) hint = [q[1], q[2], +q[3], +q[4]]; });
  p.on('pageerror', e => { bad++; console.log('PAGE', String(e).slice(0, 200)); });
  await p.goto(url); const shot = k => p.screenshot({ path: `${dir}/${String(n++).padStart(2, '0')}_${k}.png`, timeout: 30000 }).catch(() => {}), sl = ms => p.waitForTimeout(ms);
  const touch = (type, x, y) => cdp.send('Input.dispatchTouchEvent', { type, touchPoints: type === 'touchEnd' ? [] : [{ x, y, id: 1870329 }] });
  while (!ready && Date.now() - t0 < 60000) await sl(200); const wait = async (f, ms) => { const a = Date.now(); while (!f() && Date.now() - a < ms) await sl(150); return f(); };
  const X = vp.width * .5; const lift = async (until, ms) => { let y = vp.height * .88; await touch('touchStart', X, y); const a = Date.now(); while (!until() && Date.now() - a < ms) { if (y > vp.height * .16) { y -= vp.height * .035; await touch('touchMove', X, y); } await sl(120); } await touch('touchEnd'); };
  const tap = async () => { await touch('touchStart', hint[2] * vp.width, hint[3] * vp.height); await sl(60); await touch('touchEnd'); };
  await wait(() => hint[0] === 'up', 30000); await shot('start');
  for (const what of ['hand', 'temple']) { await wait(() => hint[0] === 'up', 40000); await lift(() => hint[1] === 'Let go', 40000); await shot('let_go'); await wait(() => hint[0] === 'tap:' + what, 40000); await sl(400); await shot('tap'); await tap(); await sl(1500); await shot('at_' + what); }
  await wait(() => hint[0] === 'up', 40000); await lift(() => end, 60000); await shot('covered'); await sl(5000); await shot('awake'); await sl(9000); await shot('end'); console.log(T(), 'reached the end', end, 'bad', bad); await b.close();
})();
