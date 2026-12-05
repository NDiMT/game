import itertools, sys
from design_search import *
from oracle_solver import chain
W = [frozenset(), frozenset({'head'}), frozenset({'hands'}), frozenset({'base'}), frozenset({'head','hands'}), frozenset({'head','base'}), frozenset({'hands','base'}), frozenset({'head','hands','base'})]
def exhaust(ans, ages, persons, moms, aha, maxhead=3, fixedmask=None, keep=25, need_kinds=('gaze','age','shadow','objects')):
    st = full(ans, persons, moms, ages)
    n = len(ans); res = []
    # prefilter per statue options
    for mask in itertools.product(W, repeat=n):
        if fixedmask:
            mask = tuple(fixedmask[i] if fixedmask[i] is not None else mask[i] for i in range(n))
        if sum('head' in m for m in mask) > maxhead: continue
        tb = dict(persons=persons, moments=moms, statues=wear(st, mask))
        if len(solutions(tb, limit=2)) != 1: continue
        ch, ok = chain(tb)
        if not ok: continue
        entry = [i for i in range(n) if len(unary(tb, i)) == 1]
        if not (1 <= len(entry) <= 2): continue
        need = {k: len(solutions(without(tb, k), limit=20)) for k in need_kinds}
        if any(v < 2 for v in need.values()): continue
        hard = sum(1 for _, lv in ch if lv >= 1)
        pos = [i for i, _ in ch].index(aha) if aha is not None else 0
        nw = sum(len(m) for m in mask)
        res.append((pos + hard - 0.3 * nw, mask, ch, entry, need))
    res = sorted(set((r[0], tuple(tuple(sorted(m)) for m in r[1]), tuple(r[2]), tuple(r[3]), tuple(sorted(r[4].items()))) for r in res), reverse=True)
    for r in res[:keep]: print(round(r[0],1), r[1], r[2], r[3], r[4])
    print(len(res))
    return res
if __name__ == '__main__':
    persons = ['T1','T2','I','A','P','F']; moms = list(range(1,13))
    exhaust([('I',5),('A',7),('T1',4),('T2',9),('P',8),('F',11)], [2,1,2,1,1,0], persons, moms, aha=1, maxhead=2)
