# LOOK: how MIND THE GULP is drawn (CLOSE, 2 January 2027). One look, this folder. `./run.sh 1266x585 shot=/x.png [at=1.22 cam=close|move|free night=1]`, `strip=/x.png`
Base: PEN (clean flat colour, faces, one red engine). From INK: the painted smoke, fire, star and ring (shade/puff), the washed sky with the dark turning in it, the Gulp as weather. New: whole bodies, half the triangles, land with a horizon.

## Ten rules
1. **One loud thing at a time.** Loudest: the blow and its star. Then the crew and the foes. Then the train. The land is large, calm, two tones. If a picture is noisy, take lines out of the land.
2. **Flat colour in three steps**: shade, light, full sun. Edges torn by a brush, never blurred. The shade is a colour (violet by day, blue by night), never the same paint darker.
3. **Hatching lies only in the shade**, along the form, and it is little. None on the lit side, none on faces, half as much on crew and foes (`hatch .5`).
4. **Faces stay light**: crew `lift .45`, foes `.2`, things `0`. Eyes are kind 2 (never in shade), as large as a fist: eye and pupil must read at 844x390.
5. **The line lives**: thin towards the sun, thick away from it, redrawn 6 times a second (`g_hand`).
6. **Smoke and bangs change 12 times a second, bodies move smoothly.** A bang: star .16 s, fire in nine lumps to .5 s, then the same lumps as brown smoke to .95 s, ring, pieces with the foe's own colours, hat last.
7. **Wonky on purpose**: nothing is square, parallel or the same twice. Head a third of the body, hands big, legs short. One silly thing on each (hat, glasses, fork, bow tie).
8. **Silhouette first**: fill it black; if one cannot name it, change it. Every foe has a shape AND a colour no other has.
9. **Colours with a job**: red = ours (engine, shells, gun foot). Brass and cream = may be touched. Teal = guns. Orange with yellow = Bumpkin. Poison green = Burr. Violet = the Gulp, nobody else. A sign of danger is red AND moves.
10. Ink is violet black (`g_ink`), never #000. White is cream. No outline on grass, far trees' insides, smoke of the land, coins' shine.

## Colours
| hour (Haywire Fields) | light | shade | haze near sun / far | sky, bottom to top | smoke | the Gulp |
|---|---|---|---|---|---|---|
| golden | 1.08 .99 .80 | .56 .48 .78 | 1 .80 .62 / .58 .42 .68 | ffe49a ffc877 fb9d6e e2738a | ffe9cc | 4f3080 |
| evening (boss) | 1.06 .84 .70 | .44 .36 .72 | 1 .62 .50 / .46 .30 .62 | ffd08a fb9168 dd5f7c 7c4a92 | fbd2b4 | 462a7a |
| night, in the Gulp | .50 .67 .99 | .27 .32 .66 | .27 .45 .66 / .19 .17 .42 | 62a6bd 4583ab 3c5f9c 37427f | 9fb4e0 | 37308a |

Ground (toon uniforms): green b3bf5c, mown cccc6e, clover 85ab5c, bed c29180, gold f2ba47. Train: red e5402b, navy 2b2a55, teal 2a9d94, brass f4b52e, cream fff2d0, planks d98a48.
Under cold light warm paint keeps its warmth (`cold` in toon.gdshader), or the pumpkins go to mud. At night lamps make warm pools; the crew must stand in one.
| later regions | ground | wall behind | far | light / shade |
|---|---|---|---|---|
| Cold Shoulder | snow e9eef8, blue c3d2ee | dark firs 2f5a63, orange windows | violet peaks | .98 .97 1.0 / .46 .52 .86 |
| Lastly-on-Sea | sand ecd6a6, wet c9a58a | pier, striped huts | flat teal sea, pink fog | 1.0 .95 .90 / .48 .46 .74 |
Evening, Cold Shoulder and Lastly are chosen on paper, not yet rendered: whoever builds them looks first.

## Modelling (make/lib.py, numpy; `python3 train.py | folk.py | land.py`)
- Big plain bodies, 5 to 14 corners (`q_()` gives the number from the radius), facets may be seen. Detail is **drawn on** (`stroke`, `dot`, `draw`), not built.
- Whole bodies: everybody turns. Only the luncher and the land lack far faces.
- Limbs are `hose(a, b, knee)`: no skeleton, the shader bends them between bones (up to 24). Poses are set in code: strong, held, quick change.
- Vertex: UV2.x = kind (0 paint 1 metal 2 glow 3 ink 4 smoke 6 ground), UV2.y = how much in the dark, alpha of ink = width / 2, CUSTOM0 = bones. Ends in .bin.
- Crew 1.42 times their mesh, foes as tall as crew or double, guns 1.2. Nothing on deck higher than a shoulder except the chimney; what stands at the near edge hides nobody.
- Examples: `engine larder hatstand gun helper` | crew `oona pim gaskell` | foes `bumpkin burst burr luncher` | `rock tree corn hay pole barn hill`. Posing them: scene.gd.

## The line
- **Inverted hull, baked into the mesh, pushed out on the glass by the shader.** Not from the picture, because: (a) the line must swell, be missing, have its own colour: a hull knows its body, a filter only knows edges; (b) MSAA smooths it; (c) a filter needs depth and a second full screen pass read back, the dearest thing on a phone that draws in tiles, and lines would crawl on far corn. Cost: hull and strokes are about 45% of all triangles, no extra draw call, no extra program.
- Points on a 390 high phone, for `ink=1`: from .9 (sunny side) to 4 (shaded side) at 18 m, 1 to 5 at 9 m, half of the 18 m line at 40 m and never less. Formula in toon.gdshader.
- `ink`: crew and foes 1.2 to 1.4 on the outside, 0.8 inside (fingers, straps); train 1 to 1.3; land .8; front corn only its cobs, grass and far fields none. Smaller than .15 m: no hull, a drawn dot.

## Land and camera
The camera looks down 40 degrees (core/eye.gd, was 47). Behind z = -7.5 the land rolls down by .05 (z + 7.5)^2 (`g_roll`), only for the eye: so there is a horizon with sky, barn and hills in every picture of the game, and no rule changes. Ground is one sheet; its paint runs with `g_dist`.
Foes on the far side lie in front of the corn wall (z -9.9): nothing higher than .5 m may stand between z -9 and the deck.

## Budget (measured here; nobody had a real phone)
| | kit, 1 moment | goal in the game |
|---|---|---|
| triangles, eye / sun's picture | 65 k / 29 k | 60 k / 20 k |
| draws, both together | 58 | 90 |
| own programs | toon, cast, puff, sky | + ground signs, coins: at most 8 |
| posing all | .48 ms, worst .93 (this machine) | 2 ms |
| meshes | 2.9 MB raw, about 340 KB packed with both brushes | 600 KB |
In Chromium with software WebGL2 it starts and looks the same, no shader error. Too much still: luncher 7.5 k (one at a time, never with four players), crew 3.6 to 4.1 k each. A second, plainer mesh for tier low: crew 2 k, hull only on the silhouette.
toon reads 2 brush places (5 on the ground) and 4 shadow places a pixel. If a phone is slow: 1. 3D at 600 wide, 2. no hatching (`hatch 0`), 3. sun's picture every second frame.

## Into the game
Keep `picture.draw / put / see / stats`. `material("thing")` = toon, "land" and "ground" = toon with kind 6, "puff" = puff, "spark" and "bits" = kit `bang*` and puff kinds 1 to 3. Colours pass as painted: no tone curve behind. `core/mesh.gd` learns the layout of `kit.gd mesh()`.

## Weak
Oona (white and blue) still gets lost in front of the luncher's teal and pink. Pim's hands are one pink lump. Trees are plain. Night is a blue evening more than a night. Meshes of boss, Mr Tipple and five foes do not exist.
