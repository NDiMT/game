# How it is built
DESIGN.md says what the game is. This says where things live, who owns them, and what they promise each other.

## Laws
- **Nothing depends on the editor's import.** The web page gets the project as plain files (`game.json`) and Godot runs them as they are. So: no `class_name`, no `.import`, no `.png`/`.ttf`/`.wav` as resources. `preload`/`load` only `.gd .tscn .tres .gdshader`; everything else through `core/files.gd`. Binary files end in `.bin` (also `.png .wav .ogg` are packed, but must be read by hand). `tools/web.mjs` lists what is packed.
- GDScript warns late: give a type to every variable that comes out of an untyped array or dictionary (`var d: Vector3 = m.p - p`). Run `tools/check.sh` after each change: one file that does not compile makes the engine hang without a word.
- 1 unit = 1 m. **yaw 0 looks along -z**, forward = `(-sin yaw, 0, -cos yaw)`. Pictures of monsters and heroes look along +z, so their node has `rotation.y = yaw + PI`.
- There is no physics engine and no engine light in use. Bodies ask `world/solid.gd`, light is `art/light.gd`.
- Whoever changes a promise below changes this file and tells the others.

## Who owns what
| | files | may be replaced freely | must keep |
|---|---|---|---|
| **ART** | `art/*`, `tools/bake/*` | meshes, materials, how anything moves and looks | the calls listed under "Pictures" |
| **GAMEPLAY** | `game/*`, `world/shapes.txt` | numbers, classes, items, monsters' minds, boss | `play` as the screens see it, the messages |
| **INTERFACE** | `ui/*`, `sound/*` (new, empty), icons, `core/input.gd` BUTTONS | everything drawn over the world, all sounds | `menu.chosen`, reading `play` only |
| **lead / foundation** | `core/*`, `net/*`, `world/*.gd`, `web/*`, `server/*`, `tools/*`, `main.gd` | ask before changing | |

Shared lists that several touch, one line each, appended at the end: `Table.MONSTERS`, `Table.KINDS` (never reorder: the number travels), `Table.READY`, `Room.THINGS`, `Run.MIXES`, `Mats.WHO`.

## A frame
`main.gd` polls the line and calls `play.tick(dt)`; `play` moves the own hero, on the deciding machine runs `host.tick`, else takes what the host says (`_sync`), moves friends, shows monsters, and builds the next room for 4 ms.
`core/look.gd` draws `look.world` through `look.cam` at art resolution into red = brightness, green = depth, blue = outline number; `core/screen.gdshader` makes four tones, Bayer dither that slides with the camera, and outlines; `look.hud` is drawn over that in palette colours, at the same pixels; the whole is blown up by a whole number.

## Pictures (ART)
Every 3D shader includes `art/shade.gdshaderinc` and ends with `ALBEDO=put(brightness 0..1.25, distance, number/255)`: brightness is bent for the screen, depth (exp(-.125 d)) and the outline number go out bare, because 4.8 gives a viewport's values back as they were written (bent numbers under 60 came back as 0: no outline). `lamps(place, normal, view, gloss, low)` gives (diffuse, shine) of the 12 nearest lamps with shadows from the floor plan. `tone_of(material)`: 0 dark cloth, 1 mid, 2 bone, 3 always light, 4 always black, 5 light metal, 6 dark metal, 7 stone, 8 floor, 9 wood, 10 vault. Outline numbers: `Mats.WHO`; 0 = the building (no outline). `look.gain` is a global exposure.
- `art/visuals.gd make(kind, id)` -> Node3D of a monster: `set_state(name, k)` each frame (`sleep idle walk`: k = seconds; `wind strike after rise stun`: k = 0..1 through it), `hurt(dir)`, `die()` (frees itself), `anchors` (`head` always, `mouth`, `hand`), `tall`. A new kind is one file `art/monsters/<kind>.gd` extending `base.gd` (see `slime.gd`); until it exists the slime stands in, in another size. Also: `how` (name of the move), `fly` (metres over the floor), `opened(k)`, `loot(k)`, `mark(bits)` (1 burns, 2 slow, 4 frozen, 8 rot, 32 an eye over it: it saw you), `rule(name)` for elites. Monsters and heroes look along +z, hands and weapons along -z. **The wind-up must be readable from 10 m**: `k` reaches 1 at the very moment of the blow.
- `art/hero.gd` (a friend): `setup(seat, cls) pose(speed, side, pitch, dt) act(name) carry(on) arm(weapon id)`, anchors `head hand_r hand_l arm`. Stands and breathes by itself when nobody calls `pose`. Hidden after having walked about, it leaves its bones (`art/remains.gd`). `act` gets the deed's name as GAMEPLAY gives it to `player.do(name)`: ignore what you do not know.
- `art/hands.gd` (one's own): `setup(cls) move(speed, bob, turn, fall, dt) act(name) show_hands(on) arm(weapon id) tip()` (where magic leaves). The blow lands `Table.SWORD.at` = 0.13 s after `act("swing")`. Both take weapons from `art/arm.gd setup("w:<family>:<element or ->:<grade 0..3>" or "shield:<grade>", who, near)`.
- `art/skull.gd setup(seat) bite()`; `art/signs.gd make(offer, door)`: painted faces from `art/signs.png.bin`, painted anew by `tools/art/portraits.sh` when a monster changes; `art/dress.gd` hangs flags, chains, ribs, rubble and piles of coins into a room (looks only, nobody bumps into them); `art/fx.gd` one cloud of bits for everything: `burst(place, number, speed) throw ink stain`.
- `art/props.gd make(thing)`; nodes may have `act(name, k)` and must have `smash()` if the thing has hp. Sizes for bodies are in `Room.THINGS`, keep both alike.
- `play.view.light.add(place, strength, seconds)` -> id, `move(id, place)`, `remove(id)`: flashes and glowing shots.
- **Meshes** are baked from signed distance GLSL: `art/sdf/*.json` `{name: {src: [glsl files], parts: {part: {fn, box [min, max], cell, tris, scale, at}}}}` (`fn` is `vec2 fn(vec3 p)` = distance, material); `node tools/bake/bake.mjs name` writes `art/mesh/name.json`; use `Files.mesh("name/part")`, `Files.mesh_at("name/part")` puts a part back at its joint. More keys: `all` (for every part), `bones` `{bone: [parent, x, y, z]}` (at most 16; one mesh `name/all`, moved by `art/rig.gd`: `rest turn shift size pose at hang`), `grades` n (`GR` in the GLSL is 0..n-1, one mesh each), `share` (part of the triangles in the coarse mesh for far away, 0 = none) and `away` (metres from which it is used). A MultiMesh changes to the coarse one as a whole. All meshes are read ahead (`Files.warm`): 4.3 MB now, 0.4 s natively; stay under 6 MB.
- What a room costs: `tools/art/rooms.sh` prints it, with `what=1` split by mesh. Now 30 to 57 thousand triangles and 20 to 95 draws alone in a room, up to about 80 thousand with IT or eight monsters and three friends close by.

## Pictures the fights need (GAMEPLAY asks, ART answers)
GAMEPLAY keeps simple stand-ins; ART may replace every file named here as long as the calls stay.
- **Deeds** `hero.act(name)` and `hands.act(name)` get: knight `swing` `swing2` `heavy` (third, slow blow) `poke` (spear) `shieldup` `shielddn` `bash` `throw` `catch` `leap` `slam`; ranger `arrow` `draw` (starts pulling, 0.6 s) `pierce` `knife` `trap` `volley`; mage `bolt` `ring` `fireball` `blink`; cleric `censer` `bead` `circle` `light`; everybody `dodge` `hurt` `grow` `bite` `switch`. `setup(seat, cls)` is called again when somebody takes another class.
- `art/spells.gd shot(kind)` -> Node3D looking along -z, moved by the game; may have `gone(hit)` (then it frees itself). Kinds: `arrow` `pierce` `knife` `bolt` `orb` `fireball` `ember` `bead` `shield` `wave` `trap` `eye` (watcher) `bone` (IT) `gob`.
- `art/spells.gd zone(kind, r)` -> Node3D on the floor, `age(k)` 0..1 through its life, `gone()`. Kinds: `circle` `fire` `frost` `snare` `volley` `smoke` `decoy` `warn` `cone` `line` (warnings on the floor: round, ahead, a lane; looking along -z; k reaches 1 when the blow falls: must be clear from 10 m) `ring` (a wave of the floor that grows, the game sets `reach(r)`).
- `art/spells.gd flash(play, kind, from, to, size)` once: `hit` `crit` `spark` (from -> to) `burst` `nova` `slam` `heal` `block` `shatter` `take`.
- **Monsters**: kinds as in `Table.MONSTERS`; `slimelet` is a small slime, `grave` one of ITs roots (stands still, `wind` when it feeds). `set_state(name, k)` also gets `strike` for as long as a charge or a roll lasts, `stun` (k 0..1), `flee` (imp with the bag; k = s), `hang` (bats asleep under the vault; k = s), `open` (watcher or IT showing the soft place, k 0..1). `visual.mark(bits)` when it exists: 1 burns, 2 slow, 4 frozen, 8 rot, 16 held; `visual.rule(name)` for elites: `armoured splitting thieving loud`. A move's name comes in `visual.move` (e.g. IT: `bite` `stomp` `spit` `swallow` `leap`; clerk: `stamp` `forms`; watcher `eye` `sweep`) if the picture has that variable.
- The start room has one `art/hero.gd` of each class standing there (`play.statues`); one becomes it by "use". `spikes` move: `act("up", 0..1)`.

## Rooms
`world/shapes.txt` explains its own letters; copy a block, change it, run `tools/gd.sh 58 -s tests/world_test.gd`: it says what cannot be reached. At least 2 doors out; a room should have something to stand behind, something high or low, and 4+ `m` places.
`Room.make(spec)` -> `{w, h, hgt[], ramp[], walls, doors [{id, x, y, z, dir}], things [{id, kind, x, y, z, yaw}], liked [[x,y,z]], torches, boss?, inner}`. Door 0 is the way in. Behind each door lies a passage of 6 m; it is the same piece in the old and in the new room, and `Room.carry(old, door, new, p)` moves a body over, so nobody sees the change.
`play.solid`: `move(p, step, r) floor_at(p) fits(p, r) sees(a, b) ray(a, b, things) -> 0..1 thing_near(p) shut{door: bool}`. `play.nav.toward(from, to, r)` -> next point, `reach(a, b)`.
New kinds of things: a letter and a line in `Room.THINGS` (`r` radius or 0, `h`, `hp` if it breaks), a picture in `art/prop.gd`, what it does in `play._smash` or in a new event. Things one uses: `play._near_thing`, `play.use`.

## The run (GAMEPLAY)
`Run.offers(seed, path)` -> what waits behind doors 1..3: `{shape, kind "fight elite shrine merchant treasure boss", lead, waves [{kind or "kind:rule": number}], pay "skill item weapon gold life" or "", at, floor, risk 0..3, luck 0..3, purse, dark}`. Everything about the rooms follows from (seed, path); only these travel. `Run.sign(offer)` is what the board may tell: a dark door hides everything and pays better. Two rooms without a fight never follow each other; before IT a merchant or a shrine is always among the doors.
Phases (`play.phase`): `calm` (nobody has noticed) -> `fight` -> `clear` (signs, cards, doors count) -> `go` (door open) -> `shut` -> next room; `over`, `won`. Decided in `game/host.gd`, which runs on one machine only, but may start on any other at any moment: whatever must survive that belongs into `host.world()` and `take_over()`. `count` runs while at least half stand at a door. A chest may go from `clear` back to `fight` (`spec.ambush`).
- **Who decides what.** The host: where monsters are, their life, their next blow, waves, doors, skulls in arms. The attacker's machine: what he hits and how hard (`player.strike`, shown at once, claimed in one `hits` event a frame; the host only caps it). The victim's machine: whether a blow reaches him, at the moment he sees it. So a sword never waits for the line and a dodge that looked right is right. A monster whose life is used up here is `doomed` for up to 1.5 s: it can no longer hurt this machine's hero, and stands up again if the host disagrees.
- **A monster**: a line in `Table.MONSTERS` (body, `moves {name: {wind, reach, arc, dmg, dur, after, leap, speed}}`), its name in `KINDS` and `READY`, in a mix of `Run.MIXES`; own mind in `game/monsters/<kind>.gd` extending `game/monster.gd`: `think(dt)` (host; helpers `prey may_strike turn_to walk_to begin(move, to, x)`), `strikes()` and `sweeps(s)` (every machine, at and after the moment of the blow, ask only their own hero: `hits_me hurt_me body_meets_me`), `landed()` (host, afterwards), `told()` (a wind-up begins: `zones.warn`), `quiet(dt)` (its habit), `takes()` (weak places), `felt() died_here() resume()`. An elite is `"kind:rule"`, rules in `Table.RULES`.
- **Coming late, leaving**: who comes in the middle of a fight watches (`me.waiting`) until the room is clear or nobody else stands; meanwhile he chooses cards for the rooms he missed (`play.due`). Every world message is compared with what this machine saw break and die (`_broken`, `_dead`: thing or monster -> when), and after 2.5 s the host is told again or believed: somebody may have told only half of the party before he left. Monsters are numbered `step * 1000 + n`; a new host counts on from the highest he has heard of.
- **How hard**: `Table.CROWD` monsters times `Run.MIXES`, `tougher` (life), `harder` (blows), `host._more` (more monsters for more players), `host._all_waves` (what would be too many at once comes in halves). Measure with `tools/tune.mjs` after touching any of them.
- **Turns**: only `host.turn_for` monsters strike at the same time, more with more players. One that neither gives nor takes a blow for 13 s digs itself in and comes up near somebody (`host._lost`), so no fight hangs on one that cannot be reached.
- **A thing to carry**: one line in `Items.ALL`: `for` (class; none = everybody), `slot` (makes it a skill upgrade), `rare` 0..3, `lock` (teeth), `stack`, and what it does as data: `add {dmg haste cool area life move crit luck gold heal hide fire skill1 ...}`, `vs {stun slow held unaware far away: more against}`, `on {hit kill hurt dodge block skill clear enter: {heal guard gold next nova bits cool quick}}`. What changes a shape asks `kit.has("id")` where the skill is made (`game/heroes/<class>.gd`, `shots.gd`, `zones.gd`). `tests/items_test.gd` finds what does nothing or never turns up.
- **A weapon family**: a line in `Items.WEAPONS`; a weapon is `"w:<family>:<fire frost spark rot or ->:<rare>"`.
- **A class**: `game/heroes/<class>.gd` extending `base.gd`: `attack skill1 skill2 dodged dodging block enter speed`; `act(name)` plays the deed for everybody.
- **What flies and what lies**: `play.shots.fire({kind from dir speed dmg bits r pierce bounce home hit end ...})` on the shooter's machine only, friends see an echo of the deed (`play.ECHO`). `play.cast(kind, place, r, s, stick, num, flags)` lays a zone on every machine; its maker counts the damage, everybody asks himself whether he is healed. `play.flash(kind, from, to, size, share)`.
- **Rewards are personal** and never travel: `play._paid` after `clear`, `Loot.cards` from hash(seed, path, own id). Gold is one's own. `play.give` sends an event; what does not fit the friend's class becomes something as good.
- **Between runs**: `game/book.gd` (user://book.json): teeth open things by themselves in the order of `Book.locked()`.
- What others must know of a player goes into `player.state()` (absolute, small, read with `Pack.*` in `other.gd`): place, turn, life, mode, deed, bits, guard. His weapon comes as event `arm`.

## What the screens and sounds read (INTERFACE)
`play.phase since count door gold spec offers path me others monsters room link.code link.seats`; `play.me.life most guard skull waiting lying`; `others[id].called cls life most guard mode (0 up, 1 skull, 2 waits) p where`.
- **Cards**: `play.cards` = {} or `{why "skill item weapon trade pray", shop, list [{id name text rare 0..3 kind "skill item weapon deal" slot price?}]}`. Answers: `play.take(i)`, `play.give(i, id or "" = the nearest)`, `play.refuse()` (12 gold; at the merchant: done). The game does not stop; a fight does not take them away.
- **Buttons**: `play.me.arts.left("skill1")` 1..0 = how much of the wait is left, `.ready(slot)`, `.charges`; `play.usable()` "" "grab" "drop" "class" "start" "trade" "pray" "open", `play.use_words()`.
- **The kit**: `play.me.kit.ids`, `.weapon {id name text rare}`, `Items.card(id)`; `Book.teeth() locked() seen(id)`.
- `play.boss()` a monster with `hp most kind rule`, or null; `play.pings [{from kind p t}]`, `play.ping("help" "here" "loot" "run")`; `play.tally {kills rooms falls time teeth new [ids just opened]}`, `play.last_blow` for the end.
- Signals: `play.feel(kind, strength)` = `step swing dodge miss land hurt block hit kill death grow bite monster wake clear door smash boom wave card gold`; `play.said(text)`; `play.number(place, amount, "" "crit" "block")`; `play.hurt_from(place, dmg)`; `play.got(id, friend)`; `play.news(kind, args)` = every event of the line; `play.entered`.
`ui/hud.gd` shows all of this in the plainest way, as a stand-in.
Draw in a child of `look.hud` with `_draw`, in `look.pal[0..3]` only, at whole numbers, size `look.art` (422 x 195 on a common phone, other shapes too: anchor to edges; `look.resized`). Fonts: `Files.font("Jersey10")` at 19, `"Jacquard24"` at 22 or 43, no other sizes. Controls inside `hud` get no input: connect to `look.heard(event)`, turn places with `look.to_art`.
`core/input.gd`: `BUTTONS` (places from the lower right corner), `press(name) release(name) pressed(name) held(name) move take_look() touch show_use`. The hold on "use" for pings is still to be made.
Sounds: make samples in code (`AudioStreamWAV.data`, `AudioStreamGenerator`); the browser wakes sound at the first touch.

## The line
`net/link.gd` over a transport (`offline`, `room`, `relay`, each wrapped by `fault` for tests). A transport has `open(code, create) poll(dt) send(bytes) close() state why me inbox most`.
Every message is whole, about 20 a second, at most `most` bytes (2900, so that base64 stays under 4 KiB): version, clock, who decides, seats, acknowledgements, events not yet acknowledged, own state. Measured: 100 to 700 bytes with 2 to 4 players, so there is room for loot, not for poetry.
- `link.tell(kind, args, to)`: arrives once and in order, `to` = "" everybody and me, `Link.HOST`, or an id. Heard in `play._heard`. Events now, to the host: `hits steal grab drop chest`; to all: `atk halt dead wake wave clear grow smash fell cast zend fx mend say ping arm`; to one: `gold gift enter`. **Never trust args**: read them with `Pack.num/whole/text/list/vec`, which give a harmless value for rubbish.
- `link.around(id)` = two states and how far between; what one sees of others is 80 to 400 ms old, depending on the line. `link.when(id, t)` turns their clock into mine.
- The first in `seats` who is still there decides; silence of 7 s or a farewell hands over (`play._decides` -> `host.take_over`). A phone that slept comes back by itself. If the line itself dies one goes on alone.
- Joining in the middle of a fight: one watches over a friend's shoulder until the room is clear.

## Tools
| | |
|---|---|
| `tools/check.sh` | compiles every script |
| `tools/gd.sh <s> <args>` | engine without a window, never hangs. `-s tests/world_test.gd` rooms, `-s tests/net_test.gd` line, `-s tests/parts_test.gd` pieces of preparing a room |
| `tools/shot.sh main.tscn 844x390 alone=1 bot=walk seed=5 shot=/x.png at=9` | a native picture after 9 s |
| `tools/shot.sh tools/scene_room.tscn 844x390 shape=nave out=/x.png at=15,1.55,17 mon=slime:wind:0.9,slime:sleep dist=3 hero=4 hands=1` | a room, figures in poses |
| `tools/sim.sh cls=knight,mage seed=1 runs=2 lag=100 jitter=40 loss=0.05 agree=1` | whole runs with bots, no pictures, 40 to 100 times as fast as life; `v=1` talks, `map=1` draws a room that hangs, `late= quit= hop=` people come and go; all settings in `tools/sim.gd` |
| `node tools/tune.mjs cls=knight/mage,cleric runs=20 jobs=3 show=picks,doors` | many of those added up: how often cleared, how long, what hurts, which things win |
| `tools/shot.sh tools/film.tscn 844x390 alone=1 bot=walk cls=mage seed=5 film=/tmp/x from=10 every=0.5 n=12` | twelve pictures of a real run on one sheet; `path=1,1,1` begins in that room, `kit=blink+w:staff:fire:2` with these things |
| `tools/gd.sh 50 -s tests/items_test.gd`, `tests/shapes_test.gd` | things one can get; free ground before every door |
| `tools/art/stage.sh out=/x.png set="imp:wind:.9:20,hero-mage:bolt:.1:0:staff_fire_2,hands-knight:swing:.13,fx-fire:zone:.5" dist=3 cols=4 zoom=2` | figures, hands, weapons, signs, effects at a moment of a deed: what : state : moment : turn : weapon or move |
| `tools/art/rooms.sh out=/x.png set="shop:merchant:0,pit_of_it:boss:1:it::3" hands=mage in=-9` | whole rooms: shape : kind : palette : monsters joined with + : turn : friends; how far inside the door |
| `node tools/web.mjs` then `node tools/shot.mjs /x.png 844x390@2 6 "alone=1&seed=5"` | the web page and its picture |
| `node tools/coop.mjs via=relay n=3 secs=40 lag=60 jitter=40 loss=0.05` | bots play together, then their beliefs are compared; `via=room` in the web page with a stand-in for the page's room; `late= quit= nap= shots= args=life=20` |
| `node tools/touch.mjs /x` | real touches on the page: menu, code, two thumbs and a finger |
| `node server/relay.js 7777` | the relay; clients: `relay=ws://host:7777` |

Settings after `--` or in the page's address after `#` are listed in `main.gd`. Pictures here come from software drawing: they say nothing about speed on a phone.
Export: `export_presets.cfg` has Linux and Android; both need the include filter there, or the game's own files stay out.
