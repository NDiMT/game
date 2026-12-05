<script>
(() => {
  const TOWER = /*TOWER*/;
  const DV = { U: [0, -1], R: [1, 0], D: [0, 1], L: [-1, 0] }, CW = ['U', 'R', 'D', 'L'];
  const key = p => p[0] + ',' + p[1], unkey = k => k.split(',').map(Number);
  const eq = (a, c) => !!a && !!c && a[0] === c[0] && a[1] === c[1];
  const add = (p, v) => [p[0] + v[0], p[1] + v[1]];
  const sgn = a => (a > 0) - (a < 0);
  const vd = v => CW.find(k => DV[k][0] === v[0] && DV[k][1] === v[1]);

  // ---- the rules, as the solver (faces_tower.py) has them ----
  function parse(T) {
    const b = { T, F: T.floors, floorOf: new Map(), kind: new Map(), plate: new Map(), bridge: new Map(), stairs: new Map(), stairList: [], shaft: new Map(), shaftList: [], S: null, G: null };
    T.floors.forEach((F, fi) => {
      const [ox, oy] = F.at;
      F.rows.forEach((r, y) => [...r].forEach((c, x) => {
        const q = [ox + x, oy + y], k = key(q); b.floorOf.set(k, fi); b.kind.set(k, c);
        if (c === 'S') b.S = q;
        if (c === 'G') b.G = q;
        if ('abcd'.includes(c)) b.plate.set(k, c.toUpperCase());
        if ('ABCD'.includes(c)) b.bridge.set(k, c);
      }));
    });
    for (const [foot, d, head] of T.stairs || []) {
      const v = DV[d], back = vd([-v[0], -v[1]]);
      b.stairs.set(key(foot) + '|' + d, head); b.stairs.set(key(head) + '|' + back, foot);
      b.stairList.push({ foot, d, head, lo: b.floorOf.get(key(foot)), hi: b.floorOf.get(key(head)) });
    }
    for (const [a, da, c, dc] of T.shafts || []) { b.shaft.set(key(a), [c, DV[dc]]); b.shaft.set(key(c), [a, DV[da]]); b.shaftList.push([a, c]); }
    b.face0 = DV[T.face || 'U']; b.her0 = T.her || '-';
    return b;
  }
  const sortSts = a => a.slice().sort((p, q) => p.p[0] - q.p[0] || p.p[1] - q.p[1] || (p.f < q.f ? -1 : p.f > q.f ? 1 : 0) || p.w[0] - q.w[0] || p.w[1] - q.w[1]);
  const start = b => ({ h: b.S, hf: b.face0, hface: b.her0, sts: sortSts(b.T.statues.map(([p, f, d]) => ({ p, f, w: DV[d] }))), stones: new Set() });
  function ground(b, q, ups) {
    const c = b.kind.get(key(q));
    if (c === undefined) return false;
    if ('.Sabcd'.includes(c)) return true;
    if ('ABCD'.includes(c)) return ups.has(c);
    return false;
  }
  const upsOf = (b, places) => new Set(places.map(key).filter(k => b.plate.has(k)).map(k => b.plate.get(k)));
  function gazes(b, h, hf, hface, sts, stones) {      // every Gorgon's look: its segments floor by floor, and what it falls on
    const bodies = new Map(sts.map(s => [key(s.p), s.f])), out = [];
    const lookers = sts.filter(s => s.f === 'G').map(s => [s.p, s.w]);
    if (hface === 'G') lookers.push([h, hf]);
    for (const [p0, d0] of lookers) {
      let c = p0, d = d0, fl = b.floorOf.get(key(p0)), hit = null;
      const segs = [{ fl, pts: [p0], edge: null, end: null }], seen = new Set();
      while (true) {
        const n = add(c, d), seg = segs[segs.length - 1];
        if (b.floorOf.get(key(n)) !== fl) { seg.edge = n; break; }
        c = n; const kc = key(c), sk = kc + '|' + d;
        if (seen.has(sk)) break;
        seen.add(sk); seg.pts.push(c);
        const k = b.kind.get(kc);
        if (k === '#' || k === 'G' || stones.has(kc)) { seg.end = 'block'; break; }
        if (eq(c, h)) { if (hface !== '-') hit = ['her', c]; seg.end = 'body'; break; }
        if (bodies.has(kc)) { if (bodies.get(kc) !== '-') hit = ['statue', c]; seg.end = 'body'; break; }
        if (k === '*') {
          if (b.shaft.has(kc)) { const [o, dout] = b.shaft.get(kc); seg.end = 'shaft'; c = o; d = dout; fl = b.floorOf.get(key(o)); segs.push({ fl, pts: [o], edge: null, end: null }); continue; }
          seg.end = 'block'; break;
        }
      }
      out.push({ from: p0, segs, hit });
    }
    return out;
  }
  function settle(b, h, hf, hface, sts, stones, ev) {
    while (true) {
      const G = gazes(b, h, hf, hface, sts, stones);
      if (G.some(g => g.hit && g.hit[0] === 'her')) return { r: 'caught', why: 'gaze' };
      const hit = new Set(G.filter(g => g.hit).map(g => key(g.hit[1])));
      if (hit.size) { ev.push(['stone', [...hit], sts.filter(s => hit.has(key(s.p))).map(s => s.f)]); sts = sts.filter(s => !hit.has(key(s.p))); stones = new Set([...stones, ...hit]); continue; }
      const u = upsOf(b, [h, ...sts.map(s => s.p), ...[...stones].map(unkey)]);
      if (b.bridge.has(key(h)) && !u.has(b.bridge.get(key(h)))) return { r: 'fell', why: 'bridge' };
      const sunk = new Set([...sts.map(s => key(s.p)), ...stones].filter(k => b.bridge.has(k) && !u.has(b.bridge.get(k))));
      if (sunk.size) { ev.push(['sunk', [...sunk]]); sts = sts.filter(s => !sunk.has(key(s.p))); stones = new Set([...stones].filter(k => !sunk.has(k))); continue; }
      return { r: 'ok', sts, stones };
    }
  }
  const fOfB = (b, p) => b.floorOf.get(key(p));
  function step(b, st, dn) {
    let { h, hf, hface, sts, stones } = st;
    const d = DV[dn], q = add(h, d), kq = key(q), fh = fOfB(b, h), ev = [];
    const bodies = new Map(sts.map(s => [key(s.p), s]));
    const u0 = upsOf(b, [h, ...sts.map(s => s.p), ...[...stones].map(unkey)]);
    let nh, act;
    const sk = key(h) + '|' + dn;
    if (b.stairs.has(sk)) {
      nh = b.stairs.get(sk); const kn = key(nh);
      if (bodies.has(kn) || stones.has(kn) || !ground(b, nh, u0)) return { kind: 'blocked' };
      act = 'stair';
    } else if (bodies.has(kq) && b.floorOf.get(kq) === fh) {
      const s = bodies.get(kq);
      if (s.f === '-' && hface === '-') return { kind: 'blocked' };
      const theirs = s.f;
      sts = sortSts(sts.map(t => eq(t.p, q) ? { p: t.p, f: hface, w: t.w } : t));
      hface = theirs; nh = h; act = 'swap'; ev.push(['swap', kq]);
    } else if (b.G && eq(q, b.G) && b.floorOf.get(kq) === fh) {
      if (hface !== 'I') return { kind: 'blocked', why: 'gate' };
      return { kind: 'win', act: 'move', h: q };
    } else if (b.floorOf.get(kq) === fh && ground(b, q, u0) && !stones.has(kq)) { nh = q; act = 'move'; }
    else return { kind: 'blocked' };
    hf = d;
    const moved = [];
    const ione = sts.find(s => s.f === 'I'), target = hface === 'I' ? nh : (ione ? ione.p : null);
    if (target) {
      const tf = fOfB(b, target);
      const movers = sts.filter(s => s.f === 'F' && fOfB(b, s.p) === tf).map(s => ({ m: s.p, who: 'statue' }));
      if (hface === 'F' && fOfB(b, nh) === tf) movers.push({ m: nh, who: 'her' });
      const dist = m => Math.abs(m[0] - target[0]) + Math.abs(m[1] - target[1]);
      movers.sort((p, q2) => dist(p.m) - dist(q2.m) || p.m[0] - q2.m[0] || p.m[1] - q2.m[1] || (p.who < q2.who ? -1 : p.who > q2.who ? 1 : 0));
      const cur = new Map(sts.map(s => [key(s.p), { f: s.f, w: s.w }]));
      const u = upsOf(b, [nh, ...[...cur.keys()].map(unkey), ...[...stones].map(unkey)]);
      for (const { m, who } of movers) {
        if (who === 'statue' && !cur.has(key(m))) continue;
        const dx = target[0] - m[0], dy = target[1] - m[1];
        const tries = Math.abs(dx) >= Math.abs(dy) ? [[sgn(dx), 0], [0, sgn(dy)]] : [[0, sgn(dy)], [sgn(dx), 0]];
        for (const t of tries) {
          if (!t[0] && !t[1]) continue;
          const n = add(m, t), kn = key(n);
          if (who === 'statue' && eq(n, nh)) { if (hface === 'I') return { kind: 'caught', why: 'faithful', by: m, h: nh, act, ev, moved }; continue; }
          if (cur.has(kn) || stones.has(kn) || eq(n, nh) || fOfB(b, n) !== tf || (b.G && eq(n, b.G))) continue;
          if (!ground(b, n, u)) continue;
          if (who === 'statue') { const v = cur.get(key(m)); cur.delete(key(m)); cur.set(kn, { f: v.f, w: t }); moved.push([m, n]); }
          else { moved.push(['her', nh, n]); nh = n; hf = t; }
          break;
        }
      }
      sts = sortSts([...cur].map(([k, v]) => ({ p: unkey(k), f: v.f, w: v.w })));
      if (moved.length) ev.push(['moved', moved]);
    }
    const s2 = settle(b, nh, hf, hface, sts, stones, ev);
    if (s2.r !== 'ok') return { kind: s2.r, why: s2.why, h: nh, act, ev, moved, hface };
    return { kind: act, act, h: nh, st: { h: nh, hf, hface, sts: s2.sts, stones: s2.stones }, ev, moved };
  }
  const sig = st => [key(st.h), vd(st.hf), st.hface, st.sts.map(s => key(s.p) + ':' + s.f + ':' + vd(s.w)).sort().join(';'), [...st.stones].sort().join(';')].join(' ');
  window.__game = {
    simulate(moves) {      // the state after the moves, or how it ended and at which move
      const b = parse(TOWER); let st = start(b);
      for (let n = 0; n < moves.length; n++) {
        const r = step(b, st, moves[n]);
        if (r.kind === 'win' || r.kind === 'caught' || r.kind === 'fell') return r.kind + ' ' + n;
        if (r.kind !== 'blocked') st = r.st;
      }
      return sig(st);
    },
    way: () => TOWER.way
  };

  // ---- drawing: the game's eye, isometric from the front corner, following her ----
  const cv = document.getElementById('cv'), ctx = cv.getContext('2d');
  const COL = { sea: '#b4bad8', shim: '#c9cde3', top: '#faf6f4', topE: '#d9cfd5', side1: '#8a7a8c', side2: '#6f5f71', way: '#c79a84',
    bronze: '#b58248', bronzeL: '#e0b574', bronzeD: '#7a5131', pool: '#a9b3d6', stone: '#e4d9d6', stone1: '#b3a5ae', stone2: '#958794',
    course: 'rgba(100,86,104,0.32)', pierE: '#a99aa6' };
  const LCOL = { A: '#d07a58', B: '#5f93b0', C: '#9675c0', D: '#cfa648' };
  const FACE = { I: { body: ['#fbf3f1', '#e6cfd2'] }, F: { body: ['#ddd3f0', '#ab9cc8'] }, G: { body: ['#cdb79a', '#8f6f4f'] }, '-': { body: ['#e9e3e3', '#b9aeb3'] } };
  const NAMES = { I: 'της Ιόνης', F: 'του Πιστού', G: 'της Γοργούς', '-': 'κανένα' };
  const SHN = ['α', 'β', 'γ', 'δ'];
  let b, st, TW = 40, TH = 20, ZH = 20, cam = [0, 0], dpr = 1, Wd = 400, Hd = 520;
  const SLAB = 0.22, LZ = 0.72;
  const view = { her: [0, 0, 0, 0], layer: 'f0', bump: [0, 0], herFace: '-', flash: 0, whole: false, fig: new Map(), sinkA: new Map(), red: 0, hideGaze: false, swapFly: null };
  const scr0 = (x, y, z) => [(x - y) * TW / 2, (x + y) * TH / 2 - z * ZH];
  const scr = (x, y, z) => { const p = scr0(x, y, z); return [p[0] - cam[0], p[1] - cam[1]]; };
  const depth = p => p[0] + p[1];
  const fOf = p => b.floorOf.get(key(p));
  const hOf = p => { const f = fOf(p); return f === undefined ? 0 : b.F[f].h; };
  function poly(pts) { ctx.beginPath(); pts.forEach(([x, y], i) => (i ? ctx.lineTo : ctx.moveTo).call(ctx, x, y)); ctx.closePath(); }
  function boxR(x0, y0, x1, y1, z0, z1, top, s1, s2, edge) {
    poly([scr(x1, y0, z1), scr(x1, y1, z1), scr(x1, y1, z0), scr(x1, y0, z0)]); ctx.fillStyle = s1; ctx.fill(); ctx.strokeStyle = edge; ctx.lineWidth = 1; ctx.stroke();
    poly([scr(x0, y1, z1), scr(x1, y1, z1), scr(x1, y1, z0), scr(x0, y1, z0)]); ctx.fillStyle = s2; ctx.fill(); ctx.stroke();
    poly([scr(x0, y0, z1), scr(x1, y0, z1), scr(x1, y1, z1), scr(x0, y1, z1)]); ctx.fillStyle = top; ctx.fill(); ctx.stroke();
  }
  const box = (x, y, z0, z1, top, s1, s2, edge, i = 0.03) => boxR(x + i, y + i, x + 1 - i, y + 1 - i, z0, z1, top, s1, s2, edge);
  function cylinder(x, y, z0, z1, r, top, side, edge) {
    const a = scr(x, y, z0), c = scr(x, y, z1), rx = r * TW / Math.SQRT2, ry = r * TH / Math.SQRT2;
    const g = ctx.createLinearGradient(a[0] - rx, 0, a[0] + rx, 0);
    g.addColorStop(0, side[0]); g.addColorStop(0.55, side[1]); g.addColorStop(1, side[2]);
    ctx.fillStyle = g; ctx.strokeStyle = edge; ctx.lineWidth = 1;
    ctx.beginPath(); ctx.moveTo(a[0] - rx, a[1]); ctx.lineTo(c[0] - rx, c[1]); ctx.ellipse(c[0], c[1], rx, ry, 0, Math.PI, 0, true);
    ctx.lineTo(a[0] + rx, a[1]); ctx.ellipse(a[0], a[1], rx, ry, 0, 0, Math.PI); ctx.closePath(); ctx.fill(); ctx.stroke();
    if (top) { ctx.beginPath(); ctx.ellipse(c[0], c[1], rx, ry, 0, 0, Math.PI * 2); ctx.fillStyle = top; ctx.fill(); ctx.stroke(); }
  }
  function label(x, y, z, txt, col) {
    const c = scr(x, y, z); ctx.font = `600 ${Math.max(10, TW * 0.26)}px Inter, system-ui, sans-serif`; ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
    ctx.lineWidth = 3; ctx.strokeStyle = 'rgba(42,32,48,0.75)'; ctx.strokeText(txt, c[0], c[1]); ctx.fillStyle = col; ctx.fillText(txt, c[0], c[1]);
  }
  // a face, drawn as a small mask: Ione's serene, the Faithful's lilac and wide-eyed, the Gorgon's bronze with serpents
  function mask(cx, cy, r, f, look) {
    if (f === '-') return;
    ctx.save();
    if (f === 'G') {
      ctx.lineCap = 'round';
      for (let k = 0; k < 9; k++) { const t = Math.PI * (0.05 + 0.9 * k / 8), sx = cx + Math.cos(Math.PI + t) * r * 1.05, sy = cy - Math.sin(t) * r * 0.95;
        ctx.strokeStyle = k % 2 ? '#6b7a3a' : '#7d5a30'; ctx.lineWidth = Math.max(1.6, r * 0.22); ctx.beginPath(); ctx.moveTo(cx + Math.cos(Math.PI + t) * r * 0.6, cy - Math.sin(t) * r * 0.55); ctx.quadraticCurveTo(sx + Math.cos(t * 3) * r * 0.3, sy - r * 0.25, sx + Math.cos(Math.PI + t) * r * 0.35, sy - r * 0.1); ctx.stroke(); }
    }
    const fill = f === 'I' ? '#fcf4f1' : f === 'F' ? '#d9cdf2' : '#a8805a', edge = f === 'I' ? '#c98f97' : f === 'F' ? '#7a68a8' : '#5a3a22';
    if (f === 'I') { const g = ctx.createRadialGradient(cx, cy, 0, cx, cy, r * 2.2); g.addColorStop(0, 'rgba(255,230,232,0.75)'); g.addColorStop(1, 'rgba(255,230,232,0)'); ctx.fillStyle = g; ctx.beginPath(); ctx.arc(cx, cy, r * 2.2, 0, Math.PI * 2); ctx.fill(); }
    ctx.fillStyle = fill; ctx.strokeStyle = edge; ctx.lineWidth = 1.6; ctx.beginPath(); ctx.ellipse(cx, cy, r * 0.78, r, 0, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
    const lx = look ? look[0] * r * 0.18 : 0, ly = look ? look[1] * r * 0.12 : 0;
    ctx.strokeStyle = edge; ctx.fillStyle = f === 'G' ? '#ff5a46' : edge; ctx.lineWidth = Math.max(1.2, r * 0.13);
    for (const s of [-1, 1]) {
      const ex = cx + s * r * 0.3 + lx, ey = cy - r * 0.12 + ly;
      if (f === 'I') { ctx.beginPath(); ctx.arc(ex, ey, r * 0.16, 0.15 * Math.PI, 0.85 * Math.PI); ctx.stroke(); }
      else { ctx.beginPath(); ctx.arc(ex, ey, r * (f === 'G' ? 0.13 : 0.11), 0, Math.PI * 2); ctx.fill(); }
    }
    ctx.beginPath(); if (f === 'I') ctx.arc(cx + lx * 0.5, cy + r * 0.38, r * 0.16, 0.2 * Math.PI, 0.8 * Math.PI); else { ctx.moveTo(cx - r * 0.18 + lx * 0.5, cy + r * 0.45); ctx.lineTo(cx + r * 0.18 + lx * 0.5, cy + r * 0.45); } ctx.stroke();
    ctx.restore();
  }
  const lookOn = w => { const a = scr0(0, 0, 0), c = scr0(w[0], w[1], 0), n = Math.hypot(c[0] - a[0], c[1] - a[1]) || 1; return [(c[0] - a[0]) / n, (c[1] - a[1]) / n]; };
  function statue(x, y, z, f, w, stone, a = 1) {      // a veiled body; its face as a mask over it; stone grey and cracked
    const [cx, cy] = scr(x, y, z), r = TW * 0.15, s = stone || 0;
    ctx.save(); ctx.globalAlpha = a;
    ctx.fillStyle = 'rgba(70,60,90,0.3)'; ctx.beginPath(); ctx.ellipse(cx + 2, cy + 1, r * 1.2, r * 0.5, 0, 0, Math.PI * 2); ctx.fill();
    const F = FACE[f] || FACE['-'], mix = (c1, c2) => { const p = hh => [1, 3, 5].map(i => parseInt(hh.slice(i, i + 2), 16)); const A = p(c1), B2 = p(c2); return `rgb(${A.map((v, i) => Math.round(v + (B2[i] - v) * s)).join(',')})`; };
    const g = ctx.createLinearGradient(cx - r, 0, cx + r, 0); g.addColorStop(0, mix(F.body[0], '#8f8584')); g.addColorStop(1, mix(F.body[1], '#605858'));
    ctx.fillStyle = g; ctx.beginPath(); ctx.moveTo(cx - r * 1.05, cy); ctx.quadraticCurveTo(cx - r * 0.95, cy - r * 1.6, cx - r * 0.5, cy - r * 2.5);
    ctx.quadraticCurveTo(cx, cy - r * 3.5, cx + r * 0.5, cy - r * 2.5); ctx.quadraticCurveTo(cx + r * 0.95, cy - r * 1.6, cx + r * 1.05, cy); ctx.closePath(); ctx.fill();
    ctx.strokeStyle = s > 0.5 ? '#3f3838' : '#6d6080'; ctx.lineWidth = 1.8; ctx.stroke();
    ctx.strokeStyle = 'rgba(109,96,128,0.45)'; ctx.lineWidth = 1.1;
    for (const o of [-0.35, 0.05, 0.42]) { ctx.beginPath(); ctx.moveTo(cx + o * r, cy - r * 2.3); ctx.quadraticCurveTo(cx + o * r * 1.6, cy - r * 1.2, cx + o * r * 1.9, cy); ctx.stroke(); }
    if (s > 0.5) { ctx.strokeStyle = 'rgba(40,34,34,0.75)'; ctx.lineWidth = 1.1; ctx.beginPath(); ctx.moveTo(cx - r * 0.3, cy - r * 2.9); ctx.lineTo(cx - r * 0.05, cy - r * 2.2); ctx.lineTo(cx - r * 0.35, cy - r * 1.5); ctx.lineTo(cx + r * 0.1, cy - r * 0.8); ctx.stroke(); }
    ctx.restore();
    if (s < 0.5 && f !== '-') { ctx.save(); ctx.globalAlpha = a * (1 - s * 2); mask(cx, cy - r * 2.35, r * 0.62, f, lookOn(w)); ctx.restore(); }
  }
  function her(x, y, z, f, w) {
    const [cx0, cy0] = scr(x, y, z), cx = cx0 + view.bump[0], cy = cy0 + view.bump[1], r = TW * 0.13;
    ctx.save();
    ctx.fillStyle = 'rgba(70,60,90,0.3)'; ctx.beginPath(); ctx.ellipse(cx + 2, cy + 1, r * 1.2, r * 0.5, 0, 0, Math.PI * 2); ctx.fill();
    ctx.fillStyle = '#fcfaf8'; ctx.strokeStyle = '#463a4a'; ctx.lineWidth = 2;
    ctx.beginPath(); ctx.moveTo(cx - r, cy); ctx.lineTo(cx - r * 0.7, cy - r * 2.2); ctx.lineTo(cx + r * 0.7, cy - r * 2.2); ctx.lineTo(cx + r, cy); ctx.closePath(); ctx.fill(); ctx.stroke();
    ctx.save(); ctx.clip(); ctx.strokeStyle = '#bb6243'; ctx.lineWidth = Math.max(2, r * 0.28);
    for (const o of [0.4, 1.0, 1.6]) { ctx.beginPath(); ctx.moveTo(cx - r, cy - o * r - r * 0.25); ctx.lineTo(cx + r, cy - o * r + r * 0.25); ctx.stroke(); }
    ctx.restore();
    if (f === '-') { ctx.fillStyle = '#f1ebe8'; ctx.beginPath(); ctx.arc(cx, cy - r * 2.65, r * 0.62, 0, Math.PI * 2); ctx.fill(); ctx.stroke(); }
    ctx.restore();
    if (f !== '-') mask(cx, cy - r * 2.7, r * 0.72, f, lookOn(w));
  }
  function wedge(p, w, col) {      // the way a body looks, a small mark on its slab
    const cx = p[0] + 0.5, cy = p[1] + 0.5, z = hOf(p) + SLAB + 0.01, pr = [-w[1], w[0]];
    poly([scr(cx + w[0] * 0.44, cy + w[1] * 0.44, z), scr(cx + w[0] * 0.28 + pr[0] * 0.1, cy + w[1] * 0.28 + pr[1] * 0.1, z), scr(cx + w[0] * 0.28 - pr[0] * 0.1, cy + w[1] * 0.28 - pr[1] * 0.1, z)]);
    ctx.fillStyle = col; ctx.fill();
  }
  function columnAt(p) {
    const [x, y] = p, z = hOf(p);
    box(x, y, z, z + SLAB, COL.top, COL.side1, COL.side2, COL.topE, 0.04);
    cylinder(x + 0.5, y + 0.5, z + SLAB, z + SLAB + 1.5, 0.2, '#f7f2f0', ['#f3eef0', '#ddd3d8', '#b9abb5'], COL.pierE);
  }
  function plateAt(p, held) {
    const L = b.plate.get(key(p)), c = LCOL[L], z = hOf(p) + SLAB + (held ? 0.0 : 0.02), [x, y] = p, s = 0.3;
    poly([scr(x + 0.5 - s, y + 0.5 - s, z), scr(x + 0.5 + s, y + 0.5 - s, z), scr(x + 0.5 + s, y + 0.5 + s, z), scr(x + 0.5 - s, y + 0.5 + s, z)]);
    ctx.fillStyle = c; ctx.globalAlpha = held ? 1 : 0.85; ctx.fill(); ctx.globalAlpha = 1; ctx.strokeStyle = 'rgba(70,40,30,0.6)'; ctx.lineWidth = 1.2; ctx.stroke();
    label(x + 0.5, y + 0.5, z + 0.02, L.toLowerCase(), '#fff8f0');
  }
  function bridgeAt(p, up) {
    const L = b.bridge.get(key(p)), c = LCOL[L], [x, y] = p, z = hOf(p), u = view.sinkA.has(key(p)) ? view.sinkA.get(key(p)) : (up ? 1 : 0);
    if (u < 0.03) {
      poly([scr(x + 0.08, y + 0.08, z), scr(x + 0.92, y + 0.08, z), scr(x + 0.92, y + 0.92, z), scr(x + 0.08, y + 0.92, z)]);
      ctx.strokeStyle = c; ctx.globalAlpha = 0.6; ctx.lineWidth = 1.5; ctx.setLineDash([4, 3]); ctx.stroke(); ctx.setLineDash([]); ctx.globalAlpha = 1;
      label(x + 0.5, y + 0.5, z, L, c);
      return;
    }
    const z1 = z + SLAB * u - (1 - u) * 0.2;
    box(x, y, z - 0.2, z1, COL.top, COL.side1, COL.side2, c, 0.05);
    poly([scr(x + 0.12, y + 0.12, z1), scr(x + 0.88, y + 0.12, z1), scr(x + 0.88, y + 0.88, z1), scr(x + 0.12, y + 0.88, z1)]);
    ctx.strokeStyle = c; ctx.lineWidth = 2; ctx.stroke();
    label(x + 0.5, y + 0.5, z1, L, c);
  }
  function mouthAt(p, n) {      // a bronze shaft's mouth: a funnel on a short post, its pair's letter
    const [x, y] = p, z = hOf(p);
    cylinder(x + 0.5, y + 0.5, z, z + LZ - 0.12, 0.12, null, ['#cfc3cb', '#a2939f', '#7d6f7b'], COL.pierE);
    cylinder(x + 0.5, y + 0.5, z + LZ - 0.12, z + LZ + 0.1, 0.3, '#2a2026', [COL.bronzeL, COL.bronze, COL.bronzeD], COL.bronzeD);
    label(x + 0.5, y + 0.5, z + LZ + 0.55, SHN[n] || '·', COL.bronzeL);
  }
  function gateAt(p) {      // two Doric columns and their lintel across the way to it, the opening white, an empty face on it
    const [x, y] = p, z = hOf(p) + SLAB;
    const alongX = [[1, 0], [-1, 0]].some(v => { const q = add(p, v), k = b.kind.get(key(q)); return fOf(q) === fOf(p) && k && k !== '~'; });
    const c = (px, py) => cylinder(px, py, z, z + 2.2, 0.17, '#f4efee', ['#f3eef0', '#ddd3d8', '#b9abb5'], '#a99aa6');
    const P = (u, w, hh) => alongX ? scr(x + w, y + u, hh) : scr(x + u, y + w, hh);
    const Q = (u, w) => alongX ? [x + w, y + u] : [x + u, y + w];
    ctx.fillStyle = st.hface === 'I' ? 'rgba(255,252,240,0.95)' : 'rgba(255,252,240,0.55)'; poly([P(0.12, 0.5, z), P(0.88, 0.5, z), P(0.88, 0.5, z + 2.15), P(0.12, 0.5, z + 2.15)]); ctx.fill();
    c(...Q(-0.02, 0.5)); c(...Q(1.02, 0.5));
    const l0 = Q(-0.25, 0.25), l1 = Q(1.25, 0.75);
    boxR(Math.min(l0[0], l1[0]), Math.min(l0[1], l1[1]), Math.max(l0[0], l1[0]), Math.max(l0[1], l1[1]), z + 2.2, z + 2.55, COL.top, COL.side1, COL.side2, COL.topE);
    poly([P(-0.25, 0.5, z + 2.55), P(0.5, 0.5, z + 3.05), P(1.25, 0.5, z + 2.55)]); ctx.fillStyle = '#efe7e5'; ctx.fill(); ctx.strokeStyle = COL.topE; ctx.stroke();
    mask(...scr(...Q(0.5, 0.5), z + 2.75), TW * 0.075, 'I', null);
  }
  function drawSeg(seg) {      // the Gorgon's gaze, red, at the height of the eyes
    const z = b.F[seg.fl].h + LZ, pts = seg.pts.map(p => scr(p[0] + 0.5, p[1] + 0.5, z));
    if (seg.edge) { const p = seg.pts[seg.pts.length - 1], e = seg.edge; pts.push(scr(p[0] + 0.5 + (e[0] - p[0]) * 0.5, p[1] + 0.5 + (e[1] - p[1]) * 0.5, z)); }
    if (pts.length < 2) return;
    const line = (w, c) => { ctx.strokeStyle = c; ctx.lineWidth = w; ctx.lineCap = 'round'; ctx.lineJoin = 'round'; ctx.beginPath(); pts.forEach(([px, py], n) => (n ? ctx.lineTo : ctx.moveTo).call(ctx, px, py)); ctx.stroke(); };
    line(TW * 0.16, 'rgba(230,70,60,0.14)'); line(TW * 0.07, 'rgba(235,85,70,0.45)'); line(Math.max(1.5, TW * 0.03), 'rgba(255,120,100,0.95)');
  }
  let GZ = [];      // the gazes as they stand
  function basin(f, front) {
    const F = b.F[f], [x0, y0] = F.at, x1 = x0 + F.rows[0].length, y1 = y0 + F.rows.length, z = F.h, t = 0.16;
    if (!front) {
      boxR(x0, y0, x1, y1, -0.5, z, COL.pool, COL.stone1, COL.stone2, '#7c6d7a');
      ctx.strokeStyle = COL.course; ctx.lineWidth = 1;
      for (let c = -0.2; c < z - 0.25; c += 0.42) {
        let a = scr(x1, y0, c), e = scr(x1, y1, c); ctx.beginPath(); ctx.moveTo(a[0], a[1]); ctx.lineTo(e[0], e[1]); ctx.stroke();
        a = scr(x0, y1, c); ctx.beginPath(); ctx.moveTo(a[0], a[1]); ctx.lineTo(e[0], e[1]); ctx.stroke();
      }
      ctx.strokeStyle = 'rgba(122,81,49,0.5)'; ctx.lineWidth = Math.max(1.5, TW * 0.04);
      let a = scr(x1, y0, z - 0.2), e = scr(x1, y1, z - 0.2); ctx.beginPath(); ctx.moveTo(a[0], a[1]); ctx.lineTo(e[0], e[1]); ctx.stroke();
      a = scr(x0, y1, z - 0.2); ctx.beginPath(); ctx.moveTo(a[0], a[1]); ctx.lineTo(e[0], e[1]); ctx.stroke();
      boxR(x0 - t, y0 - t, x1, y0, z - 0.05, z + 0.1, COL.stone, COL.stone1, COL.stone2, '#8c7d8a');
      boxR(x0 - t, y0, x0, y1, z - 0.05, z + 0.1, COL.stone, COL.stone1, COL.stone2, '#8c7d8a');
      label(x0 - 0.45, y1 - 0.2, z + 0.4, String(f + 1), 'rgba(243,233,225,0.85)');
    } else {
      boxR(x1, y0 - t, x1 + t, y1 + t, z - 0.05, z + 0.1, COL.stone, COL.stone1, COL.stone2, '#8c7d8a');
      boxR(x0 - t, y1, x1, y1 + t, z - 0.05, z + 0.1, COL.stone, COL.stone1, COL.stone2, '#8c7d8a');
    }
  }
  const settled = () => !busy;
  function wayAt(p, u) {      // the way's line from a slab toward each place she can step to
    const z = hOf(p) + SLAB, a = scr(p[0] + 0.5, p[1] + 0.5, z), f = fOf(p);
    ctx.strokeStyle = COL.way; ctx.lineWidth = Math.max(2, TW * 0.035); ctx.lineCap = 'round';
    for (const [dn, v] of Object.entries(DV)) {
      const q = add(p, v), stair = b.stairs.has(key(p) + '|' + dn);
      if (!stair && (fOf(q) !== f || !(ground(b, q, u) || eq(q, b.G)))) continue;
      const c = scr(p[0] + 0.5 + v[0] * 0.5, p[1] + 0.5 + v[1] * 0.5, z); ctx.beginPath(); ctx.moveTo(a[0], a[1]); ctx.lineTo(c[0], c[1]); ctx.stroke();
    }
    if (!b.plate.has(key(p))) { ctx.fillStyle = COL.way; ctx.beginPath(); ctx.ellipse(a[0], a[1], Math.max(2.5, TW * 0.05), Math.max(1.4, TH * 0.05), 0, 0, Math.PI * 2); ctx.fill(); }
  }
  function floorLayer(f) {
    basin(f, false);
    const F = b.F[f], [ox, oy] = F.at, z = F.h, things = [], u = view.u;
    const held = new Set([key(st.h), ...st.sts.map(s => key(s.p)), ...st.stones]);
    F.rows.forEach((r, y) => [...r].forEach((c, x) => {
      const p = [ox + x, oy + y], k = key(p), d = depth(p);
      if ('.Sabcd*G'.includes(c)) {
        things.push({ d, o: 0, f: () => box(p[0], p[1], z, z + SLAB, COL.top, COL.side1, COL.side2, COL.topE, 0.04) });
        if (b.plate.has(k)) things.push({ d: d + 0.02, o: 1, f: () => plateAt(p, held.has(k)) });
        if (c === 'S') things.push({ d: d + 0.03, o: 1, f: () => { ctx.strokeStyle = 'rgba(154,122,108,0.7)'; ctx.lineWidth = Math.max(1.5, TH * 0.06); poly([scr(p[0] + 0.18, p[1] + 0.18, z + SLAB), scr(p[0] + 0.82, p[1] + 0.18, z + SLAB), scr(p[0] + 0.82, p[1] + 0.82, z + SLAB), scr(p[0] + 0.18, p[1] + 0.82, z + SLAB)]); ctx.stroke(); } });
        if ('.Sabcd'.includes(c)) things.push({ d: d + 0.05, o: 1.2, f: () => { if (settled()) wayAt(p, u); } });
      }
      if ('ABCD'.includes(c)) things.push({ d, o: 0, f: () => bridgeAt(p, u.has(c)) });
      if (c === '#') things.push({ d, o: 3, f: () => columnAt(p) });
      if (c === '*') things.push({ d: d + 0.1, o: 2, f: () => mouthAt(p, b.shaftList.findIndex(s => eq(s[0], p) || eq(s[1], p))) });
      if (c === 'G') things.push({ d: d - 0.2, o: 3, f: () => gateAt(p) });
    }));
    b.stairList.forEach((s, si) => { if (s.lo === f) things.push({ d: depth(s.foot) + 0.01, o: 0.5, f: () => stairLayer(s, si) }); });
    for (const s of st.sts) if (fOf(s.p) === f && !view.moving) things.push({ d: depth(s.p) + 0.01, o: 1.1, f: () => wedge(s.p, s.w, s.f === 'G' ? 'rgba(224,103,90,0.9)' : 'rgba(120,100,130,0.55)') });
    for (const [k, fg] of view.fig) if (fg.layer === 'f' + f) things.push({ d: fg.d, o: 2.5, f: () => statue(fg.x, fg.y, fg.z, fg.f, fg.w, fg.stone, fg.a ?? 1) });
    if (view.layer === 'f' + f) things.push({ d: view.her[3], o: 2.6, f: () => her(view.her[0], view.her[1], view.her[2], view.herFace, view.herW || st.hf) });
    things.sort((a, c) => a.d - c.d || a.o - c.o).forEach(t => t.f());
    if (!view.hideGaze) GZ.forEach(g => g.segs.filter(s => s.fl === f).forEach(drawSeg));
    if (view.swapFly && view.swapFly.fl === f) {
      const { a, c, t, fa, fc } = view.swapFly, pa = scr(a[0], a[1], a[2]), pc = scr(c[0], c[1], c[2]), lift = Math.sin(t * Math.PI) * TW * 0.5;
      mask(pa[0] + (pc[0] - pa[0]) * t, pa[1] + (pc[1] - pa[1]) * t - lift, TW * 0.09, fa, null);
      mask(pc[0] + (pa[0] - pc[0]) * t, pc[1] + (pa[1] - pc[1]) * t - lift, TW * 0.09, fc, null);
    }
    basin(f, true);
  }
  function stairLayer(s, si) {      // steps of ashlar up the higher floor's wall, from the foot's place
    const v = DV[s.d], z0 = b.F[s.lo].h, z1 = b.F[s.hi].h + SLAB, n = Math.max(4, Math.round((z1 - z0) / 0.3));
    const cx = s.foot[0] + 0.5, cy = s.foot[1] + 0.5, pr = [-v[1], v[0]];
    for (let k = n - 1; k >= 0; k--) {
      const u0 = 0.12 + 0.38 * k / n, u1 = 0.12 + 0.38 * (k + 1) / n + (k === n - 1 ? 0.02 : 0), zt = z0 + SLAB + (z1 - z0 - SLAB) * (k + 1) / n;
      const P = (uu, w) => [cx + v[0] * uu + pr[0] * w, cy + v[1] * uu + pr[1] * w];
      const pts = [P(u0, -0.36), P(u1, -0.36), P(u1, 0.36), P(u0, 0.36)], xs = pts.map(p => p[0]), ys = pts.map(p => p[1]);
      boxR(Math.min(...xs), Math.min(...ys), Math.max(...xs), Math.max(...ys), z0, zt, COL.top, COL.stone1, COL.stone2, '#8c7d8a');
    }
    if (view.layer === 's' + si) her(view.her[0], view.her[1], view.her[2], view.herFace, st.hf);
  }
  function linksLayer() {      // the shafts' pipes, faint, between their floors
    ctx.save(); ctx.globalAlpha = 0.35; ctx.strokeStyle = '#7a5131'; ctx.lineWidth = Math.max(1.5, TW * 0.05); ctx.setLineDash([TW * 0.08, TW * 0.08]);
    for (const [a, c] of b.shaftList) {
      const pa = scr(a[0] + 0.5, a[1] + 0.5, hOf(a) + LZ), pc = scr(c[0] + 0.5, c[1] + 0.5, hOf(c) + LZ);
      ctx.beginPath(); ctx.moveTo(pa[0], pa[1]); ctx.lineTo(pc[0], pc[1]); ctx.stroke();
    }
    ctx.restore(); ctx.setLineDash([]);
  }
  function layers() {      // back to front: the floors from the highest down
    const order = b.F.map((f, i) => i).sort((p, q) => b.F[q].h - b.F[p].h), out = [];
    order.forEach(f => out.push(() => floorLayer(f)));
    out.push(linksLayer);
    return out;
  }
  let LAYERS = [];
  function camTarget() {
    if (view.whole) return wholeCam();
    const p = scr0(view.her[0], view.her[1], view.her[2]);
    return [p[0] - Wd / 2, p[1] - Hd * 0.47];
  }
  let wholeTW = 20;
  function fitWhole() {
    let u0 = 1e9, u1 = -1e9, v0 = 1e9, v1 = -1e9;
    const take = (x, y, z) => { const u = x - y, w = (x + y) / 2 - z; u0 = Math.min(u0, u); u1 = Math.max(u1, u); v0 = Math.min(v0, w); v1 = Math.max(v1, w); };
    b.F.forEach(F => { const [x0, y0] = F.at, x1 = x0 + F.rows[0].length, y1 = y0 + F.rows.length; for (const [x, y] of [[x0, y0], [x1, y0], [x0, y1], [x1, y1]]) { take(x, y, F.h + 3.2); take(x, y, -0.5); } });
    wholeTW = Math.min((Wd - 24) / ((u1 - u0) / 2), 2 * (Hd - 24) / (v1 - v0)); return { u0, u1, v0, v1 };
  }
  function wholeCam() { const { u0, u1, v0, v1 } = fitWhole(); return [(u0 + u1) / 2 * TW / 2 - Wd / 2, (v0 + v1) / 2 * TH - Hd / 2]; }
  function layout() {
    Wd = Math.min(560, cv.parentElement.clientWidth || 360); Hd = Math.round(Wd * 1.3);
    dpr = Math.max(1, Math.min(3, window.devicePixelRatio || 1));
    cv.width = Math.round(Wd * dpr); cv.height = Math.round(Hd * dpr); cv.style.aspectRatio = Wd + ' / ' + Hd;
    setZoom();
  }
  function setZoom() { fitWhole(); TW = view.whole ? wholeTW : Math.max(30, Math.min(70, Wd / 7.2)); TH = TW / 2; ZH = TH; }
  function draw() {
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.fillStyle = COL.sea; ctx.beginPath(); ctx.roundRect ? ctx.roundRect(0, 0, Wd, Hd, 14) : ctx.rect(0, 0, Wd, Hd); ctx.fill();
    ctx.strokeStyle = COL.shim; ctx.lineWidth = 1.5;
    for (let i = 0; i < Hd / 14; i++) {
      const y = 8 + i * 14, len = Wd * (0.15 + 0.4 * ((i * 37) % 11) / 11), x = 10 + ((i * 53) % 7) / 7 * (Wd - len - 20);
      ctx.beginPath(); ctx.moveTo(x, y); ctx.lineTo(x + len, y); ctx.stroke();
    }
    ctx.save(); ctx.beginPath(); ctx.roundRect ? ctx.roundRect(0, 0, Wd, Hd, 14) : ctx.rect(0, 0, Wd, Hd); ctx.clip();
    LAYERS.forEach(f => f());
    ctx.restore();
    if (view.red > 0) { ctx.fillStyle = `rgba(200,50,40,${view.red})`; ctx.fillRect(0, 0, Wd, Hd); }
    if (view.flash > 0) { ctx.fillStyle = `rgba(255,252,244,${view.flash})`; ctx.fillRect(0, 0, Wd, Hd); }
  }
  let loop = false;
  function kick() {
    if (loop) return; loop = true;
    const f = () => {
      const t = camTarget(), dx = t[0] - cam[0], dy = t[1] - cam[1];
      cam = [cam[0] + dx * (reduce ? 1 : 0.14), cam[1] + dy * (reduce ? 1 : 0.14)];
      draw();
      if (Math.hypot(dx, dy) > 0.4 || busy) requestAnimationFrame(f); else { cam = t; draw(); loop = false; }
    };
    requestAnimationFrame(f);
  }

  // ---- motion ----
  const reduce = matchMedia('(prefers-reduced-motion: reduce)').matches;
  const ease = t => t * t * (3 - 2 * t);
  function tween(ms, fn) {
    if (reduce) ms = Math.min(ms, 60);
    return new Promise(res => { const t0 = performance.now(); const f = now => { const t = Math.min(1, (now - t0) / ms); fn(ease(t)); kick(); t < 1 ? requestAnimationFrame(f) : res(); }; requestAnimationFrame(f); });
  }
  const sleep = ms => new Promise(r => setTimeout(r, reduce ? 0 : ms));

  // ---- the game ----
  let busy = false, pending = null, playing = false, hist = [];
  const stats = { moves: 0 };
  const msg = document.getElementById('msg'), undoBt = document.getElementById('undo'), wholeBt = document.getElementById('whole'), logEl = document.getElementById('log'), note = document.getElementById('note');
  const floorName = f => 'Όροφος ' + (f + 1) + (b.F[f].title ? ' · ' + b.F[f].title : '');
  const ORD = ['1ο', '2ο', '3ο', '4ο', '5ο'];
  function showStats() {
    const f = fOf(st.h);
    document.getElementById('tier').innerHTML = `${floorName(f)} <span class="of">· ${b.F.length} όροφοι · φοράς: ${NAMES[st.hface]}</span>`;
    document.getElementById('stats').innerHTML = `<span>Κινήσεις <b>${stats.moves}</b> · Λύση σε <b>${TOWER.way.length}</b></span>`;
    undoBt.disabled = !hist.length || playing;
  }
  const figOf = s => ({ x: s.p[0] + 0.5, y: s.p[1] + 0.5, z: hOf(s.p) + SLAB, d: depth(s.p) + 0.07, layer: 'f' + fOf(s.p), f: s.f, w: s.w, stone: 0, a: 1 });
  function settleView() {
    view.her = [st.h[0] + 0.5, st.h[1] + 0.5, hOf(st.h) + SLAB, depth(st.h) + 0.08]; view.layer = 'f' + fOf(st.h); view.bump = [0, 0]; view.herFace = st.hface; view.herW = null;
    view.fig = new Map(st.sts.map(s => [key(s.p), figOf(s)]));
    for (const k of st.stones) { const p = unkey(k); view.fig.set(k, Object.assign(figOf({ p, f: '-', w: [0, 1] }), { stone: 1 })); }
    view.sinkA = new Map(); view.hideGaze = false; view.swapFly = null; view.moving = false;
    GZ = gazes(b, st.h, st.hf, st.hface, st.sts, st.stones);
    view.u = upsOf(b, [st.h, ...st.sts.map(s => s.p), ...[...st.stones].map(unkey)]);
  }
  function reset() { st = start(b); hist = []; view.flash = 0; view.red = 0; settleView(); stats.moves = 0; msg.hidden = true; logEl.textContent = TOWER.intro || ''; showStats(); kick(); }
  function say(title, text, buttons) {
    msg.innerHTML = `<div class="card"><h2>${title}</h2><p>${text}</p><div class="btns" style="justify-content:center"></div></div>`;
    const row = msg.querySelector('.btns');
    for (const [lab, fn, primary] of buttons || []) { const bt = document.createElement('button'); bt.type = 'button'; bt.textContent = lab; if (primary) bt.className = 'primary'; bt.onclick = fn; row.appendChild(bt); }
    msg.hidden = false;
  }
  let noteT = 0;
  function tell(text) { note.textContent = text; note.hidden = false; clearTimeout(noteT); noteT = setTimeout(() => { note.hidden = true; }, 2800); }
  function undo() {
    if (playing || !hist.length) return;
    const h = hist.pop(); st = h.st; stats.moves = h.moves;
    busy = false; msg.hidden = true; view.flash = 0; view.red = 0; settleView(); logEl.textContent = ''; showStats(); kick();
  }
  const where = p => { const f = fOf(p); return f === fOf(st.h) ? '' : ` (${ORD[f]} όροφος)`; };
  function bumpOf(p, v) { const a = scr(p[0] + 0.5, p[1] + 0.5, 0), c = scr(p[0] + 0.5 + v[0], p[1] + 0.5 + v[1], 0); return [(c[0] - a[0]) * 0.1, (c[1] - a[1]) * 0.1]; }
  const alive = s => s.hface === 'I' || s.sts.some(t => t.f === 'I');
  async function move(dn) {
    if (busy) { pending = dn; return; }
    busy = true;
    const r = step(b, st, dn), h = st.h;
    if (r.kind === 'blocked') {
      const bh = bumpOf(h, DV[dn]);
      if (r.why === 'gate') tell('Η πύλη αφήνει μόνο το πρόσωπο της Ιόνης.');
      await tween(90, t => { view.bump = [bh[0] * t, bh[1] * t]; }); await tween(90, t => { view.bump = [bh[0] * (1 - t), bh[1] * (1 - t)]; });
      busy = false; return next();
    }
    hist.push({ st, moves: stats.moves }); stats.moves++;
    const lines = [];
    view.herW = DV[dn];
    if (r.act === 'swap') {      // the two faces fly past each other
      const q = add(h, DV[dn]), k = key(q), fg = view.fig.get(k), mine = st.hface, theirs = fg.f, z = hOf(h) + SLAB;
      view.hideGaze = true; view.herFace = '-'; fg.f = '-';
      await tween(420, t => { view.swapFly = { fl: fOf(h), a: [h[0] + 0.5, h[1] + 0.5, z + 0.75], c: [q[0] + 0.5, q[1] + 0.5, z + 0.8], t, fa: mine, fc: theirs }; });
      view.swapFly = null; view.herFace = theirs; fg.f = mine;
      lines.push(`Πήρες το πρόσωπο <b>${NAMES[theirs]}</b>· το άγαλμα πήρε ${mine === '-' ? 'το τίποτα που φορούσες' : 'το πρόσωπο ' + NAMES[mine]}.`);
    } else if (r.act === 'stair') {
      const si = b.stairList.findIndex(s => (eq(s.foot, h) && eq(s.head, r.h)) || (eq(s.head, h) && eq(s.foot, r.h)));
      const z0 = hOf(h) + SLAB, z1 = hOf(r.h) + SLAB; view.layer = 's' + si;
      await tween(520, t => { view.her = [h[0] + 0.5 + (r.h[0] - h[0]) * t, h[1] + 0.5 + (r.h[1] - h[1]) * t, z0 + (z1 - z0) * t, 0]; });
      view.layer = 'f' + fOf(r.h); view.her = [r.h[0] + 0.5, r.h[1] + 0.5, z1, depth(r.h) + 0.08];
      if (st.hface === 'I' && st.sts.some(s => s.f === 'F' && fOf(s.p) === fOf(r.h))) lines.push('<b>Ο Πιστός ξύπνησε:</b> το πρόσωπο της Ιόνης ήρθε στον όροφό του.');
      if (st.hface === 'I' && st.sts.some(s => s.f === 'F' && fOf(s.p) === fOf(h))) lines.push('Ο Πιστός του ορόφου που άφησες στέκεται όπου είναι.');
    } else {
      const z = hOf(h) + SLAB;
      await tween(220, t => { view.her = [h[0] + 0.5 + (r.h[0] - h[0]) * t, h[1] + 0.5 + (r.h[1] - h[1]) * t, z, Math.max(depth(h), depth(r.h)) + 0.08]; });
    }
    if (r.kind === 'win') {
      showStats(); await tween(700, t => { view.flash = 0.85 * t; });
      say('Η πύλη', `Ο πύργος σε ${stats.moves} κινήσεις (η συντομότερη: ${TOWER.way.length}).`, [['Ξανά', () => reset(), true]]);
      busy = false; pending = null; return;
    }
    // the Faithful come their step; wearing the Faithful's face, she is drawn too
    const moved = r.moved || [];
    if (moved.length) {
      view.moving = true;
      const from = moved.map(m => m[0] === 'her' ? null : [key(m[0]), view.fig.get(key(m[0]))]);
      const herM = moved.find(m => m[0] === 'her');
      await tween(240, t => {
        moved.forEach((m, j) => {
          if (m[0] === 'her') return; const fg = from[j][1]; if (!fg) return;
          const a = m[0], c = m[1]; fg.x = a[0] + 0.5 + (c[0] - a[0]) * t; fg.y = a[1] + 0.5 + (c[1] - a[1]) * t; fg.d = Math.max(depth(a), depth(c)) + 0.07; fg.w = [c[0] - a[0], c[1] - a[1]];
        });
        if (herM) { const a = herM[1], c = herM[2], z = hOf(a) + SLAB; view.her = [a[0] + 0.5 + (c[0] - a[0]) * t, a[1] + 0.5 + (c[1] - a[1]) * t, z, Math.max(depth(a), depth(c)) + 0.08]; }
      });
      if (herM) lines.push('Το πρόσωπο του Πιστού σε τράβηξε ένα βήμα προς το πρόσωπο της Ιόνης.');
    }
    if (r.kind === 'caught' || r.kind === 'fell') {
      if (r.kind === 'caught' && r.why === 'gaze') { view.herFace = r.hface; view.hideGaze = false; GZ = gazes(b, r.h, DV[dn], r.hface, st.sts, st.stones); }
      if (r.kind === 'fell') await tween(380, t => { view.her[2] = hOf(r.h) + SLAB - t * 0.6; });
      await tween(420, t => { view.red = 0.32 * t; });
      const why = r.kind === 'fell' ? 'Η γέφυρα βυθίστηκε κάτω από τα πόδια σου.' : r.why === 'gaze' ? 'Σε κοίταξε η Γοργώ, κι είχες πρόσωπο.' : 'Σε έφτασε ο Πιστός: φορούσες το πρόσωπο της Ιόνης.';
      hist.pop(); stats.moves--;
      say('Πάλι', why, [['Πίσω μία κίνηση', () => { msg.hidden = true; view.red = 0; settleView(); showStats(); kick(); }, true], ['Από την αρχή', () => reset()]]);
      busy = false; pending = null; return;
    }
    // what followed: stones, bridges going up or down
    const ns = r.st, newStones = [...ns.stones].filter(k => !st.stones.has(k));
    for (const [kind, v, faces] of r.ev || []) {
      if (kind === 'stone') v.forEach((k, j) => {
        const p = unkey(k), f = faces ? faces[j] : '?';
        if (f === 'I') lines.push(`<b>Το πρόσωπο της Ιόνης έγινε πέτρα</b>${where(p)}. Χάθηκε: πάτα «Πίσω».`);
        else lines.push(`<b>Πέτρα:</b> το βλέμμα της Γοργούς μαρμάρωσε ${f === 'F' ? 'τον Πιστό' : 'ένα άγαλμα'}${where(p)}` + (b.plate.has(k) ? `, πάνω στην πλάκα ${b.plate.get(k).toLowerCase()}: η γέφυρα ${b.plate.get(k)} μένει ψηλά για πάντα.` : '.'));
      });
      if (kind === 'sunk') v.forEach(k => lines.push(`<b>Βυθίστηκε:</b> ό,τι στεκόταν στη γέφυρα ${b.bridge.get(k)}${where(unkey(k))}.`));
    }
    const oldGZ = GZ;
    st = Object.assign({}, st, { h: ns.h, hf: ns.hf, hface: ns.hface });
    view.her = [ns.h[0] + 0.5, ns.h[1] + 0.5, hOf(ns.h) + SLAB, depth(ns.h) + 0.08]; view.layer = 'f' + fOf(ns.h); view.herFace = ns.hface;
    view.hideGaze = false; GZ = gazes(b, ns.h, ns.hf, ns.hface, ns.sts, new Set([...ns.stones]));
    const shafted = GZ.some(g => g.segs.length > 1) && !oldGZ.some(g => g.segs.length > 1);
    if (shafted) { const g = GZ.find(g => g.segs.length > 1); lines.push(`Το βλέμμα της Γοργούς πέφτει από το φρεάτιο στον <b>${ORD[g.segs[1].fl]} όροφο</b>.`); }
    if (newStones.length) {
      for (const k of newStones) { const fg = [...view.fig.values()].find(f => key([Math.floor(f.x), Math.floor(f.y)]) === k); if (fg) fg.stone = 0; }
      await tween(460, t => { for (const k of newStones) for (const fg of view.fig.values()) if (key([Math.floor(fg.x), Math.floor(fg.y)]) === k) fg.stone = t; });
    }
    const oldU = view.u, nowU = upsOf(b, [ns.h, ...ns.sts.map(s => s.p), ...[...ns.stones].map(unkey)]);
    const sinking = [...b.bridge.keys()].filter(k => oldU.has(b.bridge.get(k)) !== nowU.has(b.bridge.get(k)));
    if (sinking.length) {
      await tween(360, t => { sinking.forEach(k => view.sinkA.set(k, nowU.has(b.bridge.get(k)) ? t : 1 - t)); });
      sinking.forEach(k => { const L = b.bridge.get(k); if (!lines.some(l => l.includes('γέφυρα ' + L))) lines.push(`Η γέφυρα <b>${L}</b>${where(unkey(k))} ${nowU.has(L) ? 'σηκώθηκε' : 'βυθίστηκε'}.`); });
    }
    st = ns; settleView(); showStats();
    if (lines.length) { logEl.innerHTML = lines.join(' '); tell(lines[lines.length - 1].replace(/<[^>]+>/g, '')); }
    if (!alive(st)) say('Χάθηκε', 'Το πρόσωπο της Ιόνης δεν υπάρχει πια στον πύργο.', [['Πίσω μία κίνηση', () => undo(), true], ['Από την αρχή', () => reset()]]);
    kick(); busy = false; next();
  }
  function next() { if (pending) { const d = pending; pending = null; move(d); } }
  async function playSolution() {
    if (playing) return;
    playing = true; pending = null;
    while (busy && msg.hidden) await sleep(50);
    busy = false; reset();
    document.getElementById('solve').disabled = true; document.getElementById('restart').disabled = true; showStats();
    for (const d of TOWER.way) { await move(d); while (busy) await sleep(30); await sleep(150); }
    playing = false;
    document.getElementById('solve').disabled = false; document.getElementById('restart').disabled = false; showStats(); kick();
  }
  function fromScreen(sx, sy) {
    let best = null, bd = -2;
    for (const [k, v] of Object.entries(DV)) {
      const a = scr0(0, 0, 0), c = scr0(v[0], v[1], 0), ex = c[0] - a[0], ey = c[1] - a[1], n = Math.hypot(ex, ey) * Math.hypot(sx, sy) || 1, dot = (ex * sx + ey * sy) / n;
      if (dot > bd) { bd = dot; best = k; }
    }
    return best;
  }
  const stage = document.getElementById('stage'); let t0 = null;
  stage.addEventListener('pointerdown', e => { t0 = [e.clientX, e.clientY]; });
  stage.addEventListener('pointerup', e => {
    if (!t0 || playing || !msg.hidden) { t0 = null; return; }
    const dx = e.clientX - t0[0], dy = e.clientY - t0[1]; t0 = null;
    if (Math.hypot(dx, dy) < 22) return;
    move(fromScreen(dx, dy));
  });
  const SCREEN = { ArrowRight: [1, 0.5], ArrowDown: [-1, 0.5], ArrowLeft: [-1, -0.5], ArrowUp: [1, -0.5], d: [1, 0.5], s: [-1, 0.5], a: [-1, -0.5], w: [1, -0.5] };
  addEventListener('keydown', e => {
    if ((e.key === 'z' || e.key === 'Backspace') && !playing) { e.preventDefault(); return undo(); }
    const v = SCREEN[e.key]; if (!v || playing || !msg.hidden) return; e.preventDefault(); move(fromScreen(v[0], v[1]));
  });
  document.getElementById('restart').onclick = () => { if (!playing) { busy = false; reset(); } };
  document.getElementById('solve').onclick = playSolution;
  undoBt.onclick = undo;
  wholeBt.onclick = () => { view.whole = !view.whole; wholeBt.setAttribute('aria-pressed', String(view.whole)); setZoom(); cam = camTarget(); kick(); };
  addEventListener('resize', () => { layout(); cam = camTarget(); kick(); });

  b = parse(TOWER); LAYERS = layers(); layout();
  st = start(b); settleView(); cam = camTarget(); reset();
  window.__view = { set whole(v) { view.whole = v; wholeBt.setAttribute('aria-pressed', String(v)); setZoom(); cam = camTarget(); kick(); }, play: async s => { for (const d of s) { await move(d); while (busy) await sleep(20); } }, busy: () => busy || playing };
})();
</script>
