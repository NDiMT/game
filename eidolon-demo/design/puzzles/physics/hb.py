import sys; sys.path.insert(0, '.')
from bronze_trial import *
def run(name, rows, show=False, **kw):
    b = Board(rows, **kw); r = analyse(b)
    nh = analyse(Board(rows, nohold=True, **kw))
    if r['L'] is None: print(name, 'NO WAY', r['states']); return
    print('%-6s %2d swipes %-24s strikes %d ways %d states %d dead %d | without holding: %s' % (name, r['L'], ''.join(D4[d] for d in r['path']), r['strikes'], r['ways'], r['states'], r['dead'], nh['L']))
    if show: trace(b, r['path'])
B = {}
B['b1'] = ['~*~~~~', '@.a.B$']
B['b2'] = ['~~*~~~', '@.a.B$']
B['b3'] = ['~*~*~~~', '@a.b.D$']
B['b3b'] = ['~*~*~~~~', '@a.b.D.$']
B['b4'] = ['~~$~~', '~~C~~', '@a.b.', '~*~*~']
for k, v in B.items(): run(k, v)
