"""Signatures of the states after move strings, by the Python solvers, to check the play pages against.
usage: python3 -I check_sigs.py cases.json   (cases.json: {"idea": "lamp"|"sun", "cases": [[board index, moves], ...]})
prints a JSON list of signatures: 'x,y <mirror bits> <sunk bits>' (lamp) or 'x,y <burning bits>' (sun), or
'win n' / 'drown n' / 'fall n' at the move (counted from 0) that ends it."""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lamp_trial as LT, sunwise_trial as SW

def bits(v, n): return ''.join('1' if v >> i & 1 else '0' for i in range(n)) or '-'

def lamp_sig(i, moves):
    name, rows, fixed = LT.BOARDS[i]; b = LT.Board(rows, fixed); st = b.start()
    for n, dn in enumerate(moves):
        k, nn = b.move(st, dn)
        if k in ('win', 'drown'): return '%s %d' % (k, n)
        if k in ('move', 'turn'): st = nn
    me, mb, sunk = st
    return '%d,%d %s %s' % (me[0], me[1], bits(mb, len(b.mir)), bits(sunk, len(b.M)))

def sun_sig(i, moves):
    name, rows = SW.BOARDS[i]; b = SW.Board(rows); st = b.start()
    for n, dn in enumerate(moves):
        k, nn = b.move(st, dn)
        if k in ('win', 'fall'): return '%s %d' % (k, n)
        if k == 'move': st = nn
    me, lit = st
    return '%d,%d %s' % (me[0], me[1], bits(lit, len(b.fires)))

if __name__ == '__main__':
    d = json.load(open(sys.argv[1]))
    f = lamp_sig if d['idea'] == 'lamp' else sun_sig
    print(json.dumps([f(i, m) for i, m in d['cases']]))
