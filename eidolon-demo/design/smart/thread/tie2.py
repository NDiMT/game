import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import thread_trial as T
src = open(T.__file__).read().replace("if abs(dx) >= abs(dy) else", "if abs(dx) > abs(dy) else")
ns = {}; exec(compile(src.replace("BOARDS = json.load", "BOARDS = None and json.load"), 'tieY', 'exec'), ns)
for r in sys.argv[1:]:
    rows = r.split('/'); a = T.solve(T.Board(rows)); c = ns['solve'](ns['Board'](rows)); print(r, a and (a['way'], a['ways']), '| y first:', c and (c['way'], c['ways']))
