import sys; sys.path.insert(0,'.')
from homes_trial import report
B = {
 'q11': ['G~cDBA','C..~~b','~~###.','~.d...','~.~~##','~.aS~~'],
 'q12': ['G.C.#~','~~~B~~','bAcD#~','d~##~#','a#~#~#','S~~~#~'],
 'q13': ['~#~~G~','...~A#','B#.DC~','d~~#~#','abc.##','~~~S#~'],
 'q11c': ['G~cDBA','C..~~b','~~~~~.','~.d...','~.~~~~','~.aS~~'],
 'q13c': ['~~~~G~','...~A~','B~.DC~','d~~~~~','abc.~~','~~~S~~'],
}
for k,v in B.items(): report(k, v, show_trace=(k in sys.argv[1:]))
