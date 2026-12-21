"""The plan of the Thousand (gothou/, 21/12): the script's "he carved a thousand statues, but none was her". Veiled
statues lie asleep on the walks; she wakes them with a touch and they follow her; she spends them, and those she spends
stay: one kneels into a gap of deep water and the sunken stone comes up; one stays on a plate and holds its bridge, or the
gate, open for good.

The board is tools/go/thou_trial.py's BOARDS, proven there (every statue, the plate and the bridge needed; the gaps
straight up the middle are a dead end). It rides the sixth level's look and code (goback/: the silver dusk in mist the
owner chose, its statues, its plates of light, its bridges that rise). A step of the board is 1.5 m; board x goes to
the world's +x (down the picture to the right), board y to its +z (down the picture to the left): the gate at the top
of the picture, her start at its foot.

usage: python3 -I tools/go/thou_plan.py <out plan.json>      (writes puzzle.json beside it)
"""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from veil_plan import eye_fit
from thou_trial import BOARDS, Board, analyse, key, D4

H0 = 0.6
SEA = -0.3
STEP = 1.5
ARCH = 1.15
WORLD = {'U': [0, 0, -1], 'D': [0, 0, 1], 'L': [-1, 0, 0], 'R': [1, 0, 0]}
# great rocks at the island's back (the top of the picture), as every level has: [x, z, r, height over the walk], in the
# world, made after the rest; set by the first preview, clear of every floor and of the gaps' water
BACK_ROCKS = [
]


def plan(name='the thousand'):
    rows = dict(BOARDS)[name]; b = Board(rows); r = analyse(b)
    assert r, 'the board must have a way'
    cells = set(b.slab) | set(b.plate) | set(b.bridge) | set(b.gap)
    xs = [q[0] for q in cells]; ys = [q[1] for q in cells]
    cx = (min(xs) + max(xs)) / 2; cy = (min(ys) + max(ys)) / 2
    W = lambda x, y, h=H0: [round(STEP * (x - cx), 3), h, round(STEP * (y - cy), 3)]
    nm = lambda q: 'S' if q == b.S else 'R' if q == b.G else 'c%d%d' % q
    N = {nm(q): W(*q) for q in sorted(cells)}
    edges = []
    for q in sorted(cells):
        for d in ((1, 0), (0, 1)):
            p = (q[0] + d[0], q[1] + d[1])
            if p in cells: edges.append([nm(q), nm(p), []])
    st = (b.S, 0, frozenset(b.Z), frozenset(), frozenset()); way = []
    from thou_trial import move
    for d in r['path']:
        kind, n2, ev = move(b, st, d)
        way.append(nm((st[0][0] + d[0], st[0][1] + d[1])))      # (the node of each swipe: a step, a touch, a gap)
        if kind == 'win': break
        st = n2
    rect = lambda x0, x1, y0, y1: [[round(STEP * (x0 - cx), 3), round(STEP * (y0 - cy), 3)], [round(STEP * (x1 - cx), 3), round(STEP * (y0 - cy), 3)],
                                   [round(STEP * (x1 - cx), 3), round(STEP * (y1 - cy), 3)], [round(STEP * (x0 - cx), 3), round(STEP * (y1 - cy), 3)]]
    fixed = {q for q in cells if q not in b.bridge and q not in b.gap}
    floors = {}; left = set(fixed)
    while left:      # (greedy: the longest run across a row, then as far down as every column of it allows)
        q = min(left, key=lambda c: (c[1], c[0]))
        x1 = q[0]
        while (x1 + 1, q[1]) in left: x1 += 1
        y1 = q[1]
        while all((x, y1 + 1) in left for x in range(q[0], x1 + 1)): y1 += 1
        for x in range(q[0], x1 + 1):
            for y in range(q[1], y1 + 1): left.discard((x, y))
        y0 = q[1] - (0.5 + ARCH / STEP + 0.45) if (b.G[0] in range(q[0], x1 + 1) and b.G[1] == q[1]) else q[1] - 0.5      # (the gate's islet runs on under its arch)
        floors['F%d' % len(floors)] = {'h': H0, 'xz': rect(q[0] - 0.5, x1 + 0.5, y0, y1 + 0.5)}
    risers = []; riser_cells = {}
    left = set(b.bridge)
    while left:      # (each straight run of one letter's bridges one stone that rises and sinks)
        q = min(left, key=lambda c: (c[1], c[0])); l = b.bridge[q]
        run = [q]; x = q[0]
        while (x + 1, q[1]) in left and b.bridge[(x + 1, q[1])] == l: x += 1; run.append((x, q[1]))
        if len(run) == 1:
            y = q[1]
            while (q[0], y + 1) in left and b.bridge[(q[0], y + 1)] == l: y += 1; run.append((q[0], y))
        for c in run: left.discard(c)
        k = 'B%d' % len(risers); risers.append(k); riser_cells[k] = run
    gaps = {}
    for i, q in enumerate(sorted(b.gap, key=lambda c: (-c[1], -c[0]))):      # (each gap its own stone: W0 nearest her start)
        k = 'W%d' % i; risers.append(k); riser_cells[k] = [q]; gaps[nm(q)] = 'w%d' % i
    riser_of = {}
    for k, run in riser_cells.items():
        x0 = min(c[0] for c in run); x1 = max(c[0] for c in run); y0 = min(c[1] for c in run); y1 = max(c[1] for c in run)
        floors[k] = {'h': H0, 'xz': rect(x0 - 0.5, x1 + 0.5, y0 - 0.5, y1 + 0.5)}
        for c in run: riser_of[nm(c)] = k
    ring = N['R']; arch = [ring[0], H0, round(ring[2] - ARCH, 3)]
    bridges = {nm(q): l for q, l in b.bridge.items()}
    bridges.update(gaps)      # (a gap is a bridge of its own, up once a statue has knelt into it)
    bridge_edges = [e[:2] for e in edges if e[0] in riser_of or e[1] in riser_of]
    live = sorted(key(b, s) for s in r['live'])
    puzzle = {
        'nodes': N, 'edges': edges, 'start': 'S', 'exit': 'R', 'block': '', 'holes': [],
        'intro': [[N['S'][0], H0, N['S'][2] + 0.01], N['S']],
        'watchers': [], 'wanderers': [], 'plinths': False, 'volute': None, 'tutorial': False, 'gaps': [],
        'grid': {'E': [0, 0, -1], 'S': [1, 0, 0], 'W': [0, 0, 1], 'N': [-1, 0, 0]},
        'back': {'board': name, 'mode': 'thousand', 'statues': [nm(m) for m in b.Z],
                 'plates': {nm(q): l for q, l in b.plate.items()}, 'gate_plate': next(nm(q) for q, l in b.plate.items() if l == 'G'),
                 'bridges': bridges, 'gaps': gaps, 'riser_of': riser_of, 'bridge_edges': bridge_edges,
                 'cells': {nm(q): list(q) for q in sorted(cells)}, 'face0': [0, -1], 'dirs': WORLD,
                 'size': [b.W, b.H], 'step': STEP, 'origin': W(0, 0), 'live': live},
        'unwalked': [],
        'solution': way,
        'lines': ['Each statue was a wish of his.', 'One by one,', 'he let them go.'],      # (the script's Mourners: each one quieted, he lets go a wish; to be settled with the owner)
    }
    inner = {(x, y) for x in range(min(xs), max(xs) + 1) for y in range(min(ys), max(ys) + 1)
             if (x, y) not in cells and sum((x + dx, y + dy) in cells for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))) >= 2}
    rocks = []
    for q in sorted(fixed):
        p = W(*q, SEA)
        for d in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if (q[0] + d[0], q[1] + d[1]) in cells or (q[0] + d[0], q[1] + d[1]) in inner: continue
            k = (q[0] * 7 + q[1] * 13 + d[0] * 3 + d[1] * 5) % 5
            rocks.append([[round(p[0] + d[0] * 0.62, 3), SEA, round(p[2] + d[1] * 0.62, 3)], round(0.62 + 0.04 * k, 3), round(H0 - 0.1 - 0.03 * k, 3)])
    waters = []
    for q in sorted(set(b.bridge) | set(b.gap) | inner):      # (open water under each bridge and gap, and between the walks)
        p = W(*q); waters.append([round(p[0] - 0.75, 3), round(p[0] + 0.75, 3), round(p[2] - 0.75, 3), round(p[2] + 0.75, 3)])
    pts = list(N.values()) + [[x, f['h'], z] for f in floors.values() for x, z in f['xz']] + [[arch[0], H0 + 2.9, arch[2]]] \
        + [W(*m) for m in b.Z] + [[W(*m)[0], H0 + 2.0, W(*m)[2]] for m in b.Z]
    pl = {
        'scene': 'wake', 'sea_y': SEA, 'heights': {'H0': H0}, 'floors': floors, 'flights': [], 'risers': risers,
        'nodes': N, 'edges': edges, 'ring': ring, 'stone': None, 'holes': [], 'faces': [],
        'horizon': 0.56, 'sun': [0.782, 0.244],      # (the sixth level's backdrop, its silver mist)
        'arches': [[arch, 'x']],
        'waters': waters,
        'smooth_normals': ['rock', 'marble'],
        'rock_clamp': [0.04, 0.35, 0.06, 1.15, 0.3, 0.45],
        'statues': [], 'pedestals': [], 'shore_statues': [],
        'rocks': rocks,
        'rocks_after': [[[x, SEA, z], rr, round(H0 + h, 3)] for x, z, rr, h in BACK_ROCKS],
        'columns': [], 'volute': None, 'head': None, 'relief': None, 'cypress': None, 'observer': None,
        'eye': eye_fit(pts, top_room=0.3, bottom_room=0.16, margin=0.9),
        'shore': True,
        'scenery': [['statue', [W(*m)[0], H0 + 0.95, W(*m)[2]], [0.55, 1.9, 0.55], [0.85, 0.84, 0.9]] for m in b.Z],
    }
    return pl, puzzle


if __name__ == '__main__':
    out = sys.argv[1] if len(sys.argv) > 1 else 'gothou/plan.json'
    pl, pz = plan()
    os.makedirs(os.path.dirname(out) or '.', exist_ok=True)
    json.dump(pl, open(out, 'w'), indent=1); json.dump(pz, open(os.path.join(os.path.dirname(out), 'puzzle.json'), 'w'), indent=1)
    print('wrote', out, 'and puzzle.json:', len(pz['nodes']), 'nodes', len(pz['edges']), 'ways', len(pz['solution']), 'swipes;',
          'floors', sorted(pl['floors']), 'risers', pl['risers'], '; eye', pl['eye'], '; live states', len(pz['back']['live']))
    print('the way:', ' '.join(pz['solution']))
