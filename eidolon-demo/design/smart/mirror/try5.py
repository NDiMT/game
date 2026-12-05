import sys; sys.path.insert(0, '.')
from mirror_trial import proof
from dbg import all_shortest
from mirror_trial import Board
V = [
 {'name': 'v1 island inside itself at start',
  'worlds': [{'name': 'Νησί', 'rows': ["~~~~~~~", "~..<..T", "~S.~~~~", "~^.~~~~"], 'out': 'R'},
             {'name': 'β', 'rows': ["T.<~~", "~.>.G"], 'out': 'L'}],
  'mirrors': [(0, 1, 3), (0, 3, 1)]},
 {'name': 'v2 held at start, lure L front-only',
  'worlds': [{'name': 'Νησί', 'rows': ["~v~~~~~", "~...<.T", "~S~~~~~"], 'out': 'R'},
             {'name': 'β', 'rows': ["T.<~~", "~.>.G"], 'out': 'L'}],
  'mirrors': [None, (0, 4, 1)]},
]
for bd in V:
    b, r = proof(bd)
    print(all_shortest(b, 5))
