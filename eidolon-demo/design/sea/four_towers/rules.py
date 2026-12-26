#!/usr/bin/env python3
"""The sea's rules in a great building, and a solver for them.   python3 rules.py board.json [--play "sea 4.2, tap b, ..."]

WHAT THE PLAYER DOES: moves the sea (any height, at once, up and down) and taps a place (Ione walks there if a way is open now).

THE RULES
 1 The sea lifts what floats. It drowns Ione when it stands more than WADE over her feet; not inside a door.
 2 What the sea covers is whole again; what it leaves is a ruin again. So a ruined way (bridge, stair landing) is there only while water
   stands over it, and she can walk it only while that water is no higher than she can wade.
 3 A pool keeps the sea: once the sea has stood over its rim it stays full to the rim when the sea goes; a sluice empties it.
MOVERS   float: its deck stands LIFT over its water, between its rest (low) and its stop (top).
         counter: hangs from a float's chain over a wheel: up when that float goes down, down when it goes up.
         A way through a gate is open only while the gate's float is high enough (or low enough).

BOARD (json)
 sea [lowest, highest, start];  start, goal: places;  notes: anything
 pools {P: {rim, bottom}}
 movers {R: {kind:"float", low, top, pool?:P} , C: {kind:"counter", of:"R", low, top}}     counter's y = top - (y of its float - that float's low), never under low
 places {n: {y} or {on: mover, up?: how far over its deck}, pool?: P (it stands inside the pool), door?: true, at?: [x, z]}
 ways [{a, b, ruin?: height of the ruined part, pool?: P (the ruined part lies in the pool), gate?: {of: mover, min? , max?}, deep?: [heights of low points on the way, for wading]}]
     stone to stone: any two heights (a stair). To or from a mover: only while the two stand within STEP of each other.
 sluices {n: P}     standing at n, a tap on the sluice empties P (only while the sea is under its rim)
"""
import json, sys, heapq, itertools, random
WADE = 0.95; LIFT = 0.30; STEP = 0.60; D = 0.1

class Board:
    def __init__(b, j):
        b.j = j; b.lo, b.hi, b.s0 = [round(v / D) for v in j['sea']]; b.pools = j.get('pools', {}); b.movers = j.get('movers', {}); b.places = j['places']; b.ways = j['ways']; b.sl = j.get('sluices', {}); b.P = sorted(b.pools)
        b.adj = {n: [] for n in b.places}
        for w in b.ways: b.adj[w['a']].append((w['b'], w)); b.adj[w['b']].append((w['a'], w))
    def water(b, s, full, pool): return s * D if not pool else max(s * D, b.pools[pool]['rim' if pool in full else 'bottom'])
    def deck(b, m, s, full):
        q = b.movers[m]
        if q['kind'] == 'float': return min(max(b.water(s, full, q.get('pool')) + LIFT, q['low']), q['top'])
        f = b.movers[q['of']]; return max(q['top'] - (b.deck(q['of'], s, full) - f['low']), q['low'])
    def y(b, n, s, full): p = b.places[n]; return p['y'] if 'y' in p else b.deck(p['on'], s, full) + p.get('up', 0.0)
    def pool_at(b, n): p = b.places[n]; return p.get('pool') or (b.movers[p['on']].get('pool') if 'on' in p else None)
    def alive(b, n, s, full): return bool(b.places[n].get('door')) or b.water(s, full, b.pool_at(n)) <= b.y(n, s, full) + WADE + 1e-6
    def fill(b, s, full): f = frozenset(p for p in b.P if p in full or s * D >= b.pools[p]['rim'] - 1e-6); return f
    def open(b, w, s, full):
        a, c = w['a'], w['b']; ya, yc = b.y(a, s, full), b.y(c, s, full)
        if ('on' in b.places[a] or 'on' in b.places[c]) and b.places[a].get('on') != b.places[c].get('on') and abs(ya - yc) > STEP + 1e-6: return False
        if 'ruin' in w:
            v = b.water(s, full, w.get('pool'))
            if not (w['ruin'] - 1e-6 <= v <= w['ruin'] + WADE + 1e-6): return False
        if any(s * D > h + WADE + 1e-6 for h in w.get('deep', [])): return False
        for g in ([w['gate']] if isinstance(w.get('gate'), dict) else w.get('gate', [])):
            v = b.deck(g['of'], s, full)
            if v < g.get('min', -99) - 1e-6 or v > g.get('max', 99) + 1e-6: return False
        return True
    def goto(b, st):                                      # every place she can walk to at once, the water still
        n, s, full = st; seen = {n: None}; q = [n]
        for a in q:
            for c, w in b.adj[a]:
                if c not in seen and b.open(w, s, full) and b.alive(c, s, full): seen[c] = a; q.append(c)
        return seen
    def start(b): return (b.j['start'], b.s0, b.fill(b.s0, frozenset(b.j.get('full', []))))      # (d2: a trial may say which pools stand full when it begins: "full": [P], the game's own word for it. No new rule)
    def sea(b, st, d):
        n, s, full = st; s += d
        if s < b.lo or s > b.hi: return None
        full = b.fill(s, full); return (n, s, full) if b.alive(n, s, full) else None
    def taps(b, st):
        n, s, full = st; r = [('tap ' + c, (c, s, full)) for c in b.goto(st) if c != n]
        if n in b.sl and b.sl[n] in full and s * D < b.pools[b.sl[n]]['rim'] - 1e-6: r.append(('sluice ' + b.sl[n], (n, s, full - {b.sl[n]})))
        return r

def solve(b, goal=None, limit=2_000_000):                 # fewest moves: a tap is one, a stretch of the sea one way is one; among equals the shortest way of the sea
    goal = goal or b.j['goal']; s = (b.start(), 0); best = {s: (0, 0)}; back = {s: None}; h = [(0, 0, 0, s)]; c = itertools.count(1)
    while h:
        k, t, _, q = heapq.heappop(h)
        if (k, t) > best[q]: continue
        st, d = q
        if st[0] == goal: return path(b, back, q), k
        nx = [((b.sea(st, e), e), k + (e != d), t + 1, None) for e in (1, -1)] + [((r, 0), k + 1, t, name) for name, r in b.taps(st)]
        for z, k2, t2, name in nx:
            if z[0] is None: continue
            if (k2, t2) < best.get(z, (1e9, 1e9)): best[z] = (k2, t2); back[z] = (q, name); heapq.heappush(h, (k2, t2, next(c), z))
        if len(best) > limit: break
    return None, None
def path(b, back, q):
    r = []
    while back[q]: p, name = back[q]; r.append((name, q)); q = p
    r.reverse(); out = []; cur = None
    for name, (st, d) in r:
        if name: out.append(name); cur = None
        elif cur == d: out[-1] = 'sea %.1f' % (st[1] * D)
        else: out.append('sea %.1f' % (st[1] * D)); cur = d
    return out
def reach(b):                                             # every state she can be in, and those from which the goal can no longer be reached
    s = b.start(); seen = {s: 0}; q = [s]; fw = {}
    for st in q:
        nx = [x for x in (b.sea(st, 1), b.sea(st, -1)) if x] + [r for _, r in b.taps(st)]; fw[st] = nx
        for x in nx:
            if x not in seen: seen[x] = 1; q.append(x)
    bw = {}
    for a, l in fw.items():
        for x in l: bw.setdefault(x, []).append(a)
    ok = {x for x in seen if x[0] == b.j['goal']}; q = list(ok)
    for x in q:
        for a in bw.get(x, []):
            if a not in ok: ok.add(a); q.append(a)
    return seen, [x for x in seen if x not in ok]
def needed(b):                                            # what happens without each thing: None = no way at all, else how many moves
    r = {}; base = b.j
    def go(j):
        try: return solve(Board(j))[1]
        except KeyError: return None
    for p in b.pools: j = json.loads(json.dumps(base)); j['pools'][p]['rim'] = 999; j['full'] = [x for x in j.get('full', []) if x != p]; r['pool %s keeps nothing' % p] = go(j)
    for m, q in b.movers.items():
        j = json.loads(json.dumps(base)); y = b.deck(m, *b.start()[1:]); j['movers'][m].update(kind='float', low=y, top=y); j['movers'][m].pop('of', None); r['%s stands still' % m] = go(j)
    for n, q in b.places.items():
        if q.get('door') and n != base['start']: j = json.loads(json.dumps(base)); j['places'][n].pop('door'); r['door %s no shelter' % n] = go(j)
    for i, w in enumerate(b.ways):
        j = json.loads(json.dumps(base)); j['ways'].pop(i); r['way %s-%s gone' % (w['a'], w['b'])] = go(j)
        if 'ruin' in w: j = json.loads(json.dumps(base)); j['ways'][i].pop('ruin'); r['way %s-%s always whole' % (w['a'], w['b'])] = go(j)
    for n in b.sl: j = json.loads(json.dumps(base)); j['sluices'].pop(n); r['no sluice at %s' % n] = go(j)
    return r
def thumb(b, tries=300, moves=40, seed=1):                # a careless player: a random height of the sea or a random open tap; lost, back to the start
    R = random.Random(seed); won = 0
    for _ in range(tries):
        st = b.start()
        for _ in range(moves):
            t = b.taps(st)
            if t and R.random() < 0.5: st = R.choice(t)[1]
            else:
                to = R.randint(b.lo, b.hi)
                while st[1] != to:
                    x = b.sea(st, 1 if to > st[1] else -1)
                    if x is None: st = b.start(); break
                    st = x
            if st[0] == b.j['goal']: won += 1; break
    return won / tries
def play(b, moves):
    st = b.start(); print('  start', st[0], 'sea %.1f' % (st[1] * D))
    for m in [x.strip() for x in moves.split(',') if x.strip()]:
        k, v = m.split()
        if k == 'sea':
            to = round(float(v) / D)
            while st[1] != to:
                x = b.sea(st, 1 if to > st[1] else -1)
                if x is None: print('  %s: LOST at sea %.1f, at %s' % (m, st[1] * D, st[0])); return
                st = x
        else:
            x = dict(b.taps(st)).get(m)
            if x is None: print('  %s: no way now' % m); continue
            st = x
        print('  %-14s at %-10s y %.2f  sea %.1f  full %s  %s' % (m, st[0], b.y(st[0], st[1], st[2]), st[1] * D, ''.join(sorted(st[2])) or '-', ' '.join('%s %.1f' % (q, b.deck(q, st[1], st[2])) for q in b.movers)))
    print('  THE GOAL' if st[0] == b.j['goal'] else '  not there')
if __name__ == '__main__':
    J = json.load(open(sys.argv[1])); boards = J['trials'] if 'trials' in J else [J]
    for j in boards:
        b = Board(j); print('==', j.get('name', ''))
        if '--play' in sys.argv: play(b, sys.argv[sys.argv.index('--play') + 1]); continue
        p, k = solve(b)
        if p is None: print('  NO WAY'); continue
        print('  %d moves:' % k, ', '.join(p)); play(b, ', '.join(p)); seen, dead = reach(b); print('  states %d, stuck for good %d %s' % (len(seen), len(dead), sorted({(d[0], ''.join(sorted(d[2]))) for d in dead})[:6])); print('  a careless thumb wins %.0f%%' % (100 * thumb(b)))
        for a, v in needed(b).items(): print('    %-34s %s' % (a, 'no way' if v is None else '%d moves%s' % (v, '  <- NOT NEEDED' if v <= k and 'always' not in a else '')))
