// plays the built page as someone who does only what its hints say: node page_check.js <url> <shots dir> [phone|small|wide] ["what ends it"]
const { chromium } = require('playwright');
(async () => {
  const [url, dir, kind, until] = process.argv.slice(2); const fs = require('fs'); fs.mkdirSync(dir, { recursive: true });
  const vp = kind === 'wide' ? { width: 1280, height: 720 } : kind === 'small' ? { width: 216, height: 468 } : { width: 390, height: 844 };
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const c = await b.newContext({ viewport: vp, hasTouch: true, isMobile: kind !== 'wide', ignoreHTTPSErrors: true }); const p = await c.newPage(); const cdp = await c.newCDPSession(p);
  let hint = ['wait', '', [0, 0]], bad = 0, ended = false, n = 0; const t0 = Date.now(), T = () => ((Date.now() - t0) / 1000).toFixed(0);
  p.on('console', m => { const t = m.text(); if (/error|not found|failed/i.test(t)) { bad++; console.log(T(), 'BAD', t.slice(0, 200)); }
    if (t.startsWith('TIDE hint')) { const q = t.split(' | '); hint = [q[0].split(' ')[2], q[1], (q[2].match(/-?[\d.]+/g) || [0, 0]).map(Number)]; console.log(T(), t); } if (t.startsWith(until || 'TIDE end')) ended = true; if (t.startsWith('TIDE ready')) console.log(T(), t); });
  p.on('pageerror', e => { bad++; console.log('PAGE', String(e).slice(0, 200)); });
  await p.goto(url); const shot = async k => p.screenshot({ path: `${dir}/${String(n++).padStart(2, '0')}_${k}.jpg`, type: 'jpeg', quality: 85, timeout: 20000 }).catch(() => {});
  const touch = (type, x, y) => cdp.send('Input.dispatchTouchEvent', { type, touchPoints: type === 'touchEnd' ? [] : [{ x, y }] });
  let last = '';
  while (!ended && Date.now() - t0 < 170000) {
    const [k, w, at] = hint; if (w !== last && w) { await p.waitForTimeout(500); await shot(k); last = w; }
    if (k === 'down' || k === 'up') { const s = k === 'down' ? 1 : -1; let y = vp.height * (0.5 - 0.22 * s); await touch('touchStart', vp.width * .6, y); for (let i = 0; i < 24 && hint[1] === w; i++) { y += s * vp.height * .016; await touch('touchMove', vp.width * .6, y); await p.waitForTimeout(60); } await touch('touchEnd'); await p.waitForTimeout(700); }
    else if (k === 'tap') { await touch('touchStart', at[0] * vp.width, at[1] * vp.height); await p.waitForTimeout(80); await touch('touchEnd'); await p.waitForTimeout(1500); }
    else await p.waitForTimeout(300);
  }
  await p.waitForTimeout(3000); await shot('end'); console.log(T(), 'ended', ended, 'bad', bad); await b.close();
})();
