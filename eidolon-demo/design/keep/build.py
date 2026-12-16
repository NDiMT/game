"""builds play.html from page_tpl.html and the proven boards of tools/go/keep_trial.py (each board's shortest way from
the solver). usage: python3 -I design/keep/build.py"""
import json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'tools', 'go'))
import keep_trial as K

out = []
for nm, title, note in K.PAGE:
    b = K.BOARDS[nm]; r = K.analyse(b)
    assert r and r['way'] and r['ways'] == 1, (nm, r)
    out.append({'name': title, 'rows': b.rows, 'way': r['way'], 'note': note})
    print(f"{nm:10s} {r['len']:3d} swipes, {r['states']} states, {r['dead']} dead")
tpl = open(os.path.join(HERE, 'page_tpl.html')).read()
html = tpl.replace('__BOARDS__', json.dumps(out, ensure_ascii=False))
open(os.path.join(HERE, 'play.html'), 'w').write(html)
json.dump(out, open(os.path.join(HERE, 'boards.json'), 'w'), ensure_ascii=False, indent=1)
