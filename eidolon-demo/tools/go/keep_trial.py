"""The mirror that keeps (16/12, the owner: "can you think of unique puzzles and gameplay that are ours?", then "yes,
make it"): the goddess's mirror "keeps whatever it looks at" (the script's eighth truth; it is how Theron became the
Guardian). Nothing is pushed; the mirrors move things.

- A mirror stands on its own place and looks one way along the board. Its look runs over slabs and sea and stops at
  the first thing it meets: a column, another mirror, a statue or her.
- She swipes into a mirror to turn it: it looks the way she pushed it (she never stands in its new look).
- An empty mirror keeps whatever comes into its look: she walks into it, it is turned onto a statue, a thing is set
  down in it, or what stood before something is uncovered. The thing leaves the board and is in the mirror. What was
  already in its look when the last move began is not "coming in" (so a mirror never takes back what it has just set
  down while that stays where it is).
- A full mirror, when it is turned, sets what it keeps down as far as it now sees: on the farthest free slab before
  whatever stops its look. If its look stops at an empty mirror, it gives it to that mirror instead. With no place,
  it keeps it.
- Kept, she is the mirror's image: her swipe turns it that way and sets her down as far as it sees (or into the empty
  mirror its look stops at).
- Plates hold the bridges of their letter up while she or a statue stands on one. A sinking bridge takes a statue on
  it; her, and the board begins again.
- If two mirrors would keep one thing at once, the nearer keeps it (then the first in the board's order).

cells: '.' slab, '~' sea, '#' column, 'S' her start, 'G' the ring (the goal), 'T' a statue on a slab,
'a'/'b' plates, 'A'/'B' bridges, '^' '>' 'v' '<' an empty mirror looking up/right/down/left.

usage: python3 -I tools/go/keep_trial.py [board name]     (proves the boards and prints their ways)"""
import random
import sys
from collections import deque

DV = {'U': (0, -1), 'R': (1, 0), 'D': (0, 1), 'L': (-1, 0)}
MCH = {'^': 'U', '>': 'R', 'v': 'D', '<': 'L'}


class Board:
    def __init__(s, rows, name=''):
        s.name = name; s.rows = rows; s.H = len(rows); s.W = len(rows[0])
        assert all(len(r) == s.W for r in rows), name
        s.slab = set(); s.col = set(); s.plate = {}; s.bridge = {}; s.T = []; s.mir = []; s.f0 = []
        for y, r in enumerate(rows):
            for x, c in enumerate(r):
                q = (x, y)
                if c in '.SGT': s.slab.add(q)
                if c == '#': s.col.add(q)
                if c in 'ab': s.plate[q] = c.upper()
                if c in 'AB': s.bridge[q] = c
                if c == 'S': s.S = q
                if c == 'G': s.G = q
                if c == 'T': s.T.append(q)
                if c in MCH: s.mir.append(q); s.f0.append(MCH[c])
        s.mix = {q: i for i, q in enumerate(s.mir)}

    def inside(s, q): return 0 <= q[0] < s.W and 0 <= q[1] < s.H

    def start(s):
        st = (s.S, tuple(sorted(s.T)), tuple((f, '') for f in s.f0))
        # nothing may stand in an empty mirror's look at the start (it would be kept at once)
        w = World(s, st)
        for i in range(len(s.mir)):
            k = w.first(i)
            assert not k or k[0] == 'M', (s.name, 'in a look at the start', s.mir[i], k)
        return st


class World:
    """a state being worked on: h her place or ('in', i); ts the statues' places; mf, mc each mirror's look and what it
    keeps ('' nothing, 'T' a statue, 'H' her)"""
    def __init__(w, b, st):
        w.b = b; h, ts, ms = st
        w.h = h; w.ts = set(ts); w.mf = [m[0] for m in ms]; w.mc = [m[1] for m in ms]; w.lost = False

    def state(w):
        return (w.h, tuple(sorted(w.ts)), tuple(zip(w.mf, w.mc)))

    def her(w): return None if (w.h and w.h[0] == 'in') else w.h

    def ups(w):
        held = set(w.ts)
        if w.her(): held.add(w.her())
        return {w.b.plate[q] for q in held if q in w.b.plate}

    def standable(w, q, ups=None):
        b = w.b
        if not b.inside(q): return False
        if q in b.slab or q in b.plate: return True
        if q in b.bridge: return b.bridge[q] in (ups if ups is not None else w.ups())
        return False

    def occupied(w, q):
        return q in w.ts or q == w.her() or q in w.b.mix or q in w.b.col

    def look(w, i, f=None):
        """the places mirror i looks over, and what stops it: ('C',q) a column, ('M',j) a mirror, ('T',q) a statue,
        ('H',q) her, or None (the board's edge)"""
        b = w.b; d = DV[f or w.mf[i]]; q = b.mir[i]; over = []
        while True:
            q = (q[0] + d[0], q[1] + d[1])
            if not b.inside(q): return over, None
            if q in b.col: return over, ('C', q)
            if q in b.mix: return over, ('M', b.mix[q])
            if q in w.ts: return over, ('T', q)
            if q == w.her(): return over, ('H', q)
            over.append(q)

    def first(w, i):
        """the first thing in mirror i's look that it could keep or meet: ('T',q), ('H',q), ('M',j) or None"""
        _, stop = w.look(i)
        return stop if stop and stop[0] != 'C' else None

    def setdown(w, i):
        """mirror i, turned, sets down what it keeps; returns where (('M', j) or a place), or None"""
        what = w.mc[i]
        over, stop = w.look(i)
        if stop and stop[0] == 'M' and not w.mc[stop[1]]:
            w.mc[stop[1]] = what; w.mc[i] = ''
            if what == 'H': w.h = ('in', stop[1])
            return ('M', stop[1])
        ups = w.ups()
        free = [q for q in over if w.standable(q, ups) and not w.occupied(q)]
        if not free: return None
        q = free[-1]
        w.mc[i] = ''
        if what == 'H': w.h = q
        else: w.ts.add(q)
        return q

    def keeps(w, eligible, before):
        """the empty mirrors keep whatever comes into their look (to a fixpoint)"""
        kept = []
        while True:
            cand = {}
            for i in eligible:
                if w.mc[i]: continue
                k = w.first(i)
                if not k or k[0] == 'M' or k == before[i]: continue
                q = k[1]; dist = abs(q[0] - w.b.mir[i][0]) + abs(q[1] - w.b.mir[i][1])
                if k not in cand or (dist, i) < cand[k]: cand[k] = (dist, i)
            if not cand: return kept
            for k, (dist, i) in cand.items():
                w.mc[i] = k[0]
                if k[0] == 'H': w.h = ('in', i)
                else: w.ts.discard(k[1])
                kept.append((i, k))

    def sink(w):
        """bridges whose plates are no longer held go down, with whatever stands on them"""
        ups = w.ups(); gone = []
        for q in list(w.ts):
            if q in w.b.bridge and w.b.bridge[q] not in ups: w.ts.discard(q); gone.append(q)
        if w.her() and w.her() in w.b.bridge and w.b.bridge[w.her()] not in ups: w.lost = True
        return gone


def move(b, st, d):
    """one swipe: (kind, new state, events); kind: blocked | move | win | lost"""
    w = World(b, st); v = DV[d]; ev = []
    empty0 = [i for i in range(len(b.mir)) if not w.mc[i]]
    before = {i: w.first(i) for i in empty0}
    if w.h[0] == 'in':
        i = w.h[1]
        turned = w.mf[i] != d
        w.mf[i] = d
        to = w.setdown(i)
        if to: ev.append(('out', i, to))
        elif not turned: return 'blocked', None, None
        else: ev.append(('turn', i))
    else:
        q = (w.h[0] + v[0], w.h[1] + v[1])
        if q in b.mix:
            i = b.mix[q]
            if w.mf[i] == d: return 'blocked', None, None
            w.mf[i] = d; ev.append(('turn', i))
            if w.mc[i]:
                to = w.setdown(i)
                if to: ev.append(('set', i, to))
        elif w.standable(q) and not w.occupied(q):
            w.h = q; ev.append(('step', q))
        else:
            return 'blocked', None, None
    for _ in range(8):
        eligible = [i for i in empty0 if not w.mc[i]]
        kept = w.keeps(eligible, before)
        ev += [('kept', i, k) for i, k in kept]
        gone = w.sink()
        ev += [('sunk', q) for q in gone]
        if w.lost: return 'lost', w.state(), ev
        if not kept and not gone: break
    if w.her() == b.G: return 'win', w.state(), ev
    return 'move', w.state(), ev


def analyse(b, count=True, limit=400000):
    """breadth first from the start: the shortest way, how many shortest ways, states, dead states"""
    s0 = b.start(); dist = {s0: 0}; ways = {s0: 1}; par = {s0: None}; q = deque([s0]); wins = []; edges = {}
    while q:
        s = q.popleft(); out = []
        for d in 'URDL':
            k, n, _ = move(b, s, d)
            if k in ('blocked', 'lost'): continue
            if k == 'win':
                wins.append((s, d)); continue
            out.append(n)
            if n not in dist:
                if len(dist) >= limit: return None
                dist[n] = dist[s] + 1; ways[n] = 0; par[n] = (s, d); q.append(n)
            if dist[n] == dist[s] + 1: ways[n] += ways[s]
        edges[s] = out
    if not wins: return {'states': len(dist), 'way': None}
    best = min(dist[s] for s, _ in wins) + 1
    nways = sum(ways[s] for s, _ in wins if dist[s] + 1 == best)
    s, d = next((s, d) for s, d in wins if dist[s] + 1 == best)
    path = [d]
    while par[s]: s, d = par[s]; path.append(d)
    way = ''.join(reversed(path))
    # dead states: those that can no longer reach a win
    good = {s for s, _ in wins}; rev = {}
    for s, outs in edges.items():
        for n in outs: rev.setdefault(n, []).append(s)
    qq = deque(good)
    while qq:
        s = qq.popleft()
        for p in rev.get(s, []):
            if p not in good: good.add(p); qq.append(p)
    return {'states': len(dist), 'way': way, 'len': best, 'ways': nways, 'dead': len(dist) - len(good)}


def random_player(b, tries=400, cap=150, seed=1):
    rnd = random.Random(seed); won = 0
    for _ in range(tries):
        s = b.start()
        for _ in range(cap):
            k, n, _ = move(b, s, rnd.choice('URDL'))
            if k == 'win': won += 1; break
            if k == 'lost': s = b.start(); continue
            if k == 'move': s = n
    return won


def trace(b, way):
    s = b.start(); out = []
    for n, d in enumerate(way):
        k, s2, ev = move(b, s, d)
        out.append((n + 1, d, k, ev))
        if k in ('win', 'lost'): break
        if k == 'move': s = s2
    return out


def without(b, what):
    """the board with one thing taken out (a mirror, a statue or a plate becomes a slab or sea)"""
    rows = [list(r) for r in b.rows]
    x, y = what
    rows[y][x] = '~' if rows[y][x] in MCH else '.'
    return Board([''.join(r) for r in rows], b.name + ' -' + str(what))


def needed(b):
    """each mirror and statue: is there still a way without it?"""
    out = []
    for q in b.mir + b.T:
        try: r = analyse(without(b, q), limit=200000)
        except AssertionError: r = None      # without it, something stands in a look at the start
        out.append((q, r and r['way']))
    return out


BOARDS = {}


def board(name, rows):
    BOARDS[name] = Board(rows, name)


# ---- the boards (laid by hand, proven below) ----
board('look', [      # walk into its look: it keeps you; swipe where you want to come out
    '~~~G~',
    '~~..~',
    '~~.~~',
    '~~~~~',
    '~~~~~',
    '~~v~~',
    'S....',
])
board('statue', [      # turn it onto the statue, then turn it toward the plate: it sets it down as far as it sees
    '~~~G~~',
    '~~aA~~',
    '~~~.~~',
    '~~~.~~',
    'T.^..S',
    '~~..~~',
])
board('fill', [      # a statue set down in the rock mirror's look is kept by it, and the way under its look is safe
    '~~~~G~~~',
    '~~~~.~~~',
    '~>~~.~.~',
    '~~~~.~~~',
    '~~~~.~~~',
    '~~~~.T^.',
    '~~~~~..S',
])
board('pass', [      # a look that ends at an empty mirror gives what it holds to it
    '~~~~~G~',
    '~~~~~.~',
    '~<~~~.~',
    '~~~~~~~',
    '~~~~~~~',
    '~v~~S~~',
    '~....~~',
])
board('stop', [      # as far as it sees: set a statue where her flight must stop
    '~~G~~~~',
    '~~.~~~~',
    '<~.~~.~',
    '~~~~~~~',
    '~~~~~~~',
    'v..T.^.',
    '......S',
])
board('uncover', [      # it sets you down before the statue in the way; step aside and the statue, uncovered, is kept
    '~~~~~G~',
    '~~~~~.~',
    '~~~~~.~',
    'v~...T~',
    '~~~~.~~',
    '..S..~~',
])
board('aim', [      # kept by the rock mirror, come out into your own: it is left looking at it, not at the way
    '~~~G~~~',
    '~~~.~~~',
    '>~~.~.~',
    '~~~.~~~',
    '~~~.~~~',
    '^..S~~~',
])
board('guard', [      # turn the guard away from inside, then bring the statue onto the plate under its old look
    '~~~~G~',
    '~~~~A~',
    '>~~a.~',
    '~~~~.~',
    '~~~~S~',
    '~~.^T~',
    '.....~',
])
board('gate', [      # the gate is watched: fill its watcher with the statue first, then fly in (found by annealing, pruned)
    '~~~~G<',
    '~~~~~~',
    '~.~~~~',
    '~..~~~',
    '.^.~<~',
    '.TS..~',
])

# the page's boards in order: (name, title on the page, a line shown at the start)
PAGE = [
    ('look', 'Η ματιά', 'Περπάτα μέσα στη φωτεινή λωρίδα του καθρέφτη.'),
    ('statue', 'Το άγαλμα', ''),
    ('fill', 'Γέμισέ τον', ''),
    ('pass', 'Καθρέφτης σε καθρέφτη', ''),
    ('uncover', 'Ό,τι αφήνεις πίσω', ''),
    ('stop', 'Ως εκεί που βλέπει', ''),
    ('guard', 'Ο φύλακας', ''),
    ('gate', 'Η πύλη που κοιτάζει', ''),
]


def report(b):
    r = analyse(b)
    print(f'{b.name}: {r}')
    if r and r['way']:
        print('  random', random_player(b), '/ 400')
        for n, d, k, ev in trace(b, r['way']): print('   ', n, d, k, ev)
        for q, w in needed(b): print('   without', q, '->', w)


if __name__ == '__main__':
    names = sys.argv[1:] or list(BOARDS)
    for nm in names: report(BOARDS[nm])
