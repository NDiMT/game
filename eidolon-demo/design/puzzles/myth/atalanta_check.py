"""Atalanta's race: a quick BFS check of one illustrative board (scratch, not a full proof).
Rules: Atalanta runs her course two places a swipe, after your swipe; coming onto a golden apple she stops there, and
spends the next swipe picking it up. Swipe into Aphrodite's tree: you take its three apples (you stay; once). Carrying
apples, each course cell you step onto gets one. Whoever stands on the ring first takes the gate (you move first);
Atalanta there first: start again."""
from collections import deque
DIRS = {'U': (0, -1), 'D': (0, 1), 'L': (-1, 0), 'R': (1, 0)}

def solve(rows, course, label, speed=2, napples=3):
    at = lambda q: rows[q[1]][q[0]] if 0 <= q[1] < len(rows) and 0 <= q[0] < len(rows[0]) else '#'
    S = next((x, y) for y, r in enumerate(rows) for x, c in enumerate(r) if c == 'S')
    G = course[-1]; cset = set(course)
    s0 = (S, 0, frozenset(), 0, False, False)  # her, carried, apples on the course, her index, picking, tree used
    dq = deque([(s0, '')]); seen = {s0}; sols = []; best = None
    while dq:
        (p, carry, ap, ri, pick, used), path = dq.popleft()
        if best is not None and len(path) >= best: continue
        for d, (dx, dy) in DIRS.items():
            q = (p[0] + dx, p[1] + dy); t = at(q)
            c2, ap2, used2, p2 = carry, set(ap), used, p
            if t == 'T':
                if used: continue
                c2, used2 = napples, True
            elif t == '#': continue
            else:
                p2 = q
                if c2 and q in cset and q != G and q not in ap2: ap2.add(q); c2 -= 1
            if p2 == G:
                if best is None or len(path) + 1 < best: best = len(path) + 1; sols = []
                sols.append(path + d); continue
            ri2, pick2 = ri, pick
            if pick2: ap2.discard(course[ri2]); pick2 = False
            else:
                for _ in range(speed):
                    ri2 += 1
                    if course[ri2] == G: break
                    if course[ri2] in ap2: pick2 = True; break
            if course[ri2] == G: continue
            st = (p2, c2, frozenset(ap2), ri2, pick2, used2)
            if st not in seen: seen.add(st); dq.append((st, path + d))
    print(f'{label}: fewest swipes {best}, shortest ways {len(sols)}: {sols[:6]}')
    return best

ROWS = ['##########',
        '#######A.#',
        '########.#',
        '##S..T##.#',
        '####.###.#',
        '#G.......#',
        '##########']
COURSE = [(7, 1), (8, 1)] + [(8, 2), (8, 3), (8, 4), (8, 5)] + [(x, 5) for x in range(7, 0, -1)]

if __name__ == '__main__':
    solve(ROWS, COURSE, 'with the tree')
    solve([r.replace('T', '#') for r in ROWS], COURSE, 'no tree')
