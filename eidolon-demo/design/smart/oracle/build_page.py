"""Builds play_oracle.html from page_tpl.html and the proven data (oracle_data.json, written by oracle_trial.py)."""
import json, os
HERE = os.path.dirname(os.path.abspath(__file__))
data = json.load(open(os.path.join(HERE, 'oracle_data.json')))
tpl = open(os.path.join(HERE, 'page_tpl.html')).read()
out = tpl.replace('__DATA__', json.dumps(data, ensure_ascii=False, separators=(',', ':')))
open(os.path.join(HERE, 'play_oracle.html'), 'w').write(out)
print('play_oracle.html', len(out), 'bytes')
