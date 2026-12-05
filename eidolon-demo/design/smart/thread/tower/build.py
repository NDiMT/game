# proves the tower and writes the page: python3 -I build.py
import sys, os, json
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import tower_trial as TT
T = json.load(open(os.path.join(HERE, 'tower.json')))
T.pop('way', None)
t = TT.Tower(T); r = TT.solve(t)
assert r and r['ways'] == 1, r
T['way'] = r['way']
json.dump(T, open(os.path.join(HERE, 'tower.json'), 'w'), ensure_ascii=False, indent=1)
page = open(os.path.join(HERE, 'page_tpl.html')).read().replace('/*TOWER*/{}', json.dumps(T, ensure_ascii=False))
open(os.path.join(HERE, 'play_tower.html'), 'w').write(page)
print('the way, %d swipes: %s; page written' % (r['n'], r['way']))
