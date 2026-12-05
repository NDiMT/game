import random, sys, itertools
from design_search import *
from oracle_solver import chain
from exh import W
def run(opts, persons, moms, plinth=None, plmask=None, N=20000, seed=1, max_entries=1, keep=20, need_kinds=('gaze','age','shadow','objects'), maxhead=4, aha=None):
    random.seed(seed)
    res = []
    for name, (ans, ages) in opts.items():
        st = full(ans, persons, moms, ages)
        n = len(ans)
        amb, una = [], []
        for i in range(n):
            a, u = [], []
            for m in W:
                if plinth is not None and i == plinth: continue
                tb = dict(persons=persons, moments=moms, statues=wear(st, [m if j == i else frozenset() for j in range(n)]))
                c = unary(tb, i)
                (a if len(c) >= 2 else u).append(m)
            amb.append(a); una.append(u)
        print(name, [len(a) for a in amb])
        seen = set()
        for t in range(N):
            k = random.randint(1, max_entries)
            ent = set(random.sample([i for i in range(n) if i != plinth and una[i]], k))
            mask = []
            for i in range(n):
                if plinth is not None and i == plinth: mask.append(plmask); continue
                pool = una[i] if i in ent else amb[i]
                if not pool: pool = W
                w = [1.0 / (1 + len(m)) ** 1.5 for m in pool]
                mask.append(random.choices(pool, w)[0])
            key = tuple(tuple(sorted(m)) for m in mask)
            if key in seen: continue
            seen.add(key)
            if sum('head' in m for m in mask) > maxhead: continue
            tb = dict(persons=persons, moments=moms, statues=wear(st, mask))
            if len(solutions(tb, limit=2)) != 1: continue
            ch, ok = chain(tb)
            if not ok: continue
            entry = [i for i in range(n) if len(unary(tb, i)) == 1]
            need = {kk: len(solutions(without(tb, kk), limit=20)) for kk in need_kinds}
            if any(v < 2 for v in need.values()): continue
            hard = sum(1 for _, lv in ch if lv >= 1)
            order = [i for i, _ in ch]
            nw = sum(len(m) for m in mask if (plinth is None or m != plmask))
            score = 2 * hard - 0.25 * nw - len(entry) + (order.index(aha) if aha is not None else 0) * 0.5
            res.append((round(score, 2), name, key, ch, entry, need))
    res.sort(reverse=True)
    for r in res[:keep]: print(*r)
    print(len(res))
    return res
