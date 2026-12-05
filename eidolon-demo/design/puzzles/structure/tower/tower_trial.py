"""The Quarry of Ione as one tower: the quarry hill climbing in five tiers to the temple, one board, one proof.

The rule is the quarry's (structure/homes_trial.py), on many tiers at once:
 - Each lettered stone has two homes, anywhere in the tower: it lies in one of them (that place is floor); the other is
   an empty pit with the same letter. A swipe into an empty home on her own tier calls its stone: it leaves its other
   home, on whatever tier that is, and flies there; she does not move. She can never call the stone she stands on.
 - She walks a place a swipe on her tier, and between tiers only by a stair: one swipe up it from its foot, one swipe
   back down from its head; a stair's end can be a home, and with its stone gone that end is a pit.
 - She steps into the gate: done.

The tower's grid: x to the screen's lower right, y to its lower left; the eye looks toward +x +y; each tier stands three
places back along both (straight up the screen) and a storey higher, so nothing above ever stands before her.
Tiers (name, origin in the tower's grid, rows): '.' floor, '~' sea or a cut in the rock, 'S' start, 'G' the gate, a
capital letter a home holding its stone, the small letter the same stone's empty home (one capital and one small per
letter, on any tiers). Stairs: (foot, 'U', head) in the tower's grid, the head one place up the board from the foot.

usage: python3 -I tower_trial.py [-v]      (the proof: the way tier by tier, its states, each link cut, the trap)
"""
from collections import deque
import random, sys
D4 = {(1, 0): 'R', (-1, 0): 'L', (0, 1): 'D', (0, -1): 'U'}
DV = {v: k for k, v in D4.items()}
BACK = {'U': 'D', 'D': 'U', 'L': 'R', 'R': 'L'}

# five tiers, each three places back and a storey up; the stones: A (the first tier's lesson), B (its bed on the
# quarry floor, its seat on the second tier), P (the foot of the stair down to the second tier's east side, and the
# obvious step on the third tier: the trap), Q (lent by the fourth tier to the third), and the four letters of her name,
# I O N H, whose seats are the gate's threshold: O lent by the summit to the fourth tier, I N H in their beds on the
# way she climbs (H the summit's own landing)
O = lambda m: (3 * m, 3 * m)
TOWER = dict(
    tiers=[
        ('the quarry floor', O(4), ['.aB~~',      # (0,0) the stair up; a: A's seat; B in its bed (its seat on the cut)
                                    '~~I~~',      # I in its bed, on the way
                                    '~AS~~']),    # A in its bed; she starts
        ('the cut', O(3), ['.NP~.~~~',            # east: the stair up (0,0), N in its bed, P at the foot of the stair down; west: the stair up (4,0)
                           '~~~~.~~~',
                           '~~~.b~~~']),          # west: the stair from below lands at (3,2); b: B's seat
        ('the ledges', O(2), ['~~.~~~~~',         # west: the stair up (2,0)
                              '~~.~~.q.',         # east: q, Q's seat (Q lent by the high cut)
                              '~~..~.p.']),       # west: the stair from the cut's east lands at (3,2); east: the stair down (5,2), p: P's seat, (7,2) where she lands
        ('the high cut', O(1), ['~~~.~~~~',       # the stair up (3,0)
                                '~~~o~~~~',       # o: O's bed (O lent by the threshold)
                                '~~~.Q.~~']),     # Q in its seat; she lands at (5,2)
        ('the temple', O(0), ['~~~~~~~~',
                              '~~GhnOi~',         # the gate and its threshold, H N O I (O home at the start)
                              '~~~~~~H~']),       # H in its bed: the landing
    ],
    stairs=[((12, 12), 'U', (12, 11)),            # quarry floor -> the cut (west)
            ((13, 9), 'U', (13, 8)),              # the cut (west) -> the ledges (east)
            ((11, 9), 'U', (11, 8)),              # the cut (east) <-> the ledges (east): the stair she comes down
            ((9, 9), 'U', (9, 8)),                # the cut (east) -> the ledges (west)
            ((8, 6), 'U', (8, 5)),                # the ledges (west) -> the high cut
            ((6, 3), 'U', (6, 2))],               # the high cut -> the temple
    trap=('UULLLURRUUU', 'L'))


class Tower:
    def __init__(s, T, frozen=()):
        s.T = T; s.cells = {}; s.tier = {}; s.homes = {}; s.full0 = {}; s.frozen = set(frozen)
        for k, (name, (ox, oy), rows) in enumerate(T['tiers']):
            for y, r in enumerate(rows):
                for x, c in enumerate(r):
                    q = (ox + x, oy + y)
                    if c == '~': continue
                    assert q not in s.tier, q
                    s.tier[q] = k; s.cells[q] = c
                    if c == 'S': s.S = q
                    if c == 'G': s.G = q
                    if c.isalpha() and c not in 'SG':
                        L = c.upper(); s.homes.setdefault(L, []).append(q)
                        if c.isupper(): s.full0[L] = q
        s.letters = sorted(s.homes)
        for L in s.letters: assert len(s.homes[L]) == 2 and L in s.full0, L
        s.home_of = {q: L for L in s.letters for q in s.homes[L]}
        s.up = {}; s.down = {}
        for foot, d, head in T['stairs']:
            assert s.tier[head] == s.tier[foot] + 1, (foot, head)
            s.up[(foot, DV[d])] = head; s.down[(head, DV[BACK[d]])] = foot

    def start(s): return (s.S, tuple(s.full0[L] for L in s.letters))

    def walk(s, q, full): return q in s.cells and (s.cells[q] in '.S' or q in full)


def move(t, st, d):
    """one swipe: (kind, new state, event); kind blocked | move | stair | call | win"""
    p, full = st
    if (p, d) in t.up or (p, d) in t.down:
        q = t.up.get((p, d)) or t.down.get((p, d))
        if not t.walk(q, full): return 'blocked', None, 'stair end gone'
        return 'stair', (q, full), 'up' if (p, d) in t.up else 'down'
    q = (p[0] + d[0], p[1] + d[1])
    if t.tier.get(q) != t.tier[p]: return 'blocked', None, None
    if q == t.G: return 'win', None, None
    if t.walk(q, full): return 'move', (q, full), None
    L = t.home_of.get(q)
    if L is None or L in t.frozen: return 'blocked', None, None
    i = t.letters.index(L)
    if full[i] == p: return 'blocked', None, 'under her'
    return 'call', (p, full[:i] + (q,) + full[i + 1:]), (L, full[i], q)


def analyse(t, s0=None):
    s0 = s0 or t.start(); seen = {s0}; dq = deque([s0]); edges = {}; wins = set()
    while dq:
        s = dq.popleft(); edges[s] = []
        for d in D4:
            kind, n, ev = move(t, s, d)
            if kind == 'win': wins.add(s); edges[s].append((d, 'win'))
            elif kind != 'blocked':
                edges[s].append((d, n))
                if n not in seen: seen.add(n); dq.append(n)
    if not wins: return dict(L=None, states=len(seen))
    dist = {w: 1 for w in wins}; rev = {}
    for s, l in edges.items():
        for d, n in l:
            if n != 'win': rev.setdefault(n, []).append(s)
    dq = deque(wins)
    while dq:
        s = dq.popleft()
        for pr in rev.get(s, []):
            if pr not in dist: dist[pr] = dist[s] + 1; dq.append(pr)
    if s0 not in dist: return dict(L=None, states=len(seen))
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
    return dict(L=dist[s0], ways=cnt(s0), states=len(seen), dead=sum(1 for x in seen if x not in dist), path=path, dist=dist)


def trace(t, path, verbose=False):
    st = t.start(); out = []; tier = t.tier[st[0]]; line = []
    names = [n for n, o, r in t.T['tiers']]
    for d in path:
        k, n, ev = move(t, st, d)
        tag = D4[d]
        if k == 'call': tag += '(%s %d>%d)' % (ev[0], t.tier[ev[1]] + 1, t.tier[ev[2]] + 1)
        if k == 'stair': tag += '(%s)' % ev
        line.append(tag)
        if k == 'win': break
        st = n
        if t.tier[st[0]] != tier or k == 'stair':
            out.append('%d %-17s %s' % (tier + 1, names[tier], ' '.join(line))); line = []; tier = t.tier[st[0]]
    out.append('%d %-17s %s' % (tier + 1, names[tier], ' '.join(line)))
    return '\n'.join(out)


def random_player(t, tries=400, swipes=150, seed=1):
    rnd = random.Random(seed); wins = 0
    for _ in range(tries):
        st = t.start()
        for i in range(swipes):
            k, n, ev = move(t, st, rnd.choice(list(D4)))
            if k == 'win': wins += 1; break
            if n: st = n
    return wins


def state_after(t, moves):
    st = t.start()
    for c in moves:
        k, n, ev = move(t, st, DV[c])
        if k == 'win': return None
        if n: st = n
    return st


def sig(t, moves):
    st = t.start()
    for i, c in enumerate(moves):
        k, n, ev = move(t, st, DV[c])
        if k == 'win': return 'win %d' % i
        if n: st = n
    p, full = st
    return '%d,%d|' % p + ' '.join('%s:%d,%d' % (L, q[0], q[1]) for L, q in zip(t.letters, full))


if __name__ == '__main__':
    t = Tower(TOWER); r = analyse(t)
    if r['L'] is None: print('NO WAY, %d states' % r['states']); sys.exit()
    way = ''.join(D4[d] for d in r['path'])
    print('the tower: %d swipes, ways %s, %d states reachable, %d dead (no way to the gate from them), '
          'a random player through %d of 400 tries of 150 swipes' % (r['L'], r['ways'], r['states'], r['dead'], random_player(t)))
    print('way:', way)
    print(trace(t, r['path']))
    # each link between tiers cut: the stone frozen where it lies at the start (it can no longer be called)
    print('\nlinks cut (the stone frozen where it starts):')
    for L in t.letters:
        hs = t.homes[L]; cross = t.tier[hs[0]] != t.tier[hs[1]]
        c = analyse(Tower(TOWER, frozen=[L]))
        print('  %s  homes on %s and %s%s: %s' % (L, t.T['tiers'][t.tier[hs[0]]][0], t.T['tiers'][t.tier[hs[1]]][0],
              '' if cross else ' (one tier)', 'no way' if c['L'] is None else 'still a way in %d' % c['L']))
    # the obvious step on the third tier: the stone right before her (P), taken from the foot of the stair below
    trap = TOWER.get('trap')
    if trap:
        st = state_after(t, trap[0]); k, n, ev = move(t, st, DV[trap[1]])
        a = analyse(t, n)
        print('\nthe trap: after %s, the obvious %s calls %s from %s: %s (%d states then reachable)' % (
            trap[0], trap[1], ev[0], t.T['tiers'][t.tier[ev[1]]][0], 'no way left' if a['L'] is None else 'a way of %d more' % a['L'], a['states']))
