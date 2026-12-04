"""The Oracle's floor, a static check: the carved numeral on each shore slab counts the still (walkable) places among
the eight about it; the mist hides which places of the strait are still. A board is fair when the numerals fix the
strait uniquely and the still places join S to G."""
import itertools, random
from collections import deque

def numbers(W, H, still, shore):
    out = {}
    for (x, y) in shore:
        out[(x, y)] = sum(1 for dx in (-1, 0, 1) for dy in (-1, 0, 1) if (dx or dy) and (x + dx, y + dy) in still)
    return out

def joined(W, H, still, S, G, shore):
    ok = set(still) | {S, G}; dq = deque([S]); seen = {S}
    while dq:
        q = dq.popleft()
        if q == G: return True
        for d in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            p = (q[0] + d[0], q[1] + d[1])
            if p in ok and p not in seen: seen.add(p); dq.append(p)
    return False

def check(W, H, hidden, shore, S, G, still):
    want = numbers(W, H, still, shore); n = 0
    for bits in itertools.product([0, 1], repeat=len(hidden)):
        st = {q for q, b in zip(hidden, bits) if b}
        if numbers(W, H, st, shore) == want: n += 1
    return n, want

if __name__ == '__main__':
    # strait: columns 1..4 of rows 1..2 hidden; shores: row 0 and row 3 slabs, S at (0,1), G at (5,2)
    W, H = 6, 4
    hidden = [(x, y) for x in range(1, 5) for y in (1, 2)]
    shore = [(x, 0) for x in range(W)] + [(x, 3) for x in range(W)] + [(0, 1), (0, 2), (5, 1), (5, 2)]
    S, G = (0, 1), (5, 2)
    rnd = random.Random(5); found = []
    for bits in itertools.product([0, 1], repeat=len(hidden)):
        still = {q for q, b in zip(hidden, bits) if b}
        if not joined(W, H, still, S, G, shore): continue
        n, want = check(W, H, hidden, shore, S, G, still)
        if n == 1: found.append((len(still), still, want))
    found.sort(key=lambda t: t[0])
    print(len(found), 'fair stills')
    for k, still, want in found[:3]:
        for y in range(H):
            row = ''
            for x in range(W):
                q = (x, y)
                if q == S: row += 'S'
                elif q == G: row += 'G'
                elif q in want: row += str(want[q])
                else: row += 'o' if q in still else '~'
                row += ' '
            print('  ' + row)
        print()
