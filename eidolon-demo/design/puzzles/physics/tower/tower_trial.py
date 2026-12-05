"""The Sanctuary of the Bronze Voices: the Singing Bronze as one tower.

The rule is the Singing Bronze's, unchanged. Islets of stone in tiers out of the sea, joined by bronze drawbridges; a
swipe into a bronze cymbal strikes it (she does not move); its note fills the land it stands on, all the stone joined to
it by lowered bronze, and every bronze piece of that land swings at once: the lowered ones in it rise, the raised ones
on its shore come down. The bronze she stands on is held by her weight and does not swing (the note passes through her:
she is stone). The one new thing is that the tower's stairs are bronze too: a stair is a bridge from one tier up to the
next, walked when it lies down, a wall when it is swung up; so a note runs up or down any lowered stair and swings the
other tier's bridges as well, and a strike lowers or raises the stairs themselves. The great bell on the summit is a
cymbal like the others: its land is everything joined when it is struck.

The tower is one board: tier k (0 the lowest) is a W x 3 terrace set 2 places to the left of the one below and 4 places
back, so each higher tier stands further back along the eye's line; between a tier's back row and the next tier's front
row lies a gap row, where the stairs are (a stair touches the tier below at its back row and the tier above at its
front row). Cells: '.' stone, '~' water, '#' a column, '@' her start, '$' the gate's ring, '*' a cymbal, '%' the great
bell (a cymbal), letters bronze (lower case down, upper case up; one letter one piece).

usage: python3 -I tower_trial.py        prints the proof (the way, its uniqueness, the states, the dead states, each
                                         stair's note cut, a random player) and the way traced tier by tier"""
from collections import deque
import random
import sys

D4 = {(1, 0): 'R', (-1, 0): 'L', (0, 1): 'D', (0, -1): 'U'}
DV = {v: k for k, v in D4.items()}
W, DX, DY = 5, 2, 4

TOWER = {      # laid by hand around one idea a floor; the free choices (first states, which cymbals) proven by enumeration
    'floors': [
        {'title': 'Η φωνή', 'rows': ['~~.~~', '~~.~*', '~~A.@']},
        {'title': 'Η σκάλα φέρνει τον ήχο', 'rows': ['~~.~~', '~~.~~', '~~B..']},
        {'title': 'Ο δρόμος από κάτω', 'rows': ['.E.~~', '~~.~~', '~~C..']},
        {'title': 'Τα δύο μισά', 'rows': ['~~.~~', '~~.**', '~~.~.']},
        {'title': 'Η μεγάλη καμπάνα', 'rows': ['$~~~~', 'G%~~~', '..H..']},
    ],
    'gaps': ['~~s*~', '~~d*~', 'p~q~~', '~~R~~'],
}


class Board:
    def __init__(s, T, cut=()):
        n = len(T['floors']); s.n = n
        OX, OY = DX * (n - 1), DY * (n - 1)
        s.W, s.H = OX + W, OY + 3
        grid = [['~'] * s.W for _ in range(s.H)]
        s.floor_of = {}; s.gap_of = {}; s.tiers_xy = []
        for k, f in enumerate(T['floors']):
            x0, y0 = OX - DX * k, OY - DY * k; s.tiers_xy.append((x0, y0))
            for ly, r in enumerate(f['rows']):
                assert len(r) == W, r
                for lx, c in enumerate(r):
                    grid[y0 + ly][x0 + lx] = c; s.floor_of[(x0 + lx, y0 + ly)] = k
            if k < n - 1:
                g = T['gaps'][k]
                for lx, c in enumerate(g):
                    if c != '~': grid[y0 - 1][x0 + lx] = c
                    s.gap_of[(x0 + lx, y0 - 1)] = k
        s.rows = [''.join(r) for r in grid]
        s.stone = set(); s.walk = set(); s.gong = set(); s.cell_b = {}; s.groups = []; letters = {}; s.down0 = 0
        for y, r in enumerate(s.rows):
            for x, c in enumerate(r):
                q = (x, y)
                if c in '.#@$*%': s.stone.add(q)
                if c in '.@$': s.walk.add(q)
                if c in '*%': s.gong.add(q)
                if c == '%': s.bell = q
                if c == '@': s.S = q
                if c == '$': s.E = q
                if c.isalpha():
                    l = c.lower()
                    if l not in letters: letters[l] = len(s.groups); s.groups.append([])
                    g = letters[l]; s.groups[g].append(q); s.cell_b[q] = g
                    if c.islower(): s.down0 |= 1 << g
        s.letters = [None] * len(s.groups)
        for l, g in letters.items(): s.letters[g] = l
        s.stairs = sorted({s.cell_b[q] for q in s.gap_of if q in s.cell_b})
        s.cut = {letters[l] for l in cut}

    def tier(s, q):      # the tier a place belongs to (a stair: the tier below it, and half)
        if q in s.floor_of: return s.floor_of[q]
        return s.gap_of[q] + 0.5

    def nb(s, q):
        for d in D4:
            n = (q[0] + d[0], q[1] + d[1])
            if 0 <= n[0] < s.W and 0 <= n[1] < s.H: yield n

    def ring(s, src, down, her):
        """the note of a cymbal: the places it fills (with their distance from it) and the bronze it swings"""
        held = s.cell_b.get(her, -1)
        def cond(q):
            if q in s.stone: return True
            g = s.cell_b.get(q)
            return g is not None and g not in s.cut and bool(down >> g & 1)
        dist = {src: 0}; dq = deque([src])
        while dq:
            q = dq.popleft()
            for n in s.nb(q):
                if n not in dist and cond(n): dist[n] = dist[q] + 1; dq.append(n)
        hit = 0
        for q in dist:
            if q in s.cell_b: hit |= 1 << s.cell_b[q]
            for n in s.nb(q):
                g = s.cell_b.get(n)
                if g is not None and (not (down >> g & 1) or g in s.cut): hit |= 1 << g
        if held >= 0: hit &= ~(1 << held)
        return hit, dist


def move(b, st, d):
    """one swipe: (kind, new state, what swung); kind: blocked | move | strike | win"""
    p, down = st
    q = (p[0] + d[0], p[1] + d[1])
    if not (0 <= q[0] < b.W and 0 <= q[1] < b.H): return 'blocked', None, None
    if q == b.E: return 'win', None, None
    if q in b.walk: return 'move', (q, down), None
    g = b.cell_b.get(q)
    if g is not None and down >> g & 1: return 'move', (q, down), None
    if q not in b.gong: return 'blocked', None, None
    hit, dist = b.ring(q, down, p)
    if not hit: return 'blocked', None, None
    return 'strike', (p, down ^ hit), hit


def analyse(b, count=True):
    s0 = (b.S, b.down0); seen = {s0}; dq = deque([s0]); edges = {}; wins = set()
    while dq:
        s = dq.popleft(); edges[s] = []
        for d in D4:
            k, n, ev = move(b, s, d)
            if k == 'win': wins.add(s); edges[s].append((d, 'win'))
            elif k in ('move', 'strike'):
                edges[s].append((d, n))
                if n not in seen: seen.add(n); dq.append(n)
    if not wins: return dict(L=None, states=len(seen), dead=len(seen))
    dist = {w: 1 for w in wins}; rev = {}
    for s, l in edges.items():
        for d, n in l:
            if n != 'win': rev.setdefault(n, []).append(s)
    dq = deque(wins)
    while dq:
        s = dq.popleft()
        for p in rev.get(s, []):
            if p not in dist: dist[p] = dist[s] + 1; dq.append(p)
    if s0 not in dist: return dict(L=None, states=len(seen), dead=len(seen) - len(dist))
    memo = {}
    def cnt(s):
        if s in memo: return memo[s]
        if dist[s] == 1: v = sum(1 for d, n in edges[s] if n == 'win')
        else: v = sum(cnt(n) for d, n in edges[s] if n != 'win' and dist.get(n, 10 ** 9) == dist[s] - 1)
        memo[s] = min(v, 999); return memo[s]
    sys.setrecursionlimit(100000)
    path = []; s = s0
    while True:
        if dist[s] == 1: path.append(next(d for d, n in edges[s] if n == 'win')); break
        for d, n in edges[s]:
            if n != 'win' and dist.get(n, 10 ** 9) == dist[s] - 1: path.append(d); s = n; break
    return dict(L=dist[s0], ways=cnt(s0) if count else None, states=len(seen), dead=len(seen) - len(dist), path=path)


def walk_way(b, path):
    """what the way does: its strikes, which tiers each one swings, her climbs and descents, her holds"""
    st = (b.S, b.down0); out = []
    for i, d in enumerate(path):
        k, n, ev = move(b, st, d)
        e = dict(i=i, d=D4[d], kind=k, at=st[0], tier=b.tier(st[0]))
        if k == 'strike':
            q = (st[0][0] + d[0], st[0][1] + d[1])
            e['gong'] = q; e['gtier'] = b.tier(q)
            e['swung'] = [b.letters[g] for g in range(len(b.groups)) if ev >> g & 1]
            e['tiers'] = sorted({b.tier(b.groups[g][0]) for g in range(len(b.groups)) if ev >> g & 1})
            e['held'] = b.letters[b.cell_b[st[0]]] if st[0] in b.cell_b else None
        if n is not None: e['to'] = n[0]; e['to_tier'] = b.tier(n[0])
        out.append(e)
        if n is not None: st = n
    return out


def random_player(b, tries=400, swipes=200, seed=1):
    rnd = random.Random(seed); wins = 0; dirs = list(D4)
    for t in range(tries):
        st = (b.S, b.down0)
        for i in range(swipes):
            k, n, ev = move(b, st, rnd.choice(dirs))
            if k == 'win': wins += 1; break
            if n is not None: st = n
    return wins / tries


def show(b, st):
    p, down = st; out = []
    for y, r in enumerate(b.rows):
        row = ''
        for x, c in enumerate(r):
            q = (x, y)
            if q == p: ch = '@'
            elif q in b.cell_b: g = b.cell_b[q]; ch = b.letters[g] if down >> g & 1 else b.letters[g].upper()
            elif c == '@': ch = '.'
            elif q not in b.floor_of and q not in b.gap_of: ch = ' '
            else: ch = c
            row += ch + ' '
        out.append(row.rstrip())
    return '\n'.join(out)


def proof(T, trace=False):
    b = Board(T); r = analyse(b)
    if r['L'] is None: print('no way', r); return r
    way = ''.join(D4[d] for d in r['path'])
    ev = walk_way(b, r['path'])
    strikes = [e for e in ev if e['kind'] == 'strike']
    cross = [e for e in strikes if any(t != e['gtier'] for t in e['tiers'])]
    downs = [e for e in ev if e['kind'] == 'move' and e['to_tier'] < e['tier'] and isinstance(e['tier'], int) is False]
    print('the tower: %d tiers, %d bronze pieces (%d stairs), %d cymbals' % (b.n, len(b.groups), len(b.stairs), len(b.gong)))
    print('way: %d swipes %s; shortest ways %d; %d states, %d dead' % (r['L'], way, r['ways'], r['states'], r['dead']))
    print('strikes %d, of them %d swing another tier; holds %d; twice running %d' % (
        len(strikes), len(cross), sum(1 for e in strikes if e['held']),
        sum(1 for a, c in zip(ev, ev[1:]) if a['kind'] == 'strike' and c['kind'] == 'strike')))
    for k in range(b.n - 1):      # the link between two floors: every stair between them, the note cut there
        gl = tuple(b.letters[g] for g in b.stairs if any(b.gap_of.get(q) == k for q in b.groups[g]))
        rc = analyse(Board(T, cut=gl), count=False)
        print('  the note cut between floors %d and %d (stair %s): %s' % (k + 1, k + 2, ' and '.join(gl),
              'no way' if rc['L'] is None else '%d swipes' % rc['L']))
    rc = analyse(Board(T, cut=tuple(b.letters[g] for g in b.stairs)), count=False)
    print('  the note cut at every stair: %s' % ('no way' if rc['L'] is None else '%d swipes' % rc['L']))
    print('random player (400 tries of 200 swipes): %.1f%%' % (100 * random_player(b)))
    if trace:
        st = (b.S, b.down0); print(show(b, st)); print()
        for e in ev:
            k, n, x = move(b, st, {v: k_ for k_, v in D4.items()}[e['d']])
            line = '%2d %s %s' % (e['i'] + 1, e['d'], e['kind'])
            if e['kind'] == 'strike': line += ' cymbal on tier %s from tier %s%s: swings %s (tiers %s)' % (
                e['gtier'] + 1, e['tier'] + 1 if isinstance(e['tier'], int) else 'stair', ' holding ' + e['held'] if e['held'] else '',
                ''.join(e['swung']), ','.join(str(t + 1) if isinstance(t, int) else 'stair' for t in e['tiers']))
            elif e['kind'] == 'move' and e['to_tier'] != e['tier']: line += ' to tier %s' % (e['to_tier'] + 1 if isinstance(e['to_tier'], int) else 'stair')
            print(line)
            if n is not None: st = n
            if e['kind'] == 'strike': print(show(b, st)); print()
    return r


if __name__ == '__main__':
    proof(TOWER, trace='-t' in sys.argv)
