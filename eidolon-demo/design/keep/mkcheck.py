"""random move strings and the solver's answer for each, for check.js: every prefix of each board's way, then random
strings from points along it. usage: python3 -I design/keep/mkcheck.py <out.json> [per board]"""
import json, os, random, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'tools', 'go'))
import keep_trial as K


def key(st):
    h, ts, ms = st
    hs = f'in {h[1]}' if h[0] == 'in' else f'{h[0]},{h[1]}'
    return hs + ' ' + ('|'.join(f'{x},{y}' for x, y in sorted(ts)) or '-') + ' ' + ','.join(f + (c or '_') for f, c in ms)


def sim(b, moves):
    s = b.start()
    for n, d in enumerate(moves):
        k, s2, _ = K.move(b, s, d)
        if k in ('win', 'lost'): return f'{k} {n}'
        if k == 'move': s = s2
    return key(s)


out = sys.argv[1]; per = int(sys.argv[2]) if len(sys.argv) > 2 else 1000
rnd = random.Random(7); cases = []
for i, (nm, _, _) in enumerate(K.PAGE):
    b = K.BOARDS[nm]; way = K.analyse(b)['way']
    for n in range(len(way) + 1): cases.append([i, way[:n], sim(b, way[:n])])
    for _ in range(per):
        pre = way[:rnd.randint(0, len(way))]
        mv = pre + ''.join(rnd.choice('URDL') for _ in range(rnd.randint(1, 40)))
        cases.append([i, mv, sim(b, mv)])
json.dump(cases, open(out, 'w'))
print(len(cases), 'cases')
