import sys; sys.path.insert(0,'.')
from homes_trial import report
B = {
 # teach: the bed and the seat
 't1': ['~G~', '~a~', 'A.S'],
 # under her feet
 't2': ['~G~~', '~a.~', '~A.~', '~S~~'],
 # the way behind is the way ahead
 't3': ['~~G~', '~~a~', 'S.A.'],
 # one stone, two straits
 'h1': ['~~~~G', '~~~~a', '~.A..', '~.~~~', 'S.~~~'],
 'h2': ['~~~G~', '~a~b~', '~.~.~', 'A.B.~', '~S~~~'],
 'h3': ['~~~~G~', '~~~~c~', '~.b..~', 'a.~.C~', 'A.~B.~', 'S.~~~~'],
}
for k,v in B.items(): report(k, v, show_trace=(k in sys.argv[1:]))
