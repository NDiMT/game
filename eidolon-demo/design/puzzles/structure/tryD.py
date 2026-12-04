import sys; sys.path.insert(0,'.')
from ages_trial import report
ST = [(0,(0,0),(0,-1),(0,2)), (1,(3,0),(0,-1),(3,2))]
T = {
 'd1': ([['Fa##'.replace('F','.'), '1...', '#1#S'],
         ['b~..', '1~.~', '.1.~'],
         ['G2..', '~~~.', '~~2.']], ST, ('1',)),
}
for k,(f,s,o) in T.items(): report(k, f, s, o, v=(k in sys.argv[1:]), leaf_swing=False)
