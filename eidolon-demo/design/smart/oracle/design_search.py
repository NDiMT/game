"""Helps lay a tableau by hand: from an intended answer, every feature it would show; then which parts to wear away
(a broken head hides gaze and veil, broken hands what it held, a worn base what lay at its feet) so that the answer
is the only one, is reached without trying anything, starts from one or two statues read alone, and needs every kind
of clue. Prints candidates to choose from by eye; the kept tableaux are written by hand in tableaux.py."""
import random, sys, itertools
from oracle_kb import ROWS, MOMENTS
from oracle_solver import solutions, layers, unary, eff_gaze


def full(answer, persons, moments, ages, extra=None):
    """Every feature each statue of the answer shows."""
    present = set(persons)
    who = {p: i for i, (p, m) in enumerate(answer)}
    st = []
    for i, (p, m) in enumerate(answer):
        r = ROWS[(p, m)]
        g = eff_gaze(r['gaze'], present)
        st.append(dict(pose=r['pose'], held=r['held'], veil=r['veil'], feet=r['feet'],
                       gaze=who[g] if g in present else g, shadow=MOMENTS[m][1], age=ages[i]))
    return st


def wear(st, mask):
    """mask per statue: a set of 'head', 'hands', 'base' (and 'pose' for the empty plinth)."""
    out = []
    for s, w in zip(st, mask):
        s = dict(s)
        if 'head' in w: s.pop('gaze', None); s.pop('veil', None)
        if 'hands' in w: s.pop('held', None)
        if 'base' in w: s.pop('feet', None)
        if 'pose' in w: s.pop('pose', None)
        if 'gazeonly' in w: s.pop('gaze', None)
        out.append(s)
    return out


def without(tb, kind):
    t = dict(tb); t['statues'] = [dict(s) for s in tb['statues']]
    for s in t['statues']:
        if kind == 'gaze': s.pop('gaze', None)
        if kind == 'age': s.pop('age', None)
        if kind == 'shadow': s.pop('shadow', None)
        if kind == 'objects': s.pop('held', None); s.pop('feet', None); s.pop('veil', None)
    return t


def assess(tb):
    sols = solutions(tb, limit=3)
    if len(sols) != 1:
        return None
    lay, ok = layers(tb)
    if not ok:
        return None
    n = len(tb['statues'])
    entry = [i for i in range(n) if len(unary(tb, i)) == 1]
    need = {k: len(solutions(without(tb, k), limit=50)) for k in ('gaze', 'age', 'shadow', 'objects')}
    return dict(layers=lay, entry=entry, need=need)


if __name__ == '__main__':
    pass
