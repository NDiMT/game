# ARCHITECTURE: NIGHT FERRY

How the game hangs together, and the calls between its parts. What it shall be: BRIEF.md, VISION.md. Measured facts about engine and phones: TECH.md. Wishes to each other: SEAMS.md.
Exact calls as the code has them now: `tools/calls.sh [part ...]`. Every file begins with what it offers; if this page and a file differ, the file is right. (FRAME)

## 1. Who owns what
| folder | who | what stands there now |
|---|---|---|
| `core/ net/ save/ play/ tools/ web/ server/ tests/ main.gd` | FRAME | real |
| `data/` | DESIGN | real. Only `core/data.gd` reads it |
| `country/` | COUNTRY | the island from `lands.json`, 519 or so things, plain bodies in `looks.gd`, 15 sculpted meshes from look 3 |
| `picture/` | PICTURE | look 3 without the silk shadows: sun picture, 4 fires with shadows, sky of colours over day/season/weather, glow |
| `people/` | PEOPLE | a doll with poses, parts for hat, coat, pack |
| `creatures/` | CREATURES | all kinds stand, walk, bite as one plain animal; only hopkin and skulk have a mind |
| `face/ sound/ mystery/` | INTERFACE/SOUND/MYSTERY | plain pages; noises out of numbers; knock, bell count |
| `folk/` | **nobody yet** | talks, lessons, a shop run from `folk.json`; no hours, errands, figures |

A stand-in is there to be thrown away: keep its calls, replace the rest. New files only in your own folder. A new folder must go into `DIRS` in `tools/pack.mjs` and the list in `tools/shaders.mjs`, else it is missing in the page.

## 2. One frame
`main._process` -> `picture.tick` -> `game.tick`: link, input (or bot), world clock, friends, me, host (only the host: host, creatures.think, mystery.think, folk.think), creatures.pose, people, mystery, folk, save, eye, country.around, light -> `face.tick`.
- **What I do I see at once.** `me` moves the arm, shakes the thing (`country.shake`), makes the noise, and asks the host; the host says what becomes of it. Nobody waits for the line before something is seen.
- **Nothing takes more than 4 ms in one piece** after the title. Long work is done in slices: `build() -> bool`, called each frame until true. The line `HEAVY` (info=1) tells the worst of each part in 5 s.
- Everything is reached from `game`: `game.world .country .picture .people .creatures .face .sound .mystery .folk .me .eye .host .data .time .input .link .keep .players`.

## 3. The world (core/world.gd)
seed + log of changes. Everybody holds all of it, so everybody can become the host and has the save.
- 16 x 16 chunks of 25 m, (0,0) in the middle, island within about 95 m. 1 unit = 1 m, y up, +z to the south.
- **Thing** (core/thing.gd, read only): `id kind p turn size life when d def gone`. `kind` may carry a state: `tuliptree:stump`. `def` = `data.thing(kind)`. `d` = what else: `bag` stacks, `s` [n, wear, rots] of something lying there, `in` of a pot, `end` [clock, kind afterwards], `b` burning.
- **id**: wild = `chunk << 12 | place in country.things_of(chunk)`, made = `1 << 24 + serial`. So **order and length of `things_of` may never change for a seed** once people play; new kinds go behind.
- **change** `[number, id, payload, how]`; payload `[kind no, life, when, d]`, made things `+ [x, z, turn]`, `null` = gone. Whole, never a difference: twice or late does no harm.
- Growing, burning down and rotting are never sent: they follow from payload and clock on each machine.
- **facts**: `world.tell(key, value)` (host), `world.fact(key, or)`, signal `learnt(key, value)`. Keys in use: `p:<token>` a player's record, `beasts`, `f:<word>` folk, `e:<errand>`, `owes:<token>`, `once:<outcome>`; mystery takes `m:<word>`. A guest sets one with `ask(["fact", key, value])` (only f: e: owes:).
- Read: `near(p, r)` `at(p, r, kind)` `get_(id)` `chunk(c)` `lights()` `fuel(t)` `reach(t)` `room(p, r)` `slide(p, r)`. Write, host only: `put(kind, p, turn, d, how)` `alter(t, {...}, how)` `remove(t, how)`. Signal `changed(thing, kind before, how)`; how = `{who, verb, dx, dz, end}` for eyes and ears.
- New host: number += 1000. Sums per chunk ride with the host's state; 30 differing looks and the guest asks for that chunk (`part`, `heal`).

## 4. The line (net/)
`link.tell(kind, args, to)` arrives once and in order (args: numbers, texts, arrays, dictionaries). State rides 12 to 20 times a second and may be lost. Transports: offline, room (artifact pages), relay (`server/relay.js`, native and tests). Room codes: **4 letters**.
- To the host: `game.ask([verb, ...])`, list at the head of play/host.gd. From the host: `got no back wake bite fell pack`, `c` (changes), `m` (mystery: `tell_all`), `breath`.
- My state: `[x, z, yaw, speed, flags 1 down 2 lies 4 sits, act, act number, act secs, hand, health, head, body, off, hands, feet, pack]` (items as numbers). `people.ACTS`, `creatures.ACTS`, `data.STATES`, all lists of ids.json: **append only**, the number is what travels and what is saved.
- Late joining: `hello` -> the host sends parcel `all` (`world.pack()`, 1.5 KB for a fresh world); what changes meanwhile is kept and played after it.
- Host goes: at once when he leaves properly (`hand_over`), after 7 s of silence when he just vanishes; then the next in the order of coming takes over.

## 5. The player (play/)
- `me.target` = what the big button means now. `me.verbs(t)` finds it out of the thing's `do` in things.json; the best first. A new verb: word in `me.WORDS`, pose in `me.POSE`, what becomes of it in `host.heard` or `mystery.did` (left "=" and no gives -> `mystery.did(who, verb, thing)`).
- `me.meters` hunger health mind; `me.lasts.<id> = seconds` something that wears off; `me.has(skill)`, `me.skill(key, or)` a number out of `does` of what is learnt, `me.rule(key, or)` of the person or the sworn path; `me.learn(id)`, `me.swear(path)`, `me.tags()`, `me.pay(n)`.
- `game.event(word, arg)` tells everybody in this page (`game.happened`) and counts for habits (`skills.json` habit.event). Words: head of play/game.gd. Not told yet: `stood_in_ring trapped rites gate`, whoever builds these tells them, once each.
- `me.pockets`: stack `[kind, n, wear, rots]`; worn `hand off head body hands feet pack`; the first `own()` places are pockets, the others are the pack and go with it. A thrown off pack is the thing `pack_down` (`d.k` the pack, `d.bag` its stacks).
- **Fight** (`me.fight`, play/fight.gd; numbers arms.json): `ring` = `creatures.foes()` is not empty, then the big button strikes (held: a heavier blow), guard, step and skills come up. `bitten()` asks `fight.safe()` (stepped aside) and `fight.guard()` (share that comes through; in the first moment it is a catch and the beast staggers).
- **Down** instead of dead: a friend lifts (bare hands 5 s, salts 3 s); else `host._fell` takes the first row of defeat.json that fits and `me.outcome()` does it, a few seconds of dark with one sentence. Without others the waits are 5 s, not the 15 of the table.
- Alone and a page is open: the world stands still (`game.still()`), beds make it run 4 times as fast.

## 6. What each part must offer
Signatures: `tools/calls.sh country picture people creatures face sound mystery folk`. What matters beyond them:
- **country**: everything from the seed, no randf(), no clock. `build()` in slices. `places`: every place of lands.json, `cot1`..`cot5`, `start`. `show_(t)` is called for every new, changed or gone thing near by, at once. `fall` tree with weight, `fly` into the pocket, `pop` chips. Meshes through `core/mesh.gd`; one batch per mesh and chunk ring, not per thing.
- **picture**: `material(name)` one each for all. `put(mesh, buffer, "thing", casts, coarse)`; 20 floats per piece (`M.one(transform, colour, custom)`). `day(clock, time)`, `fires(list, walls)`, `hurt fade mind`, `tier`. Every new shader must be drawn in `warm_begin()`.
- **people**: `make(who) -> Figure`; the game sets `p yaw speed` and calls `act hold wear look mood lie ghost hurt` every frame or when it happens: all of them must be cheap when nothing changed. The blow of an act lands at `HIT` (0.45) of its time. `wear({"off","head","body","hands","feet","pack"})` items or "".
- **creatures**: host thinks, guests show. `foes(p, r)` decides when the fight buttons open. A blow that lands: `game.bite(who, beast, harm, shove)`; his machine decides whether it hit. `b.act == "wind"` is the sign before it, `b.t` its seconds. Mark `host._stir(p, verb, who)`: who minds the noise.
- **face**: `spots()` gives every button a name (input, tools and tests find them by it): `act strike guard step skill1 skill2 pack slot0.. hand`. Measures: `Input_.unit()` pixels = 1 point of a phone 390 high. `told(sentence, secs)` on the dark. Pages: title join wait pause make chest pot item pack talk over.
- **sound**: `NAMES`/`HOW`; unknown names are silent and printed with info=1. `bed(land, hour, weather, danger)` once a second.
- **mystery**: `did`, `may`, `part_`, `seen`, `glimpse`. Remember with facts, never with own variables only: the host may go.
- **folk**: `open(thing)`, `now`, `next()`, `is_(word)`, `do_(word)`, `state(errand)`. Each player runs his own talk; facts are the world's.

## 7. Tools (all from any folder; each starts and ends its own programs)
| | |
|---|---|
| `tools/check.sh` | everything compiles; after every change, 2 s |
| `tools/shot.sh seed=5 day=2 hour=19.4 at=house with=campfire@2/1 beasts=skulk@4/0 give=axe:1 tier=high out=/x.png` | a picture of the real game at 844x390. The place for the file is `out=`, a bare path is taken for a scene |
| `tools/walk.sh "to sapling; act 1; page make; tap r_axe; wait 1; shot /x.png; look" seed=5 [blank=1]` | plays by words: `go dx dz, to kind, act s, strike s, wait s, give item n, make id, use item, hour h, page name, tap button, close, look, shot file, say` |
| `tools/day.sh 4 1 [settings]` | the bot lives 4 days with seed 1 in about 10 s: HAPPENED, HEAVY, LIVED |
| `tools/gd.sh 50 -s tests/world_test.gd` | the log of changes, saves, late changes, 12 seeds have what one needs |
| `node tools/web.mjs` | builds `build/web`; 6 s, a minute when a shader has changed (writes web/glsl.json) |
| `node tools/page.mjs` | the built page with touches, saving, the artifact's store, no store (2 minutes) |
| `node tools/shot.mjs out.png 844x390@2 6 "new=1&hour=12"` | a picture of the built page |
| `node tools/coop.mjs via=relay n=3 late=6 quit=20 loss=0.1` / `via=room n=2 draw=1 shots=/x-` | bots in one world: same sums, same hour, same places. `args=falls=barnaby@9`: he goes down, the friend lifts |
| `node tools/slowphone.mjs cost=600 [parallel=0]` | how long a slow driver would freeze |
| `node tools/glsl.mjs lone [only=thing]` | weight of each shader |
| `python3 tools/else.py` | lines where an `else` may belong to the wrong `if` |
| `tools/calls.sh`, `node data/check.mjs`, `node data/fight.mjs` | calls of the code; DESIGN's checks |

Settings (behind `--`, or behind `#` in the page): head of main.gd. Most used: `new=1 dry=1 (nothing is kept) blank=1 (no picture) seed who day hour at give with beasts bot=day|walk botseed tier=high|mid|low nohud=1 mute=1 info=1 beat=s do= falls=`.

## 8. Budget
| | now (stand-ins) | may be |
|---|---|---|
| triangles, whole picture with sun | 110 to 190 thousand | 250 |
| draws, and for the sun | 20 to 52, 14 to 20 | 90, 30 |
| programs | 13 | 25, all warmed before the title |
| script a frame, this machine | 1 to 2.5 ms (once 6.4 in a crowded run) | 4 |
| page without engine, gzipped | 0.4 MB | 3 |
| engine, gzipped | 9.4 MB | fixed |

Weight of the shaders (instructions, pixel/corner): ground 904/159, thing 785/515, water 385/150, spark 196/467, ghost 218/248, cast 177/257. **Ground and thing are above the 500 TECH.md advises**: PICTURE should make them lighter on tier low.

## 9. Traps we fell into
- `if a: x; if b: y` and `else` on the next line: it belongs to the LAST if. `for k in l: a; return b` returns in the first round. Write it on several lines; `tools/else.py`.
- `JavaScriptObject.get(k)` is Godot's own get, never the page's. Give methods of the page other names.
- The artifact's database wants document paths with an EVEN number of parts: `data/users/<id>/<key>`.
- The engine asks for a program the first time something is drawn another way: MultiMesh with and without custom data are two. Always both, always `put()`.
- No `class_name`, no editor import, no png/wav as resources: nobody runs the editor here. Binaries end in `.bin`.
- Variables taken from an untyped array need a type (`var k: String = l[0]`), else the script does not compile.
