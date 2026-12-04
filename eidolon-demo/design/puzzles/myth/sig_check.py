"""The solvers' own state after each move string, in the pages' signature form, compared with what the pages gave.
usage: python3 sig_check.py cases.json      (cases: [{page, board, moves, sig}], plus the pages' layouts)"""
import json, sys
import veil_trial as V, graeae_trial as Gr


def veil_sig(b, moves):
    st = (b.S, False, b.V)
    for n, d in enumerate(moves):
        k, ns, _ = V.move(b, st, d)
        if k == 'win': return f'win {n}'
        if k == 'move': st = ns
    (x, y), w, v = st
    return f'{x},{y} {1 if w else 0} ' + ('-' if w else 'lost' if v == 'lost' else f'{v[0]},{v[1]}')


def graeae_sig(b, moves):
    st = (b.S, 0)
    for n, d in enumerate(moves):
        k, ns = Gr.move(b, st, d)
        if k in ('win', 'seen'): return f'{k} {n}'
        if k == 'move': st = ns
    (x, y), h = st
    return f'{x},{y} {h}'


data = json.load(open(sys.argv[1]))
# the pages' boards must be the solvers' boards, cell for cell
for b, rows in zip(V.BOARDS, data['layouts']['veil']): assert b.rows == rows, ('veil board differs', b.name)
for b, rows, face in zip(Gr.BOARDS, data['layouts']['graeae'], data['faces']):
    assert b.rows == rows, ('graeae board differs', b.name)
    assert {k + 1: v for k, v in b.facing.items()} == {int(k): v for k, v in face.items()}, ('facings differ', b.name)
tot = {'veil': 0, 'graeae': 0}; bad = {'veil': [], 'graeae': []}; kinds = {}
for c in data['cases']:
    if c['page'] == 'veil': mine = veil_sig(V.BOARDS[c['board']], c['moves'])
    else: mine = graeae_sig(Gr.BOARDS[c['board']], c['moves'])
    tot[c['page']] += 1
    kinds[(c['page'], mine.split()[0] if mine[0].isalpha() else 'state')] = kinds.get((c['page'], mine.split()[0] if mine[0].isalpha() else 'state'), 0) + 1
    if mine != c['sig']: bad[c['page']].append((c['board'], c['moves'], c['sig'], mine))
for p in tot:
    print(f'{p}: {tot[p]} move strings, {len(bad[p])} mismatches', bad[p][:3])
print('outcomes:', {f'{a}/{b}': n for (a, b), n in sorted(kinds.items())})
for b in V.BOARDS: print(f'veil   {b.name}: solver solution {V.analyse(b)["path"] and "".join(d for d, _ in V.analyse(b)["path"])} -> {veil_sig(b, "".join(d for d, _ in V.analyse(b)["path"]))}')
for b in Gr.BOARDS: print(f'graeae {b.name}: solver solution {Gr.analyse(b)["seqs"][0]} -> {graeae_sig(b, Gr.analyse(b)["seqs"][0])}')
