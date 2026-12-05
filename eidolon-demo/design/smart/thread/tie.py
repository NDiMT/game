# how much each board leans on the tie rule (equal distance: along x first): solve it with y first instead
import sys, os, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import thread_trial as T
src = open(T.__file__).read().replace("if abs(dx) >= abs(dy) else", "if abs(dx) > abs(dy) else")
ns = {}; exec(compile(src.replace("BOARDS = json.load", "BOARDS = None and json.load"), 'tieY', 'exec'), ns)
for bd in json.load(open(os.path.join(os.path.dirname(T.__file__), 'boards.json'))):
    r = ns['solve'](ns['Board'](bd['rows'])); print(bd['id'], 'x first:', bd['way'], '| y first:', r and (r['way'], r['ways']))
