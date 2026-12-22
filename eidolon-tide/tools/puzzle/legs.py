"""The three legs of the first body, exactly as main.gd plays them, and a solver: what is the shortest way, is there a dead
end, is each thing needed. Heights in metres (models/stage.json). A gesture is a drag of the sea to any height, or a tap on a
place she can reach. python3 legs.py"""
import json, os
from collections import deque, defaultdict
S = json.load(open(os.path.join(os.path.dirname(__file__), '../../models/stage.json')))
T, L, P, K = S['start'][1], S['hand']['top'][1], S['door'][1], S['boat']['jetty'][1]
FREE, REST, LEDGE, HULL = 0.38, S['boat'].get('rest', 9.6), S['boat']['at'][1], 0.75
TALL, TOP, LOW, DS = 2.35, S['crown'], S['low'], 0.25
Y = dict(T=T, L=L, P=P, K=K)
N = int(round((TOP - LOW) / DS)); sea = lambda i: TOP - (N - i) * DS
def boat_y(i, leg, h, w):                                     # the deck: afloat, or on her palm, the ledge or the lap
    f = LEDGE if leg < 2 else REST
    if w: f = max(f, h + HULL)
    return min(max(sea(i) + FREE, f), K)
def settle(i, at, h, w, leg, hand=True):
    """the hand's one rule at this height of the sea"""
    s = sea(i)
    if not hand or s <= h + 0.25: return h, w
    if at == 'palm': return (max(h, min(L, s - TALL)) if s > h + TALL + 0.1 else h), w
    if at == 'T': return (T, 0) if s > T - 1.2 else (h, w)
    if at == 'L': return min(L, s - 0.3) if min(L, s - 0.3) > h or not w else L, 0
    if at == 'boat': return min(L, boat_y(i, leg, -9, 0) - HULL), 1
    return h, w                                               # (the temple and her head are beyond her arm)
def pos(at, i, h, w, leg): return Y[at] if at in Y else (h if at == 'palm' else boat_y(i, leg, h, w))
def links(st, leg, boat=True):
    i, at, h, w = st; s = sea(i); b = boat_y(i, leg, h, w); o = []
    if s < L - 0.05: o.append(('L', 'P'))
    if s < h - 0.35 and not w:
        if abs(h - T) < 0.12: o.append(('T', 'palm'))
        if abs(h - L) < 0.12: o.append(('L', 'palm'))
    if boat:
        for n in 'TLPK':
            if s < Y[n] - 0.05 and -0.35 < b - Y[n] < 0.95: o.append(('boat', n))
    return o
def moves(st, leg, hand=True, boat=True):
    i, at, h, w = st; out = []
    for d in (1, -1):
        j, hh, ww = i, h, w
        while 0 <= j + d <= N: j += d; hh, ww = settle(j, at, hh, ww, leg, hand); out.append((('sea', round(sea(j), 1)), (j, at, round(hh, 2), ww)))
    if sea(i) < pos(at, i, h, w, leg) - 0.05:
        g = defaultdict(list)
        for a, b in links(st, leg, boat): g[a].append(b); g[b].append(a)
        seen = {at}; q = deque([at])
        while q:
            u = q.popleft()
            for v in g[u]:
                if v not in seen: seen.add(v); q.append(v)
        out += [(('tap', n), (i, n, h, w)) for n in seen if n != at]
    return out
def solve(start, goal, leg, **k):
    d = {start: None}; q = deque([start]); end = None; rev = defaultdict(list)
    while q:
        u = q.popleft()
        if u[1] == goal: end = end or u; continue
        for m, v in moves(u, leg, **k):
            rev[v].append(u)
            if v not in d: d[v] = (u, m); q.append(v)
    way = []; v = end
    while v and d[v]: way.append(d[v][1]); v = d[v][0]
    ok = {v for v in d if v[1] == goal}; q = deque(ok)
    while q:
        for u in rev[q.popleft()]:
            if u not in ok: ok.add(u); q.append(u)
    return way[::-1], len(d), len(ok) / len(d), end
if __name__ == '__main__':
    print('heights', {k: round(v, 1) for k, v in Y.items()}, 'sea', LOW, round(TOP, 1))
    s = (0, 'T', T - 0.6, 0); w, n, a, e = solve(s, 'P', 0); print('1 the hand:', len(w), w, 'states', n, 'alive', round(a, 3)); print('  without the hand:', solve(s, 'P', 0, hand=False)[0] or 'no way')
    w, n, a, e = solve(e, 'K', 1); print('2 the boat:', len(w), w, 'states', n, 'alive', round(a, 3)); print('  without the boat:', solve((e[0], 'P', e[2], e[3]), 'K', 1, boat=False)[0] or 'no way')
    w, n, a, e = solve(e, 'T', 2); print('3 letting go:', len(w), w, 'states', n, 'alive', round(a, 3)); 
    import random; r = random.Random(3); win = 0
    for _ in range(400):
        st = (N, 'K', L, 1)
        for _ in range(16):
            ms = moves(st, 2); tp = [m for m in ms if m[0][0] == 'tap']; st = r.choice(tp if tp and r.random() < .5 else ms)[1]
            if st[1] == 'T': win += 1; break
    print('  a random thumb, 16 gestures:', win, 'of 400')
