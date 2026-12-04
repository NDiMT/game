"""The Veils: search statue placements on a fixed, readable skeleton of ways (a peristyle, a causeway...).
usage: python3 veils_skel.py <skeleton name> seed iters nV"""
import sys, random
from veils_trial import Board, analyse, D4, random_player
from veils_search import passes

SKELS = {
    # a courtyard: a ring of ways round a pool with a bar across it; '.' a place for a statue (or sea), 'S'/'G' ends
    'court': ['.........',
              '.ooooooo.',
              '.o..o..o.',
              '.ooooooo.',
              '.........'],
    'court2': ['.......',
               '.ooooo.',
               '.o.o.o.',
               '.ooooo.',
               '.o.o.o.',
               '.ooooo.',
               '.......'],
    'ladder': ['.......',
               '.ooooo.',
               '.o...o.',
               '.ooooo.',
               '.o...o.',
               '.ooooo.',
               '.......'],
}


def place(skel, S, G, stats):
    g = [list(r.replace('.', '~')) for r in skel]
    g[S[1]][S[0]] = 'S'; g[G[1]][G[0]] = 'G'
    for (x, y), c in stats.items(): g[y][x] = c
    return [''.join(r) for r in g]


def main():
    name, seed, iters, nV = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4])
    skel = SKELS[name]; H = len(skel); W = len(skel[0]); rnd = random.Random(seed)
    slabs = [(x, y) for y in range(H) for x in range(W) if skel[y][x] == 'o']
    spots = [(x, y) for y in range(H) for x in range(W) if skel[y][x] == '.'
             and any((x + dx, y + dy) in slabs for dx, dy in D4)]
    ends = [q for q in spots]                            # S and G stand at the edge, joined to the ways
    def score(S, G, stats):
        if S == G or S in stats or G in stats: return -1e9, None
        try: b = Board(place(skel, S, G, stats))
        except AssertionError: return -1e9, None
        r = analyse(b)
        if r['L'] is None: return -1e8, None
        held, acts = passes(b, r['path'])
        sc = (50 if r['all_ways'] == 1 else 15 if r['ways'] == 1 else 0) - 5 * min(r['all_ways'], 10)
        sc += 2.5 * min(r['L'], 22) + 7 * min(held, 5) + 0.03 * min(r['dead'], 800)
        return sc, dict(r, held=held, acts=acts)
    def rand_stats():
        st = {}
        cand = [q for q in spots]
        rnd.shuffle(cand)
        for q in cand[:nV]: st[q] = 'V'
        for q in cand[nV:2 * nV]: st[q] = 'B'
        return st
    S, G = rnd.sample(ends, 2); stats = rand_stats()
    cur, info = score(S, G, stats); best = (cur, (S, G, dict(stats)), info); T = 20.0
    for it in range(iters):
        S2, G2, st2 = S, G, dict(stats); k = rnd.random()
        if k < 0.12: S2 = rnd.choice(ends)
        elif k < 0.24: G2 = rnd.choice(ends)
        else:
            a = rnd.choice(list(st2)); free = [q for q in spots if q not in st2 and q not in (S2, G2)]
            if free: st2[rnd.choice(free)] = st2.pop(a)
        sc, inf = score(S2, G2, st2)
        if sc > cur or rnd.random() < pow(2.718, (sc - cur) / max(T, 0.01)):
            S, G, stats, cur, info = S2, G2, st2, sc, inf
            if sc > best[0]: best = (sc, (S2, G2, dict(st2)), inf)
        T *= 0.999
    sc, (S, G, stats), info = best
    rows = place(skel, S, G, stats)
    print('score %.1f' % sc)
    for r in rows: print('   ', r)
    if info: print('L', info['L'], ''.join(D4[d] for d in info['path']), 'shortest ways', info['ways'], 'all ways', info['all_ways'], 'states', info['states'], 'dead', info['dead'], 'held', info['held'], 'acts', info['acts'], 'random', random_player(Board(rows)))
    print(repr(rows))


if __name__ == '__main__':
    main()
