import sys; sys.path.insert(0,'.')
from homes_trial import report
B = {
 'b4':   ['#~~#G~','c.A#C.','.~.#~.','a~b.~.','S#~B..'],
 'b4c1': ['~~~#G~','c.A#C.','.~.#~.','a~b.~.','S~~B..'],
 'b4c2': ['~~~~G~','c.A#C.','.~.#~.','a~b.~.','S~~B..'],
 'b4c3': ['~~~~G~','c.A~C.','.~.~~.','a~b.~.','S~~B..'],
 'b4c4': ['~~~~G~','c.A~C.','.~.~~.','a~b.~.','S~~B~.'],
 'b4c5': ['~~~~G~','c.A~C.','.~.~~.','a~b.~.','S~~B..'],
}
for k,v in B.items(): report(k, v, show_trace=(k in sys.argv[1:]))
