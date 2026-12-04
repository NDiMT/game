# Ideas: ancient physics and craft, clean, not contraption

Designer angle: one physical fact of the ancient world per level, with her marble body as the tool (her weight, her
stone, her shadow). One rule, or one rule plus one fact about her. No chains of machines, no stone she pushes.

## Executive summary

| Rank | Idea | The one rule | Proof |
|---|---|---|---|
| 1 | **The Singing Bronze** (resonance) | A struck gong swings every bronze bridge of the land it stands on; the bridge under her is held by her weight | **Proven**: 6 boards, each one way, 0 dead states |
| 2 | **The Chisel** (carve down to climb up) | A swipe into marble two or more blocks above her strikes one block off it, for good | **Proven**: 4 boards, each one way |
| 3 | Lost Wax | A wax floor she steps off melts, runs downhill and sets again in the first water below | Example checked by BFS |
| 4 | The Salamander | Fire takes one step each time she does; it eats wood; she is marble and can stand in it | Example checked by BFS |
| 5 | Thin Marble | She slides on polished marble; cracked marble holds her sliding, never stopped | Example checked by BFS |
| 6 | The Gnomon's Hand | Her long shadow cools the sun-vessels it falls on, and their bridges come down | Example checked by BFS |
| 7 | Chladni's Sand | A struck note gathers the sand on a bronze plate into its figure; the grain under her stays | Example checked by BFS |
| 8 | The Lodestone | Iron in her answers the lodestone: in its clear line she is drawn to it | Example checked by BFS |

My recommendation: **build the Singing Bronze first.** It is the only idea here where one local action has a large,
logical, *visible* consequence (the whole joined land rings). It has an emergent depth nobody has to explain: a row of
bridges counts in binary. Her weight is the counter-tool. It has no dead ends, it reads on a phone and it is the
goddess's Cymbal from the script. Keep the Chisel second, for its story (she is the half-carved statue), but it needs an
undo: most of its states are dead ends.

Solvers and outputs: `/tmp/claude-0/-home-user-game/9db9e6f7-f322-58a8-a673-ecffb8a05976/scratchpad/agents/physics/`
(`bronze_trial.py`, `chisel_trial.py` are the proofs; `fire_trial.py`, `wax_trial.py`, `slide_trial.py` check the
examples, and `small_checks.py` those of ideas 6 to 8; `*_anneal.py` and `bronze_lattice.py` are the scratch
searches that found the larger boards).

Board notation for every idea: `@` her start, `$` the gate's ring (entering it wins), `~` sea, `#` column. Swipes:
R, L, U, D are right, left, up and down **on the board**. Up the board is away from the eye; the game's eye looks along
the board's diagonal.

---

## 1. The Singing Bronze (resonance): PROVEN

**Hook.** Strike a bronze gong and every bronze bridge of the land it stands on swings at once. Only her marble weight
holds one still.

**Rules.**
- Islets of white stone in the still sea, joined by bronze drawbridges, each **down** (walked on) or **up** (a wall).
  Bronze gongs hang in tripods at the islets' edges or where bridges cross (Dodona's bronze).
- A swipe onto stone or a lowered bridge: she moves one place. A swipe into a gong: she strikes it and stays.
- **The note fills the land the gong stands on**: all the stone joined to it by lowered bridges. This is the same land
  she could walk to from the gong. Every bridge of that land swings at once: the lowered ones in it **rise**, and the
  raised ones on its shore **come down**.
- **The bridge she stands on does not swing**: her marble weight holds it. The note still passes through her, because
  she is stone.
- Win: step into the ring. Nothing hunts her, and she cannot fall. Every board below has **0 dead states**: any mistake
  can be undone by more strikes.

**Boards and solutions** (letters are bridges: lower case down, UPPER CASE up; `*` a gong).

```
1 the note (7: R U U R R R R)          3 where you stand (7: R R R U R R R)
  ~ * ~ ~ ~ ~                             ~ * ~ * ~ ~ ~
  @ . a . B $                             @ a . b . D $
```
- *1 the note.* She strikes from the shore. The land is her islet, bridge `a` and the middle islet, so `a` rises and
  `B` (on its shore) comes down, and now she is cut off. She strikes again. The land is only her islet now, so the
  note reaches nothing but `a`, which comes down, and `B` stays down. Aha: **the note reaches only what is joined, and
  every strike changes what is joined.**
- *2 her weight* (6, R R U R R R; the gong hangs from the bridge, `~~*~~~ / @.a.B$`). She must stand on `a` to
  strike, and `a` stays down under her. Aha: **her weight is the one thing the note cannot move.**
- *3 where you stand.* A gong hangs over each bridge. Struck from `a`, the note raises `b`. Struck from `b`, it
  raises `a` behind her and lowers `D` ahead. Aha: **stand on the bridge you will still need.** (Struck from `a`, the
  level can still be saved by a second strike, which is longer: no dead end.)

```
4 the round (14: U R U R D R R D R D L D L L)     5 one bell, three bridges (14: R D R U R U R D R D L D D D)
  . A . B .                                          ~ ~ . A .
  c * ~ * D                                          ~ ~ B * c
  @ ~ $ f .                                          @ d . ~ .
                                                     ~ * ~ ~ f
                                                     ~ ~ ~ ~ $
```
- *5 one bell, three bridges.* A small gong below lowers `B`. Then she strikes the bell between `A`, `B` and `c`
  three times, standing on a different bridge each time (on `b`, then on `a`, then on `c`). Each strike reaches a
  different land, and each time the bridge under her is the one that survives. `f`, the last bridge to the gate, is
  raised by the bell's first strike and brought down by its last. Aha: **the same bell, struck from another bridge,
  says something else.**
- *4 the round*: the same idea around a ring of islets with two gongs.

```
6 the summit (19: L U L U U R D R U R U R D R D L D D D)
  ~ ~ . A .
  ~ ~ B * c
  . D . ~ .
  F * ~ ~ h
  . i @ ~ $
```
The summit is board 5 grown by a second gong below it, which touches three bridges. She strikes it twice, from two
different bridges, to join her start to the bell's land. Then she strikes the bell three times from three bridges, as
in board 5, but its land is larger now.

**Emergent depth (proved by the same solver).** A gong at one end of a row of *n* raised bridges needs **2^n − 1
strikes** (1, 3, 7, 15, 31 for n = 1 to 5): the row counts in binary, as the Chinese-rings puzzle does. Her weight
halves it: with a lowered first bridge and three raised ones beyond, struck from the shore it takes 14 strikes, and
struck standing on the first bridge it takes 7. A level can show this once, as a surprise. No board above needs a gong struck twice in a row except board
1, which teaches the idea.

**How it grows into a great structure: the Sanctuary of the Bronze Voices.** It is a sanctuary of islets rising in
terraces out of the sea round a bronze-roofed tholos, with green-patinated bascule bridges and tripod gongs.
- Terrace 1: *the note* and *her weight* (two short lessons on one islet chain).
- Terrace 2: *where you stand*.
- Terrace 3: *the round* (two gongs).
- Terrace 4: *one bell, three bridges*.
- The summit: the great bell. Its land is the whole sanctuary when every terrace is joined, so how she left each
  terrace's bridges is what the great bell finds.

What is carried from one puzzle to the next is the state of the bridges between terraces, which belong to both
terraces. A growth step for later: *sympathetic gongs* (striking one makes its twin ring across the sea, so a land she
cannot reach can hear).

**Story fit.** This is the goddess's **Cymbal** (Κύμβαλο, Chapter IV): *"you strike it and the sound travels... it wakes
whatever the bronze remembers"*, the voice of the goddess, *the truth told whole*. The mechanic is that theme: a note
cannot stop halfway, because it reaches everything joined. Theron told Ione only half of the goddess's condition.
Possible line (to be settled): *"He told her only half the truth. / Bronze cannot keep half."*

**Risks.**
- *Readability*: if a land holds more than about six or seven bridges, the result reads like "Lights Out". Keep
  lands small. Draw the note as a ripple of light that runs over the joined stone and stops at the raised bridges,
  then swing the bridges. The player should see the land before learning the rule's words.
- *Repetition*: the binary counter can invite strike-strike-strike. The boards were chosen with no strike twice in a
  row (except the lesson).
- *Closeness to rejected ideas*: it is not level 6's plates (here no plate is involved: the bridge under her holds
  itself). It is akin to the gears' "one push turns the whole train", which is the part of the gears the owner
  *liked*.
- *Solver size*: her position × 2^bridges, which is tiny (at most 256 states above).
- *3D*: bronze bridges and tripod gongs are cheap props. The sound is the one music-only exception to consider: the
  owner turned sounds off, but a struck bell is the mechanic itself.

**Solver output** (`python3 -I bronze_trial.py`; "without her weight" reruns the board with striking from a bridge
forbidden; "random player" is the share of 400 tries, 150 random swipes each, that reach the gate):
```
1 the note                  7 swipes RUURRRR              2 strikes, shortest ways 1,  13 states, 0 dead, without her weight: 7, random player 49.5%
2 her weight                6 swipes RRURRR               1 strikes, shortest ways 1,   9 states, 0 dead, without her weight: no way, random player 68.8%
3 where you stand           7 swipes RRRURRR              1 strikes, shortest ways 1,  24 states, 0 dead, without her weight: no way, random player 50.5%
4 the round                14 swipes URURDRRDRDLDLL       4 strikes, shortest ways 1,  96 states, 0 dead, without her weight: no way, random player 10.0%
5 one bell, three bridges  14 swipes RDRURURDRDLDDD       4 strikes, shortest ways 1,  88 states, 0 dead, without her weight: no way, random player 9.2%
6 the summit               19 swipes LULUURDRURURDRDLDDD  5 strikes, shortest ways 1, 256 states, 0 dead, without her weight: no way, random player 0.5%
corridor of n raised bridges, gong at the start, n = 1..5: strikes 1 (4 swipes), 3 (8 swipes), 7 (14 swipes), 15 (24 swipes), 31 (42 swipes)
'@.a.B.C.D$': gong on the shore 14 strikes (23 swipes); gong hung over 'a', struck standing on it: 7 strikes (16 swipes)
```
Boards 1 to 3 were laid by hand. Boards 4 to 6 were found by annealing a tidy archipelago, then pruned. That
archipelago puts islets on even cells, bridges between them and gongs where bridges cross. The search was scored for
one way, strikes from different bridges, no strike twice running and no step back.

Variants tried in the solver and not chosen:
- *Knock*: every raised bridge is its own gong. Too easy: one corridor took 2 strikes.
- *Damp*: the note stops at her feet. It is harder to read, and her body would need two meanings.
- *Footfall*: every bridge she steps onto rings, with no gongs at all. It is elegant but hard to predict, because
  every step changes the world. Keep it in reserve as a late twist ("the bronze floor that sings under her feet").

---

## 2. The Chisel (carve down to climb up): PROVEN

**Hook.** She climbs a quarry of uncut marble by cutting it lower, and every strike is forever.

**Rules.**
- The level is blocks of marble stacked 1 to 5 high over the sea, shown as stepped terraces. She steps onto a place one
  block higher, as high, or one block lower. She never steps down two: marble breaks.
- A swipe into a place **two or more blocks higher** than hers is a strike of Theron's chisel. Its top block breaks off
  into the sea, so it is one block lower. She does not move.
- Nothing is ever put back. Win: step onto the ring (its pedestal cannot be cut).

**Boards and solutions** (each number is a stack's height; `@` and `$` are written before the stack they stand on).

```
1 carve down to climb (3: R R R)      2 leave it whole (6: D L L L U L)
  @1 3 $3                               $5   4 @1
                                         ~   5  2
```
- *2.* The 4 beside her looks like the step to carve, but a greedy player carves it to 2 or 3 and loses: from it the 5
  is out of reach (18 of the 26 states are dead). The way is to step onto the 2, cut the 5 beside it twice down to 3,
  climb it, then step up onto the *untouched* 4, and from it into the ring. Aha: **the block too high for you now is the right
  height later: leave it whole.**

```
3 round the pit (16: D D D D D L L L U U U U U U R D)      4 the shoulder (17: R R U U R R U L L L L L L L D D R)
   5  4 @1                                                    4  3  1  3  1
   3 $5  3                                                    5 $5  4  2  1
   1  ~  4                                                    1 @1  3  ~  ~
   2  4  2
```
- *3.* The ring stands one place from her start, on a 5. The 4 next to her start is its only step up, too high to
  climb now. The way goes all round the pit, cutting stairs, and comes back to that 4 from below, from a 5 cut down to
  3. Aha: **the step beside you is the last step, not the first: do not cut it.**
- *4.* She climbs to a 3, then goes *down* to the lowest corner (a 1) and works back along the top row, cutting each
  block from the low side. From up high, she could only cut them to one above herself. Aha: **go down to come up:
  stand low to cut deep.**

**How it grows into a great structure: the Quarry of the Colossus.** Theron's quarry is a stepped pit cut into a
marble cliff over the sea, and on its rim lies the colossus he left half-carved. Puzzles 1 to 4 lead up the pit
faces. The last one is the colossus itself: she cuts steps into its shoulder up to the ring in its open hand. What is
carried from one puzzle to the next: the blocks she cut on a lower face are the stairs of the next, and a block cut too
low below is a longer climb above.

**Story fit.** This is the strongest of all here. The chisel is Theron's (**Σμίλη**, Chapter V: *"still warm, he is
carving right now"*), "the violence of defining another", and the one tool Ione ever used, to carve her own name. The
heroine *is* the last statue he left half done. The rule never lets her carve a face, only stone: she carves her way,
and no one's face. Line idea: *"He carved a thousand faces from outside. / Each took a little more of her away."*

**Risks.**
- *Dead ends*: most states are dead (130 of 170 in board 3), so it needs an undo or a quick restart. The earlier
  samples already had one.
- *Aha depth*: it can drift into staircase arithmetic. Keep heights 1 to 5 and at most six strikes a puzzle.
- *Readability*: stacks must read at 35° pitch. Use clear block courses and a number of rings or notches per stack.
- *Closeness*: it is not "stones you push" (nothing moves sideways) and not the trail hardening into marble.
- *Solver size*: her position × the heights of the cuttable stacks. Searching is quick at 4x3 to 5x3; boards 3 and
  4 were found by annealing (scored for one way, strikes on several blocks, at most two strikes running, no step back).

Boards 2 and 3 are shown turned from how they were first found: board 2 by a half turn, board 3 by a quarter turn
(`orient.py`). The game's eye then sees her in front of the tall stacks at the start, and the gate's stack stands at
the back. The puzzles are the same; only the letters of their solutions changed.

**Solver output** (`python3 -I chisel_trial.py`):
```
1 carve down to climb       3 swipes RRR                1 strikes, shortest ways 1,   3 states,   0 dead, random player 100.0%
2 leave it whole            6 swipes DLLLUL             2 strikes, shortest ways 1,  26 states,  18 dead, random player 8.8%
3 round the pit            16 swipes DDDDDLLLUUUUUURD   6 strikes, shortest ways 1, 170 states, 130 dead, random player 1.5%
4 the shoulder             17 swipes RRUURRULLLLLLLDDR  6 strikes, shortest ways 1, 351 states, 203 dead, random player 2.0%
```

---

## 3. Lost Wax (the floor that runs downhill)

**Hook.** What she walks up here, she paves down there.

**Rules.** Wax floors are soft and warm (Theron's foundry, where the wax models are melted out of their moulds).
When she **steps off** a wax place it melts, runs straight downhill (down the board, toward the eye) over whatever is
below it, and sets in the first water it reaches as a wax floor again. If it runs off the edge it is lost in the sea.
Stone never changes.

**Example** (`w` wax; 8 swipes: R R D L R D L L; one way, 12 states, 3 dead; checked by `wax_trial.py`):
```
  @ w w
  ~ ~ .
  $ ~ .
```
She walks over the two waxes: the first runs down into the sea below it. She goes down by the stone, steps onto the
new wax and **straight back off it**, so it runs down one row further, into the gap beside the ring. Then she walks
round onto it and into the ring.
- Aha: **step on and off to send a floor one row lower**, and walk the high path *in the order you will need the low
  one*.

**Great structure.** Theron's foundry is a cliff of terraced workshops stepping down to the sea, with wax models
drying in the sun on the upper terraces and moulds and channels below. She climbs by stone stairs and comes back down
over the floors her own walking made. Carried: literally the wax, which runs from one terrace into the next.

**Story.** The thousand statues were also cast in bronze from wax. "Lost wax": the model is lost so the copy can be
made, which is what Theron does to Ione.

**Risks.**
- The state space is small (12 to 90 states in searches), so boards can read as mazes.
- "Why does it melt when she steps off?" needs one sentence: her weight crushes the soft wax, and it runs.
- *Readability*: show the run as a bright drip down the face and a pool that sets.

---

## 4. The Salamander (fire takes a step with her)

**Hook.** Fire takes one step each time she does; it eats every plank and reed, and she, being marble, can stand in it.

**Rules.**
- A swipe into reeds sets them alight (she carries Ione's lamp). She stays.
- After every swipe the fire takes one step. Every burning place burns out: planks fall into the sea, and reeds leave
  ash she can walk on. Every wood next to a place that was burning catches.
- She can stand on a burning plank. If a plank burns out under her, she falls (start again). Stone and water stop
  fire.

**Example** (`=` planks over the sea, `%` reeds; 8 swipes: R R R R R U R R; one way, 67 states, 27 dead; checked by
`fire_trial.py`):
```
  ~ % % % % % ~
  @ = = = = % $
  . ~ ~ ~ ~ ~ ~
```
She walks the plank causeway to its end, lights the reed door, then lights the hedge above her as her one moment of
waiting. As the door turns to ash, the plank under her catches. She steps through the ash a breath before the plank
falls. Light the hedge early, from the first planks, and it burns the causeway ahead of her (the board has 27 dead
states).
- Aha: **she can stand in the fire, not on what it has eaten: keep one step ahead of the ash.**

**Great structure.** The unfinished temple is wrapped in Theron's wooden scaffolding and reed screens, tier above
tier over the sea. The fire climbs the ladders as she climbs. What burned stays burned: ash floors open the way and
lost planks close it. At the top the burnt scaffold falls away from the statue.

**Story.** Ione's Lamp (Λυχνάρι: "lights the beacons"). An invented beat to settle with the owner: Theron burns the
scaffold of a work he cannot finish.

**Risks.**
- These are timing puzzles. They need a way to wait: lighting another reed does it, otherwise she steps back and
  forth, which the owner disliked in earlier samples.
- The tide (time pressure) was set aside before.
- Fire effects on a phone must stay cheap: sprite flames, ash decals.

---

## 5. Thin Marble (polished floors)

**Hook.** On polished marble she slides until something stops her; cracked marble holds her only while she slides
across it.

**Rules.**
- `_` polished: she keeps going in the swipe's direction until the next place is not polished (onto rough stone she
  steps and stops; at a column or the sea she stops where she is).
- `x` cracked polished: it holds her sliding over it, but if she would stop on it, it breaks and she falls. That swipe
  is refused (or she starts again).

**Example** (5 swipes: U R D L D; checked by `slide_trial.py`):
```
  . _ x x _ .
  @ _ ~ ~ _ .
  # x _ _ $ #
```
The short way (R, then D) stops on the cracked place under the polished one: she would fall. The way goes up, slides
over two cracked places at speed to the far stone, comes down, and slides left to stop on the polished place over the
ring, then steps down into it.
- Aha: **the broken floor can only be crossed fast.**

**Growth.** Momentum: she glides only as many places as her straight run-up before the polished floor, so the player
chooses the run. Bronze bridges from idea 1 make the moving stops.

**Structure.** The palaestra of a sanctuary, where athletes' oil polished the floors, in terraces.

**Risks.** Ice-sliding is a classic, so it has the lowest novelty of the top five. The story fit is weak.

---

## 6. The Gnomon's Hand (her shadow)

**Hook.** The low sun throws her shadow two places long, and her shadow is a hand that reaches over the sea.

**Rules.**
- The sun stands low on one side for a whole terrace. Everything tall throws a shadow two places away from it,
  columns and she alike.
- Sun-vessels are hollow bronze bulbs on posts, Heron's and Philo's air that swells in heat. In the sun their air
  swells and holds their bridge up. In shade it cools and the bridge comes down. A bridge also stays down while she
  stands on it.

**Example** (sun at the bottom, shadows fall two places up; `b` the vessel of bridge `B`; 5 swipes: R U R D R, one
way):
```
  ~ ~ b ~
  ~ . . ~
  @ . B $
```
From beside the bridge her shadow falls on nothing, so `B` stays up and the swipe into it is refused. From the place
above the bridge her shadow falls on `b` and `B` comes down. She steps down onto it (now held, and still shading `b`)
and into the ring.
- Aha: **come at the bridge from where your shadow falls on its vessel.**

**Growth.** The Sundial Tower: the sun climbs as she does, so shadows shorten tier by tier (three places at dawn, one
at noon), and what she could reach below she cannot reach above. Columns' shadows hold some vessels for good.

**Story.** The sun of "the day without waves".

**Risks.**
- The state is her position alone, so boards become mazes (the reason the earlier shade trial was dropped).
- It is close to "shadows as walkways" (set aside).
- Readability of long shadows at 35° is good.

---

## 7. Chladni's Sand (the singing plate)

**Hook.** A struck note gathers the sand on a great bronze plate into its figure, and only the figure stands above
the water.

**Rules.**
- A bronze plate lies just under the water. The sand on it lies in the figure of the last note struck (only those
  places can be walked).
- Gongs at the rim each have their own figure. A swipe into one makes the plate sing and the sand runs into the new
  figure. The grain under her stays (her weight pins it) until she steps off it, and then it sinks.

**Example** (the low note's figure is the middle row, the high note's the middle column; `h` the high gong at the
rim; 7 swipes: R R R U L D D, one way):
```
  ~ ~ ~ h ~
  @ = = = ~      (sand now in the low figure: the middle row)
  ~ ~ ~ ~ ~
  ~ ~ $ ~ ~
```
She walks the row to its end, strikes the high gong, and stands on her own pinned grain in the open water. She steps
back onto the crossing, which is in both figures, then down the new column to the ring.
- Aha: **strike the note from where the new figure will not be: your weight keeps you up.**

**Great structure.** The Odeion: a round music hall in ruins on a sea rock, with a great bronze plate in its orchestra
and smaller plates on the tiers above it. Each tier adds a note (two, then three). On the last tier, a note struck on
one plate also sings the plate above it.

**Story.** The goddess's notes; the Pythagorean link between number and sound.

**Risks.**
- Mode-switch puzzles are a known pattern, so it is shallow.
- The figures must be learned; three notes is the limit.
- Visually it is unique (sand dancing on bronze).

---

## 8. The Lodestone (Magnes' iron)

**Hook.** Marble statues are pinned with iron, and the lodestone wants it back.

**Rules.** After each of her moves, if a lodestone lies in her row or column with only open ground between, she is
drawn to it and slides until she touches it. Water, a column or a raised bridge between breaks the pull.

**Example** (`L` the lodestone; 5 swipes: D R R R R, one way):
```
  . . . . L
  @ ~ ~ ~ .
  . . . . $
```
Step up and she is drawn along the top row to the lodestone, where every move ends in its line again: a dead end.
The way keeps out of its lines (she is pulled only after a move, so entering the ring beneath it wins first).
- Aha: **step into its line only when you want to be carried, and leave its line sideways.**

**Great structure.** The Magnetic Isles: a ruined harbour sanctuary on dark lodestone outcrops, terraced up a hill. On
the lower terraces lodestones only pull. Higher up, columns and raised bridges are shields she must use, and at the top
a lodestone pulls her up a ramp to the gate. Shallow as a whole level; better as one tier in another structure.

**Story.** Ptolemy's magnetic isles that pull the nails out of ships; Thales said the lodestone has a soul because it
moves iron.

**Risks.**
- The puzzles are shallow (forced slides).
- A statue dragged along the floor looks odd.

---

## Considered and set aside (one line each)

- **Eureka**: her body raises a pool's water and so its floats. Too close to the rejected water ideas.
- **Plato's cave**: the shadows on the wall are the eidola. It is the perfect theme, but as a mechanic it becomes her
  image walking elsewhere (the mirror and obedient families).
- **Lifting tongs**: she lifts the slab in front of her and sets it in the sea ahead (Void Stranger's rod). It is clever,
  but the owner would read it as "stones you move".
- **Sisyphus' drums**: column drums roll downhill when she stops holding them. It is still moving stones.
- **The crane's rope**: she swings to the place as far beyond the rope as she started. It is a shallow teleport and
  awkward to steer with swipes.
- **Phryktoria beacons**: fire passes by sight, and her body is the shutter. It has no stakes without a second rule
  (burning towers), which makes it a contraption.
- **The Pharos beam**: glass ways solid only in its turning light. It repeats levels 3 and 5.
- **A statue that tumbles end over end** (Bloxorz): it is a copy, and odd for a heroine.

## Ranking, with the honest reason

1. **The Singing Bronze.** One rule; a local act with a large, logical consequence; her weight is the counter-move;
   binary depth for free; no dead ends; perfect story object (the Cymbal). The risk is readability past about six
   bridges, which is solvable with the ripple of light and small lands.
2. **The Chisel.** It has the best story fit (she is the half-carved statue; Theron's chisel) and a clean,
   irreversible rule. Its ahas are real but quieter ("leave the high step", "stand low to cut deep"), and it needs an
   undo.
3. **Lost Wax.** It has the most surprising single consequence ("walk it up here, pave it down there"), but small,
   maze-like state spaces and a rule that needs a sentence of justification.
4. **The Salamander.** It fits GO's turn model best (the fire is a wave that moves after her) and is spectacular, but
   its puzzles are about timing and waiting.
5. **Thin Marble.** It is readable and physical, but a classic.
6. **The Gnomon's Hand.** It is a lovely image, but the state is only her position, so boards are mazes, and it is
   near the set-aside shade walkways.
7. **Chladni's Sand.** It is visually unique, but a shallow mode switch.
8. **The Lodestone.** It is shallow forced movement.
