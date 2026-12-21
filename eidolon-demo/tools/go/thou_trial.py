"""The Thousand (21/12; the owner: "go, make the level"): the script's "he carved a thousand statues, but none was her".
Veiled statues lie asleep on the walks, kneeling. She wakes one by touching it (a swipe into it: she does not move) and
it rises and follows her, the newly woken one right behind her. She spends them, and those she spends stay for good:

- a swipe into a gap of deep water (a sunken stone's pale shape under the surface) with a statue behind her: the first
  of her line goes past her into the water and kneels there, and the stone comes up; the gap is a walk from then on.
  With none behind her she cannot.
- a plate: she holds it while she stands on it; as she steps off it with a statue behind her, the first of her line
  takes her place on it and stays, holding it for good (it is in her way from then on). A plate holds up the bridges of
  its letter; the gate's plate ('g') holds the gate open.
- the ring before the gate is entered only while the gate's plate is held.

Followers never stand in her way (they walk where she walked). A statue on a plate does. So every statue counts: wake
them all, spend each where it does most, and keep the last for the gate.

cells: 'o' slab, '~' sea, '#' column, 'S' her start, 'G' the ring, 'z' a sleeping statue (on a slab), 'w' a gap (deep
water over a sunken stone), 'a'/'b' plates, 'A'/'B' bridges up while their plate is held, 'g' the gate's plate.

usage: python3 -I tools/go/thou_trial.py      (proves the boards, prints their ways and what each wrong choice costs)"""
from collections import deque
D4 = {(1, 0): 'R', (-1, 0): 'L', (0, 1): 'D', (0, -1): 'U'}
DV = {v: k for k, v in D4.items()}


class Board:
    def __init__(s, rows):
        s.rows = rows; s.H = len(rows); s.W = len(rows[0])
        s.slab = set(); s.plate = {}; s.bridge = {}; s.Z = []; s.gap = []
        for y, r in enumerate(rows):
            for x, c in enumerate(r):
                q = (x, y)
                if c in 'oSGz': s.slab.add(q)
                if c in 'abg': s.plate[q] = c.upper()
                if c in 'AB': s.bridge[q] = c
                if c == 'w': s.gap.append(q)
                if c == 'S': s.S = q
                if c == 'G': s.G = q
                if c == 'z': s.Z.append(q)

    def inside(s, q): return 0 <= q[0] < s.W and 0 <= q[1] < s.H


def holders(b, me, anch, leaving=None):
    """the plates held: those a statue holds, the one she stands on"""
    h = {b.plate[p] for p in anch}
    if me in b.plate: h.add(b.plate[me])
    return h


def move(b, st, d):
    """one swipe: (kind, new state, event); kind: blocked | wake | fill | move | win.
    state: (her place, statues behind her, the asleep, the gaps filled, the plates a statue holds)"""
    me, n, asleep, filled, anch = st
    q = (me[0] + d[0], me[1] + d[1])
    if not b.inside(q): return 'blocked', None, None
    if q in asleep: return 'wake', (me, n + 1, asleep - {q}, filled, anch), q
    if q in b.gap and q not in filled:
        if n < 1: return 'blocked', None, None
        return 'fill', (me, n - 1, asleep, filled | {q}, anch), q
    if q in anch: return 'blocked', None, None
    # she steps: off a plate with a statue behind her, the first of her line takes her place on it and stays
    n2, anch2 = n, anch
    if me in b.plate and me not in anch and n >= 1: n2 = n - 1; anch2 = anch | {me}
    h = {b.plate[p] for p in anch2}
    if q in b.plate: h.add(b.plate[q])
    if q == b.G: return ('win', None, None) if 'G' in h else ('blocked', None, None)
    ok = q in b.slab or q in b.plate or (q in b.gap and q in filled) or (q in b.bridge and b.bridge[q] in h)
    if not ok: return 'blocked', None, None
    return 'move', (q, n2, asleep, filled, anch2), ('anchor', me) if anch2 != anch else None


def start(b): return (b.S, 0, frozenset(b.Z), frozenset(), frozenset())


def analyse(b):
    s0 = start(b); seen = {s0}; dq = deque([s0]); edges = {}; wins = set()
    while dq:
        s = dq.popleft(); edges[s] = []
        for d in D4:
            kind, n, ev = move(b, s, d)
            if kind == 'win': wins.add(s); edges[s].append((d, 'win'))
            elif kind != 'blocked':
                edges[s].append((d, n))
                if n not in seen: seen.add(n); dq.append(n)
    if not wins: return None
    dist = {w: 1 for w in wins}; rev = {}
    for s, l in edges.items():
        for d, n in l:
            if n != 'win': rev.setdefault(n, []).append(s)
    dq = deque(wins)
    while dq:
        s = dq.popleft()
        for p in rev.get(s, []):
            if p not in dist: dist[p] = dist[s] + 1; dq.append(p)
    if s0 not in dist: return None
    path = []; s = s0
    while True:
        if dist[s] == 1: path.append(next(d for d, n in edges[s] if n == 'win')); break
        for d, n in edges[s]:
            if n != 'win' and dist.get(n, 10 ** 9) == dist[s] - 1: path.append(d); s = n; break
    dead = [s for s in seen if s not in dist]
    return dict(L=dist[s0], states=len(seen), dead=len(dead), live=set(dist), path=path, seen=seen)


def key(b, st):
    """a state as the game writes it: her cell, how many behind her, the asleep, the filled, the held, by cell"""
    me, n, asleep, filled, anch = st
    c = lambda q: '%d,%d' % q
    return '%s|%d|%s|%s|%s' % (c(me), n, ';'.join(sorted(map(c, asleep))), ';'.join(sorted(map(c, filled))), ';'.join(sorted(map(c, anch))))


def show(b, st):
    me, n, asleep, filled, anch = st; h = holders(b, me, anch); out = []
    for y in range(b.H):
        row = ''
        for x in range(b.W):
            q = (x, y); c = b.rows[y][x]
            ch = '@' if q == me else 'z' if q in asleep else 'M' if q in anch else c.replace('S', 'o').replace('z', 'o')
            if q in b.gap: ch = '=' if q in filled else 'w'
            if q in b.bridge and q != me: ch = b.bridge[q] if b.bridge[q] in h else '~'
            row += ch + ' '
        out.append(row)
    return '\n'.join(out) + '\n behind her: %d' % n


def trace(b, path):
    st = start(b); print(show(b, st)); print()
    for i, d in enumerate(path):
        k, n, ev = move(b, st, d); print(i + 1, D4[d], k, ev or '')
        if k in ('blocked', 'win'): break
        st = n; print(show(b, st)); print()


# the first board (21/12), laid by hand, three trials one after another up the island:
#   1 the first one (her start): touch the sleeping one, it follows; a swipe into the gap and it kneels there, the stone
#     comes up, she crosses.
#   2 two ways up (the middle walk): two more asleep; straight up, two gaps (two statues); round by the plate in its
#     nook, one statue holds the bridge up (one statue): the gaps are the way right before her, and spend one too many.
#   3 the gate (the last islet): one more asleep; one gap; the gate's plate in its nook takes the last of her line, and
#     the gate opens as she comes off it.
# Four statues, four uses: any one spent where it was not needed, and the gate stays shut.
BOARDS = [
    ('the thousand', [
        'G~~~~~~~',      # the ring (0,0), the gate beyond it
        'og~z~~~~',      # the walk to the ring (0,1), the gate's plate in its nook (1,1); the last one asleep (3,1)
        'owooo~~~',      # the gate's islet (0,2), the last gap (1,2); the last walk (2,2)-(4,2)
        '~~A~w~~~',      # the bridge (2,3) and the gaps straight up (4,3)
        '~~A~w~~z',      # (2,4) (4,4); the first one asleep (7,4)
        '~aoooowo',      # the plate in its nook (1,5), the middle walk (2,5)-(5,5); the first gap (6,5); (7,5)
        '~~~z~z~S',      # two asleep under the middle walk (3,6), (5,6); her start (7,6)
    ]),
]

if __name__ == '__main__':
    for name, rows in BOARDS:
        b = Board(rows); r = analyse(b)
        if not r: print(name, ': no way'); continue
        print('%s: %d swipes (%s), %d states, %d dead' % (name, r['L'], ''.join(D4[d] for d in r['path']), r['states'], r['dead']))
