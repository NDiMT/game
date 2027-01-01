# ARCHITECTURE: ALL HANDS BELOW

How the game hangs together, and the calls between its parts. What it shall be: BRIEF.md, VISION.md. Measured facts about engine and phones: TECH.md. Wishes to each other: SEAMS.md.
Exact calls as the code has them now: `tools/calls.sh [part ...]`. Every file begins with what it offers; if this page and a file differ, the file is right. (FRAME)

## 1. Who owns what
| folder | who | what |
|---|---|---|
| `main.gd main.tscn project.godot core/ net/ server/ save/ tools/ web/ tests/` | FRAME | the frame: the loop (`core/game.gd`), camera (`core/eye.gd`), bot, world, line, page, tests |
| `country/ picture/` | COUNTRY | island, things, light, shaders |
| `people/` | PEOPLE | the four figures, what they wear and hold |
| `creatures/` | CREATURES | beasts, their minds, the boss |
| `face/ making/` | MAKING | pages, buttons, pictures of items; recipes, cooking, farming, chests, mending |
| `mystery/ sound/` | MYSTERY | nights, places, signs; all noises |
| `play/` | FIGHT | body, blows, skills, defeat, what the host answers |
| `folk/ ruin/` | FOLK | the folk, shop, errands, rites; the ground below |
| `data/` | everybody, with a note in SEAMS.md, `node data/check.mjs` at 0 | only `core/data.gd` reads it |

New files only in your own folder. A new folder gets into the page by itself (`tools/pack.mjs`, all but its list NOT); `main.gd` loads `<name>/<name>.gd` of the parts it names.

## 2. One frame
`main._process` -> `picture.tick` -> `game.tick`: link, input (or bot), world clock, friends, me, host (only the host: host, creatures.think, mystery.think, folk.think), creatures.pose, people, mystery, folk, save, eye, country.around, light -> `face.tick`.
- **What I do I see at once.** `me` moves the arm, shakes the thing (`country.shake`), makes the noise, and asks the host; the host says what becomes of it. Nobody waits for the line before something is seen.
- **Nothing takes more than 4 ms in one piece** after the title. Long work is done in slices: `build() -> bool`, called each frame until true. The line `HEAVY` (info=1) tells the worst of each part in 5 s.
- Everything is reached from `game`: `game.world .country .picture .people .creatures .face .sound .mystery .folk .me .eye .host .data .time .input .link .keep .players`.

### Hooks: what a part may have, and the frame calls it
| | |
|---|---|
| `setup(game)` | entering a world |
| `tick(dt)` / `think(dt)` | every machine / only the host |
| `heard(who, ask) -> bool` | host, before play/host.gd; true = mine |
| `took_over()` | I am the host from now on |
| `seen(word, args)` | an event "m" from the line |
| `lights() -> [[Vector3, reach], ...]` | asked every frame; counts as light against the dark and is drawn (the 8 nearest, walls round the nearest 3) |
| `prepare() -> bool` | under the cover, called again and again inside one frame until it is not false; no picture is drawn meanwhile, so never wait for one |
| `warm(picture) -> [nodes]` | under the cover, a frame of its own: one draw of every shader you bring |
| `face.view() -> {at yaw pitch far clock}` | from where the title is seen |

- `game.mine`: a dictionary of each player, kept with the world and with him (fact `q:<token>`). Put in plain values, the rest happens by itself.
- `game.dark(secs, then, sentence)` a door through the dark. `game.stop(secs)` limbs stand still for a hit. `game.eye.show_(place, secs, far, pitch)`, `eye.aim`, `eye.nudge(v)`, `eye.shake`.
- **Below**: the ground under the island is x 200..600 of the same world (`game.under(p)`); its chunks are 256..511, `ruin` gives heights and walls (`country.below`).
- What is saved or sent of a world is laid on it only when the land stands (`game._lay`): a thing needs the height of its place.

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
- My state: `[x, z, yaw, speed, flags 1 down 2 lies 4 sits, act, act number, act secs, hand, health, head, body, off, hands, feet, pack, mien]` (items as numbers; flags: `FLAG` in play/body.gd; mien: mood, load, mind and talking in one number, `game._mien`). Longer events are cut at 1100 bytes and joined again by link.gd. `people.ACTS`, `creatures.ACTS`, `data.STATES`, all lists of ids.json: **append only**, the number is what travels and what is saved.
- Late joining: `hello` -> the host sends parcel `all` (`world.pack()`, 1.5 KB for a fresh world); what changes meanwhile is kept and played after it.
- Host goes: at once when he leaves properly (`hand_over`), after 7 s of silence when he just vanishes; then the next in the order of coming takes over.

## 5. The player (play/)
- `me.target` = what the big button means now. `me.verbs(t)` finds it out of the thing's `do` in things.json; the best first. A new verb: word in `me.WORDS`, pose in `me.POSE`, what becomes of it in `host.heard` or `mystery.did` (left "=" and no gives -> `mystery.did(who, verb, thing)`).
- `me.meters` hunger health mind; `me.lasts.<id> = seconds` something that wears off; `me.has(skill)`, `me.skill(key, or)` a number out of `does` of what is learnt, `me.rule(key, or)` of the person or the sworn path; `me.learn(id)`, `me.swear(path)`, `me.tags()`, `me.pay(n)`.
- `game.event(word, arg)` tells everybody in this page (`game.happened`) and counts for habits (`skills.json` habit.event). Words: head of core/game.gd. Not told yet: `stood_in_ring trapped rites gate`, whoever builds these tells them, once each.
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
| `tools/check.sh` | everything compiles; after every change. Keeps the last good state; when a folder is broken, the older one of it goes into that state |
| `tools/with.sh country,picture <tool ...>` | any tool on the last good state with only these folders as they are now (`-`: none); each run has its own page folder |
| `node tools/long.mjs alone\|go\|rounds\|seeds\|all` | days alone, put away and gone on with, seven worlds, 50 seeds |
| `node tools/story.mjs` | three phones by words over a bad line: buy, learn, lay down, chest, host goes, one comes late, save goes on |
| `node tools/size.mjs` | what each folder weighs in the page |
| `tools/shot.sh seed=5 day=2 hour=19.4 at=house with=campfire@2/1 beasts=skulk@4/0 give=axe:1 tier=high out=/x.png` | a picture of the real game at 844x390. The place for the file is `out=`, a bare path is taken for a scene |
| `tools/walk.sh "to sapling; act 1; page make; tap r_axe; wait 1; shot /x.png; look" seed=5 [blank=1]` | plays by words: `go dx dz, to kind, act s, strike s, wait s, give item n, make id, use item, hour h, page name, tap button, close, look, shot file, say, stand kind, x expression` |
| `tools/day.sh 4 1 [settings]` | the bot lives 4 days with seed 1 in about 10 s: HAPPENED, HEAVY, LIVED |
| `tools/gd.sh 50 -s tests/world_test.gd` | the log of changes, saves, late changes, 12 seeds have what one needs |
| `node tools/web.mjs` | builds `build/web`; 6 s, a minute when a shader has changed (writes web/glsl.json) |
| `node tools/page.mjs` | the built page with touches, saving, the artifact's store, no store (2 minutes) |
| `node tools/two.mjs [out=/x-]` | two built pages in one room, by touches only: door, code, join, shared work, one dies, is lifted, the host closes, the guest goes on |
| `node face/try/touch.mjs build/web`, `again.mjs` | building, chest, dragging, cards by touch; saves and worlds found again |
| `tools/shot.sh bot=story days=5 seed=5 film=<folder>/ every=3 [only=light]` (`tests/player.gd`) | follows the story: parts, Eaves, ruin, Signal. A picture every 3 s of the world; set TIME= high |
| `node tools/shot.mjs out.png 844x390@2 6 "new=1&hour=12"` | a picture of the built page |
| `node tools/coop.mjs via=relay n=3 late=6 quit=20 loss=0.1` / `via=room n=2 draw=1 shots=/x-` | bots in one world: same sums, same hour, same places. `args=falls=barnaby@9`: he goes down, the friend lifts. `n=4 days=5 quick=8 loss=0.05`: five days by four, 5 minutes |
| `node tools/slowphone.mjs cost=600 [parallel=0]` | how long a slow driver would freeze |
| `node tools/glsl.mjs lone [only=thing]` | weight of each shader |
| `python3 tools/else.py` | lines where an `else` may belong to the wrong `if` |
| `tools/calls.sh`, `node data/check.mjs`, `node data/fight.mjs` | calls of the code; DESIGN's checks |

Settings (behind `--`, or behind `#` in the page): head of main.gd. Most used: `new=1 dry=1 (nothing is kept) blank=1 (no picture) seed who day hour at give with beasts bot=day|walk botseed tier=high|mid|low nohud=1 mute=1 info=1 beat=s do= falls= quick=8 (faster) until=760 (save and go at that clock) rounds=7`.

## 8. Budget (measured 01.01., all parts together, machine without a graphics chip; no real phone has seen it)
| | now | may be |
|---|---|---|
| triangles, whole picture with sun, tier mid | 69 to 86 thousand on the island, 75 to 100 in the ruin (FOLK) | 250 |
| draws for the eye, and for the sun | 21 to 58, 15 to **40** (talk at Eaves; 34 in a fight) | 90, 30 |
| programs in a whole tour | **27**, all drawn before the title goes; 2 of them only for tier low | 25 |
| script, worst frame in each 5 s, bot alone three days | middle 1.3 ms, 9 of 10 under 2.7, once 7.4 | 4 |
| laying the land, one slice | 99 of 100 under 4.0 ms, worst 5.0, the whole 188 ms | 4 |
| biggest message, four players five days | 2713 B | 2900 |
| page without engine, packed | 3.04 MB (3042 KB) (`tools/size.mjs`) | 3.07 (3072 KB) |
| engine, packed | 9.4 MB | fixed |
| title, driver with 600 ms a program (`slowphone.mjs`) | after 3.8 s, one freeze of 1.6 s under the cover; after it the longest 143 ms in play (software drawing, loaded machine) | |

`tools/walk.sh "stand roof_sevens 9; wait 2; costs"` says what the draws are. Weight of each shader: `node tools/glsl.mjs lone`.

## 9. Traps we fell into
- `if a: x; if b: y` and `else` on the next line: it belongs to the LAST if. `for k in l: a; return b` returns in the first round. Write it on several lines; `tools/else.py`.
- `JavaScriptObject.get(k)` is Godot's own get, never the page's. Give methods of the page other names.
- The artifact's database wants document paths with an EVEN number of parts: `data/users/<id>/<key>`.
- The engine asks for a program the first time something is drawn another way: MultiMesh with and without custom data are two. Always both, always `put()`.
- No `class_name`, no editor import, no png/wav as resources: nobody runs the editor here. Binaries end in `.bin`.
- Variables taken from an untyped array need a type (`var k: String = l[0]`), else the script does not compile.
- A second press of the big button breaks off what is being done; `me.use()` a second time stops the eating. Who plays by orders (bot, tests) must hold, not press again.
- `save()` writes my own record first (`keep_me`), and every ask in `game.HANDS` sends it at once: else a chest and a pocket hold the same thing twice after a pulled plug (`tools/story.mjs plug=1`).
- A test that cannot fail proves nothing: run it once with the mend taken out (`tools/with.sh tools sh -c "sed -i ... ; node tools/story.mjs"`, in the private copy).
- At load 20 every time in ms doubles and more. Look at `uptime` before you blame anybody.
- `JavaScriptBridge.eval` is refused where the page will stand: `get_interface("Net")` and a function in web/index.html.
