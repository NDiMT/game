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
