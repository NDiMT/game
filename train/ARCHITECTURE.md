# MIND THE GULP: how it is built (FRAME)
Godot 4.8, gl_compatibility, GDScript, no editor, no class_name. Exact calls of every part as they stand now: `tools/calls.sh [part ...]`. The head of each file says what it is for; this page says how they fit.

## Space
Metres, y up. The train lies still along x, **nose at +x**; side `l` = -z (far, top of the picture), `r` = +z (near). Deck at y 1.2, half width 1.9; ground y 0. Angles: 0 = +x, PI/2 = +z. What belongs to a place of the line stands at `x = its metre - game.dist`. The camera never turns (core/eye.gd: pitch 40, looks from +z), so backs of scenery need not exist; **crew, foes and guns do turn**.

## A frame (core/game.gd tick)
link.poll, input.poll | host: host.tick, foes.think; guest: reads the host's state | me.tick | foes.pose, shells.tick, crew.pose, train.pose, land.tick, fx.tick, eye.tick, picture.flush | face.tick, sound.tick. Every pose gets `dt` already slowed by `game.stop(s)` (the short stop on a hit); in co-op the host's world does not stop, only the eyes.

## Who decides what
| thing | who | how the others get it |
|---|---|---|
| body, what I hold, whether I am hit | each player himself (play/me.gd) | `me.pack()`, 20 times a second |
| train, run, stops, waves (S, play/state.gd) | host (play/host.gd, play/run.gd) | `S.pack()` whole in every message |
| foes | host (`foes.think`) | `foes.pack()` / `see()` |
| a shot and what it hits | who fires (play/shells.gd), at once | `say("shot")`, `ask("hits")` |
| a fork/egg that comes down | host throws, each asks only for himself | `say("throw")`, `game.landed` |
My hands on the train: `game.ask(verb, args)` runs `S.apply` at once here, goes reliably to the host, and is replayed over his state until he has heard it; if somebody was quicker, `me.refused` gives back what was in my hands. New verb: add it in `S.apply` (both sides) and, if the host has more to do, in `host.heard`. Host gone: `host.took_over()` on the next one; nothing that matters may live only in host.gd.

## For the builders: replace the folder, keep the calls
All get `game` in `setup(g)`: `game.S`, `game.deck` (where things are), `game.players`, `game.foes.all`, `game.pic`, `game.data`. `game.pic` is null with blank=1: then draw nothing.

**CREW** `crew/crew.gd`: `setup(g: Node)`, `prepare() -> bool` (true when done; called until then under the title), `pose(dt: float)` draws everybody in `game.players`, `colours(who: String) -> Array`.
 player p: `who p yaw speed act actn act_t held hearts off safe gun at aim name seat`. `actn` changes when an act begins anew. Acts: data/ids.json `acts`. On the title the four stand on the platform (`act` "wave" = the chosen one).
**FOES** `foes/looks.gd`: `setup(g)`, `prepare() -> bool`, `foe(f: Object, v: Vector3, dt: float)`, `throw_(q: Dictionary)`, `colours(no: int) -> Array` (pieces it bursts into).
 f: `at() act t aim size side flash sq run gold boss part soft hp life has(state) shut()`. Act "wind" is the sign before a blow, always; the red ring on the deck is drawn by fx from `foes.marks()`.
**TRAIN** `train/train.gd`: `setup(g)`, `prepare() -> bool`, `pose(dt)`, `kick(i: int, k: float)` gun i has fired, `loaded(i: int)`, `hit(p: Vector3)`, `angle(i: int) -> float`, `gun(i: int, x: Transform3D, a: float)` (also the carried one), `ammo_mesh(n: int) -> ArrayMesh`, `spare_kick`.
**LAND** `land/land.gd`: `setup(g)`, `prepare() -> bool`, `tick(dt)`, `tunnel` 0..1, `bend`. Features: `S.feat` [which, from m, to m, side].
**EFFECTS** `fx/fx.gd`: `bits puff flash streak` (born once, the shader does the rest), `muzzle(p, d, ammo, wide)`, `hit(p, d, c, harm, bull)`, `kill(p, d, no, size, how)`, `shell(q, dt)`, `swipe(p, yaw, reach)`, `batted(p, d)`, `land tink pop dust loaded coal mended doused hooked spark fell coins(n, p)`, `event(from, word, args)`, `tick(dt)`.
**FACE** `face/face.gd`: `setup(g)`, `tick(dt)`, `page`, `title() open(n) close()`, `touch(i, phase, p) -> bool`, `hover(p)`, `key(k, on) -> bool`, `typing() -> bool`, `spots() -> Dictionary`, `press(n) -> bool`, `told(text, secs, colour)`. Measures in points, 390 high. All words come from data/words.json and the data files. Hears `game.happened(word, arg)`.
**SOUND** `sound/sound.gd`: `setup(args)`, `make(usec) -> bool` (called each frame until true), `play(name, place, strong)`, `loop(name, loud, pitch)`, `has(name)`, `tick(dt, game)`. Names: RECIPES, SAME, LOOPS chug rails boil. Each sound needs something above 350 Hz or a phone does not play it: BARK, `tools/ears.py`.
**PICTURE** `picture/picture.gd` (all calls in its head): `draw(mesh, transform, colour, custom, casts)` and `figure(mesh, fig, transform, ..)` every frame for what moves, `put(mesh, buffer, material, casts)` for what stays, `air() dab() born() piece()` for smoke, strokes and splinters, `bill() wedge()` for flat drawings, `see(..) on_glass(p) fires(list) day(h, grey, deep) region(name) land(o)`.
**DESIGN** numbers only in data/*.json, read by core/data.gd; what travels is the place in a list of data/ids.json, so lists are append only.

## Drawn: how to add something to the picture
Rules, colours and widths of the ink: `looks/kit/LOOK.md`. Nine programs in all (toon, puff, cast for solid things, smoke, shadows; sky, final; the engine's own four), every one warmed under the title. **A new model, pose or puff is never a new program**: do not write shaders; what cannot be done with the ones there is a line in SEAMS.md to LOOK. What sits still is drawn by the processor for nothing: prefer `put`.
**A model**: a function in `<folder>/make/<x>.py` (start as the files there do: `from lib import *; home(__file__)`; the workshop is `picture/make/lib.py`, examples in `*/make/`), then `python3 <folder>/make/<x>.py` writes `<folder>/mesh/<name>.bin`. In `prepare()` say `Mesh_.get_("<folder>/mesh/<name>")`, when it is to be seen `pic.draw(Mesh_.get_(..), transform)`. The ink hull, drawn strokes and the shadow twin (without ink) come with it.
 `m=M(seed)`; `m.on(bone)`, `m.on(a, b, t)` between two; `m.push(T(..), R(..), S(..)) .. m.pop()`; bodies `ell box loft lathe tube ext beam hose`, strokes `stroke draw dot rivet`; `kind` 0 paint 1 metal 2 never in shade 3 ink; `ink=` width of its line, `black=` lies in the dark; `m.save(name, cone=(28,16,62))` leaves out what the eye never sees (only for what never turns). `low(f)` / `both(f)` also writes `<name>_low` (two thirds) for `pic.tier == 2`. .bin files fold to a fifth on the way into the page (`node tools/mesh.mjs` tells).
 Quick and plain: `Mesh_.of(key, [[body, place, turn, size, "colour", {code, ink, black}], ..])` has its ink line too. Everything still made that way is waiting for its builder.
**A pose**: `var f := Fig.new(lift, hatch, line)` (`picture/fig.gd`; crew .45 .5 1, foes .2 .5 .85, things 0 1 1), kept from frame to frame. Every frame: `f.bone(i, Transform3D(Fig.R(x, y, z) * Fig.sq(tall), place))`, hands and feet as places, `f.bend(knee, hip, foot, length, towards)` for what hangs between (the mesh has `m.hose(hip, foot, knee, ..)` there), then `pic.figure(mesh, f, where, colour, custom)`. Examples: `crew/crew.gd` `_one()` (a pose is: lean, bow, turn, hands, feet) and `_bones()`, `foes/looks.gd` `_bumpkin()`. At most 64 figures and 24 bones each; all copies of a mesh are one draw. Meshes of figures look along +z, guns and plain bodies along +x.
 `custom` is `Color(own number, flash 0..1, burning > 0 or frozen < 0, 0)`; `colour` multiplies the paint, the ink stays ink. Colours are what you write: no light and no curve changes them but lit/shade of the hour.
**A puff**: that lives by itself `pic.born(place, speed, kind, size, life, colour, pull, drag, wind, turn, late)`; kinds `pic.SMOKE STAR RING STREAK FIRE STORM FORCE WIND BEAM` and `BANG` (fire that becomes brown smoke). That you place anew each frame (chimney, the Gulp, a fire that stays): `pic.air(place, size, kind, colour, seed, age, turn)`, a stroke `pic.dab(place, along, width, colour, seed, kind)`. Smoke steps 12 times a second from its birth, the first drawing is there at once. Splinters: `pic.piece()`. A whole bang: `fx.boom(place, size, smoke)`; its light: `fx.light()`.
**The land**: strips `pic.put(mesh, pic.stand(x, y, z, size, turn, colour, lap, pace) + .., "land")` come round again after `lap` metres; beyond z -7.5 everything rolls down (`g_roll`), so barns and hills stand on a horizon; ground is drawn at y -.22 (foes in the lanes too), `on_glass()` knows roll and curve.
**Hours**: `pic.day(hour)` goes golden 7-15.5, evening 18.6-19.6, night from 20.7; `pic.region("haywire" | "cold" | "lastly")`; numbers in the tables GOLD EVENING NIGHT REGIONS. `pic.smoke`, `pic.gulp`, `pic.night` are what they are now. Lamps: `pic.fires([[place, reach, colour], ..])`, four at most.
**Tiers** high 1266 wide, 4x smoothed / middle 844, 2x / low 640, 2x, no hatching, shadows every third frame, `_low` figures. It starts in the middle and weighs itself; `tier=high|middle|low` holds one.

## Controls (core/input.gd)
Left 45 % of the glass: stick where the thumb falls. Right: the big button ("act", word from `me.label()`), the shovel ("swing"); a right thumb never misses: the nearer one takes it. At a gun: press, drag (away from the button in the direction of the shot), let go; a tap fires at the nearest. Keys WASD/arrows, Space/E/Enter act, F/J/Shift shovel, Esc; mouse: point and click; pad: sticks, A, X/B, Start.
Order of what the button means: `me.find()`, weighed by distance, job and where one looks.

## The feel of the gun (what must not get worse)
Press at a gun with a shell: it is in on the same frame, ready after 0.28 s. Letting go: shot, star, smoke, recoil, train jolt, sound in the **next drawn frame**; nothing waits for the line. Hit: white flash, stop 0.05 s (kill), 0.09 s (big one), pieces, ring. A fork can be batted 0.34 s before it lands: it flashes, the shovel button turns red. Check by strips: `tools/shot.sh ... "do=...; film /tmp/x/ .033 30; ..."` then `python3 tools/strip.py out.jpg "/tmp/x/*.jpg" 6`.

## Tools
`tools/check.sh` compiles all | `tools/calls.sh` calls | `tools/shot.sh` picture | `tools/walk.sh "orders"` | bot: `godot --headless --path . -- blank=1 mute=1 dry=1 bot=1 skill=.8 quick=10 runs=1 seed=3 botseed=3` prints RUN and who did the harm (why=1: where it hangs) | `node tools/coop.mjs n=3 secs=50 [late=22] [quit=28] [lag=120 jitter=80 loss=.12]`, whole run `n=4 run=1 quick=8 secs=75 lag=4 jitter=2 loss=0` | `node tools/web.mjs` page in build/web (writes web/glsl.json anew when a shader changed) | `node tools/page.mjs` real touches, saving, second tab | `node tools/slowphone.mjs cost=600` | `via=room` in coop: in the page, as in the artifact | `python3 tools/else.py` the trap below.
Settings behind `--` or `#`: head of main.gd. A setting counts as given even with =0 (`bot=0` starts the bot): leave it out.

## Budget, measured (native software drawing, 844x390)
Triangles 40-57 k (limit 60 k) + 12-20 k in the sun's picture; draws 28-37 + 14-19; programs 9, all drawn under the title; game.json 545 K gzipped, all but the engine 576 K, engine 9.4 MB. Own script work 2-3 ms a frame, single frames to 6.5 on this shared machine. What one costs in triangles: engine 5.7 k, larder 3.6, hatstand 2.5, gun 1.5, helper 1.2, one of the crew 3.6-4.1 (+ shovel .3), Bumpkin 2.9, Burr 2.0. So a new foe has 2-3 k, a boss 7 k.

## Traps of the language
1. One-line `if a: b` followed by `else:` or a deeper line binds wrongly or does not compile: `python3 tools/else.py`.
2. A lambda holds a copy of outer locals: assigning them inside does nothing. Use a box `[x]`.
3. `class X: var a; var b` on one line keeps the first only.
4. `inp.pressed()` and `inp.released()` are true once: read them into a variable.
5. `var x := untyped` fails: give the type. 6. MultiMesh: always colours AND custom data.
