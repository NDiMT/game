"""Hero's Tower: Leander's Lamp as a whole tower (a lighthouse sanctuary in tiers over a strait).

The rules are the lamp's (design/lamp_trial.py), on many floors in one grid:
  - Each tier holds a pool of sea water ('~'). Lamps (a veiled statue holding a lamp, '> < ^ v') throw a beam
    straight on, over slabs ('.') and water; bronze mirrors ('/' '\\') turn it; a column '#', a lamp, a standing
    Mourner 'M' and HER stop it.
  - Where a beam lies on the water, the water lies still and holds her; elsewhere the sea takes her. A place of water
    must be lit BEFORE she steps on it, so the water just past her on her own beam, in her shadow, is rough: she walks on
    light only toward where it comes from.
  - A swipe into a mirror beside her turns it ('/' <-> '\\'); she stays. If that leaves her on dark water: fail.
  - A Mourner ('M', veiled, standing on the water) stands only while light falls on it; in the dark it sinks for good and
    is a stone flush with the water, which she walks on and light passes over.
  - THE FLOORS: each tier stands 4 places back and 3 to the side of the one below, one storey higher. Light passes
    between two tiers only through a light-shaft (`shafts`: a place on a tier's back row and the place behind it on the
    front row of the tier above): a beam going up the board (U) into the shaft climbs the wall and lies on the upper
    tier's water, still going up the board; a beam going down the board (D) on the upper tier falls down the shaft
    onto the lower tier. Elsewhere a tier's wall stops light. So a mirror on one tier lays or takes away a path on
    another, a lamp on a high tier lights the tiers below, and her body on one tier cuts light that another tier needs.
  - She goes from tier to tier only by a stair (`stairs`: [foot, 'U', head]): one swipe up the stair's way takes her up,
    one swipe back down; both ends are slabs.
  - Win: step onto the ring 'G' before the gate on the top tier. Its gate is shut, and the ring will not be stepped on,
    until light falls on it (as on Milos): light must reach it the moment she steps.
State: (her place, mirror bits, sunk-Mourner bits). Proven by breadth-first search over the whole state.

usage: python3 -I tower_trial.py              (prints the proof)
       python3 -I tower_trial.py --trace      (and the whole tower after each swipe of the way)
       python3 -I tower_trial.py --json       (the tower as the play page embeds it)
       python3 -I tower_trial.py --sigs F     (F: a JSON list of move strings; prints the state after each, for the page's check)
"""
import sys, random
from collections import deque

D4 = {(1, 0): 'R', (-1, 0): 'L', (0, 1): 'D', (0, -1): 'U'}
DV = {v: k for k, v in D4.items()}
LAMP = {'>': (1, 0), '<': (-1, 0), '^': (0, -1), 'v': (0, 1)}
FW, FD, STEP = 6, 4, (-3, -4)      # a tier's size (across, deep) and where the next one up stands


def refl(m, d): return (-d[1], -d[0]) if m == '/' else (d[1], d[0])


class Tower:
    def __init__(s, floors, shafts=(), stairs=(), fixed=()):
        s.floors = floors; n = len(floors); s.kind = {}; s.floor_of = {}; s.at = []
        s.S = s.G = None; s.lamps = []; s.mir = []; s.M = []; s.fixed = set(fixed)
        for f, (name, rows) in enumerate(floors):
            ox, oy = -STEP[0] * (n - 1 - f), -STEP[1] * (n - 1 - f); s.at.append((ox, oy))
            assert len(rows) == FD and all(len(r) == FW for r in rows), name
            for y, r in enumerate(rows):
                for x, c in enumerate(r):
                    q = (ox + x, oy + y); s.kind[q] = c; s.floor_of[q] = f
                    if c == 'S': s.S = q
                    if c == 'G': s.G = q
                    if c in LAMP: s.lamps.append((q, LAMP[c]))
                    if c in '/\\': s.mir.append((q, c))
                    if c == 'M': s.M.append(q)
        s.mpos = {q: i for i, (q, _) in enumerate(s.mir)}
        s.Mpos = {q: i for i, q in enumerate(s.M)}
        s.m0 = sum(1 << i for i, (q, c) in enumerate(s.mir) if c == '\\')
        s.shaft = set()
        for lo, hi in shafts:
            assert hi == (lo[0], lo[1] - 1) and s.floor_of[hi] == s.floor_of[lo] + 1, (lo, hi)
            s.shaft |= {(lo, hi), (hi, lo)}
        s.up = {}; s.down = {}
        for foot, d, head in stairs:
            v = DV[d]; s.up[(foot, v)] = head; s.down[(head, (-v[0], -v[1]))] = foot
            assert s.kind[foot] in '.S' and s.kind[head] in '.G', (foot, head)
        s.shafts = list(shafts); s.stairs = list(stairs)

    def local(s, q): f = s.floor_of[q]; return f, (q[0] - s.at[f][0], q[1] - s.at[f][1])

    def light(s, me, mb, sunk, paths=False):
        standing = {q for i, q in enumerate(s.M) if not sunk >> i & 1}
        lit = set(); beams = []
        for q0, d in s.lamps:
            q = q0; seen = set(); path = [(q0, None, d)]; end = 'edge'
            while True:
                n = (q[0] + d[0], q[1] + d[1])
                if n not in s.kind: end = 'edge'; break
                if s.floor_of[n] != s.floor_of[q] and (q, n) not in s.shaft: end = 'wall'; break
                if s.kind[n] == '#' or s.kind[n] in LAMP: end = 'block'; break
                lit.add(n); din = d
                if n in standing: path.append((n, din, None)); end = 'mourner'; break
                if n == me: path.append((n, din, None)); end = 'her'; break
                if n in s.mpos:
                    d = refl('\\' if mb >> s.mpos[n] & 1 else '/', d)
                    if (n, d) in seen: path.append((n, din, d)); break
                    seen.add((n, d))
                path.append((n, din, d)); q = n
            beams.append((path, end))
        return (lit, beams) if paths else lit

    def settle(s, me, mb, sunk):
        while True:
            lit = s.light(me, mb, sunk); new = sunk
            for i, q in enumerate(s.M):
                if not sunk >> i & 1 and q not in lit: new |= 1 << i
            if new == sunk: return sunk, lit
            sunk = new

    def floor(s, q, sunk):
        c = s.kind.get(q)
        if c in ('.', 'S', 'G'): return True
        return q in s.Mpos and bool(sunk >> s.Mpos[q] & 1)

    def start(s):
        sunk, _ = s.settle(s.S, s.m0, 0)
        return (s.S, s.m0, sunk)

    def move(s, st, d):
        """one swipe d (a vector): (kind, new state, what happened); kind blocked | move | stair | turn | win | drown"""
        me, mb, sunk = st
        if (me, d) in s.up or (me, d) in s.down:
            q = s.up.get((me, d)) or s.down.get((me, d))
            if q == s.G: return ('win', None, None) if q in s.light(me, mb, sunk) else ('blocked', None, 'shut')
            return 'stair', (q, mb, s.settle(q, mb, sunk)[0]), q
        q = (me[0] + d[0], me[1] + d[1])
        if q not in s.kind or s.floor_of[q] != s.floor_of[me]: return 'blocked', None, None
        if q in s.mpos:
            if q in s.fixed: return 'blocked', None, None
            mb2 = mb ^ (1 << s.mpos[q]); sunk2, lit = s.settle(me, mb2, sunk)
            if not s.floor(me, sunk2) and me not in lit: return 'drown', None, q
            return 'turn', (me, mb2, sunk2), q
        c = s.kind[q]
        if c == '#' or c in LAMP: return 'blocked', None, None
        if q in s.Mpos and not sunk >> s.Mpos[q] & 1: return 'blocked', None, None
        lit = s.light(me, mb, sunk)
        if not (s.floor(q, sunk) or q in lit): return 'blocked', None, None
        if q == s.G: return ('win', None, None) if q in lit else ('blocked', None, 'shut')
        return 'move', (q, mb, s.settle(q, mb, sunk)[0]), q


def analyse(t, count=True):
    s0 = t.start(); seen = {s0}; dq = deque([s0]); edges = {}; wins = set()
    while dq:
        s = dq.popleft(); edges[s] = []
        for d in D4:
            k, n, ev = t.move(s, d)
            if k == 'win': wins.add(s); edges[s].append((d, 'win'))
            elif k in ('move', 'stair', 'turn'):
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
        for p in rev.get(s, []):
            if p not in dist: dist[p] = dist[s] + 1; dq.append(p)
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
    dead = [x for x in seen if x not in dist]
    return dict(L=dist[s0], ways=cnt(s0) if count else None, states=len(seen), dead=len(dead),
                path=''.join(D4[d] for d in path), dist=dist, edges=edges, seen=seen)


def show(t, st, f):
    me, mb, sunk = st; lit = t.light(me, mb, sunk); ox, oy = t.at[f]; out = []
    for y in range(FD):
        row = ''
        for x in range(FW):
            q = (ox + x, oy + y); c = t.kind[q]
            if q == me: ch = '@'
            elif q in t.mpos: ch = '\\' if mb >> t.mpos[q] & 1 else '/'
            elif q in t.Mpos: ch = 'o' if sunk >> t.Mpos[q] & 1 else 'M'
            elif c == '~': ch = '=' if q in lit else '~'
            elif c == 'S': ch = '.'
            else: ch = c
            row += ch + ' '
        out.append(row)
    return out


def show_all(t, st):
    n = len(t.floors); lines = []
    for f in range(n - 1, -1, -1):
        lines.append('  %s' % t.floors[f][0])
        lines += ['    ' + r for r in show(t, st, f)]
    return '\n'.join(lines)


def trace(t, path):
    st = t.start(); print(show_all(t, st))
    for i, ch in enumerate(path):
        k, n, ev = t.move(st, DV[ch])
        f = t.floor_of[st[0]]
        print('%d %s %s (on %s)' % (i + 1, ch, k, t.floors[f][0]))
        if k in ('win', 'drown', 'blocked'): break
        st = n
        print(show_all(t, st))


def random_rate(t, n=150, tries=2000, seed=1):
    """a player who swipes at random, n swipes a try (a drowning ends the try): the share of tries that reach the gate"""
    r = random.Random(seed); ok = 0; dirs = list(D4)
    for _ in range(tries):
        st = t.start()
        for _ in range(n):
            k, nx, ev = t.move(st, r.choice(dirs))
            if k == 'win': ok += 1; break
            if k == 'drown': break
            if nx is not None: st = nx
    return ok / tries


# ---------------------------------------------------------------- Hero's Tower ----------------------------------------
# Four tiers, each 6 places across and 4 deep, each standing 3 places to the left of and 4 behind the one below, a
# storey higher: so a higher tier is always further back along the eye's line and never stands before a lower one.
#   I   the quay at sea level: a statue's lamp shines down the quay's channel (the lesson: walk toward the light).
#   II  the keeper's beacon: a great lamp on the tier's back wall, and a bronze mirror in the light-shaft beside it that
#       lays the beacon across this tier's water ('/', down the board) or sends it up the shaft to tier III ('\').
#   III the gallery: Hero's light falls into it from the summit (down the left shaft), runs along its front and, by a
#       bronze mirror at the landing, either climbs its right side ('/') or falls on down the shaft to tier II ('\');
#       the beacon from below runs along its middle row to a second mirror that lays it across III ('/') or sends it on
#       up to the summit ('\'); a Mourner stands in the beacon's way.
#   IV  Hero's lamp: the great lamp of the tower shines down the summit's water and on down the shaft to III; the ring
#       before the gate stands where only the beacon, sent up from II through III, can reach it.
N = 4
def at(f): return (3 * (N - 1 - f), 4 * (N - 1 - f))
def P(f, x, y): return (at(f)[0] + x, at(f)[1] + y)
STAIRS = [(P(f, 0, 0), 'U', P(f + 1, 3, 3)) for f in range(N - 1)]          # every stair the same: back corner -> landing
SHAFTS = [(P(f, c, 0), P(f + 1, c + 3, 3)) for f in (1, 2) for c in (1, 2)]   # II-III and III-IV, two shafts each
FIXED = [P(2, 5, 1), P(2, 1, 3)]                                              # mirrors set in the rock on III
TOWER = [
  ('I',   ['.v~~~~',
           '.~~~~~',
           '~~~~~~',
           '~~...S']),
  ('II',  ['.~\\~~<',
           '.~~.~~',
           '..~.~~',
           '~~~.~~']),
  ('III', ['.~~~~~',
           '~~/M~\\',
           '~~~~~~',
           '~\\~./~']),
  ('IV',  ['#...v#',
           '#~~~~~',
           '#~~~~G',
           '#~~.~~']),
]
NAMES = ['the quay', "the keeper's beacon", 'the gallery', "Hero's lamp"]


def tower(shafts=None):
    return Tower(TOWER, SHAFTS if shafts is None else shafts, STAIRS, fixed=FIXED)


def bits(v, n): return ''.join('1' if v >> i & 1 else '0' for i in range(n)) or '-'


def sig(t, moves):
    """the state after a move string, as the play page's window.__game.simulate gives it: 'x,y <mirror bits> <sunk
    bits>', or 'win n' / 'drown n' at the move (counted from 0) that ends it"""
    st = t.start()
    for n, ch in enumerate(moves):
        k, nx, ev = t.move(st, DV[ch])
        if k in ('win', 'drown'): return '%s %d' % (k, n)
        if nx is not None: st = nx
    me, mb, sunk = st
    return '%d,%d %s %s' % (me[0], me[1], bits(mb, len(t.mir)), bits(sunk, len(t.M)))


def proof():
    t = tower(); r = analyse(t); path = r['path']
    print("Hero's Tower: %d tiers, %d places" % (len(TOWER), len(t.kind)))
    for f in range(len(TOWER) - 1, -1, -1):
        print('  %-4s %s' % (TOWER[f][0], NAMES[f]))
        for row in TOWER[f][1]: print('       ' + ' '.join(row))
    print('\nshortest way: %d swipes, %d way(s) of that length; %d states, %d dead (no way to the gate from them)'
          % (r['L'], r['ways'], r['states'], r['dead']))
    st = t.start(); seg = []; cur = t.floor_of[st[0]]; legs = []
    for ch in path:
        k, n, ev = t.move(st, DV[ch])
        seg.append(ch)
        if k == 'win': legs.append((cur, ''.join(seg))); break
        if t.floor_of[n[0]] != cur: legs.append((cur, ''.join(seg))); seg = []; cur = t.floor_of[n[0]]
        st = n
    print('the way, tier by tier (U up the board, R right, D down, L left; the last swipe of a leg is the stair):')
    for f, s in legs: print('  %-4s %-14s %2d' % (TOWER[f][0], s, len(s)))
    print('what crosses between tiers on the way (a swipe on one tier that changes the light on another):')
    st = t.start(); lamp_name = {0: "the quay's lamp", 1: 'the beacon', 2: "Hero's light"}
    for i, ch in enumerate(path):
        k, n, ev = t.move(st, DV[ch])
        if k == 'win': break
        hf = t.floor_of[n[0]]; L0 = t.light(*st, paths=True)[1]; L1 = t.light(*n, paths=True)[1]; said = []
        for li, ((p0, _), (p1, _)) in enumerate(zip(L0, L1)):
            for f in range(len(TOWER)):
                if f == hf: continue
                a0 = {q for q, _, _ in p0[1:] if t.floor_of[q] == f}; a1 = {q for q, _, _ in p1[1:] if t.floor_of[q] == f}
                if a0 != a1: said.append('%s %s %s' % (lamp_name[li], 'reaches' if not a0 else 'leaves' if not a1 else 'changes on', TOWER[f][0]))
        for j, q in enumerate(t.M):
            if n[2] >> j & 1 and not st[2] >> j & 1: said.append('the Mourner on %s sinks to a stone' % TOWER[t.floor_of[q]][0])
        if said: print('  %2d %s %-6s on %-3s: %s' % (i + 1, ch, k, TOWER[t.floor_of[st[0]]][0], '; '.join(said)))
        st = n
    print('  she goes down once (III -> II). Of the four turns, three change the light on another tier (the one at'
          " III's landing only once she steps out of Hero's beam, going down); the first, on II, lays the beacon across II,"
          ' which her body had already taken from III when she stepped into its beam to reach the mirror')
    print('\neach link cut (the stairs aside), is there still a way?')
    what = {0: 'II-III left shaft (Hero\'s light down to II)', 1: 'II-III right shaft (the beacon up to III)',
            2: 'III-IV left shaft (Hero\'s light down to III)', 3: 'III-IV right shaft (the beacon up to the ring)'}
    for i in range(len(SHAFTS)):
        r2 = analyse(tower([s for j, s in enumerate(SHAFTS) if j != i]), count=False)
        print('  cut %-46s -> %s' % (what[i], 'NO WAY (%d states)' % r2['states'] if not r2['L'] else 'a way of %d' % r2['L']))
    # the obvious local solution of III is wrong because of IV: crossing III to its stair without sending the beacon on
    foot = P(2, 0, 0); at_foot = [s for s in r['seen'] if s[0] == foot]
    dead_foot = [s for s in at_foot if s not in r['dist']]
    x3 = t.mpos[P(2, 2, 1)]
    print('\nthe trap: III solved locally (her at its stair foot) in %d states; %d of them are dead, and in every dead one'
          ' III\'s mirror still lays the beacon across III instead of sending it up to the ring: %s'
          % (len(at_foot), len(dead_foot), all(not (s[1] >> x3 & 1) for s in dead_foot)))
    st = t.start()
    for i, ch in enumerate(path):
        for d in D4:
            k, n, ev = t.move(st, d)
            if k in ('move', 'stair', 'turn') and n not in r['dist']:
                f, loc = t.local(st[0])
                print('  on the way, swipe %d on %s at %s: %s %s -> dead' % (i + 1, TOWER[f][0], loc, D4[d], k))
        k, n, ev = t.move(st, DV[ch])
        if k == 'win': break
        st = n
    for n_, tries in ((150, 4000), (400, 2000)):
        print('a random player, %d swipes a try: reaches the gate in %.2f%% of %d tries' % (n_, 100 * random_rate(t, n_, tries), tries))
    return t, r


def as_json(t, r):
    import json
    return json.dumps({'floors': [{'name': n, 'at': list(at(f)), 'rows': rows} for f, (n, rows) in enumerate(TOWER)],
                       'stairs': [[list(a), d, list(b)] for a, d, b in STAIRS],
                       'shafts': [[list(a), list(b)] for a, b in SHAFTS], 'fixed': [list(q) for q in FIXED],
                       'way': r['path']}, separators=(',', ':'))


if __name__ == '__main__':
    if '--sigs' in sys.argv:
        import json
        t = tower(); cases = json.load(open(sys.argv[sys.argv.index('--sigs') + 1]))
        print(json.dumps([sig(t, m) for m in cases]))
    elif '--json' in sys.argv:
        t = tower(); print(as_json(t, analyse(t, count=False)))
    else:
        t, r = proof()
        if '--trace' in sys.argv: print(); trace(t, r['path'])
