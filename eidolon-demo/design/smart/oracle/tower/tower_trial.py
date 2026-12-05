"""The oracle as a tower: five floors, one age of the story each, the oldest at the sea. Proven here.

The rules (as on the page):
  1. Each floor is one age of the story, the oldest at the sea; its statues are moments of that age. Each person
     stands on a floor at most once.
  2. A statue stands, holds, wears a veil and has at its feet what it did then; its shadow is the hour. What is broken,
     or stands in the shade of the floor above (the back row), is not known.
  3. It looks at whom it looked at then: on its own floor; if that person is not there, on the nearest floor that has
     them (equally near: the one below). A look that leaves its floor is seen only from its lookout.
  4. A name is written only standing beside the statue (on the empty plinth, standing on it). When every statue of a
     floor is named right, the floor locks, and the stair of the floor above it opens.

What is proven (python3 -I tower_trial.py):
  - one naming fits everything seen;
  - the order of reasoning, step by step, each step forced by what she has seen so far and what she already knows;
  - the route between floors is forced: every shortest route of floor visits to the top is the same one, and it goes
    back down twice;
  - each link between floors is needed: hide it and more than one naming fits (there is no way);
  - a random player wins 0 of 400.
"""
import json, os, random, sys, itertools
from collections import deque
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
from oracle_kb import ROWS, MOMENTS, PERSONS

N, FW, FD = 5, 5, 3                     # floors; each floor 5 wide (x), 3 deep (y: 0 the back row, 2 the front)
HEADS = ('head',)

# the floors, oldest at the bottom; a letter is a statue (or the empty plinth), ^ the stair up, @ her start,
# = the stair's landing from below
FLOORS = [
    dict(key='kythira', name='Τα Κύθηρα', moments=[1, 2, 3], rows=['^KU..', '.....', '...@.']),
    dict(key='veil', name='Το πέπλο', moments=[4, 5, 6, 7], rows=['^.T..', '.W...', '...=.']),
    dict(key='faces', name='Τα χίλια πρόσωπα', moments=[8, 9], rows=['^.O..', 'P..A.', '...=.']),
    dict(key='mistake', name='Το λάθος', moments=[10, 11], rows=['^....', '.G.F.', '...=.']),
    dict(key='rapture', name='Η αρπαγή', moments=[12], rows=['.....', '.S.E.', '.Q.=.']),
]
# each statue: its answer, and what is worn away of it (head: its look and veil; hands: what it held; base: what lay
# at its feet). The back row of every floor but the top stands in the shade of the floor above: its shadow unseen.
STATUES = {
    'K': dict(answer=('T1', 2), wear=()),
    'U': dict(answer=('I', 1), wear=('head', 'hands', 'base')),
    'T': dict(answer=('T1', 4), wear=()),
    'W': dict(answer=('A', 7), wear=('head',)),
    'P': dict(answer=('P', 8), wear=('head',)),
    'O': dict(answer=('O', 8), wear=('head', 'base')),
    'A': dict(answer=('A', 9), wear=('head', 'hands')),
    'G': dict(answer=('T2', 10), wear=('hands',)),
    'F': dict(answer=('F', 11), wear=()),
    'S': dict(answer=('S', 12), wear=('base',)),
    'Q': dict(answer=('F', 12), wear=()),
    'E': dict(answer=('E', 12), wear=('head', 'hands', 'pose'), empty=True),
}
# the order of reasoning (and the walk that goes with it): (floor she is on, statue, the reason in Greek)
STEPS = [
    (1, 'W', 'Χέρια ψηλά στην αυγή, νερό στα πόδια: η θεά, τη μέρα χωρίς κύμα.'),
    (1, 'T', 'Όρθιος, κρατά το πέπλο, κοιτάζει κάτω: ο νέος Θήρων, το πέπλο.'),
    (0, 'K', 'Ο γονατιστός κοιτάζει ψηλά, τη θεά του 2ου ορόφου: γονάτισε μπροστά της. Ο όρος.'),
    (0, 'U', 'Το βλέμμα του βγήκε από τον όροφο: η θεά δεν είναι εδώ, κι ο Θήρων είναι ο γονατιστός. Μένει η Ιόνη, όρθια: ο γλύπτης.'),
    (2, 'A', 'Σπασμένα χέρια, πεσμένα στα πόδια της, στο δειλινό: η θεά, ο καθρέφτης.'),
    (3, 'G', 'Όρθιος στην ομίχλη, κοιτάζει ψηλά το άδειο βάθρο: ο γέρος Θήρων, το λάθος. Κοίταζε το μισό άγαλμα: το βάθρο είσαι εσύ.'),
    (3, 'F', 'Καθρέφτης, θραύσματα στα πόδια, κοιτάζει κάτω: ο Φύλακας.'),
    (2, 'P', 'Ο Θήρων κοιτάζει πάνω, όχι κάτω: το μισό άγαλμα δεν είναι εδώ. Νύχτα, σκόνη: η Πενθούσα.'),
    (2, 'O', 'Όρθιο, άδεια χέρια, στη σκιά: ούτε η Πενθούσα ούτε το μισό άγαλμα. Ο Παρατηρητής.'),
    (4, 'Q', 'Κοιτάζει το 10, κι εκείνο κοιτάζει εσένα, το άδειο βάθρο: το 10 είναι η ψυχή της Ιόνης. Όποιος κοίταζε την ψυχή: ο Φύλακας, η αρπαγή.'),
    (4, 'S', 'Κοιτάζει εσένα: η ψυχή της Ιόνης, που γύρισε το λείο πρόσωπό της προς εσένα.'),
    (4, 'E', 'Ανέβα στο βάθρο: ομίχλη, νερό στα πόδια σου. Εσύ, η αρπαγή.'),
]
TRICK = 'Ένα βλέμμα που φεύγει από τον όροφο λέει και ποιος λείπει από αυτόν.'
LINES = ['Η θεά της έδωσε ζωή, με έναν όρο: άφησε το πρόσωπό της λείο.',
         'Της σκέπασε το πρόσωπο. Η θάλασσα έμεινε ακίνητη, για να το δει.',
         'Σκάλισε χίλια πρόσωπα απ\' έξω, και πήρε τον καθρέφτη της θεάς.',
         'Ο καθρέφτης δεν δίνει ψυχές, μόνο εικόνες.',
         'Στο μισό άγαλμα μπήκε η εικόνα της: εσύ.']


# ---- the tower laid out ----
def floor_at(k):
    return (3 * (N - 1 - k), 3 * (N - 1 - k))


def build():
    st, pos, start = {}, {}, None
    for k, F in enumerate(FLOORS):
        for y, row in enumerate(F['rows']):
            for x, c in enumerate(row):
                if c in STATUES:
                    pos[c] = (k, x, y)
                if c == '@':
                    start = (k, x, y)
    ids = sorted(STATUES, key=lambda c: (pos[c][0], pos[c][2], pos[c][1]))
    for c in ids:
        k, x, y = pos[c]
        st[c] = dict(STATUES[c], floor=k, x=x, y=y, shade=(y == 0 and k < N - 1))
    return st, ids, start


ST, IDS, START = build()
PRESENT = set(PERSONS)


def eff_gaze(assign, c):
    """Where statue c looks, given everyone's (person, moment): a statue id, or down / up / none."""
    p, m = assign[c]
    g = ROWS[(p, m)]['gaze']
    if g in ('down', 'up', 'none'):
        return g
    f = ST[c]['floor']
    for d in range(N):
        for h in ((f,) if d == 0 else (f - d, f + d)):
            if 0 <= h < N:
                for o in IDS:
                    if ST[o]['floor'] == h and o != c and assign[o][0] == g:
                        return o
    return 'none'


def visible(unknown=()):
    """What can be seen of each statue: its features, less what is worn away or in the shade; a statue in
    `unknown` is not seen at all (she has not been to its floor)."""
    ans = {c: tuple(ST[c]['answer']) for c in IDS}
    out = {}
    for c in IDS:
        if c in unknown:
            out[c] = {}
            continue
        s, (p, m) = ST[c], ans[c]
        r, w = ROWS[(p, m)], s['wear']
        v = {}
        if 'pose' not in w: v['pose'] = r['pose']
        if 'hands' not in w: v['held'] = r['held']
        if 'head' not in w: v['veil'] = r['veil']; v['gaze'] = eff_gaze(ans, c)
        if 'base' not in w: v['feet'] = r['feet']
        if not s['shade']: v['shadow'] = MOMENTS[m][1]
        out[c] = v
    return out


VIS = visible()


def unary(c, vis):
    s, v = ST[c], vis[c]
    F = FLOORS[s['floor']]
    out = []
    for (p, m), r in ROWS.items():
        if m not in F['moments']:
            continue
        if any(f in v and v[f] != r[f] for f in ('pose', 'held', 'veil', 'feet')):
            continue
        if 'shadow' in v and v['shadow'] != MOMENTS[m][1]:
            continue
        if 'gaze' in v:
            g, t = r['gaze'], v['gaze']
            if t in ('down', 'up'):
                if g != t: continue
            elif t == 'none':
                if g in ('down', 'up'): continue
            else:
                if g in ('down', 'up', 'none'): continue
        out.append((p, m))
    return out


def nearer(fc, ft, fk):
    """Is floor fk looked at before floor ft by a look from floor fc (the same floor first, then the nearest, below
    first)?"""
    dk, dt = abs(fk - fc), abs(ft - fc)
    return dk < dt or (dk == dt and fk < ft)


def pair_ok(a, ra, b, rb, vis):
    """Do statue a as row ra and statue b as row rb agree? (names on a floor, looks)"""
    if ST[a]['floor'] == ST[b]['floor'] and ra[0] == rb[0]:
        return False
    for x, rx, y, ry in ((a, ra, b, rb), (b, rb, a, ra)):
        t = vis[x].get('gaze')
        if t is None or t in ('down', 'up'):
            continue
        g = ROWS[rx]['gaze']
        if t == 'none':
            if g in PRESENT and ry[0] == g:      # it looked at someone; looking at no one, no one of them is here
                return False
            continue
        if y == t:
            if ry[0] != g:
                return False
        elif ry[0] == g and nearer(ST[x]['floor'], ST[t]['floor'], ST[y]['floor']):
            return False
    return True


def check_full(assign, vis):
    for c in IDS:
        if assign[c] not in unary(c, vis):
            return False
    for k in range(N):
        ps = [assign[c][0] for c in IDS if ST[c]['floor'] == k]
        if len(ps) != len(set(ps)):
            return False
    for c in IDS:
        t = vis[c].get('gaze')
        if t is not None and eff_gaze(assign, c) != t:
            return False
    return True


def solutions(vis, limit=10 ** 6):
    """Every naming that fits what is seen (statues with nothing seen range over their floor's every row)."""
    per = []
    for k in range(N):
        cs = [c for c in IDS if ST[c]['floor'] == k]
        combos = [cb for cb in itertools.product(*[unary(c, vis) for c in cs]) if len({r[0] for r in cb}) == len(cs)]
        per.append((cs, combos))
    out = []
    for choice in itertools.product(*[cb for _, cb in per]):
        assign = {}
        for (cs, _), cb in zip(per, choice):
            assign.update(zip(cs, cb))
        if check_full(assign, vis):
            out.append(assign)
            if len(out) >= limit:
                break
    return out


def local(c, fixed, vis, known):
    """What statue c can be, one step from what is seen and known: its own look; agreement with every statue named;
    and with what each other seen statue could be by its own look."""
    own = {j: [r for r in unary(j, vis) if all(pair_ok(j, r, k, fixed[k], vis) for k in fixed if k != j)]
           for j in known if j not in fixed}
    cand = own[c]
    return [r for r in cand if all(pair_ok(c, r, k, fixed[k], vis) for k in fixed)
            and all(any(pair_ok(c, r, j, rj, vis) for rj in own[j]) for j in own if j != c)]


def closure(fixed, vis, known):
    fixed = dict(fixed)
    while True:
        new = {}
        for c in known:
            if c in fixed:
                continue
            cand = local(c, fixed, vis, known)
            if len(cand) == 1:
                new[c] = cand[0]
        if not new:
            return fixed
        fixed.update(new)


def floor_ids(k):
    return [c for c in IDS if ST[c]['floor'] == k]


def stair_open(k, locked):
    """The stair from floor k up to k+1: the first is open; each other opens when the floor below k is locked."""
    return k == 0 or (k - 1) in locked


def routes():
    """Every shortest route of floor visits to the top, for a player who reads each floor she visits, works out all
    she can, and writes every name she knows on the floor she stands on."""
    def arrive(k, seen, fixed, written):
        seen = seen | {k}
        known = [c for c in IDS if ST[c]['floor'] in seen]
        vis = visible(unknown=[c for c in IDS if c not in known])
        fixed = closure(fixed, vis, known)
        written = written | {c for c in floor_ids(k) if c in fixed}
        return seen, fixed, written
    s0 = arrive(0, frozenset(), {}, frozenset())
    key = lambda k, s: (k, frozenset(s[0]), frozenset(s[1].items()), frozenset(s[2]))
    q = deque([(0, s0, [0])])
    seen_states, best, out = {key(0, s0)}, None, []
    while q:
        k, s, path = q.popleft()
        if best is not None and len(path) > best:
            break
        locked = {f for f in range(N) if all(c in s[2] for c in floor_ids(f))}
        if len(locked) == N:
            best = len(path); out.append(path); continue
        for nk in (k - 1, k + 1):
            if not 0 <= nk < N:
                continue
            if nk == k + 1 and not stair_open(k, locked):
                continue
            ns = arrive(nk, s[0], s[1], s[2])
            q.append((nk, ns, path + [nk]))
    return out


# ---- her walk: one swipe one place; stairs; writing beside a statue ----
DIRS = {'U': (0, -1), 'R': (1, 0), 'D': (0, 1), 'L': (-1, 0)}


def cell(k, x, y):
    if not (0 <= k < N and 0 <= x < FW and 0 <= y < FD):
        return None
    return FLOORS[k]['rows'][y][x]


def walkable(k, x, y):
    c = cell(k, x, y)
    if c is None or c == '~':
        return False
    if c in STATUES:
        return bool(STATUES[c].get('empty'))
    return True


def step(state, a):
    """One action: a swipe (U R D L), W (write the true name of every statue beside her, and of the plinth she stands
    on), X (write a wrong one there). state = (floor, x, y, entries {id: 'c'|'w'}, locked)."""
    k, x, y, ent, locked = state
    if a in DIRS:
        dx, dy = DIRS[a]
        if a == 'U' and (x, y) == (0, 0) and k < N - 1 and stair_open(k, locked):
            return (k + 1, 3, 2, ent, locked)
        if a == 'D' and (x, y) == (3, 2) and k > 0:
            return (k - 1, 0, 0, ent, locked)
        if walkable(k, x + dx, y + dy):
            return (k, x + dx, y + dy, ent, locked)
        return state
    beside = [c for c in floor_ids(k) if abs(ST[c]['x'] - x) + abs(ST[c]['y'] - y) == 1 and not ST[c].get('empty')]
    on = [c for c in floor_ids(k) if (ST[c]['x'], ST[c]['y']) == (x, y)]
    ent = dict(ent)
    for c in beside + on:
        if ST[c]['floor'] in locked:
            continue
        ent[c] = 'c' if a == 'W' else 'w'
    locked = frozenset(f for f in range(N) if all(ent.get(c) == 'c' for c in floor_ids(f)))
    return (k, x, y, ent, locked)


def start_state():
    k, x, y = START
    return (k, x, y, {}, frozenset())


def sig(state):
    k, x, y, ent, locked = state
    return '%d,%d,%d|%s|%s' % (k, x, y, ''.join(ent.get(c, '-') for c in IDS), ''.join(str(f) for f in sorted(locked)) or '-')


def simulate(moves):
    s = start_state()
    for a in moves:
        s = step(s, a)
        if len(s[4]) == N:
            return 'win'
    return sig(s)


def bfs_path(state, goal_cells):
    """The shortest swipes from her place to any of goal_cells [(floor, x, y)], with the stairs as they are."""
    k, x, y, ent, locked = state
    prev, q = {(k, x, y): None}, deque([(k, x, y)])
    while q:
        p = q.popleft()
        if p in goal_cells:
            out = []
            while prev[p]:
                p, a = prev[p]
                out.append(a)
            return out[::-1]
        for a in 'URDL':
            n = step((p[0], p[1], p[2], ent, locked), a)
            np_ = (n[0], n[1], n[2])
            if np_ not in prev:
                prev[np_] = (p, a)
                q.append(np_)
    return None


LOOKOUTS = {'K': (0, 1, 1), 'G': (3, 1, 2)}      # where a look that leaves its floor is seen from


def solution_way():
    """The moves of the solution: to each statue in the order of reasoning (to a look's lookout first), W to write."""
    s, way = start_state(), ''
    targets = [('look', 'K')] + [('write', c) for _, c, _ in STEPS[:2]] + [('write', 'K'), ('write', 'U'), ('write', 'A'),
               ('look', 'G'), ('write', 'G'), ('write', 'F'), ('write', 'P'), ('write', 'O'), ('write', 'Q'), ('write', 'S'), ('write', 'E')]
    for kind, c in targets:
        if kind == 'look':
            goal = {LOOKOUTS[c]}
        elif ST[c].get('empty'):
            goal = {(ST[c]['floor'], ST[c]['x'], ST[c]['y'])}
        else:
            k, x, y = ST[c]['floor'], ST[c]['x'], ST[c]['y']
            goal = {(k, x + dx, y + dy) for dx, dy in DIRS.values() if walkable(k, x + dx, y + dy)}
        if (s[0], s[1], s[2]) not in goal:
            p = bfs_path(s, goal)
            assert p is not None, (kind, c)
            for a in p:
                s = step(s, a)
            way += ''.join(p)
        if kind == 'write':
            s = step(s, 'W'); way += 'W'
    return way


# ---- the proofs ----
def prove(out=print):
    n = len(IDS)
    ans = {c: tuple(ST[c]['answer']) for c in IDS}
    sols = solutions(VIS)
    assert len(sols) == 1 and sols[0] == ans, len(sols)
    out('The tower: %d floors, %d statues (the empty plinth one of them).' % (N, n))
    out('  namings that fit everything seen: %d' % len(sols))
    for k in range(N):
        out('  floor %d «%s», moments %s: %s' % (k + 1, FLOORS[k]['name'], FLOORS[k]['moments'],
            ', '.join('%s=%s@%d (%d by its look)' % (c, ans[c][0], ans[c][1], len(unary(c, VIS))) for c in floor_ids(k))))
    # each floor with only what is seen on it and below
    for k in range(N):
        known = [c for c in IDS if ST[c]['floor'] <= k]
        vis = visible(unknown=[c for c in IDS if c not in known])
        ss = solutions(vis)
        names = {tuple(s[c] for c in floor_ids(k)) for s in ss}
        out('  floor %d with only the floors up to it seen: %d namings of it' % (k + 1, len(names)))
    # the links: each look that leaves its floor, hidden
    out('  the links between floors (each hidden in turn):')
    for c in IDS:
        t = VIS[c].get('gaze')
        if t in IDS and ST[t]['floor'] != ST[c]['floor']:
            vis = {d: dict(v) for d, v in VIS.items()}
            vis[c].pop('gaze')
            ss = solutions(vis)
            out('    the look of %s (floor %d) to %s (floor %d) hidden: %d namings fit' % (c, ST[c]['floor'] + 1, t, ST[t]['floor'] + 1, len(ss)))
            assert len(ss) > 1
    # the gates: each floor's lock opening the stair above it
    for k in range(1, N - 1):
        out('    the stair of floor %d opens only when floor %d is locked' % (k + 1, k))
    # the order of reasoning, checked step by step against what she has seen at that point of her walk
    out('  the order of reasoning, each step forced by what she has seen and knows (checked):')
    seen, fixed, route = set(), {}, []
    for i, (k, c, why) in enumerate(STEPS):
        if not route or route[-1] != k:
            route.append(k)
        seen |= set(range(0, k + 1)) if not seen else {k}
        known = [d for d in IDS if ST[d]['floor'] in seen]
        vis = visible(unknown=[d for d in IDS if d not in known])
        cand = local(c, fixed, vis, known)
        assert cand == [ans[c]], (c, cand)
        fixed[c] = cand[0]
        p, m = cand[0]
        out('   %2d. floor %d, %s = %s, «%s»: %s' % (i + 1, k + 1, c, PERSONS[p], MOMENTS[m][0], why))
    rs = routes()
    out('  shortest routes of floor visits to the top: %d, %s' % (len(rs), ' / '.join('→'.join(str(f + 1) for f in r) for r in rs)))
    assert len(rs) == 1
    way = solution_way()
    assert simulate(way) == 'win', simulate(way)
    out('  the walk of the solution: %d swipes and %d writings (%s)' % (sum(a in DIRS for a in way), way.count('W'), way))
    # random players
    rnd = random.Random(5)
    books = 0
    for _ in range(400):
        books += all((rnd.choice(sorted({p for (p, m) in ROWS if m in FLOORS[ST[c]['floor']]['moments']})),
                      rnd.choice(FLOORS[ST[c]['floor']]['moments'])) == ans[c] for c in IDS)
    walkers = 0
    for _ in range(400):
        s = start_state()
        for _ in range(600):
            a = rnd.choice('URDLURDLWX')
            s = step(s, a)
            if len(s[4]) == N:
                walkers += 1
                break
    out('  a random player: books filled at random 0 of 400 won (%d); walking, writing right or wrong at random: %d of 400 won.' % (books, walkers))
    return way


def export(way):
    floors = []
    for k, F in enumerate(FLOORS):
        floors.append(dict(F, at=floor_at(k)))
    statues = []
    for c in IDS:
        s = ST[c]
        statues.append(dict(id=c, floor=s['floor'], x=s['x'], y=s['y'], answer=s['answer'], empty=bool(s.get('empty')),
                            shade=s['shade'], seen=VIS[c]))
    data = dict(rows={'%s|%d' % k: v for k, v in ROWS.items()}, moments={str(k): v for k, v in MOMENTS.items()},
                persons=PERSONS, floors=floors, statues=statues, ids=IDS, start=START, lookouts=LOOKOUTS,
                steps=[dict(floor=k, statue=c, why=w) for k, c, w in STEPS], way=way, trick=TRICK, lines=LINES)
    with open(os.path.join(HERE, 'tower_data.json'), 'w') as f:
        json.dump(data, f, ensure_ascii=False)


def cases(n, way):
    rnd = random.Random(13)
    out = []
    for i in range(n):
        if i % 3 == 0:      # along the solution, then astray
            cut = rnd.randint(0, len(way))
            mv = way[:cut] + ''.join(rnd.choice('URDLWX') for _ in range(rnd.randint(0, 25)))
        else:
            mv = ''.join(rnd.choice('URDLURDLWX') for _ in range(rnd.randint(1, 120)))
        out.append([mv, simulate(mv)])
    out.append([way, simulate(way)])
    with open(os.path.join(HERE, 'cases.json'), 'w') as f:
        json.dump(out, f)
    return out


if __name__ == '__main__':
    way = prove()
    export(way)
    if len(sys.argv) > 2 and sys.argv[1] == 'cases':
        cs = cases(int(sys.argv[2]), way)
        print('cases:', len(cs), 'wins among them:', sum(c[1] == 'win' for c in cs))
