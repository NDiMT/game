"""Build play_tower.html: the page template with the solver's proven tower injected (python3 -I build.py)."""
import json, os, subprocess, sys
here = os.path.dirname(os.path.abspath(__file__))
subprocess.run([sys.executable, '-I', os.path.join(here, 'tower_trial.py'), 'json'], cwd=here, check=True)
T = json.load(open(os.path.join(here, 'tower.json')))
tpl = open(os.path.join(here, 'tower_tpl.html')).read()
out = tpl.replace('/*TOWER*/{}', json.dumps(T, ensure_ascii=False))
assert out != tpl
open(os.path.join(here, 'play_tower.html'), 'w').write(out)
print('play_tower.html', len(out))
