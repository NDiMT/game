"""The towers of cunning (Metis, 4/12): the game's own dangers and tools, played together over the floors of one
tower, each turned to serve against another.

Her: one place a swipe; she faces the way she last swiped. A swipe into a mirror or a turning head turns it a quarter
(she does not move, but time passes). A stair is one swipe up or down. A chute she may slide down if it says so.

The statues (level 6's, woken): after each swipe that is not blocked, every statue on HER floor that she does not see
takes one step toward her (the way it is farther first, the other if that is shut). She sees what is in the half of the
world she faces, and the goddess's light sees what it falls on: a lit statue keeps still. A statue reaching her takes
her. Statues never take a stair; a statue that steps into a chute slides down to its landing on the floor below and
waits there. Statues on other floors wait.

Lines (level 3's light and level 5's gaze): a lamp throws light, the Gorgon's head (X) its gaze, straight over slabs and
water across its floor, turned a quarter by a mirror, carried from floor to floor by a bronze shaft (*: a line falling
into one mouth, from any side, comes out of the other, going the way that mouth sends it); stopped by columns, statues, stones, her, a lamp or a head. Light falling on a
ring holds the ring's bridges up (as a plate does). The gaze falling on a statue turns it to stone for good: a stone
never moves, holds a plate it stands on, and stops lines and feet. The gaze falling on her takes her; falling on a head
(its own, by mirrors, or another's) turns it to stone.

Plates and rings hold the bridges of their letter up (a plate on one floor may hold a bridge on another); a bridge that
sinks takes what stands on it (her: start again).

cells: '.' slab, 'S' her start, 'G' the gate, '~' water, '#' column, 'M' a statue (on a slab), 'a'-'f' plates,
'A'-'F' bridges, '1'-'6' rings (holding A-F), '/' '\\' mirrors, 'L' a lamp, 'X' a Gorgon's head, '*' a shaft's
mouth, 'v' a chute's mouth.

usage: python3 -I tools/go/metis_trial.py      (proves the five towers, with what follows from cutting each rule)"""
import copy, json, random
from collections import deque

DV = {'U': (0, -1), 'R': (1, 0), 'D': (0, 1), 'L': (-1, 0)}
VD = {v: k for k, v in DV.items()}
CW = ['U', 'R', 'D', 'L']
def add(p, v): return (p[0] + v[0], p[1] + v[1])
def sgn(a): return (a > 0) - (a < 0)
def refl(d, o):      # o 0 '/', 1 '\\' (y down the board)
    return (-d[1], -d[0]) if o == 0 else (d[1], d[0])


class Tower:
    def __init__(s, T):
        s.T = T; s.floorOf = {}; s.kind = {}; s.F = T['floors']
        s.plate = {}; s.bridge = {}; s.ring = {}; s.rot = []; s.rot_i = {}; s.statues = []; s.chute = {}; s.shaft = {}
        s.lamps = []; s.heads = []; s.fixed = set(map(tuple, T.get('fixed', [])))
        dirs = {tuple(k): v for k, v in T.get('dirs', [])}
        for fi, F in enumerate(s.F):
            ox, oy = F['at']
            for y, r in enumerate(F['rows']):
                for x, c in enumerate(r):
                    q = (ox + x, oy + y); s.floorOf[q] = fi; s.kind[q] = c
                    if c == 'S': s.S = q
                    if c == 'G': s.G = q
                    if c == 'M': s.statues.append(q)
                    if c in 'abcdef': s.plate[q] = c.upper()
                    if c in 'ABCDEF': s.bridge[q] = c
                    if c in '123456': s.ring[q] = 'ABCDEF'[int(c) - 1]
                    if c in '/\\': s.rot_i[q] = len(s.rot); s.rot.append((q, 'mirror', '/\\'.index(c)))
                    if c in 'LX':
                        s.rot_i[q] = len(s.rot); s.rot.append((q, 'lamp' if c == 'L' else 'head', CW.index(dirs[q])))
                        (s.lamps if c == 'L' else s.heads).append(q)
        for q in T.get('statues', []): s.statues.append(tuple(q))
        s.stairs = {}
        for foot, d, head in T.get('stairs', []):
            foot, head = tuple(foot), tuple(head); v = DV[d]; back = VD[(-v[0], -v[1])]
            s.stairs[(foot, d)] = head; s.stairs[(head, back)] = foot
        for mouth, land, her_ok in T.get('chutes', []): s.chute[tuple(mouth)] = (tuple(land), her_ok)
        for a, da, b, db in T.get('shafts', []):      # a line falling into either mouth comes out of the other
            s.shaft[tuple(a)] = (tuple(b), DV[db]); s.shaft[tuple(b)] = (tuple(a), DV[da])
        s.face0 = DV[T.get('face', 'U')]
        s.rules = dict(hold=True, stone=True, shadow=True); s.rules.update(T.get('rules', {}))
        if 'lamp_turns' not in T: s.fixed |= set(s.lamps)

    def start(s):
        return (s.S, s.face0, frozenset(s.statues), frozenset(), tuple(r[2] for r in s.rot), frozenset())

    # where feet may stand
    def ground(s, q, ups, statue=False):
        c = s.kind.get(q)
        if c is None: return False
        if c in '.SM' or c in 'abcdef' or c in '123456': return True
        if c == 'G': return not statue
        if c in 'ABCDEF': return c in ups
        return False

    def lines(s, h, M, St, R, deadh):
        """trace every lamp and live head: (lit statues, lit rings, gaze statues, gaze heads, gaze on her, segments)"""
        out = dict(lit=set(), rings=set(), stone=set(), heads=set(), her=False, segs=[])
        for i, (q0, kind, _) in enumerate(s.rot):
            if kind == 'mirror' or q0 in deadh: continue
            light = kind == 'lamp'; d = DV[CW[R[i]]]; c = q0; fl = s.floorOf[q0]; seen = set(); seg = [q0]
            while True:
                n = add(c, d)
                if s.floorOf.get(n) != fl: seg.append(('edge', n)); break
                c = n
                if (c, d) in seen: break
                seen.add((c, d)); seg.append(c)
                if c == h:
                    if not light: out['her'] = True; break
                    if s.rules['shadow']: break
                if c in M:
                    (out['lit'] if light else out['stone']).add(c); break
                k = s.kind[c]
                if c in St or k in '#L' or c in deadh: break
                if k == 'X':
                    if not light: out['heads'].add(c)
                    break
                if k in '123456' and light: out['rings'].add(c)
                if k in '/\\': d = refl(d, R[s.rot_i[c]])
                if k == '*' and c in s.shaft:
                    b, dout = s.shaft[c]; out['segs'].append((light, seg)); seg = [b]; c = b; d = dout; fl = s.floorOf[b]
            out['segs'].append((light, seg))
        return out

    def ups(s, h, M, St, rings):
        u = {s.ring[q] for q in rings}
        for q in (h,) + tuple(M) + tuple(St):
            if q in s.plate: u.add(s.plate[q])
        return u

    def settle(s, h, M, St, R, deadh, ev):
        """let what follows from where things stand follow: stones, heads gone, bridges sinking"""
        while True:
            L = s.lines(h, M, St, R, deadh)
            if L['her']: return 'caught', 'gaze', None
            if not s.rules['stone']: L['stone'] = set()
            if L['stone'] or L['heads']:
                if L['stone']: ev.append(('stone', sorted(L['stone'])))
                if L['heads']: ev.append(('headstone', sorted(L['heads'])))
                M = M - L['stone']; St = St | L['stone']; deadh = deadh | L['heads']; continue
            u = s.ups(h, M, St, L['rings'])
            if h in s.bridge and s.bridge[h] not in u: return 'fell', 'bridge', None
            sunk = {m for m in M | St if m in s.bridge and s.bridge[m] not in u}
            if sunk:
                ev.append(('sunk', sorted(sunk))); M = M - sunk; St = St - sunk; continue
            return 'ok', (M, St, deadh, L, u), None

    def step(s, st, dn):
        """one swipe: (kind, new state, events); kind: blocked | turn | move | stair | slide | win | caught | fell"""
        h, f, M, St, R, deadh = st
        d = DV[dn]; q = add(h, d); fh = s.floorOf[h]; ev = []
        ups0 = s.ups(h, M, St, s.lines(h, M, St, R, deadh)['rings'])
        act = None
        if q in s.rot_i and s.floorOf.get(q) == fh and q not in s.fixed and q not in deadh:
            i = s.rot_i[q]; R = list(R); R[i] = (R[i] + 1) % (2 if s.rot[i][1] == 'mirror' else 4); R = tuple(R)
            nh = h; act = 'turn'; ev.append(('turn', q))
        elif (h, dn) in s.stairs:
            nh = s.stairs[(h, dn)]
            if nh in M or nh in St or not s.ground(nh, ups0): return 'blocked', None, None
            act = 'stair'
        elif q in s.chute and s.floorOf.get(q) == fh and s.chute[q][1]:
            nh = s.chute[q][0]
            if nh in M or nh in St or not s.ground(nh, ups0): return 'blocked', None, None
            act = 'slide'
        elif s.floorOf.get(q) == fh and q not in M and q not in St and s.ground(q, ups0):
            nh = q; act = 'move'
        else:
            return 'blocked', None, None
        if nh == s.G: return 'win', None, None
        r, val, _ = s.settle(nh, M, St, R, deadh, ev)
        if r != 'ok': return r, None, val
        M, St, deadh, L, u = val
        # the statues on her floor that she does not see come one step toward her
        fl = s.floorOf[nh]; cur = set(M); moved = []
        for m in sorted([m for m in M if s.floorOf[m] == fl], key=lambda m: (abs(m[0] - nh[0]) + abs(m[1] - nh[1]), m)):
            if (m[0] - nh[0]) * d[0] + (m[1] - nh[1]) * d[1] > 0: continue      # in front of her
            if m in L['lit'] and s.rules['hold']: continue                    # in the light
            dx, dy = nh[0] - m[0], nh[1] - m[1]
            tries = [(sgn(dx), 0), (0, sgn(dy))] if abs(dx) >= abs(dy) else [(0, sgn(dy)), (sgn(dx), 0)]
            for t in tries:
                if t == (0, 0): continue
                n = add(m, t)
                if n == nh: return 'caught', None, ('statue', m)
                if s.floorOf.get(n) != fl or n in cur or n in St: continue
                if n in s.chute:
                    land = s.chute[n][0]
                    if land in cur or land in St or land == nh or not s.ground(land, u, True): continue
                    cur.discard(m); cur.add(land); moved.append((m, n, land)); break
                if not s.ground(n, u, True): continue
                cur.discard(m); cur.add(n); moved.append((m, n)); break
        if moved: ev.append(('moved', moved))
        r, val, _ = s.settle(nh, frozenset(cur), St, R, deadh, ev)
        if r != 'ok': return r, None, val
        M, St, deadh, L, u = val
        return act, (nh, d, M, St, R, deadh), ev


def analyse(tw, cap=3_000_000):
    s0 = tw.start(); seen = {s0}; dq = deque([s0]); edges = {}; wins = set()
    while dq:
        s = dq.popleft(); edges[s] = []
        for dn in CW:
            kind, n, ev = tw.step(s, dn)
            if kind == 'win': wins.add(s); edges[s].append((dn, 'win'))
            elif n is not None:
                edges[s].append((dn, n))
                if n not in seen:
                    seen.add(n); dq.append(n)
                    if len(seen) > cap: return dict(cap=True, states=len(seen))
    if not wins: return None
    dist = {w: 1 for w in wins}; rev = {}
    for s, l in edges.items():
        for dn, n in l:
            if n != 'win': rev.setdefault(n, []).append(s)
    dq = deque(wins)
    while dq:
        s = dq.popleft()
        for p in rev.get(s, []):
            if p not in dist: dist[p] = dist[s] + 1; dq.append(p)
    if s0 not in dist: return None
    memo = {}
    def cnt(s):
        if s in memo: return memo[s]
        if dist[s] == 1: v = sum(1 for dn, n in edges[s] if n == 'win')
        else: v = sum(cnt(n) for dn, n in edges[s] if n != 'win' and dist.get(n, 10 ** 9) == dist[s] - 1)
        memo[s] = min(v, 99); return memo[s]
    import sys; sys.setrecursionlimit(100000)
    path = []; s = s0
    while True:
        if dist[s] == 1: path.append(next(dn for dn, n in edges[s] if n == 'win')); break
        for dn, n in edges[s]:
            if n != 'win' and dist.get(n, 10 ** 9) == dist[s] - 1: path.append(dn); s = n; break
    dead = sum(1 for s in seen if s not in dist)
    return dict(L=dist[s0], ways=cnt(s0), states=len(seen), dead=dead, path=''.join(path))


def random_player(tw, tries=400, swipes=200, seed=1):
    rnd = random.Random(seed); won = 0
    for _ in range(tries):
        st = tw.start()
        for _ in range(swipes):
            kind, n, _ = tw.step(st, rnd.choice(CW))
            if kind == 'win': won += 1; break
            if kind in ('caught', 'fell'): st = tw.start(); continue
            if n is not None: st = n
    return won / tries


def show(tw, st, L=None):
    h, f, M, St, R, deadh = st
    if L is None: L = tw.lines(h, M, St, R, deadh)
    litc = {}
    for light, seg in L['segs']:
        for c in seg:
            if isinstance(c, tuple) and len(c) == 2 and isinstance(c[0], int): litc[c] = litc.get(c, '') + ('l' if light else 'g')
    u = tw.ups(h, M, St, L['rings']); out = []
    for fi in reversed(range(len(tw.F))):
        F = tw.F[fi]; ox, oy = F['at']; out.append('floor %d %s' % (fi + 1, F.get('title', '')))
        for y, r in enumerate(F['rows']):
            row = '  '
            for x, c in enumerate(r):
                q = (ox + x, oy + y)
                if q == h: ch = '@'
                elif q in M: ch = 'M'
                elif q in St: ch = 'O'
                elif q in tw.rot_i:
                    i = tw.rot_i[q]; k = tw.rot[i][1]
                    ch = '/\\'[R[i]] if k == 'mirror' else ('x' if q in deadh else ('^>v<' if k == 'head' else 'NESW')[R[i]])
                elif c in 'ABCDEF': ch = c if c in u else '_'
                elif c in 'SM': ch = '.'
                else: ch = c
                if ch in '.~_' and q in litc: ch = ':' if 'g' not in litc[q] else '!'
                row += ch + ' '
            out.append(row)
    out.append('  facing %s' % VD[f])
    return '\n'.join(out)


def trace(tw, path, verbose=True):
    st = tw.start()
    if verbose: print(show(tw, st)); print()
    for i, dn in enumerate(path):
        kind, n, ev = tw.step(st, dn)
        if verbose: print(i + 1, dn, kind, ev or '')
        if kind in ('win', 'caught', 'fell', 'blocked'):
            if kind != 'blocked': return kind
            continue
        st = n
        if verbose: print(show(tw, st)); print()
    return st


# the five towers (4/12/2026, the owner: "can you find more complex, more compound, smarter ones? on your own, five"),
# each laid by hand, one idea a floor, the floors played together; a floor's rows are its places from its back row (the
# screen's top) to its front; floors stand one behind and above another (`at` its corner in the tower's grid, `h` its
# height). Their playable pages: design/puzzles/metis/ (page_tpl.html, build.py, check.js).
TOWERS = json.loads(r'''{
  "lighthouse": {"name": "lighthouse", "floors": [{"at": [12, 12], "h": 0, "title": "Το φανάρι", "rows": ["..~*~~", "...L~b", ".~.~~.", ".....S"]}, {"at": [8, 8], "h": 3, "title": "Το βούλωμα", "rows": ["..~*~~", "~.E5~~", "~~....", "*B~/~."]}, {"at": [4, 4], "h": 6, "title": "Ο φύλακας", "rows": ["..~~~~", "......", "*./...", "~~*~.."]}, {"at": [0, 0], "h": 9, "title": "Ο φακός", "rows": ["~~G~~~", "~/D4~~", "*/...~", "~\\./.."]}], "statues": [[17, 13], [9, 11], [7, 6]], "stairs": [[[13, 12], "U", [13, 11]], [[9, 8], "U", [9, 7]], [[5, 4], "U", [5, 3]]], "shafts": [[[15, 12], "D", [8, 11], "R"], [[11, 8], "D", [6, 7], "U"], [[4, 6], "R", [0, 2], "R"]], "dirs": [[[15, 13], "R"]], "lamp_turns": true, "fixed": [[11, 11], [1, 1], [1, 3], [3, 3]], "face": "U"},
  "gorgon": {"name": "gorgon", "floors": [{"at": [12, 12], "h": 0, "title": "Η ασπίδα", "rows": [".....M", "*.a...", "~~~.~.", "S....."]}, {"at": [8, 8], "h": 3, "title": "Η κεφαλή", "rows": [".....~", ".~*~.~", "c.X...", "M~*~~."]}, {"at": [4, 4], "h": 6, "title": "Ο καθρέφτης", "rows": ["M..b..", "~~....", "*../.A", "\\../~."]}, {"at": [0, 0], "h": 9, "title": "Η πύλη", "rows": ["~~G~~~", "~~B~~~", "~~.~~~", "~~.C.."]}], "stairs": [[[13, 12], "U", [13, 11]], [[9, 8], "U", [9, 7]], [[5, 4], "U", [5, 3]]], "shafts": [[[10, 11], "U", [12, 13], "R"], [[10, 9], "D", [4, 6], "R"]], "dirs": [[[10, 10], "D"]], "fixed": [[7, 7], [4, 7]], "face": "U"},
  "well": {"name": "well", "floors": [{"at": [12, 12], "h": 0, "title": "Η δεξαμενή", "rows": ["....~~", ".~~d~~", ".~~~~~", ".....S"]}, {"at": [8, 8], "h": 3, "title": "Το πρώτο φρέαρ", "rows": [".....~", ".~~~.~", ".~~v.M", ".~e..."]}, {"at": [4, 4], "h": 6, "title": "Το δεύτερο φρέαρ", "rows": ["...~~~", "....~~", "M.v...", "~~~..."]}, {"at": [0, 0], "h": 9, "title": "Η πύλη", "rows": ["~~G~~~", "~~D~~~", "~~E~~~", "~~...."]}], "stairs": [[[13, 12], "U", [13, 11]], [[9, 8], "U", [9, 7]], [[5, 4], "U", [5, 3]]], "chutes": [[[11, 10], [15, 13], false], [[6, 6], [12, 11], false]], "face": "U"},
  "perseus": {"name": "perseus", "floors": [{"at": [12, 12], "h": 0, "title": "Η πρώτη ασπίδα", "rows": ["...*~~", "L..\\.X", "~.~a..", "S..~M."]}, {"at": [8, 8], "h": 3, "title": "Η δεύτερη ασπίδα", "rows": ["..*~~~", "*.\\..X", "~.b~~.", "M..A.."]}, {"at": [4, 4], "h": 6, "title": "Ο φακός", "rows": ["~GDC..", "~~4~~B", "*.\\...", "M.c..."]}], "stairs": [[[13, 12], "U", [13, 11]], [[9, 8], "U", [9, 7]]], "shafts": [[[15, 12], "D", [8, 9], "R"], [[10, 8], "D", [4, 6], "R"]], "dirs": [[[12, 13], "R"], [[17, 13], "L"], [[13, 9], "L"]], "fixed": [[17, 13], [13, 9]], "face": "U"},
  "fall": {"name": "fall", "floors": [{"at": [12, 12], "h": 0, "title": "Ο κήπος της Γοργούς", "rows": ["......", "S~~~~.", "X.c.C.", "~~~~G~"]}, {"at": [8, 8], "h": 3, "title": "Το φως", "rows": ["..~~.~", "..~~.~", "~.bv.L", "~....."]}, {"at": [4, 4], "h": 6, "title": "Το φρέαρ", "rows": ["....~~", "M~~.~~", "..v...", "~~~..."]}], "stairs": [[[13, 12], "U", [13, 11]], [[9, 8], "U", [9, 7]]], "chutes": [[[11, 10], [14, 14], false], [[6, 6], [10, 10], false]], "dirs": [[[12, 14], "R"], [[13, 10], "L"]], "fixed": [[12, 14]], "face": "U"}
}''')


if __name__ == '__main__':
    for tid, T in TOWERS.items():
        tw = Tower(T); r = analyse(tw); cut = []
        for rule in ('hold', 'stone', 'shadow'):
            T2 = copy.deepcopy(T); T2['rules'] = {rule: False}; r2 = analyse(Tower(T2))
            cut.append('%s %s' % (rule, 'no way' if r2 is None else 'a way in %d' % r2['L']))
        print('%-10s %d swipes, %d shortest ways (one plan), %d states (%d dead), a random player %.1f%%; cut: %s' % (
            tid, r['L'], r['ways'], r['states'], r['dead'], 100 * random_player(tw), ', '.join(cut)))
        print('           ', r['path'])
