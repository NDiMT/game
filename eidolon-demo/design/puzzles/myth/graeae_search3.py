"""search: boards where the grope rule matters (holding the eye, never beside a sister); scratch tool"""
import random, sys
from graeae_search2 import make
from graeae_trial import Board, analyse

seed = int(sys.argv[1]); n = int(sys.argv[2]); rng = random.Random(seed); res = []
for i in range(n):
    m = make(rng)
    if not m: continue
    rows, fac = m
    try: b = Board('x', rows, fac, True); b0 = Board('x', rows, fac, False)
    except AssertionError: continue
    if any(len(b.gaze[k]) == 0 for k in range(3)): continue
    if b.S in set().union(*[b.gaze[k] for k in range(3)]): continue
    r = analyse(b)
    if not r or not (12 <= r['best'] <= 26) or r['nshort'] > 2: continue
    r0 = analyse(b0)
    if r0 and r0['best'] >= r['best']: continue
    res.append(((-r['nshort'], r['best'] - (r0['best'] if r0 else 0), r['best']), rows, fac))
res.sort(key=lambda t: t[0], reverse=True)
for s, rows, fac in res[:4]:
    print(s, fac); print('\n'.join(rows)); print()
