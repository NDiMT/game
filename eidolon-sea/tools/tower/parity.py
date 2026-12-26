#!/usr/bin/env python3
"""The game's rules against the solver's, in many random states:  python3 parity.py ../../models/tower.json   (run from anywhere; a few seconds)"""
import json, os, random, subprocess, sys, tempfile
H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H); from rules import Board, D, WADE
J = json.load(open(sys.argv[1])); J.setdefault('start', J['trials'][0]['start']); b = Board(J); R = random.Random(3); Q = []
for _ in range(1500):
    s = R.randint(b.lo, b.hi); f = [p for p in b.P if s * D >= b.pools[p]['rim'] - 1e-6 or R.random() < .5]; Q.append(dict(s=round(s * D, 3), full=f, k=s))
t = tempfile.mktemp('.json'); json.dump(Q, open(t, 'w')); r = subprocess.run(['/opt/godot/godot', '--headless', '--path', os.path.join(H, '../..'), '-s', 'tools/tower/parity.gd'], env=dict(os.environ, STATES=t, NO_MUSIC='1'), capture_output=True, text=True, timeout=55); os.remove(t)
o = [l for l in r.stdout.splitlines() if l.startswith('PARITY ')]
if not o: print(r.stdout[-1500:], r.stderr[-1500:]); sys.exit(1)
bad = 0
for q, g in zip(Q, json.loads(o[0][7:])):
    f = frozenset(q['full']); s = q['k']; e = []
    for m in b.movers:
        if abs(b.deck(m, s, f) - g['y'][m]) > .002: e.append(f'{m} {b.deck(m, s, f):.2f} / {g["y"][m]:.2f}')
    op = set()
    for w in b.ways:
        for a, c in ((w['a'], w['b']), (w['b'], w['a'])):
            if b.open(w, s, f) and b.alive(c, s, f): op.add(a + '>' + c)
    if op != set(g['open']): e.append('ways ' + ' '.join(sorted(op ^ set(g['open']))))
    al = {n for n in b.places if b.alive(n, s, f)}
    if al != set(g['alive']): e.append('alive ' + ' '.join(sorted(al ^ set(g['alive']))))
    if e: bad += 1; print('sea %.1f full %s: ' % (q['s'], ''.join(f)), '; '.join(e)) if bad < 8 else None
print('states %d, different %d' % (len(Q), bad)); sys.exit(bad > 0)
