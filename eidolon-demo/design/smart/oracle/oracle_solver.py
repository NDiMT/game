"""The constraint model of the oracle: which (person, moment) each statue can be, given what is seen and the book.

A tableau: persons (each on the island once), moments (the book's list), statues: each with what is seen of it
(pose, held, veil, gaze, feet, age, shadow; a key left out is worn away), gaze being another statue's number or
down / up / none. The answer is one (person, moment) per statue.
"""
import itertools
from oracle_kb import ROWS, MOMENTS

FEATS = ('pose', 'held', 'veil', 'feet')


def unary(tb, i):
    """The rows statue i can be from its own look alone (its gaze only by kind: at a statue, down, up, no one)."""
    s, present = tb['statues'][i], set(tb['persons'])
    out = []
    for (p, m), r in ROWS.items():
        if p not in present or m not in tb['moments']:
            continue
        if any(f in s and s[f] != r[f] for f in FEATS):
            continue
        if 'shadow' in s and s['shadow'] != MOMENTS[m][1]:
            continue
        if 'gaze' in s:
            g = eff_gaze(r['gaze'], present)
            if isinstance(s['gaze'], int):
                if g not in present:
                    continue
            elif g != s['gaze']:
                continue
        out.append((p, m))
    return out


def eff_gaze(g, present):
    """Where a row looks on this island: a person present, or down / up / none (a person not here: none)."""
    if g in ('down', 'up', 'none'):
        return g
    return g if g in present else 'none'


def pair_ok(tb, i, ri, j, rj):
    """Do statue i as row ri and statue j as row rj agree (names, gazes, bases)?"""
    if ri[0] == rj[0]:
        return False
    si, sj, present = tb['statues'][i], tb['statues'][j], set(tb['persons'])
    for a, ra, b, rb in ((i, ri, j, rj), (j, rj, i, ri)):
        sa = tb['statues'][a]
        g = eff_gaze(ROWS[ra]['gaze'], present)
        if 'gaze' in sa and isinstance(sa['gaze'], int):
            # a looks at statue sa['gaze']: that statue is g; and b, if it is g, must be the one a looks at
            if sa['gaze'] == b and rb[0] != g:
                return False
            if sa['gaze'] != b and rb[0] == g:
                return False
    if 'age' in si and 'age' in sj:
        if si['age'] > sj['age'] and not ri[1] < rj[1]:
            return False
        if sj['age'] > si['age'] and not rj[1] < ri[1]:
            return False
    return True


def solutions(tb, limit=10 ** 9):
    n = len(tb['statues'])
    cand = [unary(tb, i) for i in range(n)]
    order = sorted(range(n), key=lambda i: len(cand[i]))
    out, cur = [], {}

    def rec(k):
        if len(out) >= limit:
            return
        if k == n:
            out.append(tuple(cur[i] for i in range(n)))
            return
        i = order[k]
        for r in cand[i]:
            if all(pair_ok(tb, i, r, j, cur[j]) for j in cur):
                cur[i] = r
                rec(k + 1)
                del cur[i]
    rec(0)
    return out


def check_full(tb, assign):
    """Is the whole assignment consistent with everything seen? (the slow, plain statement of the rules)"""
    n = len(tb['statues'])
    if len({a[0] for a in assign}) != n:
        return False
    for i in range(n):
        if assign[i] not in unary(tb, i):
            return False
    for i in range(n):
        for j in range(i + 1, n):
            if not pair_ok(tb, i, assign[i], j, assign[j]):
                return False
    return True


def local(tb, fixed, i, level=2):
    """What statue i can be, reasoning one step from what is seen and what is already known (fixed: statue -> row).
    level 0: its own look, and agreement with every known statue (names taken, gazes, bases).
    level 1: also a name that no other unknown statue could bear (each judged at level 0) and i could: i bears it.
    level 2: also agreement with what each unknown statue could be (each judged at level 0): a gaze at or from it,
             a base older or newer than its, a name it alone must bear."""
    n = len(tb['statues'])
    own = {j: [r for r in unary(tb, j) if all(pair_ok(tb, j, r, k, fixed[k]) for k in fixed if k != j)]
           for j in range(n) if j not in fixed}
    c = own[i]
    if level >= 2:
        c = [r for r in c if all(any(pair_ok(tb, i, r, j, rj) for rj in own[j]) for j in own if j != i)]
    if level >= 1:
        for p in tb['persons']:
            if any(fixed[k][0] == p for k in fixed):
                continue
            holders = [j for j in own if any(r[0] == p for r in own[j])]
            if holders == [i]:
                c = [r for r in c if r[0] == p]
    return c


def chain(tb):
    """One statue at a time, always the one settled by the simplest step: [(statue, level)], and whether all fall."""
    n, fixed, out = len(tb['statues']), {}, []
    while len(fixed) < n:
        best = None
        for lv in (0, 1, 2):
            for i in range(n):
                if i in fixed:
                    continue
                c = local(tb, fixed, i, lv)
                if len(c) == 1:
                    best = (i, lv, c[0]); break
            if best: break
        if not best:
            return out, False
        out.append((best[0], best[1]))
        fixed[best[0]] = best[2]
    return out, True


def ac_solve(tb):
    """Arc consistency with hidden names to a fixpoint: does it settle every statue without trying anything?"""
    n = len(tb['statues'])
    cand = [unary(tb, i) for i in range(n)]
    changed = True
    while changed:
        changed = False
        for i in range(n):
            new = [r for r in cand[i] if all(any(pair_ok(tb, i, r, j, rj) for rj in cand[j]) for j in range(n) if j != i)]
            for p in tb['persons']:
                holders = [j for j in range(n) if any(r[0] == p for r in cand[j])]
                if holders == [i]:
                    new = [r for r in new if r[0] == p]
            if len(new) != len(cand[i]):
                cand[i], changed = new, True
    return cand


def layers(tb):
    """The order in which the statues fall, each round reasoning one step (local) from those already known."""
    n, fixed, out = len(tb['statues']), {}, []
    while len(fixed) < n:
        new = {}
        for i in range(n):
            if i in fixed:
                continue
            c = local(tb, fixed, i)
            if len(c) == 1:
                new[i] = c[0]
        if not new:
            return out, False
        out.append(sorted(new))
        fixed.update(new)
    return out, True


def check_steps(tb):
    """The book's own order (tb['steps']): each step's statue settled by one step of reasoning from those before."""
    fixed, res = {}, []
    for st in tb['steps']:
        i = st['statue']
        c = local(tb, fixed, i, st.get('level', 2))
        res.append((i, c))
        if len(c) != 1 or c[0] != tuple(tb['answer'][i]):
            return False, res
        fixed[i] = c[0]
    return len(fixed) == len(tb['statues']), res
