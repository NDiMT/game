"""prove.py : the drowned house solved, from each trial's start to its goal on the one whole board; what the game needs of it goes into models/tower.json: each trial's fewest moves, and `help`: from
every state she can be in, the next move of a shortest way.   python3 tools/tower/prove.py [--more]   (--more: what is needed, how a careless thumb fares)"""
import json, sys, os, heapq, itertools; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from rules import *
def board(J, t): j = {k: J[k] for k in ('places', 'ways', 'movers', 'pools', 'sluices')}; return Board(dict(j, sea=[J['sea'][0], J['sea'][1], t['sea']], start=t['start'], goal=t['goal']))
def table(b):                                             # the next move from everywhere: {"place|full pools": [[lowest sea, highest sea, move], ..]}
    q = list({(b.j['start'], b.lo, frozenset(c)) for k in range(len(b.P) + 1) for c in itertools.combinations(b.P, k)}); q = [b.start()] + q; seen = set(q); F = {}
    for st in q:
        F[st] = [(e, x) for e in (1, -1) for x in [b.sea(st, e)] if x]; T = b.taps(st); F[st] += [(n, x) for n, x in T]
        for _, x in F[st]:
            if x not in seen and x[0] != b.j['goal']: seen.add(x); q.append(x)
    B = {}                                                # backward: the state with the way the sea was going when it came there
    for st, l in F.items():
        for m, x in l: B.setdefault(x, []).append((st, m))
    best = {}; nxt = {}; h = []; c = itertools.count()
    for x in B:
        if x[0] == b.j['goal']: best[x, 0] = (0, 0); h.append((0, 0, next(c), x, 0))
    heapq.heapify(h)
    while h:                                              # (x, d): from x, the next move being the sea's way d, or a tap (0)
        k, t, _, x, d = heapq.heappop(h)
        if best[x, d] < (k, t): continue
        for st, m in B.get(x, []):
            z = ((st, m), (k + (m != d), t + 1)) if m in (1, -1) else ((st, 0), (k + 1, t))
            if z[1] < best.get(z[0], (1e9, 1e9)): best[z[0]] = z[1]; nxt[z[0]] = (m, x, d); heapq.heappush(h, (*z[1], next(c), *z[0]))
    R = {}
    for st in seen:
        o = [(best[st, d], d) for d in (0, 1, -1) if (st, d) in best]
        if not o: R[st] = 'lost'; continue
        d = min(o)[1]; m, x, e = nxt[st, d]
        if m in (1, -1):
            while e == m: _, x, e = nxt[x, e]
            R[st] = 'sea %.1f' % (x[1] * D)
        else: R[st] = m
    out = {}
    for (n, s_, f), m in sorted(R.items(), key=lambda q: (q[0][0], sorted(q[0][2]), q[0][1])):
        l = out.setdefault(n + '|' + ','.join(sorted(f)), []); v = round(s_ * D, 1)
        if l and l[-1][2] == m and abs(l[-1][1] - v + D) < 1e-6: l[-1][1] = v
        else: l.append([v, v, m])
    return out, sum(m == 'lost' for m in R.values()), len(R)
def main(more=False, f='models/tower.json'):
    J = json.load(open(f)); n = 0
    for t in J['trials']:
        b = board(J, t); p, k = solve(b); assert p, 'NO WAY: ' + t['name']; t['solution'] = p; t['help'], lost, al = table(b); n += k; print('%-18s %d moves: %s   (%d states, %d of them lost for good)' % (t['name'], k, ', '.join(p), al, lost))
        if more:
            print('    a careless thumb comes through %d times in 100' % round(100 * thumb(b, 300, 60)))
            for a, v in needed(b).items():
                if v is not None and v > k: print('    without: %-34s %d moves' % (a, v))
    w = solve(board(J, dict(sea=J['sea'][2], start=J['start'], goal=J['goal']))); print('the whole house: %d moves: %s' % (w[1], ', '.join(w[0]))); json.dump(J, open(f, 'w'), separators=(',', ':'))
if __name__ == '__main__': main('--more' in sys.argv)
