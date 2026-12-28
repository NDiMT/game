# PLAN: the final build plan
**Where we stand.** The chapter can be walked from the grave to the King in the real game: nine places stand as drafts, the whole text is in and is played to the end 400 times by `story/check.mjs` and 60 times by the game's own reader and rules (`tests/chapter_test.gd`), eight people stand in their spots and can be told apart (`people/people.gd`, first cast).
**What it is not yet: a game.** The rules do not touch the fight. The town is a flat yard. Mouths are wrong. Nobody walks. Screens are Dead Party's. Nothing has been played by a person.

**What we are after** (VISION.md wins over this file): the first look out of the coffin; a town one wants to walk through with nobody chasing one; people who are funny and mean it; a sky that keeps the score. Not more things: fewer, finished.

## Rules for everybody
1. **Touch only your own files** (each heading names them). Need something else: write it under your heading in SEAMS.md with the exact call, and go on with a stand-in. A decision there under DIRECTOR holds.
2. **Before "done"**: `tools/check.sh`, `node story/check.mjs`, `chapter_test`, `story_test`, `places_test`, `rules_test`, all 0 bad; your own `tests/<part>_test.gd`; and **pictures you have looked at yourself**, 844 x 390, `touch=1`, taken with `tools/walk.gd` **in the real game**, not on a stage.
3. **Shaders: 57 of 57 are used.** Who wants one names one that goes. Vary with parameters, vertex colours, textures. FRAME alone edits `dark/warm.gd`.
4. Never more than 4 ms in one piece while one plays. Nothing is made when it is first seen: make it with the place.
5. **Finished in small.** What does not get good goes, with everything that points to it. No star, item or line promises what the game does not do.
6. Text: at most two lines of 90 letters on a screen, first spoken line within half a second, any line skipped with a tap. `check.mjs` and `chapter_test` measure the length.
7. Four cores for all: one heavy process each, single commands under a minute, pictures with `STEP=20 dpr=1`.
8. No commits, nothing published, nothing outside `/home/user/game/rpg`.

## The nine builders

### 1. FRAME (and sound)
**Owns** `main.gd` `core/*` `rpg/*.gd` except `word.gd host.gd opening.gd` · `world/*` `dark/rooms/*` `dark/warm.gd light.gd pack.gd` `sound/*` `web/*` `tools/*` `tests/*` that exist now · small text changes in `story/*` (run check.mjs after each) · ARCHITECTURE.md.
**Delivers**
- **People who walk** (`rpg/person.gd`): `walk_to(spot)`, `follow(on)`, along `world/nav.gd`, feet not sliding; a story `spots` change while one looks is a walk, not a jump. Used by: mourners going down the hill, Nettie running ahead, the Dean to the bell.
- Barks: one at a time, only from somebody in view and within 7 m (today three lie over each other in the graveyard).
- Kneel, death and waking as SYSTEMS 7 says (last place one knelt, a tenth of the purse, nothing undone).
- `sound/`: a murmur per person (no words), bell, knock, the heart that is not yours, HAEL, a bed for each place, town at night. `world.heard`, `spoke`, `arrived` are there.
- Weight of large places: `KEEP`, `Room.make` in pieces; the page; saving on the page and by code.
**Proof** film of the mourners leaving; `report=1` on the page: no piece over 4 ms after the first minute, or the list of those that are; a save taken in one tab and loaded in another; a sheet of sounds with length and level (`tools/ear.mjs`).

### 2. OPENING
**Owns** `places/graveyard.gd` `rpg/opening.gd` `rpg/ui/book.gd` `rpg/ui/sky.gd` `dark/sky/*` `dark/heaven.gdshader` `dark/places/graveyard/*`.
**Delivers** minutes 0 to 6, in one hand because they are the game's word of honour: black, knocking, Odo's voice; **the book as one page** (`story/create.json` "how": eight lines, any order, any time BLOT THE PAGE); hands on the lid from inside, light through the crack, sitting up on two planks over the hole, six faces; the walk of the mourners; Gaffer Lunt; LOOK UP; the two late risers by the path.
**The sky**: hundreds of stars, one round place without any over the cathedral, eight figures, Tam left of the Kettle, all or 87 of them at the end. No full moon before it, no wall of cloud. It is the page of the stars too: drag to look, tap a star, its name, who it was, what it does, one button.
**Leans on** `main.gd` opens the book by itself (`setup(look)`, `at_door()`, `done(made)`, `closed`); `places/graveyard.gd see()` is called for each beat of `beginning`, `look_up`; `rules.stars light(id) why_not(id)`.
**Proof** the first six minutes as a film strip, one picture every five seconds, on phone size; making a hero in 20 s and in two minutes; the sky from the grave, from the square, at the end.

### 3. TOWN
**Owns** `places/town.gd` `dark/places/town/*`.
**Delivers** Low Vesper. **The draft is wrong in one thing and that is the first job: it is a wide yard with low walls. It must be narrow.** A street from the gate, 5 to 7 m between fronts, that bends once so that the square opens; fronts of 6 to 10 m with gables, jetties, chimneys, doors, shutters, lit panes (own meshes set before the rock of the map; rock alone is 3 m high and reads as a wall); the cathedral above it all at the end of the stair, always in sight, black, with the hole in the sky over it.
31 lamps: 12 are lights, 4 of them with shadows, the rest are glowing glass. Odo's shed with its outside stair and the roof one can sit on; Josse's boards and goods; Hesper's fire; the well; own house and chapel to walk into; signs one can read. Four hours: `dusk night late dawn` in `hour()`. Smoke, a cat on a wall, washing. Nobody fights here.
**Proof** the view from the gate next to a picture of the draft (`/tmp/claude-0/s/055610348836/scratchpad/rpg/DIRECTOR/town.png`); the same three views at four hours; a film of a walk gate, square, stair, roof; frame time there.

### 4. DEEP
**Owns** `places/nave.gd` `cistern.gd` `stacks.gd` `dark/places/deep/*`.
**Delivers** three places that each do one great thing. **Nave**: the bell falls through the floor and one after it. **Cistern, the best picture of the game**: black water with stars in it below and none above; three sluices, each lowers it; the bell rises. The draft is far too dark and green: water must be the light. **Stacks**: the tall shelf falls and becomes the way; the desk moves; the year stone.
`see()` for `bell_falls`, sluices, Tam; `word()` for what HAEL does to shelf, bell, water; states kept through `tale` notes, so that a loaded game looks as one left it.
**Proof** before and after of each great thing, as films; the cistern at three heights; loading in between.

### 5. UNDER (and the King)
**Owns** `places/cloister.gd` `basilica.gd` `forge.gd` `hall.gd` `dark/places/under/*` `game/monsters/it.gd` `dark/king/*`.
**Delivers** cloister in the rain, the lane full of the dead walking home; **the Church Below, the same church upside down** (the draft is only the nave mirrored: put the lamps on the floor, pews on the vault, the stair one came down hanging above); forge where one's own nameplate is made; the hall.
**The King speaks first.** The fight has three thirds: he sits, he stands, he kneels. At a third of his life he kneels: his pack is then `won` for the host although he lives, roots wither, nobody can strike him, `king_falls` runs and one chooses. Both ends, both skies.
**Proof** both ends as films from one save; the fight won by each class with `walk.gd`; the procession passing somebody who stands still.

### 6. FIGHT
**Owns** `game/*` except what 5 and 7 own · `rules/*` SYSTEMS.md `tests/rules_test.gd` · `dark/heroes/*` `dark/magic/*`.
**Delivers** SYSTEMS.md 2 and 3, line by line: any weapon in any hand, two sets, three bars, spells by hand, skills by use, dodge for all, loot by place, `gear` and chests through `rules`; `_purse()` and the double save go. All stars marked *there*, *move*, *small*. Bare hands until `flag:heard_heart`. Numbers come after hands: nobody has played these.
**Seam** `world.rules` is the one object; it knows no nodes. FORCE asks `me.pow.has(star)`.
**Proof** `tests/fight_test.gd`: each weapon in each hand strikes, costs and teaches; one hero of each kind through all packs of the chapter; pictures of eight pairs of hands.

### 7. FORCE
**Owns** `rpg/word.gd` `rpg/host.gd` `dark/word/*` · `game/monster.gd` `game/monsters/*` except `it.gd` · `game/shots.gd zones.gd packs.gd` · `dark/beasts/*` `dark/hollow/*`.
**Delivers** **HAEL**: a voice one sees go through the room. Bodies fly, water parts, flames lie down, things topple, dust comes off the vault; 20 s; `speak(world, id)`, then `place.code.word(world, id, from, dir)`. It must be the best button of the game.
The dead as the story has them: those who sit in pews and only look up; the procession that lets slow walkers be; late risers who help each other out; names over them only when one has buried or knows them. The packs of the nine places where `story/places.json` has them.
The 15 stars marked *new*, cheapest first (list at the end of SYSTEMS.md). What is not done by the end is taken out of `story/stars.json`, `rules/stars.json` and the sky (tell OPENING), so that no star lies.
**Proof** a film of HAEL in cistern, stacks and square; `tests/stars_test.gd`: each star on the list changes something that can be measured.

### 8. SCREENS
**Owns** `rpg/ui/*` except `book.gd sky.gd` · `dark/ui/*` `ui/*` · `core/input.gd` BUTTONS only.
**Delivers** hud with three bars that hide when full; conversation (name, line, up to five answers by the thumb, skill shown on grey ones); bag and hero in one, two taps to wear a thing; shop and smith; journal of five lines, not a book; compass; pause, death, title. One hand, one style: ink, bone, brass. No page explains how to use it.
**Leans on** the list at the head of `rpg/world.gd`; `shown("shop", who)` opens the shop; `world.reading` while a page is open.
**Proof** every page at 667 x 375, 844 x 390, 1280 x 720 with nothing under a thumb or a notch; buy, wear, forge, sell with taps only.

### 9. PEOPLE
**Owns** `people/people.gd` `dark/people/*` `dark/hands/*` `dark/arms/*`.
**Delivers**, in this order: **(1) mouths.** Open mouths show a grey bar of teeth and a sneer (`/tmp/claude-0/s/055610348836/scratchpad/rpg/DIRECTOR/talk.png`); nobody may speak in a film before this is mended. Lips closed at rest, small openings, dark behind the teeth, half the present width; judge it in motion, with the eyes and brows saying more than the mouth. **(2) warmth**: everybody looks stern; each needs a face for rest that is his (Nettie curious, Josse pleased with himself, Odo sorry, Marrable merry). **(3) hands and shoulders**: hands hang spread before the belt, shoulders are square pads. **(4) things**: from CAST to `people.json`: caps with hair under them, spectacles, whiskers, headscarf, shovel, lantern, pole, stick, scales, blanket. No nightshirts and bare feet for Wenna. A long coat for Nettie, Josse and Odo from one mesh. **(5)** sit, lean, count, walk (with FRAME); living hands for the player, bare until the weapon is thrown to him.
**Proof** eight faces at rest and eight speaking, side by side; a talk with Nettie and with Marrable as films at 844 x 390; all eight in the square at night, told apart at 15 m.

## Order
| step | who | until |
|---|---|---|
| **1. First hour of play, ugly** | FIGHT wires rules in · PEOPLE mouths · FRAME walking people, kneel, barks · TOWN the narrow plan, grey · DEEP and UNDER the drafts corrected in plan and what falls or rises as plain blocks · OPENING coffin, book, sky as they come · SCREENS conversation, hud, bag · FORCE HAEL, seated dead | `tools/walk.gd` goes from the coffin to both ends by the story's own effects, fights included |
| **2. The first ten minutes, finished** | OPENING, TOWN, PEOPLE; FRAME sound for them; SCREENS talk and shop | the closing director would show them to the player |
| **3. The rest to that level** | cistern first, then King, nave, church below, stacks, cloister, forge; smith, journal; all stars but the *new* | every place has its one great view and its one great thing |
| **4. What waits** | *new* stars; side quests' own scenes; epilogue details; wear, blood, cats | only if 1 to 3 are done |

**Cut in this order if time runs out**: quest `tongue` · quest `nails` · *new* stars · forge as a place of its own (nameplate at Hesper's) · origin and age in the book. **Never**: the first ten minutes, the town, the cistern, the King.

## The closing DIRECTOR (one, after all; may edit everything)
Plays the whole chapter twice with `walk.gd` and by eye in film strips, once as knight, once as mage, on phone size. Asks at every minute: would he go on? Mends or cuts; aligns the look of places by different hands; checks that no text promises what is not there; checks times (first star by 5:00, first talk in town by 6:30, whole chapter 60 to 80 minutes); all tests; the page built and loaded in a phone-size browser; CREDITS.md complete. Then an honest list of what is weak, and nothing published without the player's word.

## Risks
| risk | what helps |
|---|---|
| **Too large for "finished"** | the order above; step 2 before breadth |
| **Bodies and mouths stay odd** | talks are framed head and shoulders, low warm light from the side; fewer spoken shapes; at worst closed lips and moving heads |
| **The rules have never been played** | FIGHT wires in step 1, tunes in step 3 |
| **Phones**: three large places in memory, nine new sets of meshes, one shader budget | `report=1` on the page after step 1; `KEEP` 1; no new shaders |
| **The title.** The code says UNBURIED, the writer wants THE LOW SKY | the player decides; until then the code stays as it is |
| **The save on the page** has not been tried on a published page | FRAME, with the first private version; the code to copy stays |
