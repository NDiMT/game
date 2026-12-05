# the tower's proof: one plan, states, dead states, the random player, each link cut, the tie rule, never hidden
import sys, os, json, copy
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import tower_trial as TT
T = json.load(open(os.path.join(HERE, sys.argv[1] if len(sys.argv) > 1 else 'tower.json')))
t = TT.Tower(T); r = TT.solve(t); e = TT.explore(t)
print('the way: %d swipes, %d shortest way(s): %s' % (r['n'], r['ways'], r['way']))
print('states %(states)d, alive %(alive)d, dead %(dead)d, losing moves %(losing_moves)d, states with a cut thread %(cuts)d' % e)
print('random player, 200 swipes a try: %d / 400 wins' % TT.random_player(t))
rev = {'U': 'D', 'D': 'U', 'L': 'R', 'R': 'L'}
print('immediate reversals in the way (step then straight back):', [i + 1 for i in range(len(r['way']) - 1) if rev[r['way'][i]] == r['way'][i + 1]])
def try_(label, T2, **kw):
    t2 = TT.Tower(T2)
    for k, v in kw.items(): setattr(t2, k, v)
    r2 = TT.solve(t2); print('  %-62s %s' % (label, 'NO WAY' if r2 is None else '%d swipes' % r2['n']))
print('each link cut:')
fl = {i: F['title'] for i, F in enumerate(T['floors'])}
for i, F in enumerate(T['floors']):
    for c in ''.join(F['rows']):
        if c in 'abcd':
            T2 = copy.deepcopy(T); T2['cut'] = [[i, c.upper()]]
            T2['cut'] = [tuple(x) for x in T2['cut']]
            t2 = TT.Tower(T2); t2.cut_links = {(i, c.upper())}; r2 = TT.solve(t2)
            print('  plate %s on floor %d holds nothing%s %s' % (c, i + 1, ' ' * 30, 'NO WAY' if r2 is None else '%d swipes' % r2['n']))
for si, s in enumerate(T['stairs']):
    T2 = copy.deepcopy(T); del T2['stairs'][si]
    try_('stair %d removed (%s %s %s)' % (si + 1, s[0], s[1], s[2]), T2)
try_('the thread no wall for the Minotaur', T, fence=False)
# the tie rule: equal distance, along y first instead
src = open(TT.__file__).read().replace("if abs(dx) >= abs(dy) else", "if abs(dx) > abs(dy) else")
ns = {'__name__': 'tieY'}; exec(compile(src, 'tieY', 'exec'), ns)
r3 = ns['solve'](ns['Tower'](T)); print('with equal distance along y first instead: %s' % (str((r3['way'] == r['way'], r3['ways'])) if r3 else 'no way'))
# never hidden: on every line the eye looks along (x - y the same), a higher floor is always further back
bad = []
for p, fp in t.floorOf.items():
    for q, fq in t.floorOf.items():
        if p[0] - p[1] == q[0] - q[1] and T['floors'][fq]['h'] > T['floors'][fp]['h'] and q[0] + q[1] >= p[0] + p[1]: bad.append((p, q))
print('never hidden: %s' % ('yes' if not bad else bad[:5]))
