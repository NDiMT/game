"""sample.py : a tower with everything of the kit in it once (models/sample.glb): python3.11 tools/tower/sample.py [quick]"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from kit import *
K = Kit(); Q = 'quick' in sys.argv
# ---- the great foot in the sea, y -10.5 .. 2: a rounded square, flaring below; tall blind arches on every side
flare = lambda y: .9 * np.clip((-4.5 - np.asarray(y, float)) / 5.5, 0, 1) ** 2
base = rect(7.2, 7.2, -.6, -.6, r=1.7); big = dict(w=1.05, h=4.6, back='saffron', depth=.22, frame=.10)
op = [blind('right', u, -6.2, **big) for u in (-1.32, 0, 1.32)] + [window('right', u, -1.0, .42, .95, frame=.07) for u in (-1.32, 0, 1.32)] + [blind('back', u, -6.2, .9, 4.9, back='saffron', depth=.22) for u in (-.82, .82)] + [window('back', u, -1.0, .42, .95, frame=.07) for u in (-.82, .82)] + [window('left', 1.45, y, .42, .95, frame=.07) for y in (-1.0, -4.6)]
B = K.mass(base, -10.5, 2, 'red', open=op, out=flare, grid=.7); B.cornice(k=1.1).dentils(1.56, gap=.30); B.band(1.0, kind='key', h=.40, ground='trim'); B.string(.72); B.string(-1.30)
for u in (-1.64, 0, 1.64):
    with K.on(base, 'back', u, -10.5): K.buttress(9.6, .72, .52, mat='red', steps_=2)
# ---- the landing at the sea, and the stair up along the front, over arches
with K.at((1.75, 0, 3.6)):
    L = K.mass(rect(2.3, 1.7), -10.5, -2, 'coral', open=[door('front', 0, -5.0, 1.05, 2.1), window('right', 0, -4, .4, .8)], grid=.8); L.cornice(k=.8); L.rail(sides=['right'], h=.55)
    with K.on(rect(2.3, 1.7), 'front', 0, -2.62): K.awning(1.7, .8, .3)
    K.vase(.85, (.80, -2, .45)); K.mark('start', (-.1, -2, .1))
K.stair(20, 1.05, .2, .245, p=(.62, -2, 3.52), turn=90, down=8.5, cheeks=(True, False), side='coral', arches=[(1.0, 4.6, 1.05, 3.3), (2.5, 4.6, 1.05, 4.5), (4.0, 4.6, 1.05, 5.7)])
# ---- the first terrace, y 2
B.rail(2, sides=['right', 1, 3, 'back', 5, 7], inset=.16); K.rail(base.part('left', 0, .62), 2, inset=.16); K.rail(base.part('left', 3.02, 3.8), 2, inset=.16); K.rail(Foot([Flat((-2.0, 3.0), (1.3, 3.0))], False), 2, inset=.16)
K.basin(rect(1.35, 1.9, 1.62, -.95), 2, .5, 1.3, name='court', level=2.36); K.mark('court', (.9, 2, 1.7))
K.tree(2.2, 'cypress', (2.3, 2, -2.35)); K.tree(1.7, 'olive', (-1.25, 2, 2.2)); K.tree(2.0, 'cypress', (-3.75, 2, .2))
with K.on(base, 'right', 1.0, 2.0, .16): K.hanging(1.9, 1.7)
with K.on(base, 5, 0, 2.0, .16): K.hanging(1.4, 1.4)
with K.at((1.75, 2, 1.75), 45):                                                 # a small round kiosk: over the sea four broken columns, under it whole, with its dome
    K.mass(circ(.95), -.02, .16, 'marble', bev=.03, grid=.4)
    for i, hh in enumerate((1.5, .75, 1.15, .5)): K.column(2.0, .10, (.68 * np.sin(np.radians(45 + 90 * i)), .16, .68 * np.cos(np.radians(45 + 90 * i))), broken=hh)
    with K.whole(): K.mass(circ(.86), 2.14, 2.36, 'trim', bottom=True); K.dome(.76, .72, 'dome', ribs=8, p=(0, 2.34, 0))
    K.statue(1.0, (0, .16, 0), 'veiled')
# ---- the shaft at the left, a raft in it that comes up level with the terrace; the arcade at the back
W = rect(2.34, 2.34, -5.28, -.82); w = K.wall(W, .24, -10.5, 2, 'coral', top='floor', open=[passage(s_, 0, y, .95, 2.5, frame=.10) for s_, ys in (('left', (-8.6, -5.0, -1.4)), ('front', (-3.2,)), ('back', (-3.2,))) for y in ys], inner='saffron')
K.course(W, 1.73, CORNICE, k=1., sides=['front', 'back', 'left'])
K.rail(W, 2, .6, sides=['front', 'back', 'left'], inset=.12)
with K.node('raft', (-5.28, -3.2, -.82), kind='float'): K.raft(1.72, 1.72)
K.arcade(3, 1.2, 2.1, .36, .12, (-.5, 2, -3.72), top=.40, mat='marble')
# ---- the great body, y 2 .. 9
body = rect(3.7, 3.7, -1, -1)
M = K.mass(body, 2, 9, 'saffron', open=[door('front', -.62, 2, 1.15, 2.4, leaf=None, back='dark', hood=True, depth=.7), window('front', 1.05, 5.75, .5, 1.1), window('front', 1.05, 3.0, .5, 1.1), window('front', -1.25, 5.75, .5, 1.1),
    niche('right', 1.05, 5.3, .85, 1.75, 'statue'), door('right', -.70, 5.2, .8, 1.75), window('back', -.9, 3.0, .45, .9), window('back', 1.2, 5.0, .45, .9), window('left', -1.0, 6.2, .45, 1.0), window('left', .3, 6.2, .45, 1.0), window('left', 1.2, 3.1, .45, .9)], grid=.6)
M.plinth(k=.9); M.string(4.85); M.band(7.62, kind='wave', mat='ink2', ground='trim', h=.40); M.string(7.40)
with K.node('portcullis', (-1.62, 3.0, .60), kind='gate'): K.portcullis(1.13, 2.2)
with K.on(body, 'right', -.70, 5.2): K.balcony(1.5, .75)
with K.on(body, 'right', .0, 3.5): K.lion(.25, fall=1.05)
with K.on(body, 'front', -.12, 7.3): K.banner(.55, 2.2)
# the stair round it: up its left side, along its back
K.stair(16, .95, .22, .25, p=(-3.32, 2, 1.5), turn=0, down=0, cheeks=(True, False), side='saffron', arches=[(3.35, 0, .9, 2.2)])
C = K.mass(rect(1.22, 1.15, -3.37, -3.05), 2, 5.52, 'saffron', open=[blind('left', 0, 2.3, .6, 2.2, frame=.07), blind('back', 0, 2.3, .6, 2.2, frame=.07)]); C.cornice(k=.6); C.rail(sides=['back', 'left'], h=.55)
K.stair(16, .95, .2175, .25, p=(-2.86, 5.52, -3.34), turn=-90, under=.55, cheeks=(True, False), side='saffron')
for i, x in enumerate((-1.9, -.7, .5)):
    with K.at((x, 6.2 + i * 1.04, -2.86), 180): K.bracket(.85, .8, .22)
# ---- the second terrace, y 9, standing out on corbels
T2 = rect(4.6, 4.6, -1, -1); m = K.mass(T2, 8.62, 9, 'trim', bottom=True); m.string(8.62, k=.9)
for s in ('front', 'right', 'left'):
    for u in np.linspace(-1.75, 1.75, 6):
        with K.on(body, s, u, 8.63): K.bracket(.42, .5, .16)
m.rail(9, sides=['front', 'right', 'left'], inset=.13)
for i, (x, z) in enumerate(((-3.2, 1.2), (1.2, 1.2))):                            # two small round turrets hung on its corners; the first has lost its head
    with K.at((x, 0, z)):
        K.lathe([(0, 7.2), (.10, 7.25), (.50, 8.3), (.64, 8.5)], 'trim', .05, 18); f = circ(.62); hh = (10.7, 10.7)[i]
        if i == 0:
            K.mass(f, 8.5, 9.6, 'red', grid=.4).string(9.3, k=.7); K.ragged(f, .14, 9.6, 10.75, .15, .48, mat='red')
        else: K.mass(f, 8.5, 10.7, 'red', open=[window('front', a, 9.3, .34, .85, frame=.06, sill=False) for a in (0, 90, -90, 180)], grid=.4).cornice(k=.6)
        with (K.whole() if i == 0 else K.always()): K.dome(.60, kind='onion', p=(0, 10.7, 0), ribs=9)
K.tree(1.5, 'round', (.75, 9, -2.75))
# ---- the slim turret at the right, from the sea to its belvedere and its great onion
with K.at((3.75, 0, -3.15)):
    S = K.mass(circ(1.0), -10.5, 12, 'wall', out=lambda y: .5 * np.clip((-4.5 - np.asarray(y, float)) / 6, 0, 1) ** 2, open=[window('front', a, y, .36, .9) for y, a in ((-3, 45), (.2, 100), (3.4, 60), (6.6, 40), (6.6, 200), (3.4, 180), (9.4, 45), (9.4, 225), (9.4, 135))], grid=.6)
    for y in (-1.3, 2.0, 5.4, 8.6): S.string(y, k=.9)
    for y in (2.13, 5.53): S.band(y, kind='check', mat='ink2', h=.42)
    S.band(10.9, kind='tooth', mat='ink', ground='saffron', h=.34); K.course(circ(1.0), 11.71, CORNICE, k=1.1); K.mass(circ(1.25), 11.78, 12, 'trim', bev=.03)
    t = K.rotunda(1.08, 6, 1.55, .26, .085, .30, 12, turn=-66 + 30); K.dome(1.08, kind='onion', ribs=12, p=(0, t, 0))
# ---- the upper drum, y 9 .. 16, its stair winding round it; at 12 a broken bridge to the slim turret
R, WW = 1.42, .84
with K.at((-1, 0, -1)):
    U = K.mass(circ(R), 9, 16, 'red', open=[window('front', a, y, .4, 1.0) for y, a in ((13.2, 45), (10.6, 160), (13.6, -60), (13.6, 200))] + [door('front', 20, 9, .85, 1.9)], grid=.5); U.band(15.1, kind='key', h=.36, mat='ink', ground='trim'); U.string(14.88, k=.8)
    A = 114; K.stair_round(R, WW, -55, A - 24, 9, 12, under=.42, side='trim', rise=.21); K.mass(pie(R + WW + .02, A - 24, A + 27, R - .1), 11.58, 12, 'trim', bottom=True, bev=.03); K.stair_round(R, WW, A + 24, A + 214, 12, 16, under=.42, side='trim', rise=.21)
    for a in (A - 16, A, A + 16):
        with K.at(((R - .02) * np.sin(np.radians(a)), 11.6, (R - .02) * np.cos(np.radians(a))), a): K.bracket(.7, .7, .2)
    with K.at((0, 12, 0), A - 90): K.bridge(1.86, 1.0, arch=.66, thick=.3, p=(2.24 + .92, 0, 0), torn=(-.42, .52))
    # ---- the crown, y 16: open where the stair comes up
    E = A + 214 - 360; crown = pie(2.3, E, E + 268, 1.0); P = K.mass(crown, 15.7, 16, 'trim', bottom=True); P.string(15.72, k=.8, sides=[0]); K.rail(arc(2.3, E, E + 268), 16, .55, inset=.12, ends=(.1, .1)); K.rail(arc(R, E - 88, E - 4), 16, .5, inset=.05)
    for a in range(int(E) + 12, int(E) + 262, 41):
        with K.at(((R - .02) * np.sin(np.radians(a)), 15.71, (R - .02) * np.cos(np.radians(a))), a): K.bracket(.74, .80, .2)
    with K.at((0, 16, 0), 45): K.light_gate(1.0, 2.3, four=True, pier=.28, steps_=2, r=1.12); K.mark('gate', (0, .26, 1.0))
    for a in (0, 90, 180): K.tree(1.25, 'cypress', (1.86 * np.sin(np.radians(a)), 16, 1.86 * np.cos(np.radians(a))))
    K.flag(3.0, 1.4, .55, (-1.55, 16, 1.55), 0)
# ---- the lift at the left, over the sea; the raft at the landing
with K.at((-3.0, 2, 2.2), -45):
    K.gantry(h=2.3, arm=1.5)
    with K.node('lift', (0, -3.2, 1.92), kind='lift'): K.lift(1.5, 1.4, top=5.75)
with K.node('raft2', (1.75, -4.9, 5.5), kind='float'): K.raft(1.7, 1.5, 'wood')
K.rubble([(.6, 2, 2.4), (.8, 9, -.3), (2.6, 2, .7)])
K.save('models/sample.glb', **(dict(rays=40, rounds=1) if Q else {}))
