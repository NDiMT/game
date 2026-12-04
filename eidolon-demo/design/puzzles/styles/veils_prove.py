"""prove The Veils' boards: python3 veils_prove.py > veils_proof.txt"""
from veils_trial import Board, analyse, random_player, trace, D4
from veils_check import walks_ignoring
from veils_search import passes

BOARDS = [
    ('V1 passing (teaches lift and lay)', ['~V~~B~', 'SooooG']),
    ('V2 the long way round',             ['oooo', 'oooo', 'SGBV']),
    ('V3 full hands',                     ['Voooo', 'GoBoo', 'ooooo', 'oBSoV']),
    ('V4 the peristyle',                  ['~~~~~~~', 'Booooo~', '~o~oBo~', '~oooooV', '~o~oSo~', '~oooooV', '~~G~~~~']),
]

if __name__ == '__main__':
    for name, rows in BOARDS:
        b = Board(rows); r = analyse(b); held, acts = passes(b, r['path'])
        free = analyse(Board(rows, 'free'))
        print('%s: %d swipes %s | shortest ways %d | every winning walk %d | one-stroke walks to the ring if the veils did not matter %d | %d states, %d dead (%.0f%%) | passes where her hands kept a statue as it was %d | random swiper wins %.1f%% | (if slabs did not sink: %s swipes, %s shortest ways)'
              % (name, r['L'], ''.join(D4[d] for d in r['path']), r['ways'], r['all_ways'], walks_ignoring(Board(rows)), r['states'], r['dead'],
                 100.0 * r['dead'] / r['states'], held, 100 * random_player(b), free['L'], free['ways']))
    print()
    for name, rows in BOARDS[2:3]:
        b = Board(rows); r = analyse(b); print(name, " ('&' = she carries a veil, 'b' = a bare statue, 'V' = veiled)"); print(trace(b, r['path']))
