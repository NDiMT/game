import sys; sys.path.insert(0, '.')
from bronze_trial import *
tests = [
 ('corridor knock', ['@.A.B.C$'], dict(damp=True, knock=True)),
 ('corridor gong', ['*', ], None),
]
for rows, kw in [ (['@.A.B.C.$'], dict(damp=True, knock=True)),
                  (['*~~~~~~~~', '@.A.B.C.$'], dict(damp=True, knock=False)),
                  (['*~~~~~~~~', '@.A.B.C.$'], dict(damp=False, knock=False)),
                  (['.~~~~~~~~', '@.a.B.C.$'], dict(damp=True, knock=True)),
                ]:
    b = Board(rows, **kw); r = analyse(b); print(rows, kw, {k: v for k, v in r.items() if k != 'path'}, ''.join(D4[d] for d in r.get('path') or []))
    if r['L']: trace(b, r['path'])
