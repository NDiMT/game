# Ideas: other gameplay styles, still played with swipes

Angle: borrow other puzzle genres (sliding, route-planning, line-drawing, plank puzzles, deduction, meta-levels,
size-changing, parity and rhythm, rewinding) and put each into EIDOLON. Each one keeps the basics: turn-based, one
swipe is one move, a finite state a solver can check, and the heroine always in view.

## Summary

| # | Idea | Genre it borrows | One-line hook |
|---|---|---|---|
| 1 | **The Wake** | sliding / ice puzzle | On the goddess's glass-still sea she glides until stopped, and the water she breaks is what stops her next time. |
| 2 | **The Veils** | route-planning in one stroke (*Cosmic Express*) | She lifts and lays veils only by walking past statues, in a single walk that sinks behind her. |
| 3 | **The Veil Line** | line-drawing with rules (*The Witness*, *Taiji*) | Her lit path is a wall: at the gate it must have parted the veiled statues from the bare ones. |
| 4 | **The Caryatid** | plank puzzle (*River Crossing*) | She carries marble beams between pedestals, and takes up the beam she crosses unless her hands are already full. |
| 5 | **The Tower that Remembers** | meta-levels | The line she carves on one floor is cut into the floor above, so a floor's "right" answer is the one the next floor accepts. |
| 6 | **The Oracle's Count** | deduction (*Minesweeper*, no guessing) | Greek numerals on the slabs count the hollow slabs beside them, and she walks only where she can prove the stone is sound. |
| 7 | **The Canon** | size changing (Abbott's *Alice mazes*) | A slab carved with the sculptor's measure turns her into a colossus who strides two places, or back to life size for doorways. |
| 8 | **The Mosaic** | toggling / parity (*Lights Out*, nonogram) | Every step turns over the tessera she lands on, and her walk has to leave her face in the floor. |
| 9 | **The Two Bells** | turn rhythm | Slabs rise on alternate beats; pacing never changes her beat, only a bench where she can rest one beat does. |
| 10 | **Bronze Remembers** | rewinding (*Braid*) | Walking back the way she came turns time back, except for bronze, which keeps whatever she did to it. |

**Top 2, both proved by a BFS solver (below):**
- **1. The Wake.** It adds one rule, makes the game play differently (each glide is a long, committed move), and comes
  straight out of the story (truth 6, the day without a wave). It would look beautiful: white wake lines on a mirror
  sea, and the solution is left drawn on the water. The proofs are tight: on every board from 7 swipes up there is
  exactly **one** winning way (of any length, not counting pacing on a slab), and on the larger boards 90-93% of the
  states are dead ends.
- **2. The Veils.** The *Cosmic Express* "aha" (you never choose to act, you only choose where to pass), in a form
  that reads in 3D: a veil on or off a statue. It is tied to truths 4 and 7 (Theron veiling what he could not bear to
  see). Each board has exactly one winning walk. On the capstone, 46 single-stroke walks reach the ring and only 1 of
  them turns every veil over.

All the solvers and their outputs are in `/tmp/claude-0/-home-user-game/9db9e6f7-f322-58a8-a673-ecffb8a05976/scratchpad/agents/styles/`.
Every example board in this file was checked by code there (`others_check.py` for ideas 3-10).

---

## 1. The Wake ("the day without a wave"), ranked 1st
**Hook:** On the goddess's glass-still sea she glides until something stops her, and the water she has broken is
what stops her next time.

**Genre:** the classic ice-sliding puzzle, plus one twist that turns it into planning: you build your own stoppers.

**Rules (complete):**
- Still water `~` is glass. Swiped onto it, she glides on in that direction.
- She stops **on** a slab she glides onto, or **on the glass just before** a rock, a column, or broken water.
- **Her wake breaks the glass for good.** Every water cell she glides over, or stands on and then leaves, becomes
  broken water `x`. Broken water stops her as stone does, and she cannot step onto it.
- On slabs she walks one place per swipe, as in every other level.
- She will not start a glide that nothing would stop (it would carry her out to sea), so that swipe does nothing,
  just as walking into the sea does nothing elsewhere.
- Reaching the ring `G` wins. There is no death. A board is lost only when the ring can no longer be reached; the game
  would dim the ring and offer an undo.

**Board W2, "break it on purpose" (7 swipes; the only winning way of any length):**
```
start       1 D         2 D         3 U
# @ # # #   # o # # #   # o # # #   # o # # #
# ~ ~ ~ #   # x ~ ~ #   # x ~ ~ #   # x ~ ~ #
# o ~ ~ #   # @ ~ ~ #   # o ~ ~ #   # @ ~ ~ #
# ~ ~ ~ #   # ~ ~ ~ #   # @ ~ ~ #   # x ~ ~ #
# # G # #   # # G # #   # # G # #   # # G # #

4 R         5 D         6 L (wake stops her)
# o # # #   # o # # #   # o # # #
# x ~ ~ #   # x ~ ~ #   # x ~ ~ #     7 D: onto the
# o x @ #   # o x x #   # o x x #     ring, win
# x ~ ~ #   # x ~ @ #   # x @ x #
# # G # #   # # G # #   # # G # #
```
Moves 2 and 3 look pointless: she slides off the slab one cell and steps straight back. Their only purpose is to
break the glass at the lower left, so that the glide in move 6 stops exactly above the ring.

**Board W4, "the circle" (12 swipes, the only way; 117 states, 105 dead):**
```
# # # # # # #      solution: R R D L U R U R R D L D
S ~ o o ~ ~ #      Move 3 (D) breaks a column of glass under the quay. Moves 4-6 circle the small
# ~ ~ ~ ~ ~ #      islet, and her own wake stops her twice. She climbs back onto the quay (7, 8),
# ~ o ~ ~ ~ #      crosses the top (9) and runs down the right side (10). Move 11's glide stops
# ~ ~ ~ ~ ~ #      against the column she broke in move 3, directly above the ring.
# # # # G # #
```

**Aha:** "The water I break is the only wall out here, so I break it on purpose. My first glide is the wall I will
need at the very end."

**The great structure (5-6 puzzles): the Drowned Peristyle.** A sanctuary sunk to its column capitals in a glass-still
lagoon, its courtyards opening one into the next around the veiled Observer. Each courtyard is one puzzle, and each
ring is the quay where the next courtyard starts.
1. *The glass*: glide, stop at a rock, stop on a slab (W1, 3 swipes).
2. *Break it on purpose* (W2, 7).
3. *The second stopper*: two walls of her own, built in the right order (W3, 9).
4. *The circle*: an islet in the pool, and her first glide becomes the last wall (W4, 12).
5. *The lagoon*: columns standing in the water as fixed stoppers (W5, 14).
6. *Finale, "the sea remembers"*: the great pool before the Observer is joined by a breach to courtyard 2. The wake
   she left there (known exactly, because that solution is unique) is a wall she needs here. Nothing resets; the whole
   lagoon keeps her lines.

What carries from one puzzle to the next is the broken water itself. The mechanism grows by geometry (islets,
columns, a shared lagoon) rather than by new rules.

**Story:** Truth 6, the day without a wave. Aphrodite stilled the Aegean "like glass" so that Ione could see her face,
and the sea took her. The world's law: "only still water and cracked glass let things pass from one world into the
other." The heroine, inside the mirror, glides over that same glass and breaks it line by line. Level line: "The sea
lay still as glass. / She saw her face, / and it took her." There are two possible skins: white foam on the still sea
(the game already draws foam on water), or cracks in a glass floor inside the mirror world, in which case a cracked
lagoon could let Ione's reflection through at the end.

**Risks:**
- *Too close to the rejected boats?* The boats were craft that glided and knocked each other in a row (Newton's
  cradle). Here nothing is pushed or ridden: there is only her and the water, and the new rule is the wake. The
  gliding still looks alike, so say so to the owner up front.
- *Readability:* a glide is a long move. The game should show, at a glance, where each swipe would carry her (a faint
  dotted ghost line per direction). Broken water must look clearly different from glass. The wake lines on the water
  read well from above.
- *Solver size:* small. The state is her position plus the set of broken cells, which only grows. A 5x4 lagoon has
  about 200 states.
- *Frustration:* 90% of states are dead, so it needs a one-swipe undo and a dimmed ring the moment the board becomes
  unwinnable (the solver knows which states are dead).

---

## 2. The Veils (a procession in one stroke), ranked 2nd
**Hook:** She lifts and lays veils only by passing beside statues, never by choice, in a single walk that sinks behind
her.

**Genre:** *Cosmic Express*-style route planning. The actions are automatic and triggered by passing beside things,
and the route is one stroke.

**Rules (complete):**
- One swipe moves her one slab. **The slab she leaves sinks**, so her walk is one stroke and never crosses itself.
- **Passing is the only action.** When she arrives on a slab, the one statue beside it (a board never puts two beside
  one slab) responds:
  - if her hands are empty and the statue is veiled, she lifts its veil;
  - if she carries a veil and the statue is bare, she lays the veil on it.
  - Otherwise nothing happens. She carries at most one veil.
- **Goal: Theron's choice turned over.** Every statue he veiled (`V`) must stand bare, and every one he left bare
  (`B`) must stand veiled. Only then does the ring `G` take her; before that she cannot step onto it.
- There is no death. A board is lost when no way to the ring remains (dim the ring, undo).

**Board V3, "full hands" (12 swipes; the only winning walk; 136 states, 124 dead).** `&` = she carries a veil, `b` = a
bare statue, `V` = a veiled statue.
```
start       1 U         2 R         3 R lift    4 U
V o o o o   V o o o o   V o o o o   V o o o o   V o o o o
G o b o o   G o b o o   G o b o o   G o b o o   G o b o &
o o o o o   o o @ o o   o o ~ @ o   o o ~ ~ &   o o ~ ~ ~
o b @ o V   o b ~ o V   o b ~ o V   o b ~ o b   o b ~ o b

5 U         6 L         7 L lay     8 L lift    9 D
V o o o &   V o o & ~   V o @ ~ ~   b & ~ ~ ~   b ~ ~ ~ ~
G o b o ~   G o b o ~   G o V o ~   G o V o ~   G & V o ~
o o ~ ~ ~   o o ~ ~ ~   o o ~ ~ ~   o o ~ ~ ~   o o ~ ~ ~
o b ~ o b   o b ~ o b   o b ~ o b   o b ~ o b   o b ~ o b

10 D lay    11 L
b ~ ~ ~ ~   b ~ ~ ~ ~
G ~ V o ~   G ~ V o ~     12 U: the ring
o @ ~ ~ ~   @ ~ ~ ~ ~     takes her
o V ~ o b   o V ~ o b
```
- In move 7 she lays a veil, and in move 8 she lifts the next one straight away.
- Move 9 then takes her past the statue she has just veiled. Her hands are full, so nothing happens. With empty hands
  she would have lifted that veil straight back off.
- Without the veils, 20 single-stroke walks reach the ring; only this one turns every veil over.

**Board V4, "the peristyle" (20 swipes; 1 winning walk of 46 that reach the ring; 877 states, 857 dead; a random
swiper wins 0.5%):**
```
~ ~ ~ ~ ~ ~ ~      solution: R D L L U U R R U U L L L L D D D D R D
B o o o o o ~      Two veils on the right, two bare statues (one in the inner pool, one far left).
~ o ~ o B o ~      She can carry only one veil, so she must interleave: lift low right, lay at the
~ o o o o o V      inner pool, lift the second right away, then go round the long way to the far
~ o ~ o S o ~      left. The route must never take her past a statue in the wrong hands.
~ o o o o o V
~ ~ G ~ ~ ~ ~
```

**Aha:** "I never choose to act, I only choose where to pass. My hands are the shield: carry a veil past a statue you
have just veiled, or it gives the veil back."

**The great structure (4-6 puzzles): the Mourners' Way.** A processional way climbs a sanctuary in terraces (like the
Lindos stair), each terrace a courtyard of slabs among veiled and bare Mourners. The slabs fall into the cistern
under each terrace as she passes.
1. *Passing* (V1, 5 swipes).
2. *The long way round*: the ring is beside her, but the order forces her around the terrace (V2, 9).
3. *Full hands* (V3, 12).
4. *The peristyle* (V4, 20).
5. *Carried*: an uneven terrace with one more bare statue than veils, so she must arrive holding the last veil from
   the terrace below. The state at the stair is part of the proof.
6. *Finale*: the gate itself is veiled, and the only bare statue left to take its veil is the Observer far out at sea.

The mechanism grows through numbers and order, and through the veil carried between terraces.

**Story:** Truth 4 (he veiled Ione so no one would see the face life gave her) and truth 7 (he could not bear to look
at the statues he carved, so he veiled them; "each time one is quieted, he lets go of a wish"). She turns his choice
over: she uncovers what he hid and covers what he clung to. She cannot pass by without acting, as she cannot help
seeing. Level line: "He could not bear to see them, / so he veiled them all."

**Risks:**
- *One stroke vs. the rejected "trail hardening into marble":* that idea was about drawing a given figure. Here the
  stroke is only the constraint and the puzzle is the passing. Still, sinking slabs and dead ends need the same undo
  and dimmed ring as the Wake.
- *Readability:* the rule "at most one statue beside a slab" makes every pass unambiguous. The game should glow the
  slabs where something would happen, in white for a lift and plum for a lay.
- *Close to "statues" fatigue?* The statues never move: they are switches, not followers.
- *Solver size:* fine (877 states on 7x7). The single stroke prunes everything.
- A softer variant where the slabs stay up exists (`free` mode): V4 then has 24 shortest ways, so the sinking is
  what makes it clever.

---

## 3. The Veil Line (her walk as a wall), ranked 3rd
**Hook:** Her lit path to the gate is a wall: when she arrives, it must have parted the veiled statues from the bare
ones.

**Genre:** *The Witness*'s separation rule, walked in the world rather than drawn on a panel, and learnt with no
tutorial, as in *Taiji*: the first boards teach the rule by being solvable only one way.

**Rules:**
- The courtyard is a lattice of narrow ways (`+` nodes) with small pools between them. In some pools stands a statue,
  veiled `v` or bare `u`.
- She walks node to node (one swipe = one node) and never twice on one node; the way she walks lights up behind her.
- On reaching the ring `G` the lit line, with the courtyard's edge, splits the pools into parts. The gate opens only if
  **no part holds both a veiled and a bare statue**. Otherwise the line fades and she starts again.

**Board (3x3 pools; 14 swipes; 1 of the 112 self-avoiding walks from S to G works):**
```
the courtyard        her line
+ + + + +            +-+ G-+
 u . .               |u|   |
+ + + +              + +-+ +
 . u .               |  u| |
+ + + +              +-+ + +
 v u v                v|u|v|
+ S + +              + S +-+
```
To wall off the two veiled statues at the bottom corners from the bare one between them, the line has to climb
between them, run around the top, and come back down the right side. It looks wrong until it works.

**Aha:** "The line is not a path to the gate; it is a fence between statues. I have to walk the long way round a
statue to close it off."

**Structure (4-5 courtyards on a temple floor):**
1. Separate two kinds.
2. Bronze lamps on some nodes that the line must pass through.
3. Pairs: each part must hold exactly two masks of one kind (*Witness* stars).
4. Lines carried up a tower (see idea 5).
5. A final panel where all the rules combine.

There are no tutorial words: each new symbol's first board has only one possible reading.

**Story:** Theron drew a line between the faces he carved and the face life carved. The inscriptions read backwards
inside the glass, so the rules are found, not told.

**Risks:**
- It is a pen-and-paper puzzle walked out: the world does not move, so it may feel less like a GO level.
- It is famously *The Witness*.
- The parts must be shown clearly at the moment she arrives (flood each part in its colour).
- The solver is exhaustive over self-avoiding walks: fine up to about 4x4 pools, needs pruning beyond.

---

## 4. The Caryatid (carry the bridge you cross), ranked 4th
**Hook:** She carries marble beams between column stumps in the sea, and the beam she crosses comes up with her
unless her hands are already full.

**Genre:** plank puzzles (*River Crossing*, Gilbert's plank puzzles): few rules, real logistics.

**Rules:**
- She stands on pedestals. Beams lie straight between two pedestals, with only water between them; a beam's length is
  the gap it spans.
- Swipe along a beam: she walks across it. **With empty hands she takes it up behind her**; carrying a beam, she
  leaves the one she crosses in place.
- Carrying a beam of length L, swipe toward a pedestal exactly L away over open water: she lays it there (and does not
  move).
- Reach the ring to win.

**Board (7 swipes, one way, 13 states):**
```
  0 1 2 3 4 5
0 ~ ~ ~ I ~ ~      beams: S-H (length 3), H-I (length 2); the ring G is 2 from H
1 ~ ~ ~ | ~ ~
2 S = = H ~ G      solution: R (cross, takes the 3) - L (lays it back: she must free her
                   hands) - U (cross to I, takes the 2) - D (lays it) - D (cross, takes
                   it again) - R (lays it to G) - R
```

**Aha:** "To keep a bridge I must cross it carrying another. To fetch the long beam I first have to put down the one
I hold."

**Structure (the fallen stoa, 4-5 puzzles):**
1. Carry the bridge forward.
2. Put it down to free your hands.
3. Cross carrying so that a bridge stays.
4. Use the short beam to fetch the long one.
5. Rebuild the stoa's architrave as the bridge to the gate.

**Story:** The caryatids of the Erechtheion are statues made to carry a temple. She is Theron's statue, carrying the
temple he let fall into the sea.

**Risks:**
- It means moving objects again (the owner: "not again with stones you push"), even though nothing is pushed.
- Bridges between pillars echo the rejected toppled columns.
- Solutions can get long, with laying, crossing and laying again: an annealed board came out at 33 swipes, so boards
  must be designed by hand.

---

## 5. The Tower that Remembers (a floor's answer is carved into the next), ranked 5th
**Hook:** The line she carves on one floor is cut into the floor above, so the right answer below is the one the
floor above can live with.

**Genre:** meta-puzzle: solved levels change each other. Here it is laid over the Veil Line's rules, and it would work
the same way over the Veils.

**Rules (as idea 3, plus one):** The tower's floors share a plan. When she solves a floor, her line is **carved as a
groove into the floor above**: the groove cannot be walked, and it parts the pools there as her own line does. If a
floor above cannot be solved, she goes back down and walks the floor below another way.

**Proved example:** floor 1 has three good lines; floor 2 is solvable after only one of them, and then in exactly one
way (8 swipes).
```
floor 1 (S bottom left, G top right)            the floor above (S bottom right, G top left)
 6 swipes: good line   8 swipes: good line      after 6: joined, but     after 8: one way
 + + +-G              + + +-G                   no good line             G-+ +=+
    v|u                  v|u                    G + +=+                   u|v:v
 + + + +              +-+ + +                    u v:v                   +=+-+-+
    v|u               | |v|u                    + + + +                  : :v:u|
 +-+-+ +              + +-+ +                      v:u                   + +=+-+
 |u u u               |u u u                    +=+=+ +                  :  v|u
 S + + +              S + + +                   :  v u                   + + +-S
                                                + + + S
 (the 10-swipe good line cuts floor 2 in two)   = and : the groove carved below; - and | her new line
```
The shortest good line below is the wrong one.

**Aha:** "The floor below had three answers, and only one of them lets the floor above be solved."

**Structure:** It is a structure in itself. A tower of 4-5 floors with one plan, each floor adding a symbol from idea
3. The last floor is solvable only if every floor below was solved the "right" way, and each floor checks only the one
below it, so a mistake is never more than one floor away.

**Story:** "A face is carved from inside, by life, day by day." Her own walk carves the floors above her; the tower is
her face being carved from inside.

**Risks:**
- The owner disliked "solving above undoes below" in the gears tower. Here the dependence runs only upward and only
  one floor deep, but it is still a backtrack.
- It must show the groove clearly.
- The solver is easy (enumerate a floor's good lines, test the next floor).

---

## 6. The Oracle's Count (walk by proof, not by luck), ranked 6th
**Hook:** Greek numerals on the slabs count the hollow slabs beside them, and she walks only where she can prove the
stone is sound.

**Genre:** *Minesweeper*, made fair ("no guess", proved by a solver), walked rather than clicked.

**Rules:**
- Some slabs are hollow: stepping on one, the sea takes her (start again).
- Every sound slab she has stood on shows a numeral (α' β' γ'...): how many of the four slabs beside it are hollow.
- The number of hollow slabs is carved on the gate. Reach the ring.

**Board (2 hollow slabs; reachable with no guess at all):**
```
hidden          what she reads where she stands
. * . . .       1 * 1 1 0
S . . * G       0 1 1 * 1
. . . . .       0 0 0 1 0
```
The start reads 0, so its three neighbours are sound. The top-left slab reads 1, and its only unknown neighbour must
be hollow. From there every next slab can be proved, all the way to the ring.

**Aha:** "This 1 already has its hollow slab next door, so the slab across from it is safe." These are the classic
deduction chains, made into a walk.

**Structure (the flooded agora, 4-5 fields):**
1. Counts of four neighbours.
2. Counts of eight.
3. Statues that count too.
4. Ione's lamp, which reads one slab ahead.
5. A field whose proof needs the gate's total.

**Story:** Truth 9: the sea took Ione and keeps her face. The hollow slabs are where the sea waits; the numerals are
the goddess's oracle.

**Risks:**
- A known PC genre; the owner may find it "not GO".
- Falling is a reset, so it needs a solver that guarantees no guess is ever needed (the check is in
  `others_check.py`).
- The numerals must be legible in 3D at phone size.

---

## 7. The Canon (colossus or life size), ranked 7th
**Hook:** A slab carved with the sculptor's measure turns her into a colossus who strides two places at a time, or
back to life size for doorways.

**Genre:** size and stride changing, as in Robert Abbott's *Alice mazes*.

**Rules:**
- Life size, she moves one place a swipe and passes doorways (`D`, the ring is a doorway too).
- As a colossus she moves **two** places a swipe, over water or anything low, but not over a tall column, and she
  cannot land in a doorway.
- Landing on a canon slab `C` changes her size.

**Board (10 swipes, one way):**
```
  0 1 2 3 4 5 6 7 8 9
0 S o C o ~ o o C D G      solution: R D D R R (grow at the lower C) U R R (strides over the
1 ~ o ~ o ~ ~ ~ ~ ~ ~      water, landing on the far C: life size again) R R (door, ring)
2 ~ o o C ~ ~ ~ ~ ~ ~
```
The near `C` (2,0) is the trap. Grown there, a colossus lands only on even columns, and column 4 is water.

**Aha:** "A colossus lands only on every second slab. I have to grow where my stride will fall on the far shore."

**Structure (Theron's yard of colossi, 4-5 puzzles):**
1. Grow to cross water.
2. Shrink for a door.
3. The parity trap.
4. Two measures.
5. A third size, the figurine, for the drains.

**Story:** Theron carved her at every scale, from the Observer (a colossus) down to the kore. Who decides her measure?

**Risks:**
- Annealed boards came out full of toggling back and forth on a `C`, so boards must be designed by hand.
- The giant form must stay readable and never hide the map.
- It mostly gives one "aha" (parity).

---

## 8. The Mosaic (her steps turn the tesserae), ranked 8th
**Hook:** Every step turns over the tessera she lands on, and her walk has to leave a face in the floor.

**Genre:** *Lights Out* or a nonogram, embodied: toggling with parity.

**Rules:**
- Each slab of the floor is a tessera, light or dark. Landing on it turns it over; the start is not turned until she
  comes back to it.
- The ring takes her when the floor shows the picture carved over the gate.

**Board (6 swipes, one way):**
```
floor        target       solution: D D U R R D
S . .        S . .        (down twice and straight back up: the second slab stays dark,
. . .        . * *         the first turns back to light)
. . G        * . G
```
Exactly half of all pictures can never be made. Every step changes the colour of the cell she stands on, so a picture
fixes how long her walk must be. The target `S * *` / `. . .` / `. . G`, for example, is impossible.

**Aha:** "To leave a tessera as it is, I cross it twice. And if the picture is always one tessera off, my walk is the
wrong length."

**Structure:**
1. Small floors.
2. Fixed tesserae that cannot turn.
3. Two-step patterns.
4. The whole sanctuary's floor, which at the end shows Ione's face (assembled from inside, as the goddess's condition
   asks).

**Story:** The goddess's condition: a face is not carved from outside; life carves it from inside, day by day. Her
walk makes the face.

**Risks:**
- It is abstract.
- The parity law will feel like a wall to most players unless the first floors teach it.
- State is 2^n of the cells (fine up to about 20 cells).

---

## 9. The Two Bells (pacing never changes the beat), ranked 9th
**Hook:** Sun slabs and moon slabs rise on alternate beats; pacing back and forth never changes her beat, only a bench
where she can rest one beat does.

**Genre:** turn rhythm, with a hidden invariant (a grid is two-coloured, so every step flips her colour and the beat
together).

**Rules:**
- A bell tolls after every swipe. Sun slabs `a` stand above the water after odd tolls, moon slabs `b` after even ones.
- She may end a swipe only on a slab that stands.
- From a bench `z`, a swipe into the sea is a rest: one toll, and she stays where she is.

**Board (9 swipes; impossible without the bench):**
```
  0 1 2 3 4 5 6
0 S o a o o b G       solution: R D (to the bench) R (rest) U R R R R R
1 ~ z ~ ~ ~ ~ ~
```
Without the bench she always reaches `a` on an even toll, and no amount of pacing fixes that.

**Aha:** "Wandering never puts me in time; the beat is tied to the floor. I need the one place where I can stand still."

**Structure:** Each tier of a bell tower is one puzzle with two bronze bells. More benches, and two rhythms that
change at a bench.

**Story:** The bronze cymbal of the goddess, whose sound wakes "whatever the bronze remembers".

**Risks:**
- **Close to the rejected tide and the music-box cam drum** (things that rise and sink in a pattern).
- Its depth is limited: once the player sees the trick, the rest is a maze. Keep it as one moment inside another
  level, not as a level.

---

## 10. Bronze Remembers (rewinding that keeps bronze), ranked 10th
**Hook:** Walking back the way she came turns time back, except for bronze, which keeps whatever she did to it.

**Genre:** rewinding as a rule (*Braid*'s green objects, which ignore rewinds).

**Rules:**
- The marble slab she leaves sinks.
- Stepping back onto the slab she has just left is **time turning back one step**: the slab rises, and everything of
  marble is as it was.
- **Bronze keeps its present state**: a bronze lever she has thrown stays thrown, and its bronze bridge `B` stays up.

**Board (8 swipes, one way):**
```
~ ~ L ~ ~      solution: R R U U (throws the bronze lever) D D (back in time: the sunk
~ ~ o ~ ~      slabs rise) R (over the bronze bridge, still up) R
S o o B G
```

**Aha:** "I can undo my walk, but not what I did to the bronze."

**Structure:**
1. Levers.
2. Bronze bridges.
3. A bronze key carried back through time.
4. A bronze bridge that turns a quarter at every swipe, forward or back, while the marble rewinds: walking out and
   back spends time on it without spending the path.

**Story:** Rune IV, "Hours" (turning a thing back in time; "the wish to undo"), and the cymbal that wakes "whatever
the bronze remembers". It is Theron's bargaining stage of grief.

**Risks:**
- In its simple form it reads as ordinary backtracking. Only the turning bronze makes the rewind felt, and then it
  becomes "a little complicated" (the owner's words about the stone gaze).
- Visually, time going back has to read clearly.

---

## Considered and dropped (one line each)
- **Two places at once / two characters alternating:** the mirror is already kept for a later map; a second two-body
  idea would compete with it.
- **Stealth with readable patrol patterns** (*Hitman GO*): the game already has two levels of moving statues, and the
  owner dislikes followers.
- **Recursion** (*Patrick's Parabox*, a level inside its own maquette): too close to the rejected "sculptor's
  maquette", and unreadable at phone size.
- **Gravity changes:** do not read in a fixed isometric eye, and are not Greek.
- **Tile rotation:** close to the rejected turning island and turning disc.
- **Spelling ΙΟΝΗ** (a sequence maze where she may step only onto the next letter): a maze in disguise, with little
  "aha".
- **Roguelite room choice:** not provable as one authored puzzle. It belongs in the map's structure (choose the next
  courtyard), not in a mechanic.

---

## Proofs of the top 2 (BFS solvers)
Folder: `/tmp/claude-0/-home-user-game/9db9e6f7-f322-58a8-a673-ecffb8a05976/scratchpad/agents/styles/`

### The Wake: `wake_trial.py` (rules, BFS), `wake_prove.py` (boards) → `wake_proof.txt`
- State: (her place, bitmask of broken water). Broken water only grows, so the reachable set stays small.
- The solver reports:
  - minimum swipes;
  - the number of shortest ways;
  - **every** winning way that never repeats a state (a full depth-first count);
  - states, and dead states (from which the ring cannot be reached);
  - how many glides on the way are stopped by her own wake;
  - whether the board is solvable **without** the wake rule (classic ice), which shows whether the wake is needed;
  - how often a random swiper wins within 60 swipes.

```
W1 the glass (teaches the glide): 3 swipes RDL | shortest ways 1 | every winning way that never repeats a state: 1 | 3 states, 0 dead (0%) | wake stops on the way 0 | solvable without the wake rule: True | random swiper wins 100.0% (60 swipes)
W2 break it on purpose: 7 swipes DDURDLD | shortest ways 1 | every winning way that never repeats a state: 1 | 20 states, 13 dead (65%) | wake stops on the way 1 | solvable without the wake rule: False | random swiper wins 12.3% (60 swipes)
W3 the second stopper: 9 swipes ULDDURDLD | shortest ways 1 | every winning way that never repeats a state: 1 | 15 states, 6 dead (40%) | wake stops on the way 2 | solvable without the wake rule: False | random swiper wins 25.1% (60 swipes)
W4 the circle: 12 swipes RRDLURURRDLD | shortest ways 1 | every winning way that never repeats a state: 1 | 117 states, 105 dead (90%) | wake stops on the way 3 | solvable without the wake rule: False | random swiper wins 2.3% (60 swipes)
W5 the lagoon: 14 swipes DRDRULULDLLDRD | shortest ways 1 | every winning way that never repeats a state: 1 | 189 states, 175 dead (93%) | wake stops on the way 3 | solvable without the wake rule: False | random swiper wins 1.4% (60 swipes)
```
Boards:
```
W1 the glass   W2 break it   W3 second stopper   W4 the circle   W5 the lagoon
#####          #S###         ######              #######         ##S####
S~~~#          #~~~#         #~~~~#              S~oo~~#         #~~~~~#
###~#          #o~~#         #o~~~#              #~~~~~#         #~oo~##
##G~#          #~~~#         #~~~~#              #~o~~~#         #~#~~~#
#####          ##G##         ##G#S#              #~~~~~#         #~~~~~#
                                                 ####G##         ##G####
```
How they were found: W2 and W3 by enumerating every walled lagoon of that size with at most one rock or slab inside
(`wake_enum.py`), keeping the ones with a single winning way that needs the wake. W4 and W5 by annealing a walled
lagoon (`wake_frame.py`), scoring one way, wake stops, length and dead states, and penalising every inner rock or
slab. All were then re-proved by `wake_prove.py`.

### The Veils: `veils_trial.py` (rules, BFS; `sink` and `free` modes), `veils_prove.py` → `veils_proof.txt`
- State: (her place, veils bitmask, holding, bitmask of slabs still up).
- Because slabs sink, the state graph has no cycles, so **every** winning walk is counted exactly.
- The solver also counts the single-stroke walks that reach the ring if the veils did not matter
  (`veils_check.py`), to show how much of the puzzle the veils are.

```
V1 passing (teaches lift and lay): 5 swipes RRRRR | shortest ways 1 | every winning walk 1 | one-stroke walks to the ring if the veils did not matter 1 | 5 states, 0 dead (0%) | passes where her hands kept a statue as it was 0 | random swiper wins 100.0% | (if slabs did not sink: 5 swipes, 1 shortest ways)
V2 the long way round: 9 swipes UURRRDLLD | shortest ways 1 | every winning walk 1 | one-stroke walks to the ring if the veils did not matter 5 | 42 states, 33 dead (79%) | passes where her hands kept a statue as it was 0 | random swiper wins 13.2% | (if slabs did not sink: 7 swipes, 1 shortest ways)
V3 full hands: 12 swipes URRUULLLDDLU | shortest ways 1 | every winning walk 1 | one-stroke walks to the ring if the veils did not matter 20 | 136 states, 124 dead (91%) | passes where her hands kept a statue as it was 2 | random swiper wins 1.0% | (if slabs did not sink: 10 swipes, 9 shortest ways)
V4 the peristyle: 20 swipes RDLLUURRUULLLLDDDDRD | shortest ways 1 | every winning walk 1 | one-stroke walks to the ring if the veils did not matter 46 | 877 states, 857 dead (98%) | passes where her hands kept a statue as it was 2 | random swiper wins 0.5% | (if slabs did not sink: 18 swipes, 24 shortest ways)
```
Boards:
```
V1 passing    V2 long way    V3 full hands    V4 the peristyle
~V~~B~        oooo           Voooo            ~~~~~~~
SooooG        oooo           GoBoo            Booooo~
              SGBV           ooooo            ~o~oBo~
                             oBSoV            ~oooooV
                                              ~o~oSo~
                                              ~oooooV
                                              ~~G~~~~
```
How they were found:
- V1 by hand.
- V2 by enumerating every 4x3 board with one veiled and one bare statue and up to two sea cells (`veils_enum.py`;
  1,933 have a single walk, and this one has the most dead states among the longest).
- V3 by annealing (`veils_search.py`).
- V4 by annealing statue placements on a fixed, readable skeleton (a 5x5 lattice of ways round four pools,
  `veils_skel.py`), so the layout stays architectural.
- All re-proved by `veils_prove.py`.

### Checks for ideas 3-10
- `others_check.py` → `others_proof.txt`: small BFS or brute-force checks of each board above (Canon, Two Bells,
  Mosaic, Veil Line, Oracle, Bronze, Caryatid).
- `beams_trial.py`: the Caryatid's own solver.
- `tower_meta.py` and `tower_meta2.py` → `tower_meta_proof.txt`: the two-floor proof.
- These check the example boards only; they are not full trials.
