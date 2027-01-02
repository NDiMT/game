# PLAN: the final build plan
**Where we stand (round 1 is closed).** From the title to the bell that falls through the floor of the nave everything is in its final look and can be played on a phone: book, coffin, funeral, graveyard, Low Vesper with eight people, two side quests to their end, the cathedral door, the nave, and a card "To be continued" with the game kept. A player who never hesitates and leaves the side quests needs 7 minutes, with both side quests and a look round 12 to 15.
**What is shut.** `Tale.part = 1` (`rpg/tale.gd`) is this version: `world.go()` lets one only into `Tale.OUT` (graveyard, town, nave); exits and scenes of the rest ask `part:2`. Cistern, stacks, cloister, basilica, forge and hall are still the drafts of round 0 and nobody can get there. **Round 2 opens a place by adding it to `OUT` when it is finished, and ends with `part = 2`**; then the card is reached only from the next end.
**What it is not yet: played by a person, or on a real phone.** All times and all judgement come from bots, films and a browser without a graphics chip.

**What we are after** (VISION.md wins over this file): the first look out of the coffin; a town one wants to walk through with nobody chasing one; people who are funny and mean it; a sky that keeps the score. Not more things: fewer, finished.

## Rules for everybody
1. **Touch only your own files** (each heading names them). Need something else: write it under your heading in SEAMS.md with the exact call, and go on with a stand-in. A decision there under DIRECTOR holds.
2. **Before "done"**: `tools/check.sh`, `node story/check.mjs`, `chapter_test`, `story_test`, `places_test`, `rules_test`, `reach_test`, all 0 bad; your own `tests/<part>_test.gd`; and **pictures you have looked at yourself**, 844 x 390, `touch=1`, taken with `tools/walk.gd` **in the real game**, not on a stage. The whole way in one film: `STEP=4 TIME=1200 tools/shot.sh tests/opening_film.tscn 844x390 dpr=1 whole=all cls=mage every=5 upto=1500 out=/tmp/x-` (`sides=estate,nails` plays those first; it prints `WHOLE` for each step and STUCK when it cannot go on).
3. **Shaders: 57 of 57 are used.** Who wants one names one that goes. Vary with parameters, vertex colours, textures. FRAME alone edits `dark/warm.gd`.
4. Never more than 4 ms in one piece while one plays. Nothing is made when it is first seen: make it with the place.
5. **Finished in small.** What does not get good goes, with everything that points to it. No star, item or line promises what the game does not do.
6. Text: at most two lines of 90 letters on a screen, first spoken line within half a second, any line skipped with a tap. `check.mjs` and `chapter_test` measure the length.
7. Four cores for all: one heavy process each, single commands under a minute, pictures with `STEP=20 dpr=1`.
8. No commits, nothing published, nothing outside `/home/user/game/rpg`.

## Round 2: three builders, and what is left for the owners of round 1
Owners of files stay as they were: FRAME `main.gd core rpg/*.gd world dark/rooms warm light pack sound web tools tests` · OPENING `places/graveyard.gd rpg/opening.gd rpg/ui/book.gd sky.gd dark/sky dark/places/graveyard` · TOWN `places/town.gd dark/places/town` · FIGHT `game rules dark/heroes dark/magic` · SCREENS `rpg/ui dark/ui ui` · PEOPLE `people dark/people dark/hands dark/arms`. What each offers stands in SEAMS.md.

### 4. DEEP
**Owns** `places/nave.gd` `cistern.gd` `stacks.gd` `dark/places/nave/*` `dark/places/deep/*`.
**Begins at**: the hole in the nave (`dark/places/nave/nave.gd`, done: the bell falls, stars shine up out of the hole). `bell_falls` in `story/scenes.json` already goes to `cistern.landing` when `part:2`: the first look must keep what the hole promised.
**Delivers** two places that each do one great thing. **Cistern, the best picture of the game**: black water with stars in it below and none above; three sluices, each lowers it; the bell rises. The draft is far too dark and green: water must be the light. **Stacks**: the tall shelf falls and becomes the way; the desk moves; the year stone.
`see()` for `bell_falls`, sluices, Tam; `word()` for what HAEL does to shelf, bell, water; states kept through `tale` notes, so that a loaded game looks as one left it.
**Proof** before and after of each great thing, as films; the cistern at three heights; loading in between.

### 5. UNDER (and the King)
**Owns** `places/cloister.gd` `basilica.gd` `forge.gd` `hall.gd` `dark/places/under/*` `game/monsters/it.gd` `dark/king/*`.
**Delivers** cloister in the rain, the lane full of the dead walking home; **the Church Below, the same church upside down** (the draft is only the nave mirrored: put the lamps on the floor, pews on the vault, the stair one came down hanging above); forge where one's own nameplate is made; the hall.
**The King speaks first.** The fight has three thirds: he sits, he stands, he kneels. At a third of his life he kneels: his pack is then `won` for the host although he lives, roots wither, nobody can strike him, `king_falls` runs and one chooses. Both ends, both skies.
**Proof** both ends as films from one save; the fight won by each class with `walk.gd`; the procession passing somebody who stands still.

### 7. FORCE
**Owns** `rpg/word.gd` `rpg/host.gd` `dark/word/*` · `game/monster.gd` `game/monsters/*` except `it.gd` · `game/shots.gd zones.gd packs.gd` · `dark/beasts/*` `dark/hollow/*`.
**Delivers** **HAEL**: a voice one sees go through the room. Bodies fly, water parts, flames lie down, things topple, dust comes off the vault; 20 s; `speak(world, id)`, then `place.code.word(world, id, from, dir)`. It must be the best button of the game.
The dead as the story has them: those who sit in pews and only look up; the procession that lets slow walkers be; late risers who help each other out; names over them only when one has buried or knows them. The packs of the nine places where `story/places.json` has them.
The 15 stars marked *new*, cheapest first (list at the end of SYSTEMS.md). What is not done by the end is taken out of `story/stars.json`, `rules/stars.json` and the sky (tell OPENING), so that no star lies.
**Proof** a film of HAEL in cistern, stacks and square; `tests/stars_test.gd`: each star on the list changes something that can be measured.

### What is left of round 1 (small, most wanted first)
- **A person plays it on a phone.** Then the numbers of the first fights (`rules/foes.gd LIFE`, `rules/foes.json places`), the size of the buttons, the length of the talks: Odo about 60 s and Tobit about 70 s when one asks for everything.
- FRAME: `tools/touchrun.mjs` plays the built page with two thumbs from the title into the town (0 bad); `to=nave` it still loses its way behind Odo's desk: the tool, not the game, but nobody has gone through the town on the page by touch yet.
- FRAME: the real length of freezes on two or three cheap phones; `#report=1` on the page lists them.
- FIGHT: five kinds are met before the bell (hollow, three bats, one watcher, one thief), but outside the nave only the hollow. The two late risers on the path can be walked past; who fights them has done with them in 3 to 6 s.
- TOWN: washing over the lane is flat squares; the shutter beside the first window is one plain pale board.
- PEOPLE: forearms of the player with bow and staff are blotched where warm and blue light meet; the sleeves are plain tubes. Marrable is small in his talk, because he sits.

## Order
| step | who | until |
|---|---|---|
| **1. First ten minutes, finished** | done | the closing director has shown them |
| **2. Round 2** | DEEP, UNDER, FORCE beside each other; FRAME opens each place in `Tale.OUT` when it is good | `chapter_test` from the title to both ends with `part = 2` |
| **3. In this order** | cistern first, then King, nave, church below, stacks, cloister, forge; smith, journal; all stars but the *new* | every place has its one great view and its one great thing |
| **4. What waits** | *new* stars; side quests' own scenes; epilogue details; wear, blood, cats | only if 1 to 3 are done |

**Cut in this order if time runs out**: quest `tongue` · quest `nails` · *new* stars · forge as a place of its own (nameplate at Hesper's) · origin and age in the book. **Never**: the first ten minutes, the town, the cistern, the King.

## The closing DIRECTOR (one, after all; may edit everything)
Plays the whole chapter twice with `walk.gd` and by eye in film strips, once as knight, once as mage, on phone size. Asks at every minute: would he go on? Mends or cuts; aligns the look of places by different hands; checks that no text promises what is not there; checks times (first star by 5:00, first talk in town by 6:30, whole chapter 60 to 80 minutes); all tests; the page built and loaded in a phone-size browser; CREDITS.md complete. Then an honest list of what is weak, and nothing published without the player's word.

## Risks
| risk | what helps |
|---|---|
| **Too large for "finished"** | the order above; step 2 before breadth |
| **Bodies and mouths stay odd** | talks are framed head and shoulders, low warm light from the side; fewer spoken shapes; at worst closed lips and moving heads |
| **The rules have never been played by a person** | `game/bot.gd` gets through as knight and as mage without dying, one who only strikes dies in the nave; everything else is a guess |
| **Phones**: three large places in memory, nine new sets of meshes, one shader budget | `report=1` on the page after step 1; `KEEP` 1; no new shaders |
| **The save on the page** has not been tried on a published page, only with a stand-in for its store | publish with the capabilities `db` and `user`; try it with the first private version |
