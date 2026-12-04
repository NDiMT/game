import sys; sys.path.insert(0,'.')
from homes_trial import report
B = {
 '1': ['.AcCG','b~B.~','.~~~~','a~#~#','S~~~~'],
 '2': ['~~#GA','~~#~.','Ca.B.','.~~~~','cbS~#'],
 '3': ['.BG~~','.~##.','CbAc~','~~a.#','#S.~~'],
 '4': ['#~~#G~','c.A#C.','.~.#~.','a~b.~.','S#~B..'],
 '5': ['G#~#~~','A#..C#','B..~b#','##~ac~','##~S~~'],
}
for k,v in B.items(): report(k, v, show_trace=(k in sys.argv[1:]))
