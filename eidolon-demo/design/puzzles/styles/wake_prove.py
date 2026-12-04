"""prove The Wake's boards: python3 wake_prove.py > wake_proof.txt"""
from wake_trial import Board, analyse, all_wins, random_player, trace, glide_kinds, D4
from wake_search import no_wake_solvable

BOARDS = [
    ('W1 the glass (teaches the glide)', ['#####', 'S~~~#', '###~#', '##G~#', '#####']),
    ('W2 break it on purpose',           ['#S###', '#~~~#', '#o~~#', '#~~~#', '##G##']),
    ('W3 the second stopper',            ['######', '#~~~~#', '#o~~~#', '#~~~~#', '##G#S#']),
    ('W4 the circle',                    ['#######', 'S~oo~~#', '#~~~~~#', '#~o~~~#', '#~~~~~#', '####G##']),
    ('W5 the lagoon',                    ['##S####', '#~~~~~#', '#~oo~##', '#~#~~~#', '#~~~~~#', '##G####']),
]

if __name__ == '__main__':
    for name, rows in BOARDS:
        b = Board(rows); r = analyse(b)
        w, capped = all_wins(b, cap=200000)
        ks = glide_kinds(b, r['path'])
        print('%s: %d swipes %s | shortest ways %d | every winning way that never repeats a state: %d%s | %d states, %d dead (%.0f%%) | wake stops on the way %d | solvable without the wake rule: %s | random swiper wins %.1f%% (60 swipes)'
              % (name, r['L'], ''.join(D4[d] for d in r['path']), r['ways'], len(w), '+' if capped else '', r['states'], r['dead'],
                 100.0 * r['dead'] / r['states'], sum(1 for k in ks if k == 'stopped by wake'), no_wake_solvable(rows), 100 * random_player(b)))
    print()
    for name, rows in BOARDS[1:2]:
        b = Board(rows); r = analyse(b); print(name); print(trace(b, r['path']))
