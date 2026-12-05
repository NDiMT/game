  // a statue's figure, drawn about the point at its feet (fx, fy), u its size in px: what is seen of it, nothing more
  // s: { pose, held (undefined: hands broken), veil, gaze kind ('stat' | down | up | none | undefined: head broken),
  //      dir (-1..1, toward what it looks at), time (its light), head: false when broken }
  function figure(c, fx, fy, u, s) {
    const tint = TINT[s.time] || TINT.noon, marble = mix([243, 237, 233], tint, 0.55), shade = mix(marble, [120, 104, 124], 0.38), edge = rgb(mix(shade, [60, 46, 66], 0.5));
    const d = s.dir || 0, dd = d === 0 ? 1 : Math.sign(d);
    const g = c.createLinearGradient(fx - u, 0, fx + u, 0); g.addColorStop(0, rgb(marble)); g.addColorStop(1, rgb(shade));
    c.save(); c.lineJoin = 'round'; c.lineCap = 'round';
    c.fillStyle = g; c.strokeStyle = edge; c.lineWidth = Math.max(1.2, u * 0.16);
    let head, hands, sh;      // where the head and the hands are, and the shoulders
    const pose = s.pose || 'stand';
    if (pose === 'stand' || pose === 'arms') {
      c.beginPath(); c.moveTo(fx - u, fy); c.quadraticCurveTo(fx - u * 0.95, fy - u * 1.8, fx - u * 0.68, fy - u * 3.4);
      c.lineTo(fx + u * 0.68, fy - u * 3.4); c.quadraticCurveTo(fx + u * 0.95, fy - u * 1.8, fx + u, fy); c.closePath(); c.fill(); c.stroke();
      head = [fx + d * u * 0.12, fy - u * 4.15]; sh = [fx, fy - u * 3.35];
      hands = pose === 'arms' ? null : [fx + dd * u * 0.25, fy - u * 2.0];
    } else if (pose === 'kneel') {
      c.beginPath(); c.moveTo(fx - u * 1.2, fy); c.quadraticCurveTo(fx - u * 1.3, fy - u * 1.0, fx - u * 0.6, fy - u * 1.1);
      c.lineTo(fx + dd * u * 1.3, fy - u * 0.7); c.lineTo(fx + dd * u * 1.4, fy); c.closePath(); c.fill(); c.stroke();
      c.beginPath(); c.moveTo(fx - u * 0.75, fy - u * 0.8); c.lineTo(fx - u * 0.55, fy - u * 2.65); c.lineTo(fx + u * 0.65, fy - u * 2.65); c.lineTo(fx + u * 0.75, fy - u * 0.8); c.closePath(); c.fill(); c.stroke();
      head = [fx + d * u * 0.15, fy - u * 3.4]; sh = [fx, fy - u * 2.6]; hands = [fx + dd * u * 0.35, fy - u * 1.6];
    } else if (pose === 'bend') {
      c.beginPath(); c.moveTo(fx - u * 0.95, fy); c.quadraticCurveTo(fx - u * 0.9, fy - u * 1.6, fx - u * 0.3 * dd, fy - u * 2.2);
      c.lineTo(fx + dd * u * 1.25, fy - u * 2.75); c.quadraticCurveTo(fx + dd * u * 1.35, fy - u * 1.7, fx + u * 0.95 * dd, fy); c.closePath(); c.fill(); c.stroke();
      head = [fx + dd * u * 1.55, fy - u * 2.95]; sh = [fx + dd * u * 0.9, fy - u * 2.55]; hands = [fx + dd * u * 1.45, fy - u * 1.35];
    } else if (pose === 'sit') {
      const sg = c.createLinearGradient(fx - u, 0, fx + u, 0); sg.addColorStop(0, '#cfc3c9'); sg.addColorStop(1, '#9f919b');
      c.fillStyle = sg; c.fillRect(fx - u * 1.0, fy - u * 1.05, u * 1.7, u * 1.05); c.strokeRect(fx - u * 1.0, fy - u * 1.05, u * 1.7, u * 1.05);
      c.fillStyle = g;
      c.beginPath(); c.moveTo(fx - u * 0.75, fy - u * 1.0); c.lineTo(fx - u * 0.6, fy - u * 3.0); c.lineTo(fx + u * 0.6, fy - u * 3.0); c.lineTo(fx + u * 0.7, fy - u * 1.0);
      c.lineTo(fx + dd * u * 1.35, fy - u * 0.95); c.lineTo(fx + dd * u * 1.35, fy); c.lineTo(fx + dd * u * 0.95, fy); c.lineTo(fx + dd * u * 0.9, fy - u * 0.6); c.lineTo(fx - u * 0.75, fy - u * 0.6); c.closePath(); c.fill(); c.stroke();
      head = [fx + d * u * 0.12, fy - u * 3.75]; sh = [fx, fy - u * 2.95]; hands = [fx + dd * u * 0.45, fy - u * 1.55];
    }
    // the arms: to the hands in front, or raised high; broken, short stumps
    c.strokeStyle = edge; c.lineWidth = Math.max(1.5, u * 0.36);
    const armTo = (a, p, broken) => {
      const e = broken ? [a[0] + (p[0] - a[0]) * 0.45, a[1] + (p[1] - a[1]) * 0.45] : p;
      c.strokeStyle = edge; c.lineWidth = Math.max(2, u * 0.42); c.beginPath(); c.moveTo(a[0], a[1]); c.lineTo(e[0], e[1]); c.stroke();
      c.strokeStyle = rgb(marble); c.lineWidth = Math.max(1, u * 0.24); c.beginPath(); c.moveTo(a[0], a[1]); c.lineTo(e[0], e[1]); c.stroke();
      if (broken) { c.fillStyle = '#7d6d7b'; c.beginPath(); c.arc(e[0], e[1], Math.max(1.2, u * 0.16), 0, Math.PI * 2); c.fill(); }
      return e;
    };
    const broken = s.held === undefined;
    if (pose === 'arms') {
      armTo([sh[0] - u * 0.55, sh[1] + u * 0.1], [sh[0] - u * 1.35, sh[1] - u * 1.6], broken);
      armTo([sh[0] + u * 0.55, sh[1] + u * 0.1], [sh[0] + u * 1.35, sh[1] - u * 1.6], broken);
    } else {
      armTo([sh[0] - u * 0.55 * (pose === 'bend' ? 0.2 : 1), sh[1] + u * 0.15], hands, broken);
      armTo([sh[0] + u * 0.55 * (pose === 'bend' ? 1.2 : 1), sh[1] + u * 0.15], [hands[0] + u * 0.2, hands[1] + u * 0.1], broken);
      if (!broken) held(c, hands[0] + u * 0.1, hands[1], u, s.held, dd);
    }
    // the head: a smooth oval, no face; veiled, a drape; broken, a jagged neck
    if (s.head === false) {
      c.fillStyle = '#8c7c8a'; const nx = sh[0] + (head[0] - sh[0]) * 0.3, ny = sh[1] - u * 0.25;
      poly(c, [[nx - u * 0.38, ny + u * 0.2], [nx - u * 0.3, ny - u * 0.18], [nx - u * 0.08, ny + u * 0.02], [nx + u * 0.1, ny - u * 0.25], [nx + u * 0.38, ny + u * 0.2]]); c.fill();
      c.strokeStyle = '#5f4f5d'; c.lineWidth = 1; c.stroke();
    } else {
      let hx = head[0], hy = head[1];
      if (s.gaze === 'down') hy += u * 0.18; if (s.gaze === 'up') hy -= u * 0.12;
      c.fillStyle = rgb(mix(marble, [255, 255, 255], 0.3)); c.strokeStyle = edge; c.lineWidth = Math.max(1.2, u * 0.16);
      c.beginPath(); c.ellipse(hx, hy, u * 0.58, u * 0.7, (s.gaze === 'down' ? 0.35 : s.gaze === 'up' ? -0.35 : 0) * (dd || 1), 0, Math.PI * 2); c.fill(); c.stroke();
      // the smooth face: a soft sheen toward where it looks
      const fxo = hx + (s.gaze === 'stat' ? d : 0) * u * 0.22;
      c.fillStyle = 'rgba(255,255,255,0.65)'; c.beginPath(); c.ellipse(fxo, hy - u * 0.05, u * 0.24, u * 0.36, 0, 0, Math.PI * 2); c.fill();
      if (s.veil) {
        c.fillStyle = 'rgba(200,190,226,0.95)'; c.strokeStyle = '#6d6080'; c.lineWidth = Math.max(1, u * 0.12);
        c.beginPath(); c.moveTo(hx - u * 0.75, hy + u * 0.15); c.quadraticCurveTo(hx - u * 0.8, hy - u * 0.95, hx, hy - u * 0.98);
        c.quadraticCurveTo(hx + u * 0.8, hy - u * 0.95, hx + u * 0.75, hy + u * 0.15); c.quadraticCurveTo(hx + u * 1.0, hy + u * 1.1, hx + u * 0.85, hy + u * 1.5);
        c.lineTo(hx - u * 0.85, hy + u * 1.5); c.quadraticCurveTo(hx - u * 1.0, hy + u * 1.1, hx - u * 0.75, hy + u * 0.15); c.closePath(); c.fill(); c.stroke();
        c.strokeStyle = 'rgba(109,96,128,0.55)'; c.lineWidth = 1;
        for (const o of [-0.4, 0, 0.4]) { c.beginPath(); c.moveTo(hx + o * u, hy - u * 0.6); c.quadraticCurveTo(hx + o * u * 1.4, hy + u * 0.4, hx + o * u * 1.8, hy + u * 1.45); c.stroke(); }
      }
      s._head = [hx, hy];
    }
    c.restore();
    return s._head || [sh[0], sh[1] - u * 0.4];
  }
  function held(c, x, y, u, what, dd) {      // what it holds, in its hands
    c.save(); c.lineCap = 'round';
    if (what === 'chisel') {
      c.strokeStyle = '#5a4436'; c.lineWidth = Math.max(2, u * 0.3); c.beginPath(); c.moveTo(x - dd * u * 0.25, y + u * 0.35); c.lineTo(x + dd * u * 0.35, y - u * 0.3); c.stroke();
      c.strokeStyle = '#c9ccd6'; c.lineWidth = Math.max(1.5, u * 0.2); c.beginPath(); c.moveTo(x + dd * u * 0.35, y - u * 0.3); c.lineTo(x + dd * u * 0.95, y - u * 0.95); c.stroke();
    } else if (what === 'mirror') {
      c.strokeStyle = '#7a5131'; c.lineWidth = Math.max(1.5, u * 0.2); c.beginPath(); c.moveTo(x, y + u * 0.3); c.lineTo(x + dd * u * 0.2, y - u * 0.35); c.stroke();
      const g = c.createLinearGradient(x - u * 0.5, y - u * 1.3, x + u * 0.5, y - u * 0.3); g.addColorStop(0, '#f6e2b8'); g.addColorStop(0.5, '#e0b574'); g.addColorStop(1, '#b58248');
      c.fillStyle = g; c.strokeStyle = '#7a5131'; c.lineWidth = Math.max(1, u * 0.12);
      c.beginPath(); c.ellipse(x + dd * u * 0.3, y - u * 0.85, u * 0.5, u * 0.58, 0, 0, Math.PI * 2); c.fill(); c.stroke();
    } else if (what === 'veil') {
      c.fillStyle = 'rgba(206,196,230,0.95)'; c.strokeStyle = '#6d6080'; c.lineWidth = Math.max(1, u * 0.1);
      c.beginPath(); c.moveTo(x - u * 0.35, y - u * 0.1); c.quadraticCurveTo(x + dd * u * 0.9, y - u * 0.4, x + dd * u * 1.0, y + u * 0.5);
      c.quadraticCurveTo(x + dd * u * 0.7, y + u * 1.6, x + dd * u * 0.95, y + u * 2.0); c.lineTo(x - u * 0.1, y + u * 1.9); c.quadraticCurveTo(x - u * 0.45, y + u * 0.9, x - u * 0.35, y - u * 0.1); c.closePath(); c.fill(); c.stroke();
    } else if (what === 'lamp') {
      c.fillStyle = '#b58248'; c.strokeStyle = '#7a5131'; c.lineWidth = 1; c.beginPath(); c.ellipse(x + dd * u * 0.2, y - u * 0.1, u * 0.55, u * 0.25, 0, 0, Math.PI * 2); c.fill(); c.stroke();
      const f = [x + dd * u * 0.65, y - u * 0.45], gl = c.createRadialGradient(f[0], f[1], 0, f[0], f[1], u * 1.4);
      gl.addColorStop(0, 'rgba(255,236,170,0.95)'); gl.addColorStop(1, 'rgba(255,220,140,0)'); c.fillStyle = gl; c.beginPath(); c.arc(f[0], f[1], u * 1.4, 0, Math.PI * 2); c.fill();
      c.fillStyle = '#fff3c4'; c.beginPath(); c.ellipse(f[0], f[1], u * 0.14, u * 0.28, 0, 0, Math.PI * 2); c.fill();
    } else {      // empty hands
      c.fillStyle = 'rgba(255,255,255,0.7)'; c.beginPath(); c.arc(x, y, Math.max(1.2, u * 0.18), 0, Math.PI * 2); c.fill();
    }
    c.restore();
  }

  // what lies at its feet, on the plinth's top before it; worn away: rubble
  function feetThing(c, x, y, u, what) {
    c.save();
    if (what === undefined) {
      c.fillStyle = 'rgba(110,96,110,0.85)'; poly(c, [[x - u * 1.0, y + u * 0.1], [x - u * 0.6, y - u * 0.3], [x + u * 0.2, y - u * 0.35], [x + u * 0.95, y - u * 0.05], [x + u * 0.6, y + u * 0.35], [x - u * 0.3, y + u * 0.4]]); c.fill();
      c.fillStyle = '#a59aa6'; for (const [a, bb] of [[-0.5, 0], [0.1, -0.1], [0.5, 0.1], [-0.1, 0.2]]) { c.beginPath(); c.arc(x + a * u, y + bb * u, u * 0.16, 0, Math.PI * 2); c.fill(); }
    } else if (what === 'dust') {
      c.fillStyle = '#ffffff'; c.strokeStyle = 'rgba(120,100,110,0.6)'; c.lineWidth = 0.8;
      for (const [a, bb, r] of [[-0.8, 0.1, 0.16], [-0.3, -0.15, 0.12], [0.2, 0.15, 0.18], [0.7, -0.05, 0.13], [0.05, -0.3, 0.1], [-0.55, 0.32, 0.1]]) { c.beginPath(); c.arc(x + a * u, y + bb * u, Math.max(1, r * u), 0, Math.PI * 2); c.fill(); c.stroke(); }
    } else if (what === 'boat') {
      c.fillStyle = '#8a5a3a'; c.strokeStyle = '#4e3020'; c.lineWidth = 1;
      poly(c, [[x - u * 1.0, y - u * 0.1], [x + u * 0.6, y - u * 0.3], [x + u * 1.1, y - u * 0.75], [x + u * 0.8, y + u * 0.2], [x - u * 0.9, y + u * 0.3]]); c.fill(); c.stroke();
      c.strokeStyle = '#d7b48c'; c.beginPath(); c.moveTo(x - u * 0.6, y + u * 0.05); c.lineTo(x + u * 0.5, y - u * 0.1); c.stroke();
    } else if (what === 'water') {
      c.fillStyle = 'rgba(120,150,205,0.8)'; c.beginPath(); c.ellipse(x, y, u * 1.15, u * 0.42, 0, 0, Math.PI * 2); c.fill();
      c.strokeStyle = 'rgba(235,245,255,0.9)'; c.lineWidth = 1; c.beginPath(); c.ellipse(x - u * 0.15, y - u * 0.05, u * 0.6, u * 0.18, 0, Math.PI * 1.1, Math.PI * 1.9); c.stroke();
    } else if (what === 'arms') {
      c.fillStyle = '#efe8e4'; c.strokeStyle = '#7d6d7b'; c.lineWidth = 1;
      for (const [a, bb, r] of [[-0.45, 0.05, 0.3], [0.45, -0.1, -0.5]]) { c.save(); c.translate(x + a * u, y + bb * u); c.rotate(r); c.beginPath(); c.ellipse(0, 0, u * 0.6, u * 0.17, 0, 0, Math.PI * 2); c.fill(); c.stroke(); c.restore(); }
    } else if (what === 'shard') {
      c.fillStyle = 'rgba(220,236,255,0.95)'; c.strokeStyle = '#7d8cb0'; c.lineWidth = 1;
      poly(c, [[x - u * 0.5, y + u * 0.2], [x + u * 0.1, y - u * 0.75], [x + u * 0.55, y + u * 0.15]]); c.fill(); c.stroke();
      c.strokeStyle = '#ffffff'; c.beginPath(); c.moveTo(x - u * 0.1, y + u * 0.05); c.lineTo(x + u * 0.12, y - u * 0.4); c.stroke();
    } else if (what === 'comb') {
      c.fillStyle = '#f3dccd'; c.strokeStyle = '#9c7563'; c.lineWidth = 1;
      c.beginPath(); c.moveTo(x - u * 0.6, y + u * 0.2); c.quadraticCurveTo(x, y - u * 0.75, x + u * 0.6, y + u * 0.2); c.closePath(); c.fill(); c.stroke();
      for (let k = -2; k <= 2; k++) { c.beginPath(); c.moveTo(x + k * u * 0.22, y + u * 0.2); c.lineTo(x + k * u * 0.12, y - u * 0.35); c.stroke(); }
    }
    c.restore();
  }

  function shadowAt(c, x, y, u, time) {      // the light of its moment
    c.save();
    if (time === 'morning' || time === 'dusk') {
      const s = time === 'morning' ? -1 : 1;
      c.fillStyle = 'rgba(46,32,58,0.42)'; poly(c, [[x - u * 0.85, y + u * 0.1], [x + u * 0.85, y - u * 0.2], [x + s * u * 4.8 + u * 0.55, y + u * 1.0], [x + s * u * 5.0 - u * 0.45, y + u * 1.5]]); c.fill();
    } else if (time === 'noon') {
      c.fillStyle = 'rgba(46,32,58,0.48)'; c.beginPath(); c.ellipse(x, y + u * 0.05, u * 1.25, u * 0.5, 0, 0, Math.PI * 2); c.fill();
    } else if (time === 'mist') {
      const g = c.createRadialGradient(x, y, u * 0.6, x, y, u * 2.6); g.addColorStop(0, 'rgba(60,46,72,0)'); g.addColorStop(0.55, 'rgba(60,46,72,0.32)'); g.addColorStop(1, 'rgba(60,46,72,0)');
      c.fillStyle = g; c.beginPath(); c.ellipse(x, y, u * 2.6, u * 1.1, 0, 0, Math.PI * 2); c.fill();
      const h = c.createRadialGradient(x, y - u * 2.2, 0, x, y - u * 2.2, u * 2.6); h.addColorStop(0, 'rgba(236,232,244,0.22)'); h.addColorStop(1, 'rgba(236,232,244,0)');
      c.fillStyle = h; c.beginPath(); c.arc(x, y - u * 2.2, u * 2.6, 0, Math.PI * 2); c.fill();
    } else if (time === 'night') {
      const g = c.createRadialGradient(x, y - u * 2.5, 0, x, y - u * 2.5, u * 3); g.addColorStop(0, 'rgba(150,170,230,0.35)'); g.addColorStop(1, 'rgba(150,170,230,0)');
      c.fillStyle = g; c.beginPath(); c.arc(x, y - u * 2.5, u * 3, 0, Math.PI * 2); c.fill();
    }
    c.restore();
  }

  // a plinth: its age (moss, cracks, fresh), its number on the front face
  function plinth(c, P, x, y, z0, age, num, u) {
    const C = age === 2 ? ['#d8d5c6', '#9e9b8a', '#868371', '#77735f'] : age === 1 ? ['#e8e2de', '#aca3a9', '#90868c', '#776d74'] : ['#fdfbf8', '#dcd5d9', '#c7bec5', '#a99ea7'];
    boxAt(c, P, x, y, z0, z0 + PH, C[0], C[1], C[2], C[3], 0.12);
    const fr = (a, bb, z) => P(x + 0.88, y + 0.12 + a * 0.76, z0 + PH * z), fl = (a, z) => P(x + 0.12 + a * 0.76, y + 0.88, z0 + PH * z);
    c.save();
    if (age === 2) {      // moss on its faces and its top's edge
      c.fillStyle = 'rgba(104,138,84,0.85)';
      for (const [a, z, r] of [[0.15, 0.25, 0.09], [0.4, 0.7, 0.07], [0.78, 0.3, 0.1], [0.62, 0.85, 0.06]]) { const p = fr(a, 0, z); c.beginPath(); c.ellipse(p[0], p[1], u * r * 3, u * r * 2, 0, 0, Math.PI * 2); c.fill(); }
      for (const [a, z, r] of [[0.2, 0.5, 0.08], [0.7, 0.2, 0.1]]) { const p = fl(a, z); c.beginPath(); c.ellipse(p[0], p[1], u * r * 3, u * r * 2, 0, 0, Math.PI * 2); c.fill(); }
      const t1 = P(x + 0.2, y + 0.85, z0 + PH), t2 = P(x + 0.85, y + 0.3, z0 + PH);
      for (const p of [t1, t2]) { c.beginPath(); c.ellipse(p[0], p[1], u * 0.35, u * 0.14, 0, 0, Math.PI * 2); c.fill(); }
    } else if (age === 1) {      // cracks
      c.strokeStyle = 'rgba(52,40,50,0.85)'; c.lineWidth = Math.max(1, u * 0.12);
      const a = fr(0.25, 0, 1), b1 = fr(0.35, 0, 0.6), b2 = fr(0.22, 0, 0.35), b3 = fr(0.4, 0, 0);
      c.beginPath(); c.moveTo(a[0], a[1]); c.lineTo(b1[0], b1[1]); c.lineTo(b2[0], b2[1]); c.lineTo(b3[0], b3[1]); c.stroke();
      const e = fl(0.7, 1), e1 = fl(0.6, 0.55), e2 = fl(0.75, 0.2);
      c.beginPath(); c.moveTo(e[0], e[1]); c.lineTo(e1[0], e1[1]); c.lineTo(e2[0], e2[1]); c.stroke();
    } else {      // fresh: a little white dust, a sheen
      c.strokeStyle = 'rgba(255,255,255,0.9)'; c.lineWidth = 1.2; const a = fr(0.1, 0, 0.9), e = fr(0.9, 0, 0.9);
      c.beginPath(); c.moveTo(a[0], a[1]); c.lineTo(e[0], e[1]); c.stroke();
    }
    if (num) {
      const p = fr(0.62, 0, 0.5);
      c.font = `700 ${Math.max(10, u * 1.25)}px Inter, system-ui, sans-serif`; c.textAlign = 'center'; c.textBaseline = 'middle';
      c.fillStyle = age === 0 ? '#5a4a58' : '#2e2430'; c.fillText(num, p[0], p[1] + 1);
    }
    c.restore();
  }

  function heroFig(c, x, y, u, a = 1, arms = false) {      // her: white, in terracotta bands
    if (a <= 0) return;
    const r = u * 0.88;
    c.save(); c.globalAlpha = a;
    c.fillStyle = 'rgba(70,60,90,0.3)'; c.beginPath(); c.ellipse(x + 2, y + 1, r * 1.2, r * 0.5, 0, 0, Math.PI * 2); c.fill();
    c.fillStyle = '#fcfaf8'; c.strokeStyle = '#463a4a'; c.lineWidth = 2;
    c.beginPath(); c.moveTo(x - r, y); c.lineTo(x - r * 0.7, y - r * 2.2); c.lineTo(x + r * 0.7, y - r * 2.2); c.lineTo(x + r, y); c.closePath(); c.fill(); c.stroke();
    c.save(); c.clip(); c.strokeStyle = '#bb6243'; c.lineWidth = Math.max(2, r * 0.28);
    for (const o of [0.4, 1.0, 1.6]) { c.beginPath(); c.moveTo(x - r, y - o * r + r * 0.25); c.lineTo(x + r, y - o * r - r * 0.25); c.stroke(); }
    c.restore();
    if (arms) { c.strokeStyle = '#463a4a'; c.lineWidth = Math.max(2, r * 0.3); for (const s of [-1, 1]) { c.beginPath(); c.moveTo(x + s * r * 0.55, y - r * 2.0); c.lineTo(x + s * r * 1.2, y - r * 3.2); c.stroke(); } }
    c.fillStyle = '#fcfaf8'; c.strokeStyle = '#463a4a'; c.beginPath(); c.arc(x, y - r * 2.65, r * 0.62, 0, Math.PI * 2); c.fill(); c.stroke();
    c.restore();
  }

