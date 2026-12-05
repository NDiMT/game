# the proof of each board, and what each rule does for it: python3 -I proofs.py
import sys, os, json
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from thread_trial import Board, solve, explore, random_player, simulate
def need(rows, **kw):
    b = Board(rows)
    for k, v in kw.items(): setattr(b, k, v)
    r = solve(b); return r['n'] if r else 'none'
for bd in json.load(open(os.path.join(HERE, 'boards.json'))):
    b = Board(bd['rows']); r = solve(b); e = explore(b)
    nob = solve(Board([x.replace('M', 'o') for x in bd['rows']])) if 'M' in ''.join(bd['rows']) else None
    naive = simulate(b, nob['way']) if nob else '-'
    print('%s | %s | %d swipes, %d shortest way | %d states, %d dead | random 0-200 swipes: %d/400 wins' % (
        bd['id'], bd['name'], r['n'], r['ways'], e['states'], e['dead'], random_player(b)))
    print('    way %s' % r['way'])
    if nob: print('    without the bull: %d (%s); that way with the bull: %s' % (nob['n'], nob['way'], naive))
    print('    if the thread were no wall for him: %s; no weight on plates: %s; the bull no weight: %s' % (
        need(bd['rows'], fence=False), need(bd['rows'], weight=False), need(bd['rows'], bullweight=False)))
