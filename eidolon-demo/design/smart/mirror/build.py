"""Build play_mirror.html: the page template with the solver's proven boards injected (python3 -I build.py)."""
import json, os, subprocess, sys
here = os.path.dirname(os.path.abspath(__file__))
subprocess.run([sys.executable, '-I', os.path.join(here, 'mirror_trial.py'), 'json'], cwd=here, check=True)
boards = json.load(open(os.path.join(here, 'boards.json')))
for bd in boards:
    bd.pop('idea', None)
tpl = open(os.path.join(here, 'page_tpl.html')).read()
out = tpl.replace('/*BOARDS*/[]', json.dumps(boards, ensure_ascii=False))
assert out != tpl
open(os.path.join(here, 'play_mirror.html'), 'w').write(out)
print('play_mirror.html', len(out))
