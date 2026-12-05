"""Faces as one tower (5/12/2026, the owner: "big, whole structures with floors that combine with each other").

The Faces rules (faces_trial.py), over the floors of one tower:
- One swipe, one place; a stair is one swipe up or down; she faces the way she last swiped.
- A swipe into a statue swaps faces (she stays, and faces it); blocked if neither has a face. A face goes with its
  wearer: she carries hers up and down the stairs. Statues never take a stair.
- After every swipe that is not blocked:
  the Faithful (F) step one place toward Ione's face (I), but only while it is on their own floor: Ione's face carried
  onto a floor wakes its Faithful, carried away it leaves them where they stand. A Faithful stepping onto her while she
  wears Ione's face takes her; wearing the Faithful's face she is drawn herself.
  the Gorgon's face (G): its wearer's gaze runs straight ahead over slabs and water to the first body or stone, and a
  bronze shaft carries it to another floor (a line falling into one mouth comes out of the other); a body with a face
  turns to stone (her: taken), a body with no face is only marble and stops it.
- Plates hold up the bridges of their letter on any floor while a body or a stone stands on them; a bridge that sinks
  takes what stands on it. Only Ione's face passes the gate. Ione's face turned to stone or sunk is lost.

cells: '.' slab, 'S' her start, 'G' the gate, '~' water, '#' column, 'a'-'d' plates, 'A'-'D' bridges, '*' a shaft's
mouth (on a post: lines only). A tower: floors (rows, 'at' its corner in one grid, 'h' its height), stairs [foot, way,
head], shafts [mouth, way out, mouth, way out], statues [place, face, way].

usage: python3 faces_tower.py      (proves the tower, cuts each link, prints the way)"""
import json, random, sys
from collections import deque

DV = {'U': (0, -1), 'R': (1, 0), 'D': (0, 1), 'L': (-1, 0)}
VD = {v: k for k, v in DV.items()}
CW = ['U', 'R', 'D', 'L']
def add(p, v): return (p[0] + v[0], p[1] + v[1])
def sgn(a): return (a > 0) - (a < 0)


class Tower:
    def __init__(s, T):
        s.T = T; s.floorOf = {}; s.kind = {}; s.plate = {}; s.bridge = {}
        for fi, F in enumerate(T['floors']):
            ox, oy = F['at']
            for y, r in enumerate(F['rows']):
                for x, c in enumerate(r):
                    q = (ox + x, oy + y); s.floorOf[q] = fi; s.kind[q] = c
                    if c == 'S': s.S = q
                    if c == 'G': s.G = q
                    if c in 'abcd': s.plate[q] = c.upper()
                    if c in 'ABCD': s.bridge[q] = c
        cut = set(T.get('cut', []))
        s.stairs = {}
        for foot, d, head in T.get('stairs', []):
            foot, head = tuple(foot), tuple(head); v = DV[d]
            s.stairs[(foot, d)] = head; s.stairs[(head, VD[(-v[0], -v[1])])] = foot
        s.shaft = {}
        if 'shaft' not in cut:
            for a, da, b, db in T.get('shafts', []):
                s.shaft[tuple(a)] = (tuple(b), DV[db]); s.shaft[tuple(b)] = (tuple(a), DV[da])
        s.far_plates = 'plates' not in cut          # a plate holding a bridge on another floor
        s.carry = 'carry' not in cut                # her face goes with her up and down the stairs
        s.st0 = tuple(sorted((tuple(p), f, DV[d]) for p, f, d in T['statues']))
        s.face0 = DV[T.get('face', 'U')]; s.her0 = T.get('her', '-')

    def start(s):
        return (s.S, s.face0, s.her0, s.st0, frozenset())

    def ground(s, q, ups):
        c = s.kind.get(q)
        if c is None: return False
        if c in '.Sabcd': return True
        if c in 'ABCD': return c in ups
        return False

    def ups(s, places):
        u = set()
        for q in places:
            if q in s.plate:
                L = s.plate[q]
                if s.far_plates or any(s.floorOf[b] == s.floorOf[q] for b, l in s.bridge.items() if l == L): u.add(L)
        return u

    def gazes(s, h, hf, hface, sts, stones):
        """every Gorgon's look: [(from, [segments], what it falls on)]; segments are lists of places, a shaft starts a new one"""
        bodies = {p: f for p, f, w in sts}; out = []
        lookers = [(p, w) for p, f, w in sts if f == 'G'] + ([(h, hf)] if hface == 'G' else [])
        for p0, d in lookers:
            c = p0; fl = s.floorOf[p0]; segs = [[p0]]; hit = None; seen = set()
            while True:
                n = add(c, d)
                if s.floorOf.get(n) != fl: segs[-1].append(n); break
                c = n
                if (c, d) in seen: break
                seen.add((c, d)); segs[-1].append(c)
                k = s.kind[c]
                if k in '#G' or c in stones: break
                if c == h:
                    if hface != '-': hit = ('her', c)
                    break
                if c in bodies:
                    if bodies[c] != '-': hit = ('statue', c)
                    break
                if k == '*':
                    if c in s.shaft:
                        b, dout = s.shaft[c]; segs.append([b]); c = b; d = dout; fl = s.floorOf[b]; continue
                    break
            out.append((p0, segs, hit))
        return out

    def settle(s, h, hf, hface, sts, stones, ev):
        while True:
            G = s.gazes(h, hf, hface, sts, stones)
            if any(g[2] and g[2][0] == 'her' for g in G): return 'caught', 'gaze', None, None
            hit = {g[2][1] for g in G if g[2]}
            if hit:
                ev.append(('stone', sorted(hit)))
                sts = tuple(x for x in sts if x[0] not in hit); stones = stones | hit; continue
            u = s.ups([h] + [p for p, f, w in sts] + list(stones))
            if h in s.bridge and s.bridge[h] not in u: return 'fell', 'bridge', None, None
            sunk = {p for p, f, w in sts if p in s.bridge and s.bridge[p] not in u} | {p for p in stones if p in s.bridge and s.bridge[p] not in u}
            if sunk:
                ev.append(('sunk', sorted(sunk)))
                sts = tuple(x for x in sts if x[0] not in sunk); stones = stones - sunk; continue
            return 'ok', None, sts, stones

    def step(s, st, dn):
        """one swipe: (kind, new state, events); kind: blocked | move | stair | swap | win | caught | fell"""
        h, hf, hface, sts, stones = st
        d = DV[dn]; q = add(h, d); ev = []; fh = s.floorOf[h]
        bodies = {p: (f, w) for p, f, w in sts}
        u0 = s.ups([h] + list(bodies) + list(stones))
        if (h, dn) in s.stairs:
            nh = s.stairs[(h, dn)]
            if nh in bodies or nh in stones or not s.ground(nh, u0): return 'blocked', None, None
            if not s.carry and hface != '-': return 'blocked', None, None
            act = 'stair'
        elif q in bodies and s.floorOf.get(q) == fh:
            f, w = bodies[q]
            if f == '-' and hface == '-': return 'blocked', None, None
            sts = tuple(sorted((p, hface, ww) if p == q else (p, ff, ww) for p, ff, ww in sts))
            hface = f; nh = h; act = 'swap'; ev.append(('swap', q))
        elif q == getattr(s, 'G', None) and s.floorOf.get(q) == fh:
            if hface != 'I': return 'blocked', None, None
            return 'win', None, None
        elif s.floorOf.get(q) == fh and s.ground(q, u0) and q not in stones:
            nh = q; act = 'move'
        else:
            return 'blocked', None, None
        hf = d
        # the Faithful on the floor where Ione's face is step toward it
        target = nh if hface == 'I' else next((p for p, f, w in sts if f == 'I'), None)
        if target is not None:
            tf = s.floorOf[target]
            movers = [(p, 'statue') for p, f, w in sts if f == 'F' and s.floorOf[p] == tf]
            if hface == 'F' and s.floorOf[nh] == tf: movers.append((nh, 'her'))
            movers.sort(key=lambda m: (abs(m[0][0] - target[0]) + abs(m[0][1] - target[1]), m[0], m[1]))
            cur = {p: (f, w) for p, f, w in sts}; moved = []
            u = s.ups([nh] + list(cur) + list(stones))
            for m, who in movers:
                if who == 'statue' and m not in cur: continue
                dx, dy = target[0] - m[0], target[1] - m[1]
                tries = [(sgn(dx), 0), (0, sgn(dy))] if abs(dx) >= abs(dy) else [(0, sgn(dy)), (sgn(dx), 0)]
                for t in tries:
                    if t == (0, 0): continue
                    n = add(m, t)
                    if who == 'statue' and n == nh:
                        if hface == 'I': return 'caught', None, ('faithful', m)
                        continue
                    if n in cur or n in stones or n == nh or s.floorOf.get(n) != tf or n == getattr(s, 'G', None): continue
                    if not s.ground(n, u): continue
                    if who == 'statue':
                        f, w = cur.pop(m); cur[n] = (f, t); moved.append((m, n))
                    else:
                        nh = n; hf = t; moved.append(('her', n))
                    break
            sts = tuple(sorted((p, f, w) for p, (f, w) in cur.items()))
            if moved: ev.append(('moved', moved))
        r, why, sts2, stones2 = s.settle(nh, hf, hface, sts, stones, ev)
        if r != 'ok': return r, None, why
        return act, (nh, hf, hface, sts2, stones2), ev


def alive(st):
    h, hf, hface, sts, stones = st
    return hface == 'I' or any(f == 'I' for p, f, w in sts)


def norm(st):
    """her facing is set anew by every swipe that is not blocked, before any face acts: it never matters later"""
    return (st[0], st[2], st[3], st[4])


def analyse(tw, cap=4_000_000, graph=False):
    s0 = tw.start(); n0 = norm(s0); rep = {n0: s0}; dq = deque([n0]); edges = {}; wins = set()
    while dq:
        k = dq.popleft(); s = rep[k]; edges[k] = []
        if not alive(s): continue      # Ione's face lost: nothing more can come of it
        for dn in CW:
            kind, n, ev = tw.step(s, dn)
            if kind == 'win': wins.add(k); edges[k].append((dn, 'win'))
            elif n is not None:
                nk = norm(n); edges[k].append((dn, nk))
                if nk not in rep:
                    rep[nk] = n; dq.append(nk)
                    if len(rep) > cap: return dict(cap=True, states=len(rep))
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
    if n0 not in dist: return None
    sys.setrecursionlimit(100000); memo = {}
    def cnt(s):
        if s in memo: return memo[s]
        if dist[s] == 1: v = sum(1 for dn, n in edges[s] if n == 'win')
        else: v = sum(cnt(n) for dn, n in edges[s] if n != 'win' and dist.get(n, 10 ** 9) == dist[s] - 1)
        memo[s] = min(v, 999); return memo[s]
    path = []; s = n0
    while True:
        if dist[s] == 1: path.append(next(dn for dn, n in edges[s] if n == 'win')); break
        for dn, n in edges[s]:
            if n != 'win' and dist.get(n, 10 ** 9) == dist[s] - 1: path.append(dn); s = n; break
    dead = sum(1 for x in rep if x not in dist)
    out = dict(L=dist[n0], ways=cnt(n0), states=len(rep), dead=dead, path=''.join(path))
    if graph:
        allp = []
        def walk(s, acc):
            if len(allp) >= 50: return
            if dist[s] == 1:
                for dn, n in edges[s]:
                    if n == 'win': allp.append(acc + dn)
                return
            for dn, n in edges[s]:
                if n != 'win' and dist.get(n, 10 ** 9) == dist[s] - 1: walk(n, acc + dn)
        walk(n0, ''); out['all'] = allp
    return out


def random_player(tw, tries=400, swipes=200, seed=1):
    rnd = random.Random(seed); won = 0
    for _ in range(tries):
        st = tw.start()
        for _ in range(swipes):
            k, n, _ = tw.step(st, rnd.choice(CW))
            if k == 'win': won += 1; break
            if k in ('caught', 'fell'): st = tw.start(); continue
            if n is not None: st = n
    return won / tries


def show(tw, st):
    h, hf, hface, sts, stones = st
    bodies = {p: (f, w) for p, f, w in sts}
    u = tw.ups([h] + list(bodies) + list(stones)); out = []
    for fi in range(len(tw.T['floors']) - 1, -1, -1):
        F = tw.T['floors'][fi]; ox, oy = F['at']; out.append('floor %d' % (fi + 1))
        for y, r in enumerate(F['rows']):
            row = ''
            for x, c in enumerate(r):
                q = (ox + x, oy + y)
                if q == h: ch = '@' + (hface if hface != '-' else ' ')
                elif q in bodies: ch = (bodies[q][0] if bodies[q][0] != '-' else 'o') + '^>v<'[CW.index(VD[bodies[q][1]])]
                elif q in stones: ch = 'X '
                elif c in 'ABCD': ch = (c if c in u else '_') + ' '
                elif c == 'S': ch = '. '
                else: ch = c + ' '
                row += ch + ' '
            out.append('  ' + row)
    return '\n'.join(out) + '\n  she faces %s, wears %s' % (VD[hf], hface)


def trace(tw, path):
    st = tw.start(); print(show(tw, st)); print()
    for i, dn in enumerate(path):
        k, n, ev = tw.step(st, dn); print(i + 1, dn, k, ev or '')
        if n is None:
            if k == 'blocked': continue
            break
        st = n; print(show(tw, st)); print()


def prove(T, name='', cuts=True):
    tw = Tower(T); r = analyse(tw)
    if not r or r.get('cap'): print(name, 'NO WAY' if not r else 'CAP'); return None
    print('%-10s %2d swipes, ways %s, %d states (%d dead), random %.1f%%  %s' % (
        name, r['L'], r['ways'], r['states'], r['dead'], 100 * random_player(tw), r['path']))
    for c in (['shaft', 'plates', 'carry'] if cuts else []):
        T2 = dict(T); T2['cut'] = [c]; r2 = analyse(Tower(T2))
        print('    cut %-7s -> %s' % (c, 'no way' if not r2 else 'WAY %d %s' % (r2['L'], r2['path'])))
    return r


TOWERS = {}

if __name__ == '__main__':
    for name, T in TOWERS.items(): prove(T, name)
