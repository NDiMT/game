// plays the built page with real touches, as someone who does only what it shows: node page_check.js <url> <shots dir> [w] [h] [dpr]
const { chromium } = require('playwright'); const fs = require('fs');
(async () => {
  const [url, dir, w, h, dpr] = process.argv.slice(2); fs.mkdirSync(dir, { recursive: true }); const vp = { width: +w || 216, height: +h || 468 };
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const c = await b.newContext({ viewport: vp, deviceScaleFactor: +dpr || 1, hasTouch: true, isMobile: vp.width < vp.height, ignoreHTTPSErrors: true }); const p = await c.newPage(), cdp = await c.newCDPSession(p);
  let bad = 0, end = false, lost = false, again = false, atHand = false, ready = false, hint = ['-', '', 0, 0], tapAt = ['', 0, 0, 0], n = 0;      // tapAt: the last mark shown to tap, for the words hide while the sea runs
  const t0 = Date.now(), T = () => ((Date.now() - t0) / 1000).toFixed(0);
  p.on('console', m => { const t = m.text(); if (/error|not found|failed|INVALID_|back buffers|incomplete/i.test(t)) { bad++; console.log(T(), 'BAD', t.slice(0, 260)); } if (/^SEA/.test(t)) console.log(T(), t); if (/^SEA ready/.test(t)) ready = true; if (/^SEA end/.test(t)) end = true; if (/^SEA lost/.test(t)) lost = true; if (/^SEA again/.test(t)) again = true; if (/^SEA at hand/.test(t)) atHand = true; const q = t.match(/^SEA hint (\S+) \| (.*?) \| ([\d.-]+) ([\d.-]+)/); if (q) hint = [q[1], q[2], +q[3], +q[4]]; if (q && q[1].startsWith('tap')) tapAt = [q[1], Date.now(), +q[3], +q[4]]; });
  p.on('pageerror', e => { bad++; console.log('PAGE', String(e).slice(0, 200)); });
  await p.goto(url); const shot = k => p.screenshot({ path: `${dir}/${String(n++).padStart(2, '0')}_${k}.png`, timeout: 30000 }).catch(() => {}), sl = ms => p.waitForTimeout(ms);
  const touch = (type, x, y) => cdp.send('Input.dispatchTouchEvent', { type, touchPoints: type === 'touchEnd' ? [] : [{ x, y, id: 1870329 }] });
  while (!ready && Date.now() - t0 < 60000) await sl(200); const wait = async (f, ms) => { const a = Date.now(); while (!f() && Date.now() - a < ms) await sl(150); return f(); };
  const X = vp.width * .5; const lift = async (until, ms, down) => { let y = vp.height * (down ? .4 : .88); await touch('touchStart', X, y); const a = Date.now(); while (!until() && Date.now() - a < ms) { if (down ? y < vp.height * .9 : y > vp.height * .16) { y -= vp.height * (down ? -.02 : .02); await touch('touchMove', X, y); } await sl(120); } await touch('touchEnd'); };
  const seen = what => hint[0] === 'tap:' + what || (tapAt[0] === 'tap:' + what && Date.now() - tapAt[1] < 1500);
  const tap = async () => { await touch('touchStart', tapAt[2] * vp.width, tapAt[3] * vp.height); await sl(60); await touch('touchEnd'); };
  await wait(() => hint[0] === 'up', 30000); await shot('start');
  if (process.env.LOSE) {                                                     // first the way to be lost: onto the hand, and the sea let down under her
    await lift(() => seen('hand'), 40000); await wait(() => seen('hand'), 20000); await sl(300); await tap(); await wait(() => atHand, 20000); await lift(() => lost, 40000, 1); await shot('falls'); await sl(700); await shot('sinks'); await wait(() => again, 30000); await shot('again'); await sl(1200);
  }
  const aside = async d => { let x = vp.width * (.5 - d / 2), y = vp.height * .6; await touch('touchStart', x, y); for (let i = 0; i < 14; i++) { x += vp.width * d / 14; await touch('touchMove', x, y); await sl(60); } await touch('touchEnd'); await sl(900); };
  await aside(.6); await shot('turned'); await aside(.6); await shot('turned_on'); await aside(-.6); await aside(-.6);      // the eye turns, and back
  for (const what of ['hand', 'gate']) { const is = () => seen(what); for (let k = 0; k < 6 && !is(); k++) { await wait(() => is() || hint[0] === 'up' || hint[0] === 'down', 40000); if (!is()) await lift(() => is() || (hint[0] !== 'up' && hint[0] !== 'down' && hint[0] !== '-'), 30000, hint[0] === 'down'); await wait(is, 3000); } await sl(400); await shot('tap'); await tap(); await sl(1000); await shot('goes_' + what); }
  await wait(() => end, 60000); await shot('in'); await sl(5000); await shot('awake'); if (process.env.STAY) await sl(9000); await shot('end'); console.log(T(), 'reached the end', end, ...(process.env.LOSE ? ['lost', lost, 'and back', again] : []), 'bad', bad); await b.close();
})();
