# TECH: what the 3D co-op survival game can stand on
Written by the technical scout on 01.01.2027. **M** = measured for this file, **D** = from the notes of `dungeon/` or `rpg/`, **A** = assumption, to be checked on a phone.
Measured on 4 CPU cores with software drawing: triangles, draws, programs, bytes and script times count; picture times are only good for comparing two ways.
Trial scene with terrain, trees, water, seasons and both ways of shadows: `$S/field` (`main.gd`, `inc.gdshaderinc`, `run.sh`), `S=/tmp/claude-0/s/055610348836/scratchpad/survival`. It is scratch and will vanish: copy from it early.

## 0. Decisions in short
1. Take `net/`, `server/`, `core/`, `web/` and the tools. Write world, chunks, saving, terrain, plants, sun and figures anew.
2. Own light in our shaders. Engine lights drew everything again for each light with a shadow: 13 programs instead of 6, 122 draws instead of 28 (M).
3. Camera pitch 45 to 50 degrees, about 17 m away, fov 38. No horizon in play. At 32 degrees the same wood costs 344 000 triangles instead of 103 000 (M).
4. World = seed + list of changes. Every player holds all changes all the time, so any phone can become the host and everybody has a save.
5. Stylised figures of at most 4 000 triangles. The humans of `rpg/` cost 15 000 each and are 50 to 60 pixels high from up there (M).

**Risks that are not technical work but decide about co-op**
- The artifact `room` only connects **signed-in people of the organisation, or guests invited to the artifact**. Somebody with only a public link cannot join. Nobody has solved this; the game must say it in plain words (`main.gd alone_because()`).
- For anybody else, and for the Android app, `server/relay.js` must run somewhere behind TLS. No such server exists (`relay=""`). An artifact page may not be allowed to reach a foreign server (A): then such friends need the app or a page hosted elsewhere.
- Saving through the artifact's store (`rpg/web/keep.js`) has only been tried with a stand-in, never on a published page (`rpg/PLAN.md`).

## 1. Copy, adapt, new
| what | from | how |
|---|---|---|
| messages, seats, who decides, clocks | `dungeon/net/link.gd pack.gd room.gd relay.gd offline.gd fault.gd` | **as it is**; add the parcel lane (1.3) |
| relay server | `dungeon/server/relay.js` (42 lines, no packages) | as it is |
| page's side of the room | `dungeon/web/index.html` (`window.Net`, `window.Lie`) | copy; change `"dungeon-"` in `api.join`, pictures, words |
| programs made ahead | `rpg/web/shaders.js` | copy; rename the IndexedDB `dead-party-glsl` |
| saving on the page | `rpg/web/keep.js`, `rpg/rpg/save.gd` | adapt: several worlds, key names, base64 (1.4) |
| fingers, pad, keys | `rpg/core/input.gd` (newer than dungeon's) | adapt: right thumb = act and choose, not look; `taken`, `clear()` stay |
| reading files | `dungeon/core/files.gd` | as it is |
| picture, tiers by the clock | `dungeon/dark/look.gd` (`_weigh _spare _fit tier`) | adapt: keep these four; other passes |
| lamps | `dungeon/dark/light.gd` (12 lamps in one small texture, chosen by `_choose`) | adapt: lamps yes, its room shadows no |
| warm-up | `dungeon/dark/warm.gd` (`DRAWN` table, `helper()`) | adapt: much shorter list |
| interface kit | `dungeon/dark/ui/kit.gd page.gd`, `bake/` | code yes, drawings must be new (own style) |
| sound made in code | `rpg/sound/sound.gd around.gd forge.gd score.gd` | adapt: beds per biome, hour, season; `HOME` table is the pattern |
| mesh baker (SDF to mesh, coarse twins) | `dungeon/dark/hands/bake/bake.mjs`, `dark/things/bake/bake.mjs` | adapt paths; good for figures, creatures, tools |
| meshes packed small | `dungeon/dark/pack.gd`, `tools/mesh.mjs`, `web/mesh.js` | copy; `fill()` names caches of the old game |
| monsters, host | `dungeon/game/host.gd monster.gd` | pattern only: `think` on the host, `strikes` on the victim |
| bodies, ways | `dungeon/world/solid.gd nav.gd` | **new**: they know rooms and tiles of one place |
| world, chunks, crafting, hunger, seasons, building, map | | **new** |

Laws that stay (D): no editor import, no `class_name`, no png/ttf/wav as resources, binaries end in `.bin`, a type on every variable from an untyped array, no physics engine. 1 unit = 1 m.

### 1.1 How the line works
- One transport, one message layer. Each machine sends **one whole message about 20 times a second** (`EVERY` 50 ms, 34 ms when something happened): `[version, number, clock, term, seats, acks, events, state]`. State is absolute and may be lost. Events ride in every message until acknowledged, so they arrive once and in order.
- `Link.SEATS` = 4. Host = first in `seats` who is there. 7 s of silence or a farewell: the next one decides (`_heir`, `decides`, `host.take_over`). `link.busy(ms)` announces a long silence, up to 45 s.
- Who decides: host = creatures and world; attacker = what he hits; victim = whether it reaches him. Keep this: no blow waits for the line.
- Room code: four letters. In the page `room.join("dungeon-abcd")`, each player keeps one string in his *presence*. Via relay `ws://host/ABCD?new=1`. `tell` sends events, `around(id)` gives two states to blend, 80 to 400 ms old.
- Everything is **broadcast**: presence cannot go to one person. Interest areas therefore save bytes only as the union of all players' surroundings.
- Publishing a new version reloads every page and empties the room: never publish while they play.

### 1.2 Sizes
| | |
|---|---|
| platform limit of a presence | 4 096 bytes of JSON, sent at most 30 a second, all sends of a page together about 40 a second |
| `most` per message (base64 in it) | 2 900 bytes |
| relay | 4 096 bytes, 90 messages a second, 8 people a room |
| four players, 15 monsters (M) | host at most 699 B, 7.4 KB/s; guests 218 to 297 B, 2 KB/s |
| one creature as an array, as now (M) | 23 B: 40 creatures = 920 B |
| the same packed by hand in a `PackedByteArray` (A) | 10 B: id 2, kind and state 2, x 2, z 2, turn 1, life 1 |

**Budget:** a message normally under 1 200 B: own state 80, head and acks 100, events 300, **at most 60 awake creatures, packed**. Further than 40 m from every player a creature sleeps: the host moves it by a rule (place as a function of time) and nobody is told.
Nothing that grows, falls or burns by itself is sent: it follows from `(seed, id, world clock)` on each machine.

### 1.3 What an open world needs beyond that
- **Ids without tables.** Chunk 25 x 25 m, 12 x 12 = 144. A wild thing = chunk 1 byte + number in its chunk 2 bytes, both from the seed. A built or dropped thing = number from the host.
- **Same world on every machine.** Place things by whole-number hash (`hash([seed, cx, cz, n])`, `RandomNumberGenerator`), and round noise to 1/256 before any decision. wasm and arm may differ in the last bits of a float (A). Exchange a checksum per chunk when joining.
- **Change log.** The host gives each change a running number: `[n, chunk, thing, what, when]`, about 8 to 26 B as an event. Each guest applies all of them, also far away ones. State after n changes is the same everywhere.
- **Chunk checksum.** The host sends number and checksum of 4 chunks in each message (1 KB a second in all). Who differs asks for that chunk. This also heals what a leaving host told only half of them.
- **Parcels.** Do not send big things through `link.tell`. 30 KB took **4.6 to 6.5 s and 168 to 181 KB on the line** at 220 ms round trip and 3 % loss (M), because each unacknowledged event is repeated in every message. New lane `net/parcel.gd`: numbered pieces of 2 000 B in a field of their own, the receiver names the missing ones, up to 10 pieces a second, `busy()` not needed. Estimate: 30 KB in about 2 s (A). In the page use a second named room (up to 16 allowed), so that it does not push out the live presence; together stay under 40 sends a second.
- **Coming late**: seed, clock, season and change number at once; the world is made from the seed meanwhile (2 to 4 s behind a loading picture); then the parcel; then he stands beside a friend. The others go on playing.
- **The host leaves**: the new one already has the log and continues from the highest number, and from the creatures he has heard of (`take_over(w)` is the pattern). What only the host knew is lost: put nothing there but next plans of creatures.
- **A phone in a pocket** is the host for at most 7 s (D). On `visibilitychange` send a farewell at once, so that it is one second (new).
- **Whose world?** The save belongs to all: whoever opens it again with the same world id invites the others. Newest change number wins; different branches are shown by date, never mixed.
- Trust: read everything with `Pack.num whole text list vec`. The host caps amounts and distances.

### 1.4 Saving
- Content: seed, clock, changes folded to the last state per thing, built things, chests, creatures with names, what each player has and knows. Estimate for a long world: 3 000 changed things x 4 B + 500 built x 10 B + the rest = **20 to 30 KB** (A), deflated less.
- Limits: a document of the artifact's store 256 KiB, localStorage about 5 MB in most browsers (A). Write at most every 5 s and only when something changed (`keep.js send`).
- `keep.js` writes localStorage and the store `data/users/<id>/saves/...`, newest wins. Needs capabilities `db`, `user`, `room`. **Viewers, commenters and outside guests cannot write to the store**, they have localStorage only: every player keeps the whole world on his own phone.
- Keep the code to copy the game as text (`save.gd code()`); two files, old and new; a version number with defaults for new fields.

## 2. Hard limits learnt
### 2.1 Programs of the graphics chip: the freezes
- A phone needs 0.5 to 1.5 s for each program, the engine asks for it at the first draw and waits (D). The dungeon went from 200 to **57 programs**. Test now (M): driver with 600 ms a program, 18.8 s of its work, title after 5.3 s, **longest freeze in play 0 ms**.
- The cure, take all of it: (1) `web/shaders.js` opens the engine's canvas during the download and gives the driver all known programs, 8 at a time, shortened; (2) `web/glsl.json` is that list, written from real runs by `tools/shaders.mjs`; (3) `dark/warm.gd` draws each shader once before it is needed; (4) the loading page goes when the title has been drawn (`Net.up()`).
- **A new shader costs twice**: drawn alone and as MultiMesh are two programs. Draw *everything* as MultiMesh, also single things (`instance_count` 1).
- **Goal: at most 25 programs, 8 of them before the title.** ground, plant, thing, figure, creature, water, fire, particle, ghost (building), sky, post passes, interface. Variety comes from meshes, vertex colours and uniforms. The trial scene needs 6 (M).
- Never `load()` a `.gdshader` in the game: keep it (`look.gd reads()`), or its programs are thrown away and made again.
- Keep shaders light (D): a big function at one place in the text; loops to a bound the driver cannot know; no second shader that differs by a number. `node tools/glsl.mjs lone` tells the weight: middle of ours about 500 instructions, `shadow` 218.
- `driver/depth_prepass/enable=false`, `msaa_3d=0` in `project.godot`.
- **Found today, both cost an hour if not known (M):** a shader that draws into a texture must not declare that texture, not even as an unused global: WebGL drops the draws, natively nothing is seen. And a MultiMesh with `use_custom_data` but without `use_colors` makes `COLOR` rubbish (black or loud): switch on both, buffer is then 20 floats.

### 2.2 Budgets for a picture on a middle phone (30 to 60 a second)
| | dungeon now (D) | here |
|---|---|---|
| picture across, art pixels | 1266 / 844 / 600 by tier | same; **begin at 844**, but smooth, not hard pixels |
| triangles seen | at most 130 000 / 105 000 / 56 000 | **80 000 / 60 000 / 40 000** |
| triangles in the sun's picture | small boxes | 40 000, every 2nd or 3rd picture |
| draws | 20 to 95 | at most 90, sun included |
| passes over the whole picture | 3D, air, 3 small glow, colours | 3D, 2 small glow, colours. No screen-space mirror, no shafts by steps |
| lamps per pixel | 12, 4 with shadows | 4, one of them with shadows (the fire), plus the sun |
| blended surfaces | mist, puffs | at most one layer over the whole picture (water, or fog, or rain) |
| textures | 256 x 256 layers, 1.6 MB packed | one array of at most 16 x 256 x 256, one noise, one height |
| lighter than 4 ms of script | rooms are built 4 ms a frame | same |

### 2.3 Download
Engine 9.4 MB gzipped (32 MB wasm), cannot shrink without an own build. Dungeon's game data 10.6 MB gzipped, file 15 MB (M), RPG 24 MB. **Goal: game data under 5 MB gzipped.** Meshes were 7 MB of the 15, pictures 2 MB, interface atlas 2.5 MB. Plants and terrain made in code cost nothing. Sounds are made in code.

### 2.4 The 4 ms rule
- One piece of work in a frame at most 4 ms; nothing of 5 (D). The page is single-threaded: **no `WorkerThreadPool`, no `Thread`**.
- **The same GDScript in the page takes 2 to 3.5 times as long as natively on this machine (M)**: heights of 301 x 301 points 18 ms native, 47 to 67 ms in the page. A phone is slower still (A: twice). So measure natively and allow **1 ms**.
- Native (M): ground of a chunk 0.36 ms on average, 900 tufts 0.50, 40 trees 0.04. In the page 0.8 and 1.0, worst 4.8. Cut heights into rows, tufts into pieces of 300.
- Everything in the world is *described* at the start (under the bar); chunk pictures are made round the players, one piece a frame, and kept in a ring of 5 x 5 chunks.
- Simulation: no loop over all trees in a frame. Growth, rot, fuel: a list sorted by time of the next event.

## 3. Drawing the open world in gl_compatibility
Seen working in the trial scene, native and in the page: terrain, 4 000 trees, 90 000 tufts, rocks, water with foam, sun, fire, snow, dusk, night.
### 3.1 Light
All shaders `render_mode unshaded` and one include with `lit(place, normal, colour)`: sun x shadow + sky above / ground below + up to 4 lamps + fog. Global uniforms: `sun`, `sun colour`, `sky`, `ground`, `fog`, `snow`, `wind`, `time`, `eye`. `CAMERA_POSITION_WORLD` is not known in functions of an include: pass it or use a global.
Write bent light (`d_put`: sqrt(c/(1+c))) into ALBEDO, unbend it in the last pass, as `dungeon/dark/screen.gdshader` does; nothing in between. Dark must stay readable: night has blue moonlight of about 0.10 0.16 0.30 and bright sky light; the danger of night is shown by colour, edge and sound, never by black.
### 3.2 Shadows
- **Sun or moon**: own picture 1024 x 1024 in a SubViewport that shares the world. Casters are second MultiMeshInstances on visibility layer 2 that **share the same MultiMesh**, with a tiny caster shader which places corners itself (orthographic along the sun) and writes depth into red and green. It covers 60 x 60 m round the middle of the players on screen; the middle moves in steps of 8 texels, so nothing crawls. Four looks blended by hand = soft edges. 6 cm a texel.
  Cost in the trial: 30 draws, 212 000 triangles with full trees. **Give trees a caster mesh of 60 to 80 triangles**; draw every 2nd or 3rd picture. Sun never lower than 16 degrees, else shadows leave the picture's area.
- **Fire**: no cube of pictures. One row of 512 pixels: for each direction the distance and height of the nearest round thing (trunk, person, post). Made in script from circles within 20 m: 0.15 ms native (M). In the shader `round_()`: a point behind it and under the line over its head is dark. Gives long turning shadows for one texture look. Row per fire, four fires = 512 x 4. Limit: walls must be made of circles or sections, no leaf pattern.
- Engine lights, same scene (M, page): sun and one omni with shadows 122 draws, 13 programs, 464 000 triangles in the shadow passes; own way 28 + 30 draws, 6 programs. **Honest limit:** in software drawing ours was not quicker (68 ms a picture against 50 to 60, page 114 against 103), for it paints more per pixel (noise in the ground, 4 looks for the shadow, both pictures every time). What speaks for it is half the programs and draws and fewer triangles (315 000 against 567 000 in all); compare both once on the phone before building on it.
### 3.3 Ground
- Height picture 301 x 301, one float, filtered: read by ground, water, plants, and the same array in script for feet. 144 chunks of 25 x 25 squares = 1 250 triangles each. Seen: about 10 to 20 chunks. No coarser levels needed with this camera; one for the map or title picture.
- Colour: a second 301 x 301 picture with biome weights (4 channels), broken up by noise, plus wetness and worn paths (update rectangle when players walk or build). Cliffs: steps in the height with rock meshes in front, no overhangs in the ground.
- Edge of the world: island with sea. No walls, no other chunks behind it.
### 3.4 Plants
- One MultiMesh per chunk and kind (4 to 8 kinds a chunk). Kinds that look alike share a mesh and differ in `INSTANCE_CUSTOM` (hue, size, age, fruit). Trees at most 350 triangles, bushes 120, tufts 5, flowers 20.
- **Wind** in the vertex shader: weight in `COLOR.a` (0 at the foot), slow swing by place + quick tremble, stronger in storms. Same function in the caster without the tremble. A blow shakes one tree through its custom data.
- **Fading**: no blending. Each thing shrinks into its foot between 80 and 100 % of its distance (grass 42 m, flowers 50, trees 60). `visibility_range_end` only as a switch behind that; the engine's own fading by transparency works in Forward+ only.
- **Coarse twins**: a MultiMesh takes one level for all its copies, by distance of the chunk. Instead give two instance lists for fine (near 2 x 2 chunks) and coarse.
- **Before the player**: trees between camera and any player on screen get a hole with a 4 x 4 pattern (`discard`), in a second material used only for chunks in front, for `discard` is dear on phones.
- **Felling**: set the copy's transform to zero and put a single falling tree there. A stump is another kind in the same chunk. Never rebuild a chunk for it.
- Grass: 900 tufts a chunk look thin, 2 000 good and cost 17 000 triangles more in the picture (M). Grass throws no shadow. Painted ground does the rest.
### 3.5 Water, fog, weather
- Water: one plane at 0, `blend_mix`, `depth_draw_never`. Depth = -height picture, so no depth texture: colour by depth, foam line, glint of the sun, two sine normals. Rivers the same: cut the ground under 0. Ice in winter: same shader, other numbers.
- Fog: in `lit`, by distance from 16 m on and by height (valley fog in the morning). Mystery fog banks: 10 to 20 big soft discs near the ground, one MultiMesh, in only one place at a time.
- Rain, snow, leaves, fireflies, sparks: one MultiMesh of 300 quads round the camera, places from `time` in the vertex shader. No GPUParticles (feedback programs, a stop at the first use). Snow lies by `normal.y` and the global `snow`; rain darkens by a global `wet`.
### 3.6 Hours and seasons
- Sun direction, five colours and the grade are rows of a table (hour x season x weather), blended in script, 10 numbers a frame. Last pass: lift, gain, saturation or a 32-cube strip as in `dungeon/dark/tools/ramp.py`; blend two strips for dusk.
- Seasons need no new programs: palette rows for leaves and ground by global, leaves shrink by a global (bare trees), `snow`, `wet`, other flowers by the seed.

## 4. Tools that work
All tried today on copies in `$S` unless marked. Start from the game's folder. Adapt by copying `dungeon/tools/{gd.sh,check.sh,shot.sh,lib.mjs,shot.mjs,web.mjs,pack.mjs,mesh.mjs,shaders.mjs,driver.js,slowphone.mjs,coop.mjs,room_stub.js,film.gd,film.tscn,glsl.mjs}`. `lib.mjs` finds playwright in `/home/user/game/node_modules`.
```
tools/check.sh                                                     every script compiles: 3.5 s, "FILES 377 bad 0"
tools/gd.sh 58 -s tests/net_test.gd                                engine without window, stops by itself (this test: 48 s)
tools/shot.sh main.tscn 844x390 alone=1 bot=walk seed=5 shot=/x.png at=9      a native picture: 20 s
STEP=12 tools/shot.sh tools/film.tscn 844x390 alone=1 bot=walk cls=mage seed=5 film=/x from=4 every=0.5 n=4      film sheet /x.png: 14 s
node tools/web.mjs <folder> glsl=keep                              the page for trying: 26 s. Without glsl=keep it also lists the programs: 2 to 3 min (D, not run)
node tools/shot.mjs /x.png 844x390@1 3 "alone=1&seed=5"            picture of the page in build/web: 27 s
node tools/slowphone.mjs cost=600 parallel=1 cpu=1 play=15         freezes on an imitated phone: 41 s. Again with parallel=0
node tools/glsl.mjs lone                                           weight of every shader: 31 s
node tools/coop.mjs via=relay n=4 secs=32 lag=60 jitter=40 loss=0.05          four natives over a bad line, beliefs compared: 36 s, bad 0
node tools/coop.mjs via=relay n=3 secs=34 lag=60 jitter=40 loss=0.05 late=8 quit=16      one comes late, the host goes: 45 s, bad 0
node tools/coop.mjs via=room n=2 secs=35 lag=60 jitter=40 loss=0.05 args=tier=low        two pages with the stand-in room
(rpg) STEP=10 TIME=50 tools/shot.sh tools/walk.tscn 844x390 tier=low at=town.well keep=0 out=/x- "go=wait 1; shot a"      led by words, 6 s; the "go=" is needed
(rpg) node tools/page.mjs out=/x-                                  saving with each store shut in turn (not run)
```
- **Two pages need `blind=1`, which is new.** As it stands the test fails here (2 bad, 13 looks in 127 s), because software needs half a second a picture. With one line more in `coop.mjs` it passes (53 s, bad 0). In the `if(web)` block, after the stand-in is added:
  `if(o.blind)await ctx.addInitScript(()=>{const P=WebGL2RenderingContext.prototype;for(const k of ["drawArrays","drawElements","drawArraysInstanced","drawElementsInstanced","drawRangeElements"])P[k]=function(){};});`
- What must be rewritten inside: `shaders.mjs` `TOUR` (walks dungeon rooms: here hours, seasons, biomes, building), `pack.mjs` `DIRS OUT` and its call of `dark/tools/pack.gd`, `main.gd _report` (line `BELIEF`: add change number and checksum of chunks; `coop.mjs` compares them).
- Build from the first day: `bot=` that gathers, builds and travels; `hour= season= at=x,z snow=`; `tools/sim` without pictures at 40 times speed for a year in two minutes; a seed test over 200 seeds (is everything reachable, enough food near the start).
- The page's rules forbid `JavaScriptBridge.eval`. Use `get_interface("...")` (M).
- App: `tools/android.sh` with `RELAY=` (not run; the APK was 47 MB).
- Never more than one drawing test at a time on these four cores, or the times and even the results lie.

## 5. People
Measured from a raised camera, fov 40, picture 633 x 293 (4 figures, walking; a finer picture keeps the fine meshes even longer):
| | triangles each | draws each | script each, native | files |
|---|---|---|---|---|
| `rpg/dark/people/person.gd` | 15 700 up to 14 m, 9 000 at 20 m | 4 to 5 | 0.08 ms pose, 4.6 ms to make (worst 8.2) | 3 MB hair, skin, faces + meshes |
| `dungeon/dark/heroes/hero.gd` | 12 700 up to 14 m, 6 100 at 20 m | 3 | 0.12 ms | meshes |
- Four persons alone take 63 000 triangles: a whole picture's budget here. Making one breaks the 4 ms rule in the page.
- At 14 m a person is 57 pixels high in a picture of 390, the face about 8. Pores, lashes, 16 doings of the face are invisible. Thin limbs and grey cloth vanish against grass (`$S/out/four.png`).
- **So: stylised figures.** Head about a quarter of the height, big hands and feet, one strong shape per character (hat, coat, back load), 2 to 3 flat colours, eyes as shapes that can be read at 60 pixels. At most 3 000 to 4 000 triangles, coarse 1 000, one mesh, **one draw**, at most 16 bones in a uniform array (as `dungeon/art/rig.gd` and the heroes do), tool in the hand as a second draw. Silhouette and manner of walking carry the character.
- From the old figures take only code: bones as uniforms, `pose(speed, ..., dt)`, `act(name)`, anchors, `capsules()` (here the circles for the fire's shadow), the edge of light round everything alive (`surface.gdshaderinc`, `DARK_BODY`). Close-ups (character choice, talk) use the same figure at 5 m: 160 pixels, still fine.
- Creatures: the same rule, at most 2 500 triangles, 8 to 12 in the picture. Small ones (birds, insects) one MultiMesh moved in the vertex shader.

## 6. Order of work
1. Folder, tools, a page with seed, terrain, one hero, sun, one fire: on the player's phone in the first days. Ask for tier, picture time and freezes: nothing here has been seen on a real phone by this scout.
2. Ids, change log, checksum, parcel, `coop.mjs` with them, before the second gatherable thing.
3. Saving and coming back. 4. Plants, hours, seasons. 5. Creatures and content.
Open questions: who are the friends and can they be invited to the artifact, or do we host a relay; does a published page keep saves; are four phones in one room quick enough in life.
