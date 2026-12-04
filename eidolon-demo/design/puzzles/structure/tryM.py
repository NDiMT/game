import sys; sys.path.insert(0,'/home/user/game/eidolon-demo/tools/go')
from back_trial import Board, analyse, D4, trace
B = {
 'm1': ['~G~~', '~M~~', '~ooo', '~o~o', '~ooo', '~~So'],
 'm2': ['~G~~~', '~M~~~', 'oooo~', 'o~~o~', 'oooS~'],
 'm3': ['~G~~~', '~M~~~', '~ooo~', 'oo~o~', '~ooo~', '~~S~~'],
 'm4': ['~~G~~', '~~M~~', '~ooo~', '~o~o~', '~ooo~', '~~S~~'],
 'm5': ['~~G~~', '~~M~~', 'ooooo', 'o~o~o', 'ooSoo'],
}
for k,rows in B.items():
    b=Board(rows); r=analyse(b)
    if r is None: print(k,'no way'); continue
    print(k, r['L'], ''.join(D4[d] for d in r['path']), 'ways', r['ways'], 'states', r['states'], 'dead', r['dead'])
    if k in sys.argv[1:]: trace(b, r['path'])
