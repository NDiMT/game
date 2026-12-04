# Ideas: the great structure is the puzzle (designer: structure)

## Summary

Each idea starts from a built thing (a quarry that became a temple, a house at four ages, a sculptor's model, a
ruin held up by pillars) and finds the one rule that the thing itself suggests.

| Rank | Idea | Hook | Proven |
|---|---|---|---|
| 1 | **The Quarry of Ione** | Every stone has two homes. A hole calls its stone, wherever it lies. | yes: 4 boards, the main one 22 swipes, one way, 0 dead states |
| 2 | **The House at Four Ages** | One hall, stacked as a tower at four ages. What she changes in an age stays changed in every age above. | yes: 25 swipes, one way, 0 dead states |
| 3 | Theron's Maquette | What lies on the sculptor's model lies on the island, made great. | by hand |
| 4 | What Holds What | Break a pillar and what it held falls one tier, becoming a step. | by hand |
| 5 | The Two Temples | One set of stones for two temples of one plan. | yes: 14 swipes, one way, 0 dead (a sibling of 1) |
| 6 | The Cloister of Mourners | Level 6's statues are the labyrinth's walls. | yes, with level 6's own solver |
| 7 | The Drowned Courtyard | The sea is a floor. She can sink anywhere, but she rises only at stairs. | by hand |
| 8 | Daedalus' Leap | The higher she stands, the farther she leaps. | by hand |

**Top 2, and why:**
1. **The Quarry of Ione** has the simplest rule I found that makes a structure into a puzzle. It is conservation:
   to build the way ahead, she must unbuild a way somewhere else.
   - Its surprises come straight from the rule: "I have to borrow the gate's own threshold", "the stone I just
     crossed is my next step", "I can't call the stone I'm standing on".
   - She never pushes or carries anything. She only swipes into holes.
   - The proven board has no dead state at all.
   - It ends on Ione's name: ΙΟΝΗ, the only thing she ever carved herself.
2. **The House at Four Ages** is a great structure that tells the story by its shape: the same hall, whole, veiled,
   crowded with statues, then ruined, stacked up the screen.
   - Its rule is one sentence and is the script's own theme: Theron's first lie wrote everything after it.
   - The surprise: "the gate up here can't be touched; it is the same gate down there, where its ring still lies".
   - The deeper surprise: she uses the gate as it is first, then goes back down in time to change it.

The solver files are in `structure/`. Their outputs are at the end of this file.

Conventions in the boards: U means up the board, away from the eye (↗ on the isometric screen); D, L and R
likewise. '~' is sea, '#' is rock or wall, S is the start and G is the gate.

---

## 1. The Quarry of Ione: every stone has two homes

**Hook:** Theron cut a thousand faces out of one white hill. The stone still remembers where it was cut.

**The structure.** A marble quarry at the sea's edge climbs in squared, stepped cuts up to a small temple on the
summit. It looks like the ancient quarries of Paros or Naxos: wedge-holes along the cut lines, an unfinished kouros
still lying in its bed. The way up is built of the quarry's own blocks. The quarry is at the front, low by the sea;
the temple is at the back, high.

**Rules.**
- Each lettered stone has exactly two homes on the board: its *bed* (where it was cut) and its *seat* (where it was
  built). It lies in one of them, which is then floor. The other is an empty hole with the same letter cut into its
  floor; she cannot walk into it.
- A swipe into an empty home *calls* its stone: the stone lifts out of its other home, arcs over and settles here.
  She does not move. The home it left is now a hole.
- She can never call the stone she is standing on. It stays; she would fall.
- Otherwise a swipe moves her one place.
- Nothing else moves. She wins by stepping into the gate. There is no way to lose. Most boards can be stranded only
  by mistake, and the proven ones cannot be stranded at all: every call can be called back.

**Board: "the lent threshold"** (proven: 22 swipes, one way, 46 states, 0 dead). Capital = a stone in that home;
small letter = its empty home. C is the gate's own threshold.

```
       x 0 1 2 3 4 5
  y0     ~ ~ ~ ~ G ~        the temple's gate
  y1     c . A ~ C .        C: the threshold, already in place; c: its bed on the quarry face
  y2     . ~ . ~ ~ .
  y3     a ~ b . ~ .        a, b: empty homes
  y4     S ~ ~ B . .        S: the quarry floor; B: the foot of the temple stair
```

**Solution, 22 swipes:**

| Swipes | What happens |
|---|---|
| 1 U | The hole a calls A: it leaves the middle ledge and lands before her. |
| 2–3 U U | She climbs the quarry face. |
| 4 U | The hole c calls C. **The gate's own threshold flies down to her.** |
| 5 U, 6 R | She steps onto C and along the ledge. |
| 7 R | A's seat calls A back from behind her. The step she came up by becomes the way ahead. |
| 8 R, 9 D | She crosses A and goes down the ledge. |
| 10 D | The hole b calls B from the temple stair's foot. |
| 11 D, 12 R | She crosses B. |
| 13 D | B's old home calls it back. The stone she has just crossed becomes her step down. |
| 14 D, 15–16 R R, 17–19 U U U | She walks round and up the temple stair. |
| 20 L | The threshold's seat calls C home from the quarry face. |
| 21 L, 22 U | She crosses the threshold into the gate. |

Every stone is used twice, there and back.

**The "aha":** to reach the gate she must first take the gate apart. The threshold is the only stone that can lift
her up the quarry face. She calls it home once she stands beside it again.

**How it grows into the structure, five puzzles up the hill.** Each puzzle opens the next.
1. **The bed** (4 swipes): `~G~ / ~a~ / A.S`. A hole calls its stone.
2. **Under her feet** (6): `~G~~ / ~a.~ / ~A.~ / ~S~~`. She stands on the very stone the gap needs and must reach
   the hole from beside it.
3. **Behind becomes ahead** (6): `~~~G / ~~~a / S.A.`. The stone just crossed is called on before her.
4. **The lent threshold** (22), as above.
5. **Her name** (the summit): four stones lettered Ι, Ο, Ν, Η. Their seats are the four places of the gate's
   threshold, and the gate opens when the name is whole. Their beds are the stair she climbed, so the last climb
   unbuilds itself.
   - The search found 4-stone boards of 22–26 swipes that are one way with 0 dead states (`try4.py`, q11c and
     q13c). That shows the depth is there.
   - This board should be laid by hand around the name.

**What is carried from one puzzle to the next:** the stones themselves. Each stone's second home is in the tier
above. The quarry empties as the temple fills: at the end, looking down the hill, every bed is empty.

**The mechanism grows** later in a chapter: **the Armless Goddess**. The same rule on a colossus: a colossal Aphrodite
lies in the sea, and her broken arms and hands are islands. Each fragment has two homes, where it fell or back on her
body, and fragments cover several places (a forearm three long, a hand two by two). In the script she takes her hands
back in chapter IV.

**In 3D:**
- White marble with crisp squared cuts and chalk lines.
- Each stone is an ashlar with its letter cut in its top face; its empty home is a clean pit with the same letter
  cut in its floor.
- A call: the block rises out of its home with a breath of marble dust, arcs over in about a second (as level 1's
  stones rise), settles with a knock, and the pit it left shows its letter.

**Why she is never hidden:** every home is flush with the floor; tiers rise toward the back; the flying stone's arc
is short and over the ground between the two homes.

**Story:**
- The goddess's second answer was to give life to everything Theron carved, so the stones he carved obey a call.
- ΙΟΝΗ is the only thing Ione ever carved herself, on her boat. The summit's gate opens on her name.
- One line: "Every stone remembers / where it was cut."

**Risks:**
- "Stones again." She never pushes or carries; she only swipes toward holes. If the owner balks at the word, pitch
  it as *the hill gives and takes back*.
- Readability: which hole belongs to which stone. Answer: letters, and a faint chalk line from the hole to its stone
  while she stands beside it.
- Remote calling may read as magic. Frame it as the goddess's answer.
- Solver size is tiny (2^stones × places).
- Not close to anything rejected. "She lifts the floor" (Void Stranger, 24/11) moved any slab freely; here each
  stone has two fixed homes and she never holds it.

---

## 2. The House at Four Ages: the past writes the future

**Hook:** one hall of Theron's house, stacked as a tower: as he carved her, when he veiled her, when the thousand
statues filled it, and the ruin. What she changes in an age stays changed in every age above it.

**The structure.** A tower of four halls, each three places further back and one storey up, so every floor's top
shows (as in the cistern tower).
- **Age I, the carving:** whole and sunlit, with a sculptor's bench.
- **Age II, the veil:** veils over doorways and hidden mirrors; the floor begins to break.
- **Age III, the thousand:** veiled statues stand as walls.
- **Age IV, the ruin:** roofless, with the sea inside.

A short stair climbs from each hall's back corner to the next hall's front corner, in a zigzag.

**Rules.**
- A bronze gate hangs on a post and closes one of two places. Its two leaves are low bronze grilles.
- Stepping onto the gate's bronze ring (set in the floor with the gate's sign) swings it: the shut place opens and
  the open one shuts.
- **A ring swings its gate in its own age and in every age above it** (the past writes the future). A later swing
  writes only its own age and those above it.
- Rings are lost where the floor has fallen in a later age. A gate whose ring is gone can only be moved from below.
- Stairs go up or down one age.
- Nothing else moves. She wins by reaching the gate at the top. No losing. The proven tower has no dead state: she can
  always go back down and set things again.

**Board: "go back down"** (proven: 25 swipes, one way, 56 states, 0 dead). Three ages, drawn as the tower stacks them.
- `^` is the stair up. `v` is where the stair from below arrives.
- Gate 1 (leaves `1`) is open at (0,1) and shut at (1,2); its ring `a` is only in age I.
- Gate 2 (leaves `2`) is shut at (1,0), with a dead end at (2,2); its ring `b` is only in age II.

```
  age III (top, furthest back)   age II              age I (bottom, nearest)
      G 2 . .                       b ~ . ^             ^ a # #
      ~ ~ ~ .                       1 ~ . ~             1 . . .
      ~ ~ 2 v                       v 1 . ~             # 1 # S
```

**Solution, 25 swipes:**

| Age | Swipes | What happens |
|---|---|---|
| I | `U L L L U U↑` | She walks to the stair through gate 1's open leaf and goes up, without touching ring a. |
| II | `U U` | Through the same open leaf, onto ring b. Gate 2 swings in ages II and III. |
| II | `D D D↓` | She cannot reach the stair up: gate 1's other leaf is shut and its ring has fallen in this age. She goes back down into the past. |
| I | `R L U↑` | She steps on ring a. Gate 1 swings in ages I, II and III; she watches its copy above swing. She goes up again. |
| II | `R R U U R U↑` | Through gate 1's other leaf to the stair. |
| III | `U U L L L` | Through gate 2, opened from age II, to the gate. |

**The "aha":** the gate up here has no ring, but it is the same gate as down there, so she changes it in the past.
Then the twist: she has to use it as it was first (to reach the other ring), and only then go back down and change
it.

**How it grows, four puzzles up the tower:**
1. **The fallen ring** (2 ages): the upper gate's ring is in the broken floor. She swings it in the age below and
   sees both swing.
2. **The past writes the future** (2 ages, the gate has a ring in both): she needs it one way below and the other
   way above. She must set below first, then above. Done the other way round, the lower ring overwrites the upper,
   and she sees it swing back.
3. **Go back down** (3 ages, 25 swipes), as above.
4. **Four ages, three gates:** the summit, where she goes down twice.

**What is carried:** the gates' states (everything set below stays set above) and her knowledge of which rings
survive.

**In 3D:** four halls of the same plan, so the eye compares them like a comic strip. When a ring is stepped on, its
gate swings and the copies above swing one after another: a soft echo going up the tower.

**Why she is never hidden:** each higher age is further back; the gates are waist-high grilles; the stairs run up
the halls' side corners.

**Story:**
- Truth 4: "It is his first lie, and all the following come from it." The house's past writes its future.
- Going down the tower is going back into memory: Ione alive in age I, the veil in age II, the Mourners in age III.
- One line: "Everything he did / was done again above."

**Risks:**
- Rings and gates may read as a switch puzzle. Keep it to two or three gates.
- "The temple then and now" (one toggle between two states, among the ten ideas of 24/11) is a cousin. Here all
  ages are on screen at once and changes propagate upward.
- After the gears and cistern towers, "a tower again" may tire the owner, but this tower holds no machine.
- The ripple must read on a phone: three or four halls of 4×3 fit, as the cistern page showed.

---

## 3. Theron's Maquette: the model is the island

**Hook:** a sculptor models before he carves. On Theron's table lies a marble model of the very island she stands
on, and whatever lies on the model lies on the island, made great.

**The structure.**
- A workshop island at the heart of an archipelago, with a long marble table and the miniature archipelago on it.
- Each model cell is a whole island region (3×3 places); a pebble on the model is a colossal boulder in the world.
- At the summit puzzle the model is held in the open hand of a colossal statue of Ione.

**Rules.**
- She stands beside the table. A swipe into the table lifts the small piece at the model cell in front of her (if
  her hands are empty) or sets her piece there. She carries one piece at a time.
- A slab piece raises its region one tier: sea becomes a platform, a platform a terrace. A pebble is a boulder that
  blocks. Pieces stack.
- Lifting removes the colossal thing at once, and setting raises it.
- She climbs one tier at a time.
- **If the region she stands on rises, she rises with it.** This includes the workshop's own cell on the model,
  where the table is.

**Board: "the workshop rises"**. Three regions in a row: W the workshop (tier 1, the table), U a terrace (tier 3, with
a slab on its model cell, so tier 4), G the gate terrace (tier 4).

```
  model on the table:  [ W ][ U* ][ G ]          * a slab piece lies on U
  world:               W tier 1 | U tier 3+1 | G tier 4
  workshop floor:       w-spot    u-spot    g-spot      (the places in front of each model cell)
                        S
```

**Solution:**
- `R` to the u-spot, then `U` into the table: she lifts the slab, and the colossal slab on the terrace lifts away
  (U is now tier 3).
- `L` to the w-spot, then `U`: she sets the slab on the model of the workshop, and the whole workshop rises one
  tier with her and the table on it (tier 2).
- `R R R` to the edge, onto U (3), then `R` onto G (4).
- With W at 1 she could never step up to 3. Setting the slab anywhere else does not help.

**The "aha":** put the piece under the model of where you are standing, and you rise.

**Growth:**
1. The boulder is a pebble: lift it, and the colossal rock blocking the strait is gone.
2. A slab across the strait.
3. The workshop rises.
4. Two tables: a second model on the far island. She carries pieces from one model to the other across the world
   they make, and must not carry away the piece she needs to walk on.
5. The model in the colossus's hand, with the gate on her palm.

**What is carried:** the pieces, literally.

**In 3D:**
- The table is three or four places long, with the miniature in the level's own style (the same eye, in small).
- Colossal pieces rise out of the sea or sink back with mist.

**Why she is never hidden:** pieces raise whole regions only one tier at a time; tall pieces only at the back.

**Story:**
- He made a small world to keep her in; the goddess gave life to everything he made, even the model.
- One line: "He made a small world / to keep her in."

**Risks:**
- The most out-of-the-box idea here, and the most complex.
- Carrying is a new verb. Lifting and setting by swiping into the table needs care on a phone (the model cells
  must be large).
- "The cast" (24/11, a 3×3 region copied once a level) is a distant cousin. Here the model *is* the island, live.
- Solver: regions × pieces × hand, small.

---

## 4. What Holds What: a ruin held up by pillars

**Hook:** every stair is a fallen piece of the floor above. Choose the piece you won't need.

**The structure.** A temple ruin in tiers. Slabs and lintels rest on pillars over the lower floor or over the sea;
higher tiers are further back.

**Rules.**
- She steps one tier up or down.
- A swipe into a slab that is two or more tiers above her, whose pillar stands beside her, breaks the pillar. The
  slab drops straight down onto what lies under it and becomes a step one tier above that ground. Over the sea it
  becomes a stepping stone at the water.
- A lintel resting on two pillars, broken at one end, becomes a ramp.
- Nothing rises again.

**Board: "the wrong pillar"**. Numbers are tiers; `3p` is a slab at tier 3 on a pillar from the ground at tier 1.

```
        x0     x1     x2
  y0    G 4    ~      ~
  y1    3p     3p     ~
  y2    S 1    1      ~
```

**Solution:** `R` to (1,2), `U` (breaks (1,1)'s pillar; its slab falls to a step at 2), `U` onto the step (2), `L`
onto (0,1) (3), `U` into the gate (4).

**The trap:** break (0,1)'s pillar first (`U` from S) and the slab under the gate falls to 2. She can still climb to
(1,1), but never up the two tiers from (0,1) to the gate. That is a dead end.

**The "aha":** the stair is made of the floor you will not stand on.

**Growth:**
1. The step.
2. The wrong pillar.
3. The lintel ramp.
4. Into the sea: a slab dropped as a stepping stone.
5. Bringing the roof down in order, so the stair to the gate is made of the temple itself.

**What is carried:** the ruin she makes is the next puzzle's floor.

**Variant: the chisel.** Nothing falls: a swipe into a rough block two tiers up cuts it down one. Same form, quieter.

**Story:** chapter VII, "before the temple sinks"; the chisel breaks wrong faces. One line: "He built it too high /
for her to reach."

**Risks:**
- The toppled columns were turned down (24/11), and this is near them in spirit (destroying to make a way).
- It only ever destroys, so a wrong break is a dead end. It would need a visible reset, like level 4's square.

---

## 5. The Two Temples (a sibling of 1)

**Hook:** the Ship of Theseus. Theron rebuilt the temple from the ruin's own stones; every place of the plan has its
stone in one temple or the other.

**The structure:** two temples of one plan side by side over a strait, the ruin and the rebuilt, joined by a
causeway.

**Rules:** the same as idea 1, but each stone's two homes are *the same place in the two temples*. A swipe into a hole
calls the stone from the same place across the water, unless she stands on it.

**Board** (proven: 14 swipes, one way, 2,373 states, 0 dead). Left is the ruin, right is the rebuilt temple; the
middle is the causeway.

```
  ~ ~ ~ ~ ~ G ~
  a B c ~ A b C
  D e f . d E F
  h i j ~ H I J
  S ~ ~ ~ ~ ~ ~
```

**Solution:**
1. `U` calls H over to the ruin; `U U` she climbs.
2. `R` calls E; `R` she steps on. `R` calls F; `R R` she walks over F onto the causeway.
3. `R` calls D *from behind her in the ruin* into the rebuilt temple.
4. `R`, `U`; `R` calls B; `R`, `U` into the gate.

**The "aha":** the temple behind becomes the temple ahead.

**Story:** which temple is the real one, the ruin or the copy? It is the heroine's own question ("if I am his image,
what is left of me?").

**Risks:**
- Coupling every place makes it harder to read than idea 1's lettered pairs (thousands of states for a 3×3 plan).
- Level 4 already pairs two places. Better kept as a variant of 1.

---

## 6. The Cloister of Mourners (level 6's rule, grown on a structure)

**Hook:** the labyrinth's walls are Theron's veiled statues. Turn your back on a wall and it walks.

**The structure:** a cloister and labyrinth of Theron's house, its corridors stopped by veiled statues. Its rule is
level 6's exactly: statues not in the half she faces glide one place toward her after each of her steps.

**Board** (proven with level 6's own `back_trial.py`: 10 swipes, one way, 69 states, 6 dead where she is caught). The
only corridor to the gate is stopped by a statue `M`; below it is a small cloister.

```
  ~ G ~ ~ ~
  ~ M ~ ~ ~
  ~ o o o ~
  o o ~ o ~
  ~ o o o ~
  ~ ~ S ~ ~
```

**Solution:** `U L R R U U L L U U`. She enters the cloister and turns her back on the corridor. The statue walks out
of it after her, round the cloister behind her back, and she slips into the corridor it left.

**The "aha":** the labyrinth's walls are its visitors.

**Growth:**
1. The cloister.
2. Two statues that must be parked in two niches.
3. A labyrinth whose shape is wherever she left them.
4. The heart, where a statue she brought along stands on a plate.

**Risks:** not a new mechanism, and the owner wanted something new. Dense crowds of statues turn to chaos. It is
best as a later level that grows level 6.

---

## 7. The Drowned Courtyard: the sea is a floor

**Hook:** she is marble and needs no breath (the script's Rune of Weight). The sea is not a wall; it is a door down.

**The structure:** a sanctuary half sunk. Islets on the surface; under them, drowned streets, walls and stairs.

**Rules:**
- She steps off any edge into open water and sinks to the seabed below it (if the seabed there is floor).
- On the seabed she walks between drowned walls.
- She rises only by a drowned stair onto the islet it leans on.
- Islets are rock below; open water is floor below.

**Board** (two layers of one plan):

```
  surface (seen)        seabed (under it)
  ~ ~ ~ o G             . . > # #        '>' a drowned stair rising east onto the islet (3,0)
  S o ~ ~ ~             # # . . #        '#' rock under the islets, or a drowned wall
```

**Solution:** `R` to (1,1); `R` off the edge, sinking to the seabed at (2,1); `U` to the stair (2,0); `R` up onto the
islet (3,0); `R` into the gate.

**The "aha":** going down is free; going up is precious.

**Growth:**
1. Down and up.
2. A drowned street maze under a calm surface.
3. The gate on a sea stack, reached only from inside.
4. The seabed's statue (the Observer's body).

**Story:** chapter III, the Sunken Court; the sea keeps her face.

**Risks:** she is under water (seen dimmed through the still sea), which breaks "never hidden" unless the water is
glass-clear. On its own it is a static maze and needs a second rule.

---

## 8. Daedalus' Leap

**Hook:** the higher she stands, the farther she leaps: from a ledge at tier h she can leap off an edge and land
exactly h places away on anything lower.

**Board** (side view, tiers):

```
  x:  0   1   2   3   4   5   6
      S1  2   3   ~   ~   1   G1
```

**Solution:** `R R` climbs to tier 3 at x2; `R` leaps three places to x5; `R` into the gate. From tier 2 at x1, a leap
lands in the sea at x3, which is not allowed.

**The "aha":** climb away from the goal to reach it.

**Growth:** a sanctuary in tiers whose stairs only go up, with every way down a leap. Leaps cannot be reversed, so
order matters.

**Risks:** it is close to a maze; every leap is a possible dead end; the story tie is weak (Daedalus, not Theron).

---

## Ranking, honestly

1. **The Quarry of Ione.** The cleanest rule, real surprises, nothing pushed, no dead states in the proven boards,
   the name at the end. Weakness: it is still "stones" in name.
2. **The House at Four Ages.** The most story in its structure, with a true time-travel surprise. Weakness: gates
   and rings sit close to switches, and it is a tower again.
3. **Theron's Maquette.** The most out of the box (the self-lift is a real "wow"), but it needs a new verb (carry)
   and a readable model on a phone. I would prototype it third.
4. **What Holds What.** Physical and cinematic, but it only destroys, and it sits near the turned-down toppled
   columns.
5. **The Two Temples.** Proven and neat, but a harder-to-read version of 1.
6. **The Cloister of Mourners.** Proven, but not new.
7. **The Drowned Courtyard.** Lovely and story-true, but it hides her under water and needs a second rule.
8. **Daedalus' Leap.** The weakest: a maze with leaps.

Checked against the brief's rejected list: none of these use pushing, gears, hoists, wind, water machines,
balance, the eye or turning, following or obedient statues, boats, or swapping.
- 6 reuses level 6's own statues, deliberately.
- 1 and 5 are not "she lifts the floor" (24/11): stones are never held and have two fixed homes.

---

## Solver proofs (top 2)

Method:
- BFS over every reachable state:
  - Quarry: her place plus where each stone lies.
  - House: her age and place, plus each gate's state in every age.
- **ways** is the number of distinct shortest solutions.
- **dead** is the number of reachable states from which the gate can no longer be reached.
- **random player** counts wins in 400 tries of 150 random swipes.

### Idea 1, `structure/homes_trial.py` (`python3 -I homes_trial.py`, `-v` for a full trace)

```
the bed: 4 swipes (LUUU), ways 1, 6 states reachable, 0 dead (no way to the gate from them), calls A, random player 372/400
under her feet: 6 swipes (URULLU), ways 1, 7 states reachable, 0 dead (no way to the gate from them), calls A, random player 341/400
behind becomes ahead: 6 swipes (RRRUUU), ways 1, 6 states reachable, 0 dead (no way to the gate from them), calls A, random player 349/400
the lent threshold: 22 swipes (UUUUURRRDDDRDDRRUUULLU), ways 1, 46 states reachable, 0 dead (no way to the gate from them), calls ACABBC, random player 7/400
```

- "The lent threshold" was found by a small search (`ann_homes.py`: rewarding length, one way, every stone called,
  few back-steps), then cleaned by hand: every rock cut away, and it stays one way. Its idea reads clearly (borrow
  the threshold, call it home), but it should still be redrawn by hand around that idea before it is built.
- Four-stone searches (`try4.py`) gave one-way boards of 22 and 26 swipes with 0 dead states, raw search output to
  be redesigned:
  - q13c: 22 swipes, 64 states.
  - q11c: 26 swipes, 86 states.

### Idea 2, `structure/ages_trial.py` (`python3 -I ages_trial.py`, `-v` for a full trace)

```
the fallen ring: 8 swipes (LUULLUUU), ways 1, 19 states reachable, 0 dead, events g1 up, random player 154/400
two rings: 13 swipes (LUDLLUUUUURRR), ways 1, 23 states reachable, 0 dead, events g1 up g1, random player 63/400
go back down: 25 swipes (ULLLUUUUDDDRLURRUURUUULLL), ways 1, 56 states reachable, 0 dead, events up g2 down g1 up up, random player 2/400
```

The two lessons (added for the play page, laid by hand):
- **The fallen ring**: the upper gate's ring is lost with its floor, so she swings the gate from below.
- **Two rings**: the ring below swings the gate in both ages, the ring above only in its own.

- Laid by hand.
- An earlier rule, where the gate is swung by swiping into its shut leaf, could always be fixed in the age she
  stood in. A search over 5×3 and 4×4 towers never needed a trip down. That is why the gates are moved by
  **rings** that the ruin can take away.

### Others checked by solver

- Idea 5 (`structure/twin_temples.py`, through `homes_trial`): 14 swipes `UUURRRRRRRURRU`, ways 1, 2,373 states,
  0 dead.
- Idea 6 (`structure/tryM.py`, with the game's own `tools/go/back_trial.py`, read only): board m3, 10 swipes
  `ULRRUULLUU`, ways 1, 69 states, 6 dead.

Files in `/tmp/claude-0/-home-user-game/9db9e6f7-f322-58a8-a673-ecffb8a05976/scratchpad/agents/structure/`:
- `homes_trial.py`, `ages_trial.py`, `twin_temples.py`: the solvers.
- `ann_homes.py`, `ann_ages.py`, `ann_ages2.py`: the searches.
- `try*.py`: the trial boards.
- `proof_*.txt`, `trace_*.txt`: the outputs.

## Play pages (made after the first report)

| Page | Boards | Check |
|---|---|---|
| `structure/play_quarry.html` | the bed, under her feet, behind becomes ahead, the lent threshold | 3,238 cases, 0 mismatches |
| `structure/play_ages.html` | the fallen ring, two rings, go back down | 3,346 cases, 0 mismatches |

- Every solution wins, both through the page's moves and through its Λύση button.
- The phone screenshots are `structure/shot_quarry.png` and `structure/shot_ages.png`.
- The check is `structure/check.js` (Playwright) against `structure/sig.py` (the Python solvers).

