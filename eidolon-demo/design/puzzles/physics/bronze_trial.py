"""The Singing Bronze: one rule of resonance.

Islands of stone in the sea, joined by bronze drawbridges. A swipe into a raised bridge strikes it (she does not move).
Its note runs through all the stone it touches and on through every lowered bridge joined to that stone. Every bridge
the note reaches swings: a lowered one rises, a raised one comes down. The bridge she stands on is held by her weight:
it does not swing, and (variant DAMP) the note stops at her feet, so she cuts the stone in two.

cells: '.' stone, '~' sea, '#' column (stone, not walked), '@' her start, '$' the gate's ring (entering it wins),
'*' a bronze gong (variant: struck by a swipe into it, the note starting from it), letters a bronze bridge, lower case
lowered (walked), upper case raised; one letter is one bridge (its cells swing together).

usage: python3 -I bronze_trial.py   (proves the boards, prints their ways and a trace of the first)"""
from collections import deque
import sys

D4 = {(1, 0): 'R', (-1, 0): 'L', (0, 1): 'D', (0, -1): 'U'}


class Board:
    def __init__(s, rows, damp=False, knock=False, foot=False, nohold=False):
        s.rows = rows; s.H = len(rows); s.W = len(rows[0]); s.damp = damp; s.knock = knock; s.foot = foot
        s.nohold = nohold                         # a check: may she not strike from a bridge at all?
        s.stone = set(); s.gong = set(); s.cell_b = {}; s.groups = []; letters = {}; s.walk_stone = set()
        down0 = 0
        for y, r in enumerate(rows):
            assert len(r) == s.W, r
            for x, c in enumerate(r):
                q = (x, y)
                if c in '.#@$*': s.stone.add(q)
                if c in '.@$': s.walk_stone.add(q)
                if c == '*': s.gong.add(q)
                if c == '@': s.S = q
                if c == '$': s.E = q
                if c.isalpha():
                    k = c.lower()
                    if k not in letters: letters[k] = len(s.groups); s.groups.append([])
                    i = letters[k]; s.groups[i].append(q); s.cell_b[q] = i
                    if c.islower(): down0 |= 1 << i
        s.letters = {v: k for k, v in letters.items()}
        s.down0 = down0

    def nb(s, q):
        for d in D4:
            n = (q[0] + d[0], q[1] + d[1])
            if 0 <= n[0] < s.W and 0 <= n[1] < s.H: yield n

    def ring(s, src_cells, down, her):
        """the bridges a note started in src_cells reaches (a bitmask), as the rule has it"""
        held = s.cell_b.get(her, -1)
        def cond(q):
            if q in s.stone: return True
            b = s.cell_b.get(q)
            if b is None: return False
            if s.damp and b == held: return False
            return bool(down >> b & 1)
        seen = set(); dq = deque()
        for q in src_cells: seen.add(q); dq.append(q)          # the struck thing rings whatever its state
        while dq:
            q = dq.popleft()
            for n in s.nb(q):
                if n not in seen and cond(n): seen.add(n); dq.append(n)
        hit = 0
        for q in seen:
            if q in s.cell_b: hit |= 1 << s.cell_b[q]
            for n in s.nb(q):
                b = s.cell_b.get(n)
                if b is not None and not (down >> b & 1): hit |= 1 << b
        if held >= 0: hit &= ~(1 << held)
        return hit


def move(b, st, d):
    """one swipe: (kind, new state, note); kind: blocked | move | strike | win"""
    p, down = st
    q = (p[0] + d[0], p[1] + d[1])
    if not (0 <= q[0] < b.W and 0 <= q[1] < b.H): return 'blocked', None, None
    if q == b.E: return 'win', None, None
    if q in b.walk_stone: return 'move', (q, down), None
    bq = b.cell_b.get(q)
    if bq is not None and down >> bq & 1:
        if b.foot and b.cell_b.get(p) != bq:     # variant FOOT: her footfall rings the bridge she steps onto
            hit = b.ring(b.groups[bq], down, q) & ~(1 << bq)
            return ('strike' if hit else 'move'), (q, down ^ hit), hit
        return 'move', (q, down), None
    src = None
    if q in b.gong: src = [q]
    elif bq is not None and b.knock:
        src = b.groups[bq]                       # the struck bridge rings, and so does all it touches
    if src is None: return 'blocked', None, None
    if b.nohold and p in b.cell_b: return 'blocked', None, None
    hit = b.ring(src, down, p)
    if bq is not None: hit |= 1 << bq            # the struck bridge itself always swings
    held = b.cell_b.get(p, -1)
    if held >= 0: hit &= ~(1 << held)
    nd = down ^ hit
    if nd == down: return 'blocked', None, None
    return 'strike', (p, nd), hit


def analyse(b):
    s0 = (b.S, b.down0); seen = {s0}; dq = deque([s0]); edges = {}; wins = set()
    while dq:
        s = dq.popleft(); edges[s] = []
        for d in D4:
            kind, n, ev = move(b, s, d)
            if kind == 'win': wins.add(s); edges[s].append((d, 'win'))
            elif kind in ('move', 'strike'):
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
    if s0 not in dist: return dict(L=None, states=len(seen), dead=len(seen))
    memo = {}
    def cnt(s):
        if s in memo: return memo[s]
        if dist[s] == 1: v = sum(1 for d, n in edges[s] if n == 'win')
        else: v = sum(cnt(n) for d, n in edges[s] if n != 'win' and dist.get(n, 10 ** 9) == dist[s] - 1)
        memo[s] = min(v, 999); return memo[s]
    path = []; s = s0
    while True:
        if dist[s] == 1: path.append(next(d for d, n in edges[s] if n == 'win')); break
        for d, n in edges[s]:
            if n != 'win' and dist.get(n, 10 ** 9) == dist[s] - 1: path.append(d); s = n; break
    dead = sum(1 for s in seen if s not in dist)
    strikes = 0; st = s0
    for d in path[:-1]:
        k, st, ev = move(b, st, d); strikes += k == 'strike'
    return dict(L=dist[s0], ways=cnt(s0), states=len(seen), dead=dead, path=path, strikes=strikes)


def show(b, st):
    p, down = st; out = []
    for y in range(b.H):
        row = ''
        for x in range(b.W):
            q = (x, y); c = b.rows[y][x]
            if q == p: ch = '@'
            elif q in b.cell_b:
                i = b.cell_b[q]; ch = b.letters[i] if down >> i & 1 else b.letters[i].upper()
            elif c == '@': ch = '.'
            else: ch = c
            row += ch + ' '
        out.append(row.rstrip())
    return '\n'.join(out)


def trace(b, path):
    st = (b.S, b.down0); print(show(b, st)); print()
    for i, d in enumerate(path):
        k, n, ev = move(b, st, d)
        hit = '' if not ev else ' swings ' + ''.join(sorted(b.letters[j] for j in range(len(b.groups)) if ev >> j & 1))
        print('%d %s %s%s' % (i + 1, D4[d], k, hit))
        if k not in ('move', 'strike'): break
        st = n
        if k == 'strike': print(show(b, st)); print()
    print()


def random_player(b, tries=400, swipes=150, seed=1):
    import random
    rnd = random.Random(seed); wins = 0; dirs = list(D4)
    for t in range(tries):
        st = (b.S, b.down0)
        for i in range(swipes):
            k, n, ev = move(b, st, rnd.choice(dirs))
            if k == 'win': wins += 1; break
            if n is not None: st = n
    return wins / tries


# the Sanctuary of the Bronze Voices: hand-laid teaching boards, then two found by annealing a tidy archipelago (islets
# on even cells, bridges between, gongs hung where bridges cross; scored for one way, strikes from different bridges,
# no strike twice running, no step back) and pruned of an islet that changed nothing
BOARDS = [
    ('1 the note', ['~*~~~~', '@.a.B$'], {}),
    ('2 her weight', ['~~*~~~', '@.a.B$'], {}),
    ('3 where you stand', ['~*~*~~~', '@a.b.D$'], {}),
    ('4 the round', ['.A.B.', 'c*~*D', '@~$f.'], {}),
    ('5 one bell, three bridges', ['~~.A.', '~~B*c', '@d.~.', '~*~~f', '~~~~$'], {}),
    ('6 the summit', ['~~.A.', '~~B*c', '.D.~.', 'F*~~h', '.i@~$'], {}),
]

if __name__ == '__main__':
    for name, rows, kw in BOARDS:
        b = Board(rows, **kw); r = analyse(b)
        if r['L'] is None: print(name, 'no way', r); continue
        nh = analyse(Board(rows, nohold=True, **kw))['L']
        print('%-26s %2d swipes %-20s %d strikes, shortest ways %d, %3d states, %d dead, without her weight: %s, '
              'random player %.1f%%' % (name, r['L'], ''.join(D4[d] for d in r['path']), r['strikes'], r['ways'],
                                         r['states'], r['dead'], nh if nh else 'no way', 100 * random_player(b)))
    # the row counts in binary: a gong at one end of n raised bridges
    out = []
    for n in range(1, 6):
        r1 = '@.' + ''.join(c + '.' for c in 'ABCDE'[:n]); r1 = r1[:-1] + '$'
        r = analyse(Board(['~*' + '~' * (len(r1) - 2), r1])); out.append('%d (%d swipes)' % (r['strikes'], r['L']))
    print('corridor of n raised bridges, gong at the start, n = 1..5: strikes ' + ', '.join(out))
    r0 = analyse(Board(['~*~~~~~~~~', '@.a.B.C.D$'])); r1 = analyse(Board(['~~*~~~~~~~', '@.a.B.C.D$']))
    print("'@.a.B.C.D$': gong on the shore %d strikes (%d swipes); gong hung over 'a', struck standing on it: %d strikes "
          "(%d swipes)" % (r0['strikes'], r0['L'], r1['strikes'], r1['L']))
    if len(sys.argv) > 1:
        name, rows, kw = BOARDS[int(sys.argv[1])]; b = Board(rows, **kw); trace(b, analyse(b)['path'])
