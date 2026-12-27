# The dark look: "The Drowned Nave"
A 24 second proof of a second look for the game: full colour, 3D in crisp pixels, light that makes the air visible, grave monsters. It stands beside the old look and touches nothing of it. Everything is in this folder; only `core/files.gd` and `project.godot` are used from outside.

## See it
- A picture: `tools/shot.sh dark/proof.tscn 1264x584 out=/tmp/a.png t=5.2,11.5,23 cols=1 zoom=3 info=1` (`t` seconds; `info=1` prints draws and triangles)
- The web page: `node dark/tools/web.mjs /tmp/nave`, then serve that folder, or `node dark/tools/shot.mjs /tmp/nave out.png 844x390@2 "start=6.4" 3`
- One figure alone: `dark/beasts/stage.sh out=... set="hound:wind:0.6:0"`, `dark/arms/shot.sh out=... set="hollow:walk:0.4:20:2"`
- All figures side by side in the nave: `dark/beasts/family.sh out=/x.png dists=2.5,6,12 set="hound:wind:.9:bite,hero-knight:rest:1"`; does every kind hold together: `dark/beasts/family.sh check=1` (see `family.gd`)

This file tells of that film. The game is drawn finer now (no hard texels, no steps of light): that is written in `ARCHITECTURE.md`, "The dark look"; numbers below are those of the film.

It is a film played by the engine, not a level: camera and blows are written down in `proof.gd`. Nothing listens to the player yet.

## How it works
1. **The world is drawn small**, about 632 x 292, and blown up by a whole number. Every surface reads its texture at the middle of a texel that lies on the thing itself, so the pixels stick to stone and skin and do not swim (`surface.gdshaderinc`: `dark_texel`, `d_level`).
2. **Light is ours, not the engine's** (`light.gd`): up to 12 lamps, a moon and its shadows sit in one small texture; the four nearest lamps that ask cast shadows into a 1024 picture made of simple boxes and capsules, drawn anew every third frame. Light falls in steps, per texel.
3. **The great window** is a picture made by code (`nave/build.gd glass()`). Moonlight, the shafts in the air and the mirror of the floor all look through the same picture, so the colours on the flagstones move with the window.
4. **Air** (`air.gdshader`): shafts, haze round the lamps, wet floor that mirrors, a light edge on what stands before the dark. Then glow at quarter size, then one ramp of 78 colours (`tools/ramp.py` -> `tex/ramp_nave.png.bin`). A new place = a new ramp.
5. **Bodies** are baked from distance formulas in `*/sdf/*.glsl` to small meshes (`bake/bake.mjs`), each with a coarse twin for far away. Poses are code (`set_state(name, k)`).

## The contract
- A solid thing includes `surface.gdshaderinc` as its head shows, gives a material number (0 stone ... 14 eye light), and hands the result to `ALBEDO` as it is.
- `Light.begin()` once, before the first such material. Lamps: `lamp(place, colour, strength, reach, shadow)`, `move`, `power`, `remove`. Shadows: `solid(boxes)` once, `bodies = [[from, to, radius]]` every frame. A window: `glass(rect, z, picture)`.
- `look.gd` has the calls of `core/look.gd`; figures have the calls of `art/monsters/base.gd` plus `capsules()` for shadows; the hands have `setup move act show_hands tip`.
- No `class_name`, no `.import`, no engine lights. Textures are `.png.bin`, meshes `.json`.
- Colour rule: warm where fire reaches, cold elsewhere, and the strong colours (ruby, blue, blood) only in the window, the banners and wounds. Iron and leather on monsters stay grey so that they read.

## What it costs
| | measured | wished |
|---|---|---|
| triangles in the picture | 108 to 139 thousand | under 120 |
| draws | 36 to 50 | under 120 |
| full-screen passes at art size | 2, and 2 at a quarter | 3 |
| lamps / with shadows | up to 12 / 4 | 12 |
| files on the web page | about 2.7 MB before compression | |

The triangles are over the wish while a corpse, the hound and the near statues share the picture. The hands alone are 26 thousand; a leaner glove and shield is the first place to save. **It has only been run on a software renderer. Frames per second on a real phone are not known and must be measured before anybody decides.** If it is slow: fewer steps in the shafts first, then two shadow lamps instead of four, then a smaller picture.

## Moving the whole game
This is being done: `look=dark` draws the whole game (see "The dark look" in `ARCHITECTURE.md`). The table below is the estimate from before.

Rules, network, input and bots stay as they are; the pictures change. Sizes: S = days, M = one to two weeks, L = more, for one person who knows the code. These are estimates, not measurements.

| part | what | size |
|---|---|---|
| Measure first | the proof on three real phones, old and new | S |
| Frame | `look.gd` behind a switch, `world/view.gd` feeding `Light`, hit flash, pain and fade | S to M |
| Rooms | `world/shell.gd` builds from tiles; needs piers, vaults, floors in the new material, shadow boxes from the room's grid, and a ramp and window per kind of place | L |
| Things | doors, chests, spikes, signs, loot, merchant (`art/prop*.gd`, `signs`, `dress`) | M |
| Monsters | nine kinds and IT. In this proof the Hollow, the hound and the executioner exist; the slime, bats, imp, clerk, watcher, boulder need graver designs, not new paint | L |
| Heroes | three classes seen by friends and three pairs of hands with all weapons; this proof has only the knight's hands, sword and shield | L |
| Spells and warnings | shots, zones and warning marks on the floor must stay readable on a coloured floor | M |
| Interface | hud, menu and cards in the same ramp | M |
| Tests | the sheets and `tools/check.sh` for both looks until the old one goes | S |

Order that keeps the game playable: measure, frame, one room with one monster and the knight, then decide, then rooms, monsters, heroes, the rest. **Main risks:** speed on old phones; two looks to maintain in between; warnings that drown in detail. Eight monsters at once have not been tried: at 5 to 12 thousand triangles each they need the coarse twin nearly always.

Folders beside the ones named here (heroes, king, more beasts) belong to later work and are not part of this proof or its numbers.

Credits of the photographs behind some textures: `CREDITS.md`.
