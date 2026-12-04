"""signatures of the state after a move string, as the play pages' window.__game.simulate gives them.
stdin: {"game": "quarry" | "ages", "cases": [[board_index, "UDLR..."], ...]}  stdout: a JSON list of strings."""
import json, sys
sys.path.insert(0, __file__.rsplit('/', 1)[0])
import homes_trial as H
import ages_trial as A
DV = {'U': (0, -1), 'D': (0, 1), 'L': (-1, 0), 'R': (1, 0)}


def quarry(i, moves):
    name, rows = H.BOARDS[i]; b = H.Board(rows); st = b.start()
    for n, c in enumerate(moves):
        k, nx, ev = H.move(b, st, DV[c])
        if k == 'win': return 'win %d' % n
        if nx: st = nx
    p, full = st
    return '%d,%d|' % p + ' '.join('%s:%d,%d' % (L, q[0], q[1]) for L, q in zip(b.letters, full))


def ages(i, moves):
    name, floors, stairs, op = A.TOWERS[i]; t = A.Tower(floors, stairs, op, leaf_swing=False); st = t.start()
    for n, c in enumerate(moves):
        k, nx, ev = A.move(t, st, DV[c])
        if k == 'win': return 'win %d' % n
        if nx: st = nx
    (k, p), gs = st
    return '%d:%d,%d|' % (k, p[0], p[1]) + ' '.join('%s:%s' % (g, ''.join(map(str, row))) for g, row in zip(t.gates, gs))


if __name__ == '__main__':
    data = json.load(sys.stdin)
    f = quarry if data['game'] == 'quarry' else ages
    print(json.dumps([f(i, m) for i, m in data['cases']]))
