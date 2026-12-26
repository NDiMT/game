"""parts.py : every part of the kit once, laid out on a floor (models/parts.glb), to see what one gets: python3.11 tools/tower/parts.py"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from kit import *
K = Kit(); G = 3.2
def cell(i, j): return K.at((-8 + i * G, 0, -8 + j * G))
K.mass(rect(19.5, 19.5), -.6, 0, 'wall', grid=.8).string(-.35)
with cell(0, 0): m = K.mass(rect(1.8), 0, 2.6, 'red', open=[window('front', 0, .9), door('right', 0, 0, .8, 1.8, hood=True), niche('left', 0, .4), blind('back', 0, .2)]); m.cornice().dentils(2.2); m.crenels(w=.3, h=.3, gap=.3); m.plinth()
with cell(1, 0): m = K.mass(circ(.95), 0, 2.6, 'saffron', open=[window('front', 0, .9), window('front', 90, .9, arch='point'), blind('front', 180, .4, .8, 1.6)]); m.cornice(k=.8).string(1.0); K.dome(.95, kind='onion', ribs=10, p=(0, 2.6, 0))
with cell(2, 0): K.mass(ngon(8, .9), 0, 1.6, 'coral', top='floor').cornice(k=.7); K.dome(.85, kind='dome', p=(0, 1.6, 0), ribs=12)
with cell(3, 0): K.mass(rect(1.6), 0, 1.4, 'wall').cornice(k=.7); K.roof(1.6, 1.6, .9, p=(0, 1.4, 0))
with cell(4, 0): K.mass(rect(1.6), 0, 1.4, 'wall').cornice(k=.7); K.roof(1.6, 1.6, .85, p=(0, 1.4, 0), kind='curve')
with cell(5, 0): K.mass(rect(1.6), 0, 1.2, 'wall'); K.roof(1.6, 1.6, .8, p=(0, 1.2, 0), kind='gable')
with cell(0, 1): K.arcade(2, 1.2, 1.5)
with cell(1, 1): K.rotunda(1.15, 8, 1.4, .24, .08); K.dome(1.15, kind='low', mat='roof', p=(0, 1.4 + .39 + .5, 0))
with cell(2, 1): 
    for i, c in enumerate(('plain', 'leaf', 'ion')): K.column(2.4, .15, (-.8 + i * .8, 0, 0), cap=c)
with cell(3, 1): K.stair(7, 1.1, p=(0, 0, 1))
with cell(4, 1): K.mass(circ(.7), 0, 2.4, 'wall'); K.stair_round(.7, .7, 0, 200, 0, 2.2, down=0)
with cell(5, 1): K.stair(6, .9, p=(0, 0, .9), under=.2, cheeks=(False, True)); 
with cell(0.5, 2): K.bridge(4.2, 1.2, 1.4, .9, p=(0, 1.4, 0), torn=(-.7, .8))
with cell(2.5, 2): K.bridge(3.0, 1.0, p=(0, 1.2, 0), arch=.7, rail='bars', thick=.3)
with cell(4, 2): 
    with K.node('raft', (0, .4, 0)): K.raft()
with cell(5, 2): 
    with K.node('raft2', (0, .5, 0)): K.raft(kind='wood')
with cell(0, 3): K.basin(rect(2.2, 1.8, r=.0), 0, .6, .9, name='a')
with cell(1, 3): K.basin(circ(1.0), 0, .6, .9, name='b'); K.statue(1.2, (0, -.3, 0))
with cell(2, 3): K.mass(rect(2, .3), 0, 1.8, 'wall').cornice(k=.6); K.lion(p=(0, 1.0, .15), fall=.9); K.banner(p=(.7, 1.7, .15), h=1.4, w=.4)
with cell(3, 3):
    for i, q in enumerate(('veiled', 'jar', 'headless')): K.statue(1.4, ((i - 1) * .85, 0, 0), q)
with cell(4, 3):
    for i, q in enumerate(('cypress', 'round', 'olive')): K.tree(1.8, q, ((i - 1) * .9, 0, 0))
with cell(5, 3): K.tree(2.2, 'palm'); K.vase(.8, (.9, 0, .4)); K.bush(p=(-.8, 0, .5), flowers=5)
with cell(0, 4): K.flag(2.2, turn=45); K.mass(rect(1.2, 1.2, .3, -.6), 0, 1.1, 'wall'); K.hanging(1.1, 1.0, (.3, 1.12, .02))
with cell(1, 4): K.mass(rect(2.2, .8, 0, -.8), 0, 2., 'wall', open=[door('front', 0, 0, .8, 1.5)]); K.awning(1.6, .9, p=(0, 1.9, -.4))
with cell(2, 4): K.mass(rect(2.0, .5, 0, -.8), 0, 2.4, 'wall'); K.balcony(1.5, .8, (0, 1.4, -.55)); K.buttress(2.0, .6, .5, (-1.1, 0, -.55))
with cell(3, 4): K.gantry(h=1.8, arm=.9); K.wheel(.5, p=(1.1, .5, .3))
with cell(4, 4):
    with K.node('lift', (0, .4, 0)): K.lift(top=2.6)
with cell(5, 4): K.wall(rect(2.2, .4), .1, 0, .1); K.mass(rect(1.9, .5), 0, 2.4, 'wall', open=[passage('front', 0, 0, 1.1, 1.9)]); K.portcullis(1.05, 1.9, (0, .3, 0))
with cell(1, 5): K.light_gate()
with cell(0, 5): m = K.mass(circ(1.2), 0, 2.6, 'wall'); K.swell(-60, 60, 1.0, 1.16, 1.75, .7); K.mass(pie(1.8, -61, 61, 1.1), .98, 1.2, 'trim', bottom=True); K.parapet(1.68, -58, 58, 1.2, h=.26); K.garden(1.2, 80, 170, 2.6, 1.2)
with cell(2, 5): K.mass(rect(2.2, .8, 0, -.8), 0, 2.9, 'honey', open=[opening('front', 0, .2, 1.1, 2.3, back='niche', depth=.6, inside=lambda k: k.veiled(1.9))])
with cell(4, 5): K.mass(rect(2.2, .5, 0, -.8), 0, 2.2, 'lilac'); K.oculus(.6, (0, 1.2, -.55))
with cell(3, 5):
    for i, k in enumerate(('key', 'wave', 'check', 'tooth', 'dots')):
        with K.at((0, 0, -.9 + i * .45)): m = K.mass(rect(5., .3), 0, .5 + (4 - i) * .4, 'wall', top='floor'); m.band(.08 + (4 - i) * .4, kind=k, h=.34, mat=('ink', 'ink2', 'ink3', 'ink', 'ink2')[i])
with cell(5, 5): K.wall(arc(1.2, -80, 80), .25, 0, 1.4, open=[passage(0, a, 0, .6, 1.1, frame=.06) for a in (-45, 0, 45)]); K.rubble([(0, 0, 0), (.3, 0, .5), (-.4, 0, .3)])
K.save('models/parts.glb')
