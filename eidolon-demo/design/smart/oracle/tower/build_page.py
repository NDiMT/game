"""Builds play_tower.html from page_tpl.html, the oracle page's statue drawings (_parts.js) and tower_data.json."""
import json, os
HERE = os.path.dirname(os.path.abspath(__file__))
data = json.load(open(os.path.join(HERE, 'tower_data.json')))
tpl = open(os.path.join(HERE, 'page_tpl.html')).read()
parts = open(os.path.join(HERE, '_parts.js')).read()
out = tpl.replace('/*PARTS*/', parts).replace('__DATA__', json.dumps(data, ensure_ascii=False, separators=(',', ':')))
open(os.path.join(HERE, 'play_tower.html'), 'w').write(out)
print('play_tower.html', len(out), 'bytes')
