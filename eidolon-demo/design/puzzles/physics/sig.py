"""the solvers' state after a string of moves, as the play pages sign it (for check_play.js).
usage: python3 -I sig.py < cases.json   (cases: [[game, board index, moves], ...]) -> one signature a line, then the
boards' state and dead counts"""
import json, sys
sys.path.insert(0, __file__.rsplit('/', 1)[0])
import bronze_trial as BT
import chisel_trial as CT
DV = {'R': (1, 0), 'L': (-1, 0), 'D': (0, 1), 'U': (0, -1)}

def sim_bronze(i, moves):
    name, rows, kw = BT.BOARDS[i]; b = BT.Board(rows, **kw); st = (b.S, b.down0)
    for n, ch in enumerate(moves):
        k, nst, ev = BT.move(b, st, DV[ch])
        if k == 'win': return 'win %d' % n
        if nst is not None: st = nst
    p, down = st
    return '%d,%d ' % p + ''.join(b.letters[g] if down >> g & 1 else b.letters[g].upper() for g in range(len(b.groups)))

def sim_chisel(i, moves):
    name, rows, S, E = CT.BOARDS[i]; b = CT.Board(rows, S, E); st = (b.S, tuple(b.h0[q] for q in b.carv))
    for n, ch in enumerate(moves):
        k, nst = CT.move(b, st, DV[ch])
        if k == 'win': return 'win %d' % n
        if nst is not None: st = nst
    p, hs = st
    grid = '/'.join(''.join(str(b.height((x, y), hs)) if b.height((x, y), hs) else '~' for x in range(b.W)) for y in range(b.H))
    return '%d,%d ' % p + grid

cases = json.load(sys.stdin)
out = [sim_bronze(i, m) if g == 'bronze' else sim_chisel(i, m) for g, i, m in cases]
stats = {'bronze': [], 'chisel': []}
for name, rows, kw in BT.BOARDS:
    r = BT.analyse(BT.Board(rows, **kw)); stats['bronze'].append({'states': r['states'], 'dead': r['dead'], 'way': ''.join(BT.D4[d] for d in r['path']), 'rows': rows})
for name, rows, S, E in CT.BOARDS:
    r = CT.analyse(CT.Board(rows, S, E)); stats['chisel'].append({'states': r['states'], 'dead': r['dead'], 'way': ''.join(CT.D4[d] for d in r['path']), 'rows': rows, 'S': list(S), 'E': list(E)})
print(json.dumps({'sigs': out, 'stats': stats}))
