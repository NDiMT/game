import sys, os; sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../../tools/go")); sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from faces_tower import *
import sys, time, json
def F(at, h, rows, title): return dict(at=at, h=h, rows=rows, title=title)
def G(x, y, fl): return [[12, 8, 4, 0][fl] + x, [12, 8, 4, 0][fl] + y]
def tower(f1, f2, f3, f4, statues, shaft, face='U'):
    return dict(floors=[F([12, 12], 0, f1, 'Η Γοργώ'), F([8, 8], 2.2, f2, 'Ο Πιστός'), F([4, 4], 4.4, f3, 'Η Ιόνη'), F([0, 0], 6.6, f4, 'Η πύλη')],
                stairs=[[[12, 12], 'U', [12, 11]], [[8, 8], 'U', [8, 7]], [[4, 4], 'U', [4, 3]]],
                shafts=[shaft], statues=statues, face=face)
TOWER = H = tower(['..~~~~', '~..~~~', '~...~~', '~~~.S~'],
          ['......', '.~~~a*', '.....~', '~~~~.~'],
          ['....~~', '~~.~.*', '~~..~~', '~....~'],
          ['~~G~~~', '~~A~~~', '~~...~', '~~~~.~'],
          statues=[[G(2, 1, 0), 'G', 'D'], [G(3, 2, 1), 'F', 'U'], [G(4, 1, 2), 'G', 'R'], [G(1, 3, 2), 'I', 'U']],
          shaft=[G(5, 1, 2), 'L', G(5, 1, 1), 'L'])
if __name__ == '__main__':
    t = time.time(); r = analyse(Tower(H), graph=True)
    if not r or r.get('cap'): print('H', r); sys.exit()
    print('H', r['L'], 'ways', r['ways'], r['states'], 'dead', r['dead'], '%.0fs' % (time.time() - t), flush=True)
    for p in r['all'][:12]: print('  ', p)
    json.dump(dict(path=r['path'], L=r['L'], ways=r['ways'], states=r['states'], dead=r['dead'], all=r['all']), open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'proof_H.json'), 'w'))
    tw = Tower(H); st = tw.start(); L = {0: (12, 12), 1: (8, 8), 2: (4, 4), 3: (0, 0)}
    loc = lambda p: 'f%d(%d,%d)' % (tw.floorOf[p] + 1, p[0] - L[tw.floorOf[p]][0], p[1] - L[tw.floorOf[p]][1])
    for i, dn in enumerate(r['path']):
        k, n, ev = tw.step(st, dn)
        if n is None: print(i + 1, dn, k); break
        print(i + 1, dn, k, loc(n[0]), 'wears', n[2], '|', ' '.join('%s%s' % (f, loc(p)) for p, f, w in n[3]), '| stones', [loc(p) for p in n[4]], flush=True)
        st = n
    print('random %.1f%%' % (100 * random_player(tw)), flush=True)
    for c in ['shaft', 'plates', 'carry']:
        T2 = dict(H); T2['cut'] = [c]; r2 = analyse(Tower(T2))
        print('cut', c, '->', 'no way' if not r2 else ('CAP' if r2.get('cap') else 'WAY %d %s' % (r2['L'], r2['path'])), flush=True)
