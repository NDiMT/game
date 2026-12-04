import sys; sys.path.insert(0,'.')
from ages_trial import report
ST2 = [(0,(0,0),(0,-1),(0,2))]
T = {
 'fallen ring': ([['..a#', '1..#', '##1S'], ['G~~~', '1~~~', '..1~']], ST2, ()),
 'two rings':   ([['.1.#', '1#a#', '...S'], ['a1.G', '1###', '.~~~']], ST2, ('1',)),
}
for k,(f,s,o) in T.items(): report(k, f, s, o, v=('-v' in sys.argv), leaf_swing=False)
