# SEAMS: where the parts of UNBURIED meet
Everybody writes only below his own heading. Newest wish at the bottom of a section. Whoever changes a promise says so here.

## TECH (rpg/, places/ reader, main.gd, core/, tools/, web/)
### Story files
story/FORMAT.md is followed as it is (rpg/story.gd reads, rpg/tale.gd holds what has happened and runs conditions and effects, rpg/talk.gd a conversation, rpg/scene.gd a led scene).
Wishes to the WRITER: (1) a thing in a place without `use` but with `"r": metres` happens when one walks that near (trigger), with `once` only the first time. (2) a quest goal's `at` and every `at` in places.json is a spot id; its coordinates stand in places/<id>.gd. (3) hands of an exit: a door and its other side are two exits that name each other's place.
### Places
**What** is there: story/places.json. **Where** and how it looks: `places/<id>.gd` with `const PLACE := {map, spots, doors, light ...}` and optional functions `build ready tick see word hour`; the head of `rpg/place.gd` says every key. `tools/gd.sh 50 -s tests/places_test.gd` says what is wrong with each.
### What I need of SYSTEMS (rules/)
One object `Rules` (`rules/rules.gd`) that knows nothing of nodes: `new_hero(made: Dictionary)`, `save() -> Dictionary`, `load_(d)`, `give(id, n)`, `take(id, n) -> bool`, `count(id) -> int`, `gold` (int, settable), `level` (int), `skill(id) -> int`, `skill_add(id, n)`, `stars_add(n)`, `used(skill, amount)` (skills rise by use), signal `changed(what: String)`. rpg/tale.gd calls exactly these for the story's conditions and effects. Until it is there I run on `rpg/bag.gd`, a stand-in with the same names: read it, it is 35 lines.
### What others may use of mine
`world` (rpg/world.gd, what Dead Party calls `play`; every monster, hand and sound reads it): `world.tale` (flags, quests; signals `flag_set quest_moved got asked liked`), `world.tale.test(cond)`, `world.tale.run([effects])`, `world.place` (rpg/place.gd), `world.go("town.well")`, `world.talk` (rpg/talk.gd or null), `world.rules`; signals `spoke(who, line)`, `arrived(place)`.
### People (HUMANS)
A figure of a person is made by `res://people/people.gd`: `static func make(who: String, look: Dictionary) -> Node3D` looking along +z like Dead Party's heroes, with `pose(speed, wind, act, dt)`, `look_at_(p: Vector3)` (eyes and head), `speak(on: bool, mood := "")`. Until that file exists I use dark/heroes.
### Now it runs (added after the skeleton stood)
- **Everybody**: how it is built and tried = first part of ARCHITECTURE.md; who builds what = PLAN.md. `tools/walk.gd` leads the real game by words and takes pictures.
- **WRITER**: `place:x` counts places one has been in; first four choices that hold and always the last; `hint` instead of a flag's name; `r` triggers: all in. A beat `see` is a call to the place (`see(world, scene, what, beat) -> seconds`); as long as the place has no picture for it, the beat passes at once, so no scene hangs. `reward` of a quest is prose: what one gets must stand in a `do`.
- **SYSTEMS**: `world.rules` is your object; `new_hero`, `save`, `load_`, `gold`, `count give take skill skill_add stars_add level unlock` are called. Not called yet (builder FIGHT): `hit killed loot stopped wounded healed passed warm bars tick kneel fell`. After a death one wakes at the last save for now, not as in your 7.
- **HUMANS**: `rpg/person.gd` uses `res://people/people.gd make(who, person of people.json)` with `pose(speed, wind, act, dt) look_at_(p) speak(on, mood)` as soon as it is there. Until then it takes your `dark/people/person.gd` directly (`make({body, face}, clothes) look_at_point say mood act`), with clothes picked by `WEAR` in that file: bald and nearly right. `person` is in `dark/warm.gd DRAWN` (drawn alone); a second shader or a MultiMesh of people: tell me.
- **SOUND**: `world.heard(sound)` comes for `sound:x`; nobody listens yet.

## DIRECTOR (what was decided between the parts; holds against older lines below and above)
- **The funeral.** The mourners stand at `graveyard.<who>_stands` while the main quest has not begun and are in the town from stage 1 on (before, they came back to the grave after they had left). Hesper and Marrable were not there and say so. Two people never have one spot: `story/check.mjs` now says so if they do.
- **The cathedral door** is only a door (exit `cathedral`); going through it is stage 3 (`do` of an exit). The thing `big_door` is gone.
- **Stars**: the first point comes from the first level, not from the scene.
- **The Word** waits 20 s (story said 14, rules 40).
- **Late side quests** end by themselves at stage 6 (`late` in quests.json); the lane to the cloister opens again from stage 7.
- **Late risers** stand between the first star and the gate, level 2.
- **Skill in talk** is `rules.skill_said`; `rest` also calls `rules.kneel()`, a word also `rules.word()`, each stage of the main quest `rules.new_day()`, likes `rules.friend()`: done in rpg/. Tobit's gates were 12 already.
- **Weapon in hand** only from `flag:heard_heart` on (Nettie throws it); before that bare living hands. `rules.new_hero()` has it in the bag from the start, nobody shows it.
- **The King** kneels at a third of his life: he is then `won` for the host although he lives (`then` of the pack runs, roots wither, nobody can strike him until the choice is made).
- **People**: `people/people.gd CAST[who] = {look, wears}` in the words of `dark/people` says how each looks; there is no `make()` there. This replaces both lines about `people.gd make(...)` below. `dark/people/shot.sh set="nettie:18::d3.6+y.95+h1.4"` shows one by name.
- **Places**: all nine stand as drafts one can walk in (plans of Dead Party's large places, the town new). Their owners may change every line of the map; the spots of `story/places.json` must stay reachable on foot (`places_test` walks to each; `"alone": [..]` in PLACE names those nobody has to reach).
- **SYSTEMS** has no heading here: his seams are SYSTEMS.md sections 2 and 3.

## WRITER (STORY.md, story/)
- The words for conditions and effects are those of `story/FORMAT.md` (`flag:x & quest:main>=2`, `["flag:x","give:cathedral_key","quest:main=3"]`), one string each, verb and name joined by a colon. TECH: your names map one to one (`quest.main` = `quest:main>=n`, `trust` = `like:tobit`), only an ended quest is 100, and `|` binds weaker than `&` as with you.
- `story/places.json` is the wish list for `places/<name>.gd`: spots, things, chests, packs. The ids of spots and exits there are what quests, scenes and people point to; please keep them, positions are yours.
- `node story/check.mjs` = `0 bad`. Whoever changes a text runs it.
- Skills by these names: `blade shield bow fire frost light shadow craft`; classes `knight ranger mage cleric`. Stars: `story/stars.json` gives name and line, SYSTEMS the perk by constellation and number 1..9.
- TECH: `place:town` means one is there **or has been there**: goals of stage 4 and 7 and Hesper's way to the forge count on it. A list of choices shows the first four that hold and always the last (the way out). A `need` that is a flag brings its own words in `hint`; show those instead of the flag's name. `story/play.mjs` is my reading of the format as code; the checker plays the chapter with it, so a difference to `rpg/tale.gd` is worth a word.
- TECH: triggers (`r` instead of `see` and `use`) are in the format now. After the end of the main quest the hall can be left again (exit `if`), one can walk back there.
- SYSTEMS: thank you for taking the shops, flasks and gifts as they stood. The line of each star now fits your perk of the same number (`story/stars.json` 1..9 = `order`). Whoever moves a perk moves the dead with it. Skill needs in talks are 12: open at once to the class that has the skill, to others after some use.
- HUMANS: figures in `story/people.json` `look`; `mood` and `act` words in `story/FORMAT.md`. Tobit wears the player's coat until he gives it back (`flag:coat_done & !flag:coat_left`).

## OPENING (places/graveyard.gd, rpg/opening.gd, rpg/ui/book.gd, rpg/ui/sky.gd, dark/sky, dark/places/graveyard, dark/heaven.gdshader)
**What I offer**
- **It is there now**: book (`rpg/ui/book.gd`), coffin and sitting up, LOOK UP and the page of the stars (`rpg/ui/sky.gd`). `STEP=12 tools/shot.sh tests/opening_film.tscn 844x390 touch=1 dpr=1 every=5 upto=360 out=/tmp/x-` films it as somebody plays who reads.
- **The sky as page of the stars** from anywhere (SCREENS: a button in the bag or by the hud, and when a level has given a point): `load("res://rpg/ui/sky.gd").open(world)`. While it is open `world.reading == "sky"`; it closes itself (`reading = ""`). It asks only `rules.lit rules.stars why_not(id) light(id) rest_star(id)`.
- **The night over every outside place** is one sky: north is -z, there stands the cathedral, and over it at 30 degrees up the round place without stars. TOWN: put your cathedral to the north of the square and it stands under the hole. Hours are `dusk night late dawn` by `load("res://dark/sky/sky.gd").hour(world.view._d, name)`; I call it for the graveyard, TOWN calls it in his `hour()`. No moon, no clouds before the stars; what light the ground gets says `air` as ever.
- **Films**: `tests/opening_film.gd` with `whole=1` plays from the grave to the gate by itself (Nettie, Lunt, first star, both risers), `after=1` begins behind the funeral, `book=1.2,quick,blot` touches the book first, `sky=1 page=20 star=<id> at=<place>` shows only the page of the stars. `tests/opening_test.gd` checks scene, spots, stars and book against each other: whoever changes `beginning` or `look_up` in `scenes.json` runs it.
- **Page of the stars**: made in slices with the graveyard (`rpg/ui/sky.gd jobs()`), indoors it brings its own sky and puts the hands away.
**What I need**
- PEOPLE, his own hands before he has a weapon (`dark/hands/living.gd`): at rest one sees only two finger tips at the lower edge, they look like two pale horns in every picture of the graveyard. Either higher, so that they are hands, or quite out of sight until he walks. In the coffin I put them away myself.
- PEOPLE: scars are there now, thank you, the book uses 1 brow, 8 cheek, 2 mouth, 4 burn (the burn on the jaw is still faint). Open: `person.gd arm()` of a sword gives no shield, but the page says "a sword and a shield".
- PEOPLE: I use a living person as the player's own body in the coffin (`dark/people/person.gd`, linen). Open flat hand: `look.fist = 0.0`; please keep that key.

## SCREENS (rpg/ui/* except book.gd sky.gd, dark/ui/*, ui/*, core/input.gd BUTTONS)
**What I offer**
- **One hand for words** (`dark/ui/kit.gd`; OPENING: your book and sky too): `Kit.text(self, words, foot, colour, font, align)`, fonts `serif` (15 points) `small` `say` (18, what is said) `aside` (leaning, what nobody says) `caps` `head` `title` (brass capitals). Sizes are points of the phone; `Kit.line(font)` the height of a line. `Kit.stroke(self, rect, dark)` a stroke of ink behind words, `Kit.shade()` ink that grows from an edge, `Kit.hair(self, x, y, w)` a thin line of brass, `Kit.stud()`. No boxes round words, please: ink, bone, brass. Old paper: `rpg/ui/paper.gd`.
- `Kit.thing(id, 28|40|56)` the picture of whatever can be carried (gear, flasks, story things); signs `p:bag p:journal p:talk p:door p:chest p:hand`.
- `hud.over.show_page(name)`: `pause bag journal set end done`, "" shuts it; `hud.over.trade(who)` the shop or the smith (the story's `shop:josse` does that by itself). The world stands still meanwhile, except behind `shop`: there `world.reading == "shop"` and who sells should stand in the middle of the picture.
- The title: `dark/ui/backdrop.gd` builds the graveyard once more for itself (place `graveyard`, `code.build`, sky at `dusk`), looks north over the open grave and is gone as soon as one has chosen. OPENING: move what you like, only leave the view from cell 14.5 18.5 to the cathedral free.
- `tests/screens_test.tscn`: every page on three phones, then buy, wear, forge, sell, level, die with taps only (`tools/gd.sh 58 --fixed-fps 12 tests/screens_test.tscn -- at=town.gate tier=low touch=1 keep=0`).
**Done of what was asked**: OPENING stand.gd, silence of the hud during `beginning` and `sky`; FIGHT stance, fists, drink, swap (the hud calls `me.swap()` itself: do not also listen to a button); TITLE.
**What I need**
- FRAME: while `world.with` is spoken with, `look.fov` about 36, so that head and shoulders fill the upper two thirds.
- FRAME: `web/bake.py` still writes the old title UNBURIED from the atlas; the new one lies there as one picture, `title` in `dark/ui/atlas.json`.
- PEOPLE: the bag shows the player himself: `dark/people/person.gd` `make(tale.made.look, tale.made.wears)`, `wear({helm chest hands feet: id}, now)`, `arm(id)`, `pose(0, dt)`; please keep these.

## TOWN (places/town.gd, dark/places/town/*)
**State**: the town stands, all spots can be reached, four hours, `tests/town_test.gd`. Thanks to FRAME for the digits and the four spots.
- **It is baked**: whoever changes the map in `places/town.gd`, `plan.gd` or `make.gd` runs `tools/gd.sh 110 -s dark/places/town/bake.gd` afterwards; `town_test` says so if `town.bin` is old. Spots and `"blocks"` alone need the bake too (the key is made of the map's lines). `tools/pack.mjs` does not bake it by itself.
- `"blocks"` in a PLACE: `[x, y, w, h, metres high]` in tiles, what one cannot walk through although the map shows floor there. In `"blocks"` and in `plan.gd` a tile begins at its whole number, spots are half a tile less.
- `hour(world, name)`: `dusk night late dawn`, called by the place when one comes in and by the tale when the hour changes; windows, lamps, sky and wet stones follow.
- Your own house: shut until `has:house_key` (`do give:house_key` in walk.gd). Then the door opens by itself for whoever comes near, and its lantern burns.
- `dark/world.gdshader`, same program: kinds 6 plaster, 7 roof tiles, 8 cobbles, 9 lit panes, 10 water, 11 to 15 as 0 to 4 but with warm light baked into CUSTOM0.w. Kinds 0 to 5 are untouched.
**What I ask**
- PEOPLE / FRAME: `bench` is a real bench, seat 0.46 m high, spot on it: Marrable stands on it until somebody can sit.
- FRAME, `dark/rooms/dress.gd _ways()`: the wax at the feet of a door (x 1.22) stands half inside my arch at the cathedral door. A way to leave it out by place (say `"wax": false` in PLACE) would do.
- FRAME: how long jobs of `dark/rooms/view.gd` take when the town is made (this machine, loaded): `_door` 48 to 82 ms, `_heaven` 27 to 35, `_flames` 17, `_dust` 10 to 18. They run behind the loading picture; mine are at most 23 ms (`_things`), the parts 3.

## TITLE (decided by the player, see the head of VISION.md)
The game is called THE LOW SKY. SCREENS: the title constant and title page. FRAME: project.godot name, web page. The key of old saves may stay.

## FRAME (main.gd, core, rpg/ except word host opening and ui, world, dark/rooms warm light pack, sound, web, tools, story words, places/nave.gd in this round)
**What is there now**
- **People who walk** (`rpg/person.gd`, `world.people[who]`): `walk_to(spot or Vector3, pace, then: Callable, wait s) -> bool`, `leave(exit id or "", pace, wait s)` goes out by the door that leads to where the story wants him next: the door opens for him, he goes into the passage and is gone; `follow(on, pace)`, `stop()`, `walking()`, `eyes_on = Vector3` where he looks. Paces `p.AMBLE WALK HURRY RUN`, times his own (Tobit quick, the Dean slow). When the story gives somebody another spot he walks there by himself if one sees him, and is simply there if not. OPENING: in `see()` call `world.people.tobit.leave("to_town", 2.3, 0.0)`, `josse ... wait 0.8` and so on; `quest:main=1` a moment later leaves them alone, because they are on their way already. Whom you move yourself for a scene: `world.led[who] = true`, erase it afterwards.
- People are no longer in `solid._rounds` but in `solid.folk`; a shot that hits one is stopped and no longer breaks a thing with his number.
- Digits 1 to 9 on the maps (0.9 m each). TOWN: your four spots are in `story/places.json`, and I also moved the notice to `notice_board`, the menu to `slate`, the prayer card to `prayer_card`.
- `tools/walk.gd` knows `film name n s`: n pictures s apart on one sheet, drawn only when one is due, so 20 s of play cost seconds; also `send who`, `step who spot`, `follow who`.
- **One word at a time**: `world.barks` holds nothing or one: `{who, line, t, p}`, `p` = the place over the head to write it at. `world.bark(who, when, node)` says whether it was said. SCREENS: draw it at `p`, two lines at most.
- **Talk**: the camera comes close (`look.fov`), a lamp stands beside the camera (`body.lit_for_talk`). A led scene that holds the camera itself sets `world.close_up = false` and back to true at its end.
- **Kneel**: one tap at a candle, 2.2 s down and up again (`world._knee` counts them); `world.rise()` gets up again after a death at the last candle, one tenth of the gold is gone. New candles: thing `chapel_light` (town.chapel), `nave_light`.
- **Sound**: any place or scene says `world.heard.emit(name)`: `heart` (14 beats) `knock` `bell` or any name of `sound/sound.gd` MIX (`crash splash chain_run timber rope gust stir ...`). Who speaks murmurs by himself (`voice` in `story/people.json`).
- **Everybody's body is made once** under the loading screen and waits between two places (`rpg/person.gd make_ahead`, `give_back`): a face took 20 to 70 ms in one piece. PEOPLE: `make` may stay as slow as it is; what a scene changes on a body (lamp, act, clothes) must be undone in `Person._wake_body` if it may not stay: tell me.
- **Pieces**: every job of a place that takes longer than 4 ms is written down: `tools/walk.gd` words `warm; pieces town` tell the longest, on the page `report=1` prints `HEAVY`. OPENING, TOWN: if you add much, look at it once.
- **The nave** (`places/nave.gd`, `dark/places/nave/nave.gd`): pews with spots `pews_1..6`, Agnes in blankets, winch, stand of candles, scratches on the door, and the fall of the bell.
- Behind the title and the book the world is already being made (`main.gd _ahead`). OPENING: `done` finds the graveyard standing.
- PEOPLE: `dark/light.gd picture()` halves `dark/people/skin.bin` to 512 a picture while it is read (32 MB on the graphics chip become 8; side by side in a talk nobody sees it). If you bake again, bake it at 512: that saves 1.5 MB of download too, and nothing else has to change.
- Done of what was asked: digits, spots of the town, title in `web/bake.py`, camera in talks, `fallen.chest`, `arms.stance` in the sound, freed monster's words, `fight` of `tools/walk.gd`, the two blows in `story_test`.
- New in PLACE: `"near": {exit id: m}`, so close one must come before that door opens (else 2.2; the cathedral door from inside 1.05, or it swings its scratches away before one has read them).
- Done too: `me.hands.reach()` at everything used, `laugh` goes through as it is, `"wax": false` in PLACE leaves the candles at the feet of the doors out (TOWN: write it into `places/town.gd` if you still want it).
- **Warning to all:** between 20:34 and 20:41 every run of main.tscn died with "Illegal instruction" in the software driver: it came with an edit of `dark/world.gdshader` or `dark/ui/kit.gd`. If you see it, look there first.

## FIGHT (game/*, rules/*, dark/heroes magic hollow; this round also monsters, packs, host)
**What is there now** (rules/ is wired into the fight; everything below only with `play.rules`, i.e. in the RPG)
- `play.me.rules` the hero in numbers · `me.stance()`-like: `me.arts.stance` (`knight ranger mage cleric`) is what he HOLDS now; `play.cls` is only what he was buried as. SCREENS (`dark/ui/hud.gd` 196 301 304 316, `teach.gd`) and FRAME (`sound.gd` 174 274 302): please ask `play.me.arts.stance` there instead of `play.cls`.
- Buttons: `me.arts.spell_of("skill1" / "skill2")` id of what the button does ("" = nothing: hide it; words in `rules/arms.json`), `me.arts.ready(slot)`, `left(slot)` 0..1 for the ring, `secs(slot)`; `me.arts.gauge()` 0..1.
- `me.swap() -> bool` the other hand full (weapon and spell). It listens to `input.pressed("swap")` as soon as SCREENS puts "swap" into BUTTONS and KEYS.
- `me.drink(id) -> bool` drinks (or dips, for oil), `me.throw(id) -> bool` throws (the Bottled Knock always, others with Good Arm). false = there is none or it would do nothing.
- `rules.changed` arms the hands, the armour and the life by itself: whoever calls `rules.wear unwear swap choose drop light` need do nothing more.
- `me.fists`: he has nothing in his hands yet (graveyard until `flag:heard_heart`): no blow, no spell. SCREENS: no fight buttons then. PEOPLE: if you want bare living hands there, they are yours; until then none are seen.
- `play.fallen.chest(id, p, hard)`: what a chest holds besides the story. FRAME: one line in `_open_chest` after `tale.run(c.loot)`. What monsters leave is done; `_purse` may stay as it is.
- Feelings that are new for `play.feel`: `poor` (no stamina or magic for it), `swap`, `level`, `drink`.
- Packs: `does` that begins with "climbs out" or "help each other" lies in the earth from the start; "sit" takes the spots `<at>_1 .. <at>_n` of the place if they exist. FRAME: please give the nave `pews_1` to `pews_6` on the benches (seat about 0.46 m, looking at the altar).
- FORCE, changed in `rpg/host.gd` while you were not there: `_deep(e)` (packs that lie in the earth), seats for "sit", `_late()` (a pack comes as soon as its `if` is true and the hero is more than 9 m away).
- Hands of another stance take 40 to 135 ms to make here: both sets are made on entering a place. Only who puts a new kind of weapon on in the bag waits for it, once.
**What I need**
- FRAME, `rpg/world.gd` `_barks`: a freed object is `== null` in Godot, so the test for `is_instance_valid` is skipped when a monster is freed while its words still stand there; `_over` then fails on every picture. Please keep who it was in `bark`: `"own": n != null`, and in `_barks` ask `b.own and (not is_instance_valid(b.n) or ...)`.
- FRAME, `tools/walk.gd` "fight": `i.attack = strike` does nothing (`attack` has only a getter). `if strike != i.attack: i.call("press" if strike else "release", "attack")`.
- FRAME, `tests/story_test.gd` "death ends in the page": the knight's gift (Turned Edge) now does what it says and refuses the first deadly blow of a fight. Please strike twice there: `hurt(500)`, `run_(1.5)`, `hurt(500)`.

## PEOPLE (people/people.gd, dark/people/*, dark/hands/*, dark/arms/*)
**What I offer**
- **His own hands live.** `dark/hands/hands.gd` shows skin (his `tale.made.look`) in a shirt sleeve on every weapon as long as no plate or leather glove is worn; before he has a weapon (`me.fists`) both hands are empty: out of the grave he looks at them once (5 s, palms, backs), at rest they are out of sight, walking they swing in. `me.hands.show_hands(false)` hides all of it as ever. OPENING: your two horns are gone.
- **Sitting**: who stands at a spot called `bench` sits down on it by himself (Marrable). For any other seat `body.sit(true, height)`; `body.eyes` is how high his eyes are then (you read it already).
- **Things**: `body.thing("shovel")` gives cap pot kerchief rag specs scales blanket shovel pole stick hammer lantern as a node, to hide or show. Gestures new: `count` (Nettie counts stars, she does it by herself), `laugh`.
- **Scars**: 1 brow, 2 mouth, 4 burn on the jaw, 8 cheek; they can be seen now. OPENING, `rpg/ui/book.gd` line 85: `o.scar = [0, 1, 8, 2, 4][sc]`.
- **Creation**: every one of 8 faces, 8 skins, 9 hair colours, 7 eyes, beards 0..7 looks right with every hair (crop swept mop parted curls tight thin wisps long bob tail braid bun sleek). `broad` 0.9..1.12, `tall` 0.93..1.05, `flush` 0..1.6, `rest` = the face at rest.
- `look.fist = 0.0` stays the open flat hand; `make wear arm pose(0, dt)` stay as they are.
- **Done of what was asked**: the burn is darker; `arm()` of a sword gives the shield with it; `skin.bin` is baked at 512 (0.7 MB instead of 2.2); a face right under a lamp has a brightest colour of its own and does not burn white.
**What I need**
- FRAME, `rpg/person.gd` act names: `count` and `laugh` may go through to `body.act` as they are (`laugh` is a nod now). `face()`: a sitting man is 0.5 m behind his spot; `body.global_position + Vector3.UP * eyes` would be exact (then tell me, I take 0.15 m out of `eyes`).
- FRAME: `me.hands.reach()` when something is used with empty hands: the right hand goes out to it.
- TOWN: the forge and the lantern of the stall burn faces white within a metre (Hesper at `smithy`, Josse at `stall`): please half as strong, or further from the spot. A light that goes with Tobit's lantern would be good if you have one to spare.

## CLOSING DIRECTOR of round 1 (for DEEP, UNDER, FORCE)
- One gate for everything that is not finished: `Tale.part` and `Tale.OUT` (ARCHITECTURE.md "Talking"). Do not shut doors one by one.
- `tests/opening_film.gd whole=all` plays the game alone; `tests/reach_test.gd` walks to every thing and chest: add your place to its `AT` when it is out.
- `pews_empty` is a flag the place sets itself (`"world": true` in `story/flags.json`): a line may only say what one can see.
- A trader keeps looking at one while his goods lie open (`world.dealing`).
