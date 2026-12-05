"""The oracle of the statues (Το μαντείο των αγαλμάτων): three tableaux, proven.

For each tableau it proves that exactly one naming fits everything seen, that the book's own order of reasoning
settles every statue one step at a time (each step forced by what is seen and what is already known, no trying), and
that every kind of clue is needed. It also writes the data the page draws (oracle_data.json) and the cases the page is
checked against (cases.json): the lock-in-threes of the book and the heroine's walk.

  python3 -I oracle_trial.py            the proofs (README's numbers)
  python3 -I oracle_trial.py cases N    also N random cases for the page check
"""
import json, random, sys, os, itertools
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from oracle_kb import ROWS, MOMENTS, PERSONS, BOOK, TIME_GR, POSE_GR, HELD_GR, FEET_GR, AGE_GR
from oracle_solver import solutions, unary, chain, local, check_full, pair_ok
from design_search import full, wear, without

F = frozenset
HERE = os.path.dirname(os.path.abspath(__file__))

# ---- the tableaux, laid by hand ----
# grid: ~ sea, o slab, S her start (a slab), G the gate (shut until the book is complete), 1-9 a statue's plinth (its number), each statue's answer and the
# age of its base (2 moss, 1 cracked, 0 fresh) and what is worn away of it (head: gaze and veil; hands: what it held;
# base: what lay at its feet). The plinth of 'you' is empty: its pose, gaze and hands are never seen; what lay at its
# feet and its light are seen only while she stands on it.
EMPTY = F({'head', 'hands', 'pose'})
TABLEAUX = [
    dict(key='chisel', name='Η σμίλη',
         persons=['T1', 'I', 'A'], moments=[1, 2, 3, 4, 5],
         grid=['~~oG~',
               'o1oo~',
               'ooo2o',
               '~3ooo',
               '~~oS~'],
         answer=[('T1', 2), ('A', 2), ('I', 5)], ages=[2, 2, 1],
         wear=[F(), F(), F({'head', 'base'})],
         trick='Ένα εργαλείο δεν λέει ποιος το κρατούσε.', needs=(),
         lines=['Μια φορά μόνο σκάλισε κάτι η Ιόνη: το όνομά της, με τη σμίλη του, κρυφά.'],
         steps=[
             (0, 'Γονατιστό, με τη σκιά μακριά προς τα δεξιά: δειλινό. Στο βιβλίο γονατίζει μόνο ο νέος Θήρων, και '
                 'στο δειλινό μόνο στον όρο.'),
             (1, 'Το 1 το κοιτάζει, κι ο Θήρων στον όρο κοίταζε τη θεά. Όρθιο, με καθρέφτη, στο δειλινό: η θεά στον '
                 'όρο.'),
             (2, 'Κρατά σμίλη, μα ο Θήρων είναι ήδη το 1, κι η θεά το 2. Μένει η Ιόνη: σκυφτή με τη σμίλη, το '
                 'μεσημέρι, χαράζει το όνομά της στη βάρκα.'),
         ]),
    dict(key='sea', name='Η θάλασσα χωρίς κύμα',
         persons=['T1', 'T2', 'I', 'A', 'P', 'F'], moments=list(range(1, 13)),
         grid=['~~oG~~',
               '~o3oo~',
               'o1oo4o',
               'ooo2oo',
               'oo5oo6',
               '~oooSo'],
         answer=[('I', 5), ('A', 7), ('T1', 4), ('T2', 9), ('P', 8), ('F', 11)], ages=[2, 1, 2, 1, 1, 0],
         wear=[F({'base', 'head'}), F({'base'}), F({'hands'}), F({'head'}), F({'hands', 'head'}), F()],
         trick='Δύο εξηγήσεις μπορεί να ταιριάζουν ζευγάρι· ρώτα τις βάσεις ποια ήρθε πρώτη.',
         needs=('gaze', 'age', 'shadow'),
         lines=['Δεν ήταν τύχη. Τη μέρα χωρίς κύμα η θεά κρατούσε τη θάλασσα ακίνητη.',
                'Εκείνος έκρυψε κάθε καθρέφτη· εκείνη της έδωσε τη θάλασσα για καθρέφτη.'],
         steps=[
             (5, 'Κρατά καθρέφτη, έχει θραύσματα γυαλιού στα πόδια, κοιτάζει κάτω, και η σκιά του είναι μαλακός '
                 'κύκλος: ομίχλη. Μόνο ο Φύλακας.'),
             (4, 'Δεν έχει σκιά: νύχτα. Η Πενθούσα υπάρχει μόνο στα χίλια πρόσωπα, νύχτα, και πρέπει να στέκεται '
                 'κάπου στο νησί. Το 5 είναι το μόνο άγαλμα της νύχτας.'),
             (2, 'Όρθιο στο δειλινό, κοιτάζει κάτω, με σπασμένα χέρια: ο νέος Θήρων με το πέπλο ή ο γέρος με τον '
                 'καθρέφτη. Η βάση του έχει βρύα, πιο παλιά από τη ραγισμένη του 5 (τα χίλια πρόσωπα): άρα πιο νωρίς. '
                 'Ο νέος, το πέπλο.'),
             (0, 'Σκυφτό με σμίλη, το μεσημέρι: ο νέος Θήρων που σκαλίζει ή η Ιόνη που χαράζει το όνομά της. Ο νέος '
                 'Θήρων είναι το 3: η Ιόνη.'),
             (1, 'Χέρια ψηλά στην αυγή, και κοιτάζει το 1, την Ιόνη. Η Ιόνη όταν ζωντάνεψε κοίταζε τον Θήρωνα· την '
                 'Ιόνη την κοίταζε η θεά, τη μέρα χωρίς κύμα.'),
             (3, 'Όρθιο με καθρέφτη στο δειλινό: η θεά στον όρο ή ο γέρος Θήρων που τον παίρνει. Η θεά είναι το 2.'),
         ]),
    dict(key='plinth', name='Το άδειο βάθρο',
         persons=['T1', 'T2', 'F', 'I', 'S', 'A', 'P', 'O', 'E'], moments=list(range(1, 13)),
         grid=['~~ooG~~',
               '~oo1ooo',
               'oo3oo6o',
               'o4oo9oo',
               'Soo2ooo',
               '~o8oo5o',
               '~ooo7oo'],
         answer=[('T2', 10), ('A', 9), ('P', 8), ('O', 8), ('S', 12), ('F', 12), ('I', 3), ('T1', 1), ('E', 12)],
         ages=[0, 1, 1, 1, 0, 0, 2, 2, 0],
         wear=[F({'base', 'hands'}), F({'base', 'hands', 'head'}), F({'head'}), F({'base', 'head'}), F({'base'}),
               F({'base'}), F({'base'}), F(), EMPTY],
         empty=8,
         trick='Μέτρα τα ονόματα και τα αγάλματα.', needs=('gaze', 'age', 'shadow', 'objects'),
         lines=['Η θεά της έδωσε ζωή· εκείνος δεν άντεξε ένα πρόσωπο που δεν σκάλισε ο ίδιος.',
                'Σκάλισε χίλια πρόσωπα απ\' έξω, και τα σκέπασε με πέπλα. Μετά πήρε τον καθρέφτη της.',
                'Ο καθρέφτης δεν δίνει ψυχές, μόνο εικόνες. Στο μισό άγαλμα μπήκε η εικόνα της: εσύ.'],
         steps=[
             (7, 'Σκυφτό με σμίλη, το μεσημέρι, σκόνη στα πόδια, και κοιτάζει το 7: ο νέος Θήρων που σκαλίζει (η '
                 'Ιόνη με τη σμίλη κοίταζε κάτω).'),
             (6, 'Χέρια ψηλά στην αυγή, και κοιτάζει το 8, τον Θήρωνα: η Ιόνη που ζωντανεύει. (Η θεά τη μέρα χωρίς '
                 'κύμα κοίταζε την Ιόνη, όχι τον Θήρωνα.)'),
             (1, 'Η θεά πρέπει να στέκεται κάπου, και μόνο το 2 μπορεί: όρθια στο δειλινό, στον όρο ή στον '
                 'καθρέφτη. Η βάση του είναι ραγισμένη, νεότερη από τα βρύα του 7 (το πρώτο πρωί): άρα μετά. Ο '
                 'καθρέφτης.'),
             (0, 'Κι ο γέρος Θήρων πρέπει να στέκεται κάπου. Τη νύχτα κρατούσε σμίλη (το 3 και το 4 έχουν άδεια '
                 'χέρια), στο δειλινό είναι η θεά: μένει το 1, στην ομίχλη, το λάθος. Και κοιτάζει το άδειο βάθρο: '
                 'στο λάθος κοίταζε το μισό άγαλμα. Το βάθρο είσαι εσύ.'),
             (2, 'Όρθιο στη νύχτα, άδεια χέρια, σκόνη στα πόδια: η Πενθούσα ή το μισό άγαλμα. Το μισό άγαλμα είναι '
                 'το βάθρο 9: η Πενθούσα.'),
             (3, 'Όρθιο στη νύχτα, άδεια χέρια: η Πενθούσα, το μισό άγαλμα ή ο Παρατηρητής. Η Πενθούσα είναι το 3, το '
                 'μισό άγαλμα το 9: ο Παρατηρητής.'),
             (8, 'Είσαι εσύ. Ανέβα στο βάθρο: πέφτει πάνω σου η ομίχλη, και στα πόδια σου νερό. Η αρπαγή.'),
             (4, 'Στην ομίχλη, με άδεια χέρια, κοιτάζει το βάθρο 9, εσένα: η ψυχή της Ιόνης, που γύρισε το λείο '
                 'πρόσωπό της προς εσένα (ο Φύλακας κοίταζε την ψυχή).'),
             (5, 'Κοιτάζει το 5, την ψυχή της Ιόνης: ο Φύλακας, στην αρπαγή.'),
         ]),
]


def build(t):
    """The statues as seen: every feature of the answer, less what is worn away."""
    st = wear(full(t['answer'], t['persons'], t['moments'], t['ages']), t['wear'])
    tb = dict(persons=t['persons'], moments=t['moments'], statues=st)
    return tb


def layout(t):
    pos, start = {}, None
    for y, row in enumerate(t['grid']):
        for x, ch in enumerate(row):
            if ch.isdigit():
                pos[int(ch) - 1] = (x, y)
            if ch == 'S':
                start = (x, y)
            if ch == 'G':
                t['gate'] = (x, y)
    return pos, start


# ---- the book: three right at once lock ----
def lock(answer, entries, locked):
    """entries: per statue [who, when] or None; locked: the statues already locked. Every time three statues not yet
    locked are named right, the first three of them (by number) lock and wake a line."""
    n, locked, newly = len(answer), set(locked), []
    while True:
        ok = [i for i in range(n) if i not in locked and entries[i] and tuple(entries[i]) == tuple(answer[i])]
        if len(ok) < 3:
            break
        locked |= set(ok[:3])
        newly.append(ok[:3])
    return dict(locked=sorted(locked), newly=newly, complete=len(locked) == n)


# ---- her walk: one swipe one place; sea and statues stop her; the empty plinth she may stand on ----
DIRS = {'U': (0, -1), 'R': (1, 0), 'D': (0, 1), 'L': (-1, 0)}


def walk(t, moves):
    pos, start = layout(t)
    stat = {p: i for i, p in pos.items()}
    empty = t.get('empty')
    h = start
    for c in moves:
        dx, dy = DIRS[c]
        q = (h[0] + dx, h[1] + dy)
        if not (0 <= q[1] < len(t['grid']) and 0 <= q[0] < len(t['grid'][0])):
            continue
        ch = t['grid'][q[1]][q[0]]
        if ch in '~G':      # the sea; the gate, shut while the book is not complete
            continue
        if q in stat and stat[q] != empty:
            continue
        h = q
    near = sorted(stat[(h[0] + dx, h[1] + dy)] + 1 for dx, dy in DIRS.values() if (h[0] + dx, h[1] + dy) in stat)
    on = stat.get(h)
    return '%d,%d|%s|%s' % (h[0], h[1], ','.join(map(str, near)) or '-', (on + 1) if on is not None else '-')


# ---- proofs ----
def reachable(t):
    """Every statue can be read (a slab beside it she can reach), the empty plinth stood on and the gate reached, all
    without crossing the empty plinth."""
    pos, start = layout(t)
    stat = {p: i for i, p in pos.items()}
    seen, todo = {start}, [start]
    while todo:
        h = todo.pop()
        for dx, dy in DIRS.values():
            q = (h[0] + dx, h[1] + dy)
            if not (0 <= q[1] < len(t['grid']) and 0 <= q[0] < len(t['grid'][0])): continue
            if t['grid'][q[1]][q[0]] in '~': continue
            if q in stat: continue
            if q not in seen: seen.add(q); todo.append(q)
    ok = all(any((p[0] + dx, p[1] + dy) in seen for dx, dy in DIRS.values()) for p in pos.values())
    g = t['gate']
    return ok and any((g[0] + dx, g[1] + dy) in seen for dx, dy in DIRS.values())


def prove(t, out=print):
    tb = build(t)
    n = len(tb['statues'])
    ans = tuple(tuple(a) for a in t['answer'])
    out('== %s (%s): %d statues, %d names, %d moments in the book' % (t['name'], t['key'], n, len(t['persons']), len(t['moments'])))
    sols = solutions(tb)
    assert sols == [ans], sols
    out('  namings that fit everything seen: %d (the answer)' % len(sols))
    own = [unary(tb, i) for i in range(n)]
    out('  what each statue could be from its own look alone: ' + ', '.join('%d:%d' % (i + 1, len(c)) for i, c in enumerate(own)))
    # namings that fit each statue's own look with names all different (no gazes between them, no bases compared)
    cnt = 0
    for combo in itertools.product(*own):
        if len({r[0] for r in combo}) == n:
            cnt += 1
    out('  namings that fit each statue alone, names all different: %d' % cnt)
    for k in ('gaze', 'age', 'shadow', 'objects'):
        ss = solutions(without(tb, k), limit=10 ** 6)
        alt = [x for x in ss if x != ans][:1]
        out('  without the %-7s: %d namings fit%s' % (k, len(ss), ('; e.g. ' + ', '.join('%d %s@%d' % (i + 1, p, m) for i, (p, m) in enumerate(alt[0]) if (p, m) != ans[i])) if alt else ''))
        assert len(ss) > 1 or k not in t['needs'], k      # the kinds of clue the board is about must be needed
    ch, ok = chain(tb)
    assert ok
    entry = [i + 1 for i in range(n) if len(own[i]) == 1]
    out('  read alone (an entry): %s' % entry)
    # the book's order, each step checked: forced by what is seen and the steps before it
    fixed = {}
    out('  the order of reasoning (each step forced, checked):')
    for k, (i, why) in enumerate(t['steps']):
        lv = None
        for level in (0, 1, 2):
            c = local(tb, fixed, i, level)
            if len(c) == 1:
                lv = level
                break
        assert lv is not None and c[0] == ans[i], (t['key'], k, i, c)
        fixed[i] = c[0]
        kind = {0: 'seen + known', 1: 'a name that must stand somewhere', 2: 'one step on from the others'}[lv]
        p, m = c[0]
        out('   %d. %s %d = %s, «%s»  [%s]' % (k + 1, 'Βάθρο' if i == t.get('empty') else 'Άγαλμα', i + 1, PERSONS[p], MOMENTS[m][0], kind))
        out('      %s' % why)
    assert len(fixed) == n
    assert reachable(t)
    # random books: 400 filled at random, and 400 filled with what each statue's own look allows
    rnd = random.Random(7)
    persons, moments = t['persons'], t['moments']
    win_any = sum(all((rnd.choice(persons), rnd.choice(moments)) == ans[i] for i in range(n)) for _ in range(400))
    win_look = 0
    for _ in range(400):
        pick = [rnd.choice(own[i]) for i in range(n)]
        win_look += pick == list(ans)
    space = (len(persons) * len(moments)) ** n
    out('  a book filled at random: 1 in %.3g; 400 tries won %d. Filled from each statue\'s own look: 400 tries won %d.'
        % (space, win_any, win_look))
    return dict(cnt_look=cnt, entry=entry)


def export():
    data = dict(rows={'%s|%d' % k: v for k, v in ROWS.items()}, moments={str(k): v for k, v in MOMENTS.items()},
                persons=PERSONS, book={str(k): v for k, v in BOOK.items()}, tableaux=[])
    for t in TABLEAUX:
        tb = build(t)
        pos, start = layout(t)
        data['tableaux'].append(dict(
            key=t['key'], name=t['name'], persons=t['persons'], moments=t['moments'], grid=t['grid'],
            statues=[dict(s, pos=pos[i]) for i, s in enumerate(tb['statues'])], start=start, gate=t['gate'],
            empty=t.get('empty'), answer=t['answer'], trick=t['trick'], lines=t['lines'],
            steps=[dict(statue=i, why=w) for i, w in t['steps']]))
    with open(os.path.join(HERE, 'oracle_data.json'), 'w') as f:
        json.dump(data, f, ensure_ascii=False)


def cases(N):
    """Random book states and walks, with what the rules make of them (the page must say the same)."""
    rnd = random.Random(11)
    out = []
    for k in range(N):
        ti = k % len(TABLEAUX)
        t = TABLEAUX[ti]
        n = len(t['answer'])
        if k % 2 == 0:      # a book: some right, some wrong, some empty, some already locked
            ent = []
            for i in range(n):
                r = rnd.random()
                if r < 0.45: ent.append(list(t['answer'][i]))
                elif r < 0.75: ent.append([rnd.choice(t['persons']), rnd.choice(t['moments'])])
                elif r < 0.85: ent.append([t['answer'][i][0], rnd.choice(t['moments'])])
                else: ent.append(None)
            pre = lock(t['answer'], [e if rnd.random() < 0.5 else None for e in ent], [])['locked']
            got = lock(t['answer'], ent, pre)
            out.append(dict(kind='book', t=ti, entries=ent, locked=pre, want=got))
        else:
            mv = ''.join(rnd.choice('URDL') for _ in range(rnd.randint(1, 40)))
            out.append(dict(kind='walk', t=ti, moves=mv, want=walk(t, mv)))
    # every wrong-in-one-place book: never complete, the wrong one never locked
    for ti, t in enumerate(TABLEAUX):
        n = len(t['answer'])
        out.append(dict(kind='book', t=ti, entries=[list(a) for a in t['answer']], locked=[], want=lock(t['answer'], t['answer'], [])))
        for i in range(n):
            for p in t['persons']:
                for m in t['moments']:
                    if (p, m) == tuple(t['answer'][i]) or (p != t['answer'][i][0] and m != t['answer'][i][1]):
                        continue
                    ent = [list(a) for a in t['answer']]
                    ent[i] = [p, m]
                    w = lock(t['answer'], ent, [])
                    assert not w['complete'] and i not in w['locked']
                    out.append(dict(kind='wrong1', t=ti, entries=ent, locked=[], want=w))
    with open(os.path.join(HERE, 'cases.json'), 'w') as f:
        json.dump(out, f, ensure_ascii=False)
    return out


if __name__ == '__main__':
    for t in TABLEAUX:
        prove(t)
        print()
    export()
    if len(sys.argv) > 2 and sys.argv[1] == 'cases':
        cs = cases(int(sys.argv[2]))
        print('cases:', len(cs), 'of which wrong in one place:', sum(c['kind'] == 'wrong1' for c in cs))
