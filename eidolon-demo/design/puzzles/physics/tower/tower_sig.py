"""the solver's state after each string of moves, as play_tower.html signs it (for check_tower.js).
usage: python3 -I tower_sig.py < moves.json   (a list of move strings) -> {"sigs": [...], "states", "dead", "way"}"""
import json, sys
sys.path.insert(0, __file__.rsplit('/', 1)[0])
import tower_trial as TT
DV = {'R': (1, 0), 'L': (-1, 0), 'D': (0, 1), 'U': (0, -1)}
b = TT.Board(TT.TOWER)

def sim(moves):
    st = (b.S, b.down0)
    for n, ch in enumerate(moves):
        k, nst, ev = TT.move(b, st, DV[ch])
        if k == 'win': return 'win %d' % n
        if nst is not None: st = nst
    p, down = st
    return '%d,%d ' % p + ''.join(b.letters[g] if down >> g & 1 else b.letters[g].upper() for g in range(len(b.groups)))

cases = json.load(sys.stdin)
r = TT.analyse(b, count=False)
print(json.dumps({'sigs': [sim(m) for m in cases], 'states': r['states'], 'dead': r['dead'],
                  'way': ''.join(TT.D4[d] for d in r['path'])}))
