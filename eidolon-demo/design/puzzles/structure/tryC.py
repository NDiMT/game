import sys; sys.path.insert(0,'.')
from ages_trial import report
ST = [(0,(0,0),(0,-1),(0,3)), (1,(4,0),(0,-1),(4,3))]
T = {
 'c1': ([['.a###', '1####', '.....', '##1#S'],
         ['b~#..', '1~~.~', '.~~.~', '..1.~'],
         ['G.2..', '~~~~.', '~~~~.', '~~~2.']], ST, ('1',)),
}
for k,(f,s,o) in T.items(): report(k, f, s, o, v=(k in sys.argv[1:]), leaf_swing=False)
