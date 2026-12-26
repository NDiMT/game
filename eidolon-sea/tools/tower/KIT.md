# kit.py: great buildings for the sea

A building is a plain Python description. `kit.py` makes its geometry, bakes its soft shade in both worlds and writes one `.glb`
(no textures) and a `.json` beside it. `shaders/tower.gdshader` and `tower_cut.gdshader` colour it: pale stone over the water,
alive and whole under it. `sample.py` is a whole tower, `parts.py` one of each part (`out/parts.jpg` shows them, stone above, alive below).

    python3.11 tools/tower/sample.py [quick]      # models/sample.glb + .json, about 30 s (quick: 10 s, coarser shade)
    python3.11 tools/tower/count.py models/x.glb  # faces by material and by node
    python3.11 tools/tower/kit.py palette         # after changing MATS: writes shaders/tower_pal.gdshaderinc

Same description, same file, to the byte. Needs numpy, embreex, and bpy's mathutils (all in python3.11 here).

## The smallest building

    from kit import *
    K = Kit()
    m = K.mass(rect(4, 4, r=.4), -8, 3, 'red', open=row(window, 'front', 3, 1.1, .8) + [door('right', 0, 0)])
    m.cornice().dentils(2.55).rail().string(0)
    with K.at((0, 3, 0)):
        K.mass(circ(1.2), 0, 3, 'saffron', open=[window('front', a, 1) for a in (0, 90, 180, 270)]).cornice(k=.8)
        K.dome(1.2, kind='onion', ribs=10, p=(0, 3, 0))
    K.mark('start', (1.6, 3, 1.6))
    K.save('models/mine.glb')

Metres; y up; the front is +z, the right +x; `p` is where a part stands (foot, middle), `turn` degrees about the up (0 faces +z, 90 +x).

## Frames, worlds, nodes

| call | what |
|---|---|
| `with K.at((x,y,z), turn=0, tip=0, roll=0, scale=1):` | all within is laid in this frame; they nest |
| `with K.mirror():` | mirrored left and right |
| `with K.on(foot, side, u, y, out=0):` or `m.on(side, u, y)` | a frame on a wall: x along it, z out of it |
| `with K.whole():` | drawn **only under the water** (what the ages took: the missing span, the dome, the flag's cloth) |
| `with K.ruin():` | drawn **only over the water** (the torn edge, the stump, the rag) |
| `with K.always():` | both (the default); use it inside a `whole` |
| `with K.toned(t):` | a breath lighter or deeper, -0.5 .. 0.5, so neighbouring masses part |
| `with K.node('lift', (x,y,z), turn=0, **props):` | **a thing that moves**: its own node in the glb, its origin at that place. props go to the json |
| `K.lamp(p, r=2.2, k=1, n=None)` | warm light baked on what stands about p (n: only out of that side) |
| `K.mark('door', (x,y,z), **props)` | a named place for the game, in the json |

A flag is decided **point by point in the shader** by the water at that point (the sea or a pool), so a dome half under the sea is half there.
Give a `whole` piece and its `ruin` partner the same place; `column(broken=)`, `bridge(torn=)`, `ragged`, `flag`, `banner`, `awning` do it by themselves.
Whole/ruin pieces go to the glb's second surface ("cut": it throws points away, and is drawn from both sides); keep them the smaller part of the building.
A flagged piece must not rest inside an unflagged one's face: leave 1 cm, or they flicker.
In a moving node, flags follow where the node is now.

## Outlines (`foot`)

`rect(w, d, x, z, r=0)` sides 'front' 'right' 'back' 'left', r rounds the corners. `circ(r)`, one side 'front', places on it in **degrees** (any, 225 or -135).
`ngon(n, r, turn=)`, `poly(pts)` seen from outside left to right, `arc(r, a0, a1)` an open part of a ring, `pie(r, a0, a1, r0)` a slice of a round floor.
`foot.grow(o)` further out, `foot.part(side, u0, u1)` a piece of one side as an open line (metres from its left end), `foot.hollow()` seen from within.

## Masses and walls

| call | options | faces |
|---|---|---|
| `K.mass(foot, y0, y1, mat, top='floor', open=[...])` | `bev=.045` the cut edge, `bottom=True` for what hangs in the air, `holes=[foot..]` in its top, `out=f(y)` a flaring foot, `grid=.5` coarser is lighter | 100-900 |
| `K.wall(foot, t, y0, y1, mat, top='trim', open=)` | a wall of thickness t inward of the line; `inner=` its inner material | |
| `K.ragged(foot, t, y0, y1, keep=.35, stone=.55, seed=)` | a wall whose top is gone over the sea | |
| `K.shaft(foot, y0, y1, floor=)` | the inside of a well | |
| `K.box(w, h, d, mat, p, bev=.03)` | bev 0: 12 faces | 12-44 |
| `K.lathe([(r,y),..], mat, r=round, m=20, ribs=)` | anything turned: cones, vases, corbelled feet | |
| `K.slab([(z,y),..], w, mat, p, turn)` | a flat shape w thick: brackets, gables | |
| `K.tube(pts, r, mat)`, `K.ball(r, mat, p)` | | |

A mass returns a handle that chains: `m.cornice(y=None, k=1)`, `.string(y)`, `.plinth()`, `.band(y, kind=, h=, mat=, ground=)`, `.dentils(y)`, `.rail(y=None, ...)`, `.crenels()`, `.on(side, u, y)`.
On any outline: `K.course(foot, y, CORNICE|STRING|PLINTH, k=, sides=[..])`, `K.band(foot, y, h=.42, kind='key'|'wave'|'check'|'tooth'|'dots')`, `K.dentils`,
`K.rail(foot, y, h=.62, kind='bars'|'turned'|'solid', inset=.12, sides=, ends=(a, b))` (h .62 is right for Ione's 1.36 m), `K.crenels(foot, y, w, h, t, gap)`. `sides=` picks sides by number.
Cornice 1000 faces round a 4 m square, string 450, key band 14 m 400, wave band 950, dentils 590, rail 125 a metre.

## Openings (given to `open=` of a mass or a wall)

`window(side, u, y, w=.55, h=1.1)`, `door(side, u, y, w=.95, h=2)`, `blind(...)` a shallow arch, `niche(..., what='statue'|'vase'|function)`,
`passage(...)` right through, `row(window, side, n, gap, y)`. u: metres from the side's middle, degrees on a round one; y: its foot.
All take `arch=True|False|'point'`, `depth`, `frame`, `out`, `sill`, `hood=True` (a small tiled roof), `key=True`, `leaf=None` (a door without its leaf), `back='dark'|'deep'|'glass'|None`.
`glass` is a dark window over the sea and golden light under it. Leave 10 cm between an opening's frame and the wall's edge or another opening.
A round wall begins and ends somewhere: the kit puts that line where no opening is, and says so if there is no such place.

## Parts

| call | options | faces |
|---|---|---|
| `K.dome(r, kind='dome'|'onion'|'low'|'cone'|'bell'|'bud', p=, ribs=0, mat='tile')` | low + mat 'roof': a flat terracotta cap | 1080 |
| `K.roof(w, d, h, p, kind='hip'|'gable'|'curve')`, `K.tent(w, h, p)`, `K.canopy(w, d, p)` | terracotta | 100-500 |
| `K.column(h, r, p, cap='plain'|'leaf'|'ion', broken=height)` | broken: a stump over the sea, whole under it | 634 |
| `K.arcade(n, w, h, p, turn)` | n arches on columns, returns length, height | 930 an arch |
| `K.rotunda(r, n, h, y=)` | a ring of arches; returns the height of its top for a dome | |
| `K.stair(n, w, rise=.2, run=.28, p, turn, down=, under=, cheeks=(True,True), arches=)` | from p up along -z; solid down to `down`, or flying, `under` thick | 60 a step |
| `K.stair_round(r, w, a0, a1, y0, y1, down=|under=)` | round a drum, either way | |
| `K.bridge(L, w, y, arch, thick, p, turn, torn=(x0, x1), rail='solid'|'bars'|None)` | along x; torn: between x0 and x1 it is only there under water | |
| `K.oculus(r, p, turn)`, `K.swell(a0, a1, y, r0, r1, h, mat)`, `K.parapet(r, a0, a1, y, h=.34)` | a great round window; the hollow round under a walk; the low plain wall at its edge | 330, , |
| `K.balcony(w, d, p)`, `K.bracket(out, h, w, p)`, `K.buttress(h, out, w, p)` | z out of the wall, p on the wall | 678, 40, 60 |
| `K.basin(foot, y, rim=.5, deep=1.2, name='a', level=)` | with its pool's surface as node `pool_a` | |
| `K.pool(name, foot, low, top, level)` | only the water, in a basin of your own | |
| `K.lion(r, p, fall=h)`, `K.fall(h, w, p)` | a spout (blue: it is worked), falling water | 664 |
| `K.statue(h, p, kind='veiled'|'jar'|'headless')`, `K.vase(h, p)` | | 1020, 814 |
| `K.veiled(h, p)` | the great veiled woman for a niche (`veiled.npz`, made by `veiled.py` from the game's own `props/observer_veiled.glb`; `veiled_parts.py` parts her into veil, robe, skin: `koreveil`, `korerobe`, `koreskin`) | 3000 |
| `K.garden(r, a0, a1, y, drop)` | a garden falling over a round edge | |
| `K.tree(h, 'cypress'|'round'|'olive'|'palm', p)`, `K.bush(...)`, `K.hanging(w, drop, p)` | in pots; hanging: p at the edge's top, z out | 620-910 |
| `K.flag(h, w, d, p, turn)`, `K.banner(w, h, p)`, `K.awning(w, d, p=)`, `K.curtain(w, h, p)` | bright and moving under the water, grey rags over it | |
| `K.light_gate(w, h, p, four=False)` | the shining gate, its light baked about it; four: open to every side | 2930 |
| `K.finial(h, p)`, `K.rubble([(x,y,z)..])` | | |
| `K.plate(w, d, thick, round_=False)` | the floor of whatever moves, at y 0: a pale deck in a broad blue lip, a blue ring where one stands | 700 |
| `K.raft(w, d, kind='plate'|'wood')` | its deck at y 0 | 700, 2000 |
| `K.lift(w, d, top=, arm=0)` | a plate on two rods from a yoke, floor at y 0, one chain up; not drawn over `top` (the wheel) wherever it hangs | 1080 + chain |
| `K.chain(y0, y1, p, top=, bead=1)`, `K.wheel(r, w, p, spokes=6)`, `K.gantry(w, h, arm)` | one line, a bead a metre; an axle along x. The game turns a wheel about the `axis` of its node, by its `r` | 24 a metre, 490, 700 |
| `K.portcullis(w, h, p)` | foot at p | 500 |

Materials: `wall red saffron coral` (over the sea all the great tower's stone, whose colour goes with the height: `fade`), `honey rose lilac` (stones of their own, for parts beside it), `tank tankdeep tankrim` (what keeps the sea),
`marble floor trim deep niche white`, `roof rail pot` terracotta in both worlds, `way` (the opening of a door one can go in at), `tile tile2 ink ink2 ink3`, **`move` and `chain`: the one blue, only for what moves or can be worked**,
`wood wood2 bronze gold chain`, `glass dark leafdoor light`, `cloth cloth2 cloth3`, `leaf leaf2 flower`, `water`. Colours: `MATS` in kit.py (its number beside the stone's colour: -1 the tower's stone by height, 0 a tint in the light, 1 a colour of its own).

## A moving node

    with K.node('raft', (2, -3.2, 1), kind='float', top=2.0): K.raft()

The game finds a `MeshInstance3D` named `raft`, moves its `position`; its place at rest and its props are in the json: `nodes.raft.at`, `.kind`, `.top`.
Its shade is baked where it stands, with the building about it but not the other way round: a mover leaves no shadow behind when it goes. Build it where it is most seen.

## The files

glb: node `building`, one node a mover, `pool_<name>` for each pool; every mesh has up to two surfaces, material names `solid` and `cut`.
Points: COLOR r = material + 64 x flag, g = shade over the sea, b = shade alive, a = tone (to 0.6) or the gate's light (from there), for cloth and leaves their sway; UV only for windows, the gate, chains, pools.
json: `nodes {name: {at, ..props}}`, `pools [{name, box [x0,z0,x1,z1], low, top, level, round}]`, `marks {name: {at, ..props}}`.
`K.save(path, thin=.07, least=.11, rays=96, rounds=3)`: fewer `rounds` (0-3) or a larger `least` for fewer faces. Faces that lie buried are dropped: masses may stand in one another.

## In the game

As `live/sample_level.gd` (the shortest whole example; the game's own `tower.gd` does the same): surface `solid` gets `tower.gdshader`, `cut` gets `tower_cut.gdshader`, `pool_*` get `pool.gdshader` (priority 1).

| uniform | |
|---|---|
| `pool_box[4]`, `pool_y` | boxes x0,z0,x1,z1; the water's height in each, -99 none. Move the `pool_*` node to the same height |
| `pool_lo`, `pool_hi`, `pool_round` | its floor, the height up to which it counts, 1 if round. **Two pools one over the other need lo and hi** |
| `lit` | the gate's light, 0..1 |
| `follow` | 1: the light goes round with the eye, every side as well lit; 0: it stays in the world |
| `foot` | Ione's soft shade: x, y, z, size |
| `axis` | middle x, z of the building for the water running down, lines round, how much (0: none, cheaper) |
| `fade` | x, y: from where to where the great tower's stone goes from its foot's rose sand by cream to its top's lilac white |

`sea now mv wet_y run noise_t flow ex ev` come from common/wet as for every other shader. `pool.gdshader`: `stir` 0..1 widens its white hem while its water moves; UV.x is the distance to the rim; it reads the depth picture, as the sea does.
The foam: `python3.11 tools/shore.py models/x.glb tex/shore_x.png <lowest> <highest>` (python3.11, then `--import`), after every change of outline. It draws the node
`building` alone and leaves out what is `ruin`; what moves has its foam from the sea shader's `raft` places (`_more` in sample_level.gd).

## Looking at it

`./tshot.sh out.jpg look.json [WxH] [columns]` alone, 1 s a still (`MODEL=parts`); `./lshot.sh out.jpg look.json [WxH] [columns] [scene]` in the game's own sea (`live/`).
look.json: `[{"n":"a","sea":3,"deg":90,"cy":8,"size":26,"wet":5}]` (tshot: `ty` for the bearing); wet over sea: the stone the sea has just left.

## What makes it good

- One clear silhouette first: a wide foot, a middle set back, one tall slim thing off the middle, a crown. Look at it at 200 px wide.
- Big plain faces first; one idea a side (a blind arcade, a great niche, a round window, a garden), small things only at the doors. No two storeys alike, each living colour once.
- What moves is blue and nothing else is: at 270 px wide one must see at once what goes with the sea. `K.use = {name: bits}` before the nodes are made (and `K._set(used=bits)` for what stands still) lets the blue of a thing sleep in the puzzles it is not for.
- Turn it: a stair, a door or a balcony on every side. What is alive must differ from what is ruined in outline too, not only in colour.
- Under 150k faces: rails and stairs cost most (`count.py`); `grid=.7` on what is always deep under.
