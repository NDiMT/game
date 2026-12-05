# proves the boards and writes the page: python3 -I build.py
import sys, os, json
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from thread_trial import Board, solve, explore, random_player
src = json.load(open(os.path.join(HERE, 'boards_src.json')))
out = []
for bd in src:
    b = Board(bd['rows'], bd['name']); r = solve(b)
    assert r, bd['id']
    e = explore(b)
    print('%-8s %-14s %2d swipes, %d shortest way(s), %d states, %d dead, random %d/400' % (bd['id'], bd['name'], r['n'], r['ways'], e['states'], e['dead'], random_player(b)))
    out.append(dict(bd, way=r['way'], proof=dict(n=r['n'], ways=r['ways'], states=e['states'], dead=e['dead'])))
json.dump(out, open(os.path.join(HERE, 'boards.json'), 'w'), ensure_ascii=False, indent=1)
tpl = open(os.path.join(HERE, 'page_tpl.html')).read()
page = tpl.replace('/*BOARDS*/[]', json.dumps([{k: bd[k] for k in ('name', 'title', 'teaser', 'rows', 'way')} for bd in out], ensure_ascii=False))
open(os.path.join(HERE, 'play_thread.html'), 'w').write(page)
print('page written')
