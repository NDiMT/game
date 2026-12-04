# EIDOLON: puzzle mechanics from puzzle-game design research

Angle: what makes the best turn-based grid puzzles clever, distilled into principles, then applied to original rules
for EIDOLON (Greek marble ruins in a misty sea, a statue heroine, one swipe = one step).
Solvers and their outputs are in `scratchpad/agents/design/` (Python 3, run with `python3 -I <file>`).

## Summary

- **Top 1: Leander's Lamp.** Where a lamp's beam falls on the sea, the sea goes still and holds her. She is marble, so
  she casts a shadow: the beam stops at her and the sea just past her stays rough. So **she can only walk on light
  toward its lamp**. One physical rule gives a consequence nobody states: to go somewhere, the light must come *from*
  there. Proven on four boards, from a 5-swipe lesson to a 12-swipe board with 88 states, 40 dead.
- **Top 2: Sunwise (epi dexia).** A brazier she passes on her right catches fire. One she passes on her left goes out.
  A burning brazier holds up the stones around it. **What counts is the direction she passes in, not the cell she
  stands on.** Two braziers side by side act like meshed gears: passing between them lights one and puts out the
  other. Proven on two boards, a lesson and a 15-swipe board with 100 states, 40 dead.
- The other eight ideas are below, with honest risks. Every example board was checked by a solver (except the
  deduction one, which was checked by brute force).

---

## 1. What makes the best grid puzzles clever (distilled)

| # | Principle | Where it shines | What it means for EIDOLON |
|---|---|---|---|
| P1 | **A consequence the rules never state.** Two plain rules meet and imply a third that the player has to discover. | Stephen's Sausage Roll (you can stand on the sausage); A Monster's Expedition (a log that lands in water becomes a raft); Snakebird (your own body is ground). | Choose rules whose consequence is the aha. For example, "light holds the sea" + "she blocks light" ⇒ "only toward the light". |
| P2 | **The wrong-looking move.** The solution goes away from the goal, undoes progress or gives something up. | Sokoban backing off; Bonfire Peaks burning the crates you climbed on; AME pushing a log away to bring it back. | Turn the light *away* so the statue sinks. Send the beam to the far side so it comes back to you. |
| P3 | **One object, two jobs.** An element is both obstacle and tool, or threat and key. | Lara Croft GO's boulder that chases you and crushes the enemy; Toki Tori's bridge; Bonfire Peaks' crates (stairs and fuel). | A Mourner blocks the beam while it stands and becomes the stepping stone once it sinks. |
| P4 | **The player's body as a tool.** | Snakebird; SSR's fork; Lara GO's pressure plates; EIDOLON level 3 (her shade), level 6 (her weight). | She is marble: she blocks light, has weight and has a right and a left side. |
| P5 | **Small, complete levels.** Nothing is idle, every piece is needed, and the size is the hint. | SSR, AME; Corey Martin (Bonfire Peaks): "as few elements as possible : as much depth as possible", and "if you can't state a puzzle's point, it is unfocused". | Every board below was checked "without each thing → no way" by the solver. |
| P6 | **The eureka of something that was always there.** | The Witness (the environment is the panel); Can of Wormholes (techniques hidden in old rules); Islands of Insight. | Every EIDOLON level ends in a gate of light. In Hero's Tower the gate's light is finally the last lamp. |
| P7 | **New interactions, not new objects.** | Can of Wormholes ("continuously introduces new interactions without ever adding new objects"); Linelith (old rules in a new context). | A great structure grows by consequences of the same rule, so the mechanism grows without a new contraption on each floor. |
| P8 | **Consequences that persist across the whole.** | Corrypt (a limited power whose uses stay frozen for the rest of the game); AME (moved trees stay). | This gives the "something carried from one puzzle to the next" that the owner asks for. |
| P9 | **Cause and effect on one screen, at once.** | The GO games: every effect of a move is visible on the same node graph. | It must read on a phone. The owner already hit this with the gears tower: an effect the eye can't see reads as chance. |

Two warnings came out of the research:
- **Copying hides in plain sight.** "Jump to your reflection across a mirror" is exactly Mirror Isles (Hazelden and
  Ostroff, 2014), so it was dropped.
- **Agent rules collapse into known families.** Many "the statue does X relative to her" rules turn out to be
  "copy her step", "follow her" or "come toward her", which the owner has already turned down. The best fresh ground is
  in *physical* rules (light, fire, carving), not new chasers.

---

## 2. The ideas, best first

Notation: boards are rows from the top (y down), x to the right. `U R D L` are swipes up, right, down and left on the
board. `S` start, `G` the ring before the gate, `~` sea, `.` slab, `#` column.

### 1. Leander's Lamp (light holds the sea)  ★ proven

**Hook.** Where a lamp's beam falls, the sea lies still as glass and holds her. She is marble and casts a shadow, so she
can only walk on light toward the lamp.

**Rules.**
- Lamps are veiled statues holding a lamp (`> < ^ v`). Each throws a beam straight on, over slabs and sea. The bronze
  mirrors (`/ \`, level 3's) turn it. A column, a lamp, a standing Mourner or **she herself** stops it.
- She may step onto a slab, onto a stone, or onto sea that is **lit before she steps**. So the sea just past her on her
  own beam, in her shadow, is rough. She can step onto a beam from the side, and walk along it only toward its lamp.
- A swipe into a mirror beside her turns it `/` ↔ `\`. If that leaves her on dark sea, she drowns. This counts as a fail;
  the game could also refuse the swipe, and the proofs come out the same either way.
- A **Mourner** (`M`, a veiled statue standing on the sea) stands only while light falls on it. Cut its light, with her
  body upstream or with a mirror turned away, and it sinks for good. It becomes a stone flush with the sea, which she can
  walk on and light passes over.
- Win: step onto `G`.

**The small proof: "the Mourner's stone"** (13 swipes)
```
x:  0 1 2 3
y0: > ~ ~ G      lamp A at (0,0) shines east; the ring at (3,0)
y1: . \ ~ ~      bronze mirror at (1,1)
y2: . ^ . ~      lamp B at (1,2) shines up into the mirror; a rock at (2,2)
y3: M ~ ~ <      a Mourner at (0,3), lit by lamp C at (3,3) shining west
y4: ~ S ~ ~
solution: U L U U R D D R R U U U R
```
1. `U`: she steps into C's beam between C and the Mourner. Her body cuts its light, so it sinks and becomes a stone.
2. `L U U`: over its stone to the slabs by the mirror.
3. `R`: she turns the mirror. B's beam now runs east along row 1.
4. `D D R R`: back over the stone and along C's beam, toward C.
5. `U U U R`: onto the rock, then into row 1's new light, then into A's light, then the ring.

**Traps** (dead states, found by the solver):
- Walk toward C first: she is stranded on the rock. The sea behind her is in her own shadow and row 1 is still dark.
- Walk west on A's beam: she is stuck at the lamp's feet.
- Turn the mirror back while standing on its beam: she drowns.

**The aha.** "To go there, the light has to come from there." Also: "my body is a shutter", so stepping into the light
upstream is what drops the Mourner.

**How it grows into a great structure: Hero's Tower**, a lighthouse sanctuary rising in tiers out of a strait (no new
objects after floor 3; each floor is a new consequence, P7):
1. **Toward the light** (5 swipes, the lesson): walk a beam to its lamp.
2. **Send it away** (8): the lamp is on her side. Turn the near mirror so the beam goes round two far mirrors and comes
   back along another row.
3. **The Mourner's stone** (13, the proof above): her body sinks the Mourner, and its stone is the corner she needs.
4. **The strait** (12, the harder proof below): she turns the mirror above her while her own light comes from below.
5. **Hero's lamp**, the summit, as a concept and not yet proven. She takes the lamp from the statue's hands. Carried, it
   lights the sea ahead of her, so now she walks *away* from the source, straight on, and can never turn on the water.
   When the gate opens, its light falls on the sea before it, and the last crossing is the walk toward the gate. Every
   level has always ended in a gate of light; here it is the last lamp (P6).
- **What carries over:** the mirror turned last on one tier sends the beam up to the next tier, where it is the road.
  Sunk Mourners stay as stones.
- **Late twist (optional):** in the glass, the rule inverts: light is a wall and shadow the floor. This uses the same
  pieces, like Inscryption's turn of a rule.

**Story fit.**
- Truth 6, "the day without a wave": Aphrodite stilled the sea, the one mirror Theron could not hide. Here, still water
  is light's gift.
- Hero lit a lamp every night so Leander could swim the Hellespont. The night it went out, the sea took him, as it took
  Ione.
- A possible opening line, to be settled with the owner: "Where the lamp fell, / the sea lay still."

**Risks.**
- Light and the bronze mirror are level 3's. That is P7 working in our favour, but the owner may read it as "light
  again". What's new: the light is the floor, and it is one-way.
- The rule "the cell must be still *before* she steps" must be seen. The beam has to visibly end at her, with her shadow
  on rough sea beyond.
- Keep it to two or three beams per floor on a phone.
- Solver size is tiny (19 to 88 states).
- Nothing rejected is close: "falling light through floors" was about light shafts, not light as a floor.

### 2. Sunwise (epi dexia: keep the fire on your right)  ★ proven

**Hook.** As she passes a brazier on her right it catches fire; on her left it goes out. A burning brazier holds up the
stones around it.

**Rules.**
- Bronze braziers stand on rocks in the sea (`F` burning, `f` cold). Around each lie flat stones `o`. A stone stands at
  the surface while any brazier among its eight neighbours burns, and lies under the water while none does.
- A swipe moves her onto a slab or a standing stone.
- As she comes into a place, the brazier **directly on her right hand** lights and the one **directly on her left hand**
  goes out. One straight ahead, behind her or only diagonal to her is not touched.
- If the stone under her sinks, the sea takes her. As in idea 1, this counts as a fail or a refused swipe; the graph is
  the same either way.
- Win: step onto the ring.
- **Consequences:**
  - Going round a brazier clockwise as seen from above (sunwise) keeps it lit under her. Going the other way kills it
    under her.
  - Passing between two braziers lights the one on her right and kills the one on her left, like meshed gears turning
    opposite ways.

**The lesson: "keep it on your right"** (8 swipes, 1 way)
```
~ ~ o o o ~ ~
S . o F o . G        the upper way round (R R U R R D R R) keeps F on her right;
~ ~ o o o ~ ~        the lower way puts it out under her
```

**The proof: "the handover"** (15 swipes, 1 way, 100 states, 40 dead)
```
x:  0 1 2 3 4 5 6
y0: ~ ~ ~ o o o G
y1: ~ ~ ~ o F o ~      D (4,1) burning
y2: ~ o ~ o . o ~
y3: ~ o f . ~ ~ ~      C (2,3) cold
y4: ~ o F o ~ ~ ~      B (2,4) burning
y5: S . . . ~ ~ ~
solution: R U U D D R R U U U U U R R R
```
- The only way up runs through (3,4), and stepping there puts B on her left, so B dies. If only B holds that stone, she
  sinks.
- So first `R U U`: up C's west side with C on her right, which lights it.
- Then `D D`: back down. B dies now, but C holds the stones.
- Then `R R U U U U U R R R`: east, up past B and C, and round D sunwise (D on her right all the way) to the ring.

**Traps:**
- Straight up from the slabs: B dies under her.
- Round D's east side going north: D dies under her.

**Solver checks:**
- Without each brazier, there is no way.
- If C starts lit, the way is 11 swipes. Lighting C is the trick.

**The aha.** "It is not where you step but which way you pass." Then "light the next fire before you let the one under
you die".

**How it grows: the Beacons of Ione.** The script's lamp "lights the Beacons" (Φάροι). She carries Ione's lamp in her
**right** hand, which is why the right side kindles. The tiers of a round sanctuary:
1. Keep it on your right (the lesson).
2. A cold beacon, lit by passing it from the shore.
3. Two fires side by side: only one survives your passing.
4. The handover (the proof).
5. A ring of four beacons round the summit stair. The only way up is a spiral that keeps the right pairs burning.
- **What carries over:** the fires left burning on one terrace hold the stones of the stair up to the next. *How you
  leave* a floor decides what stands on the next one. The owner liked exactly this logic in the gears tower.
- **Combines with idea 1:** a burning brazier can be a lamp throwing light four ways, for a late floor.

**Story fit.**
- The heroine is half carved. Her right side is smooth, life's to carve, and kindles. Her left is Theron's carved half,
  cold, and quenches. This is the goddess's condition as a rule of movement.
- Greeks circled an altar keeping it on the right (ἐπὶ δεξιά), the lucky way, the way the sun goes.

**Risks.**
- Left and right relative to her heading on an isometric phone screen. Mitigations: the flame visible in her right hand;
  fires flaring and dying as she passes; each ring's stones glowing in its own fire's colour.
- Solutions contain purposeful "up and back" moves (`U U D D` above). They are the trick, but they can look like
  dithering, which the owner criticised in annealed boards.
- The rule is new. As far as I know no game uses the side you pass on as a switch; nothing rejected is close.
- Solver size is small (≤ 100 states).

### 3. He Looks Where She Looks

**Hook.** The Guardian (Theron, kept by the mirror) always turns to face the way she faces. He wants to see what she
sees.

**Rules.**
- After every step of hers he faces the way she just stepped.
- His gaze runs straight on over slabs and sea until a column or the mirror stops it.
- If she ends a move in his gaze, she goes back to the start (level 5).
- If his gaze reaches the goddess's mirror `X`, he sees himself and is kept, and the gate opens.

**Board** (she starts facing east; 9 swipes, 19 states, 2 dead, 4 ways of that length)
```
~ ~ . . ~ ~ ~ ~
X S . . . . G T        R U R L D R R R R
```
On the upper ledge she steps *west* (`L`): he looks west along the lower row. She is not in that row, so his gaze
reaches the mirror.
Stepping west on the lower row gets her seen.

**The aha.** "To make him look back, look back yourself, out of his sight." The corollary: in his row or column she can
only walk toward him.

**How it grows.**
- Two mirrors, one blocked by a Mourner.
- Corridors where every way out of his line faces away.
- With level 6's statues: what she looks at stands still, and he looks where she looks, so one glance sets both.

**Story fit.** Truth 10: the Guardian is redeemed only by letting her go. Here he finally looks at himself.

**Risks.**
- A level-5 variant, though the owner approved that character.
- It shares the "only toward" consequence with idea 1.
- Shallow alone.

### 4. The Casts (twin stones)

**Hook.** Every raised stone has its plaster cast somewhere else. When she steps off a stone, it sinks and its cast
rises.

**Rules.**
- Pairs share a letter. Upper case is raised, lower case is sunk.
- Stepping off a raised stone, whichever side she steps to, sinks it and raises its twin.

**Board** (10 swipes, 1 way, 23 states, 2 dead)
```
S A . b G
~ ~ . ~ ~         R R D D R L U U R R
~ a . B ~         step onto B and straight back: B sinks, and b rises on the upper strait
```

**The aha.** "Step on and back: you didn't cross, but the far stone rose." (P2)

**How it grows.**
- Pairs that chain, so crossing one strait raises the stone of the next.
- A pair inside one strait, which can then only be crossed one way at a time.
- A statue and its plaster cast that never stand together.
- At the summit, the last stone's cast is the one under her.

**Story fit.** Chapter II, the Hall of Casts, Bargaining: Theron's "I will make her again". The copy and the original
never stand together; "none was her".

**Risks.**
- Abstract switch-flipping.
- Both stones of a pair must be on screen and visibly paired.

### 5. The Keeping Mirror

**Hook.** The goddess's mirror keeps whatever it looks at exactly as it is.

**Rules.**
- A plate `a` raises bridge `A` while she stands on it.
- The mirror `K` turns a quarter at a swipe. It keeps the first raised bridge it sees, which then stays up with no one on
  its plate until the mirror looks away.
- She is an image, so the mirror sees through her.

**Board** (8 swipes, 1 way)
```
S . A A . G
~ a K ~ ~ ~        R D R U R R R R: stand on the plate, turn the mirror onto the raised bridge, walk off
```

**The aha.** "Look at it while it's up, and it stays up."

**How it grows** (with level 6's pieces):
- Keep a statue still.
- Keep a bridge up.
- A statue walking into the mirror's look releases the bridge behind it: a trap, or a key.
- Last: the mirror turned on the Guardian.

**Story fit.** Truth 8, word for word: "a mirror that keeps whatever it looks at". It kept Theron.

**Risks.**
- On its own it is a latch.
- It is deep only with moving pieces.
- It may read as close to the rejected stone gaze.

### 6. Charon's Obols (one purse for the whole structure)

**Hook.** One purse of coins for the whole tower. Each coin drops a stone into rough sea for good. Every floor can be
solved with fewer coins if solved cleverly (Corrypt's principle, P8).

**Rules.**
- On top of a base mechanic, here idea 1: a swipe into rough sea, while she has a coin, drops a stone there.
- The floors are solvable *together* only within the purse.

**Example, on "the Mourner's stone"** (solver-checked):
- A coin dropped at (2,1) turns the dead-end rock into a shortcut: `U R U`, then `U` (drops the coin), then
  `U U R`. That is 7 swipes and one coin.
- The coinless way is the 13-swipe mirror trick.
- If the tower's purse is one coin short, floor 1 must be done the clever way.

**The aha.** "What I spend here, I lack four floors up."

**Story fit.** The obol for Charon. Ione's soul cannot cross until she sees her face.

**Risks.**
- It can feel stingy.
- Dead ends that span floors need a per-floor reset.
- The solver adds the purse to the state: small.

### 7. The Chisel (carving down)

**Hook.** She carves. A swipe into a block two or more levels higher cuts one layer off it. She climbs or descends one
level at a time.

**Board** (heights; 8 swipes, 1 way)
```
0 3 3 3         R R (cut the first block 3→2→1) R (climb) R (cut the next 3→2) R (climb) D D R
~ ~ 3 ~
~ ~ 3 3=G
```

**Consequence.** A block can only be cut down to one level above where she stands. So *where she stands decides how deep
she cuts*: cut from up there, not from down here. A block cut too low from below never comes back.

**How it grows.**
- A block that must be a step for one climb and a wall for another.
- Workshops of rough blocks.
- The finale: the chisel laid down.

**Story fit.** The Chisel: Theron's tool, "the violence of defining another", and the only tool Ione ever touched, to
carve her name.

**Risks.**
- Near the rejected "she lifts the floor" (Void Stranger) and near digging games.
- Needs undo.

### 8. The Oracle's Floor (deduction)

**Hook.** The strait is in mist. A Greek numeral carved on each shore slab counts the still (walkable) places among its
eight neighbours.

**Board.** Unique by brute force over all 256 layouts.
```
mist                       truth (6 swipes: R R R D R R)
1 2 3 2 1 0                1 2 3 2 1 0
S ? ? ? ? 1                S o o o ~ 1
1 ? ? ? ? G                1 ~ ~ o o G
0 0 1 2 2 1                0 0 1 2 2 1          (S and G carry a 1 too)
```
The deduction runs: 0 at the top right ⇒ (4,1) is sea ⇒ the 1 beside it ⇒ (3,1) is still. Likewise along the bottom.

**The aha.** A logic chain (P6, as in Hexcells and Tametsi).

**How it grows.** Delphi's tiers of mist; the lamp later reveals one place per floor.

**Story fit.** Under the glass's mist, only the oracle knows where the true stones lie.

**Risks.**
- It is Minesweeper or Hexcells, another genre. The walking adds little, and the owner will not find it "out of the
  box".

### 9. The Kneeling Ones

**Hook.** The Mourners bow to the face Theron wanted. A statue kneels while she stands right before it, and stands
otherwise. She can step onto its head, and it rises with her.

**Board** (heights; `K` a statue facing down; 7 swipes)
```
0 0 K 2=G      D D R R U U R: come round to the statue's front, where it kneels,
0 ~ 0 ~        step on, and it stands and lifts her to the terrace;
0 0 0 ~        from the west side it stands too tall
```

**How it grows.** Statues as lifts between terraces; ones that face the sea, with no front to stand on; two facing
each other.

**Risks.**
- One trick deep.
- Close to the rejected hoists.
- Standing on a statue's head may look odd to the owner.

### 10. The Cymbal (sound lures the veiled)

**Hook.** The goddess's cymbal: stepping onto a bronze disc rings it. The sound runs out four ways like light, and every
veiled (blind) statue it reaches takes a step toward the sound.

**Board** (11 swipes, 2 ways)
```
S . . . .
~ ~ ~ ~ .         R R R R D D L R L D D: ring it twice, and the statue walks onto the plate
M . a c .         and the bridge rises under the disc
~ ~ ~ A ~
~ ~ ~ G ~
```

**Story fit.** The script's cymbal: "its sound travels from mirror to mirror like light".

**Risks.**
- Luring statues is close to "again stones you push" and to the rejected Faithful.
- It is Hitman GO's noise.

---

## 3. Ranking, with reasons

1. **Leander's Lamp.**
   - The strongest single aha: two plain rules imply "only toward the light" (P1).
   - Wrong-looking moves come for free: send the light away, turn it off to sink the statue (P2).
   - The Mourner is two things, obstacle and stone (P3).
   - It reuses known pieces, so the tower grows by consequences, not contraptions (P7).
   - It is beautiful (paths of still light on a misty sea) and never hides her.
   - Proven.
2. **Sunwise.**
   - The freshest rule: the direction she passes in, not the place.
   - Gear-like coupling between fires, which the owner liked in the gears.
   - A clean story reason (her two halves).
   - Proven.
   - Main risk: left and right on a phone.
3. **He Looks Where She Looks.**
   - A one-line twist on a character the owner already approved, with a strong story beat.
   - Shallower, and it shares #1's "only toward" consequence.
4. **The Casts.** Clean, remote cause and effect, a natural chapter (Bargaining), but abstract.
5. **The Keeping Mirror.** The best story fit of all, but a latch. Best used as a tool inside another level.
6. **Charon's Obols.** A structure-level principle that fits any base mechanic. Risk: it feels stingy.
7. **The Chisel.** Solid, but too near rejected floor-lifting.
8. **The Oracle's Floor.** Good logic, but a different genre.
9. **The Kneeling Ones.** One trick, near the rejected hoists.
10. **The Cymbal.** A lure, near the rejected Faithful and pushing.

---

## 4. Solver outputs (top 2)

`design/lamp_trial.py` (rules in its docstring; `--trace` prints every step). "Dead states" are reachable states from
which the ring can no longer be reached. "Without each thing": the board with that piece replaced by sea or a column,
or with that mirror fixed so it cannot be turned.
```
== toward the light
   ~ ~ ~ ~ G ~
   S . ~ ~ ~ <
   shortest 5 swipes: RRRRU   ways of that length: 1   states: 5   dead states: 0   drowning swipes: 0
   random swiper wins 99.5% of 4000 tries (120 swipes each)
   without each thing: <(5, 1):needed
== send it away
   ~ v ~ ~ ~ ~ ~
   ~ / ~ ~ ~ ~ \
   ~ . ~ ~ ~ ~ ~
   ~ S ~ ~ ~ ~ /
   ~ ~ ~ ~ ~ G ~
   shortest 8 swipes: UUDRRRRD   ways of that length: 1   states: 8   dead states: 0   drowning swipes: 0
   random swiper wins 86.9% of 4000 tries (120 swipes each)
   without each thing: v(1, 0):needed, /(1, 1):needed, turning (1, 1):needed, \(6, 1):needed, /(6, 3):needed
== the Mourner's stone
   > ~ ~ G
   . \ ~ ~
   . ^ . ~
   M ~ ~ <
   ~ S ~ ~
   shortest 13 swipes: ULUURDDRRUUUR   ways of that length: 1   states: 19   dead states: 4   drowning swipes: 1
   random swiper wins 1.7% of 4000 tries (120 swipes each)
   without each thing: >(0, 0):needed, \(1, 1):needed, turning (1, 1):needed, ^(1, 2):needed, M(0, 3):needed, <(3, 3):needed
== the strait
   ~ ~ ~ ~ M G
   ~ > ~ . ~ ~
   ~ ~ ~ / / ~
   . . . ~ ~ ~
   . ~ . \ ~ <
   ~ ~ S . ~ ~
   shortest 12 swipes: UURULUURDRUR   ways of that length: 1   states: 88   dead states: 40   drowning swipes: 6
   random swiper wins 0.4% of 4000 tries (120 swipes each)
   without each thing: M(4, 0):needed, >(1, 1):needed, /(3, 2):needed, turning (3, 2):needed, /(4, 2):needed, turning (4, 2):not needed (12), \(3, 4):needed, turning (3, 4):not needed (12), <(5, 4):needed
== the strait, two mirrors fixed
   (same board; the two mirrors that never need turning are set in the rock)
   shortest 12 swipes: UURULUURDRUR   ways of that length: 1   states: 32   dead states: 0   drowning swipes: 1
   random swiper wins 4.3% of 4000 tries (120 swipes each)
```
"The strait", step by step:
1. `U U R`: she steps into the Mourner's light path, upstream of it, and sinks it.
2. `U`: she turns the mirror above her. She is safe because her light comes from below.
3. `L U U R`: along the new westward row, into the eastward beam, onto a slab.
4. `D`: she turns the mirror back, so the beam runs up past the Mourner's stone.
5. `R U R`: into that light, onto the stone, to the ring.

Its 40 dead states come from turning the two mirrors that never need turning. Fixed in the rock, the board is gentler:
32 states, no dead ones.

`design/sunwise_trial.py`:
```
== keep it on your right
   ~ ~ o o o ~ ~
   S . o F o . G
   ~ ~ o o o ~ ~
   shortest 8 swipes: RRURRDRR   ways of that length: 1   states: 11   dead states: 0   falling swipes: 4
   random swiper wins 3.0% of 4000 tries (120 swipes each)
   each brazier changed: F(3, 1) gone:no way, F(3, 1) cold:no way
== the handover
   ~ ~ ~ o o o G
   ~ ~ ~ o F o ~
   ~ o ~ o . o ~
   ~ o f . ~ ~ ~
   ~ o F o ~ ~ ~
   S . . . ~ ~ ~
   shortest 15 swipes: RUUDDRRUUUUURRR   ways of that length: 1   states: 100   dead states: 40   falling swipes: 18
   random swiper wins 0.3% of 4000 tries (120 swipes each)
   each brazier changed: F(4, 1) gone:no way, F(4, 1) cold:no way, f(2, 3) gone:no way, f(2, 3) lit:11, F(2, 4) gone:no way, F(2, 4) cold:19
```

The other ideas' boards (`design/others.py`, BFS with the same output fields; the Oracle by `design/oracle_check.py`):
```
3 looks      {'L': 9,  'ways': 4, 'states': 19, 'dead': 2, 'path': 'RURLRDRRR'}
4 casts      {'L': 10, 'ways': 1, 'states': 23, 'dead': 2, 'path': 'RRDDRLUURR'}
5 keeping    {'L': 8,  'ways': 1, 'states': 15, 'dead': 0, 'path': 'RDRURRRR'}
6 chisel     {'L': 8,  'ways': 1, 'states': 10, 'dead': 0, 'path': 'RRRRRDDR'}
9 kneeling   {'L': 7,  'ways': 1, 'states': 8,  'dead': 0, 'path': 'DDRRUUR'}
10 cymbal    {'L': 11, 'ways': 2, 'states': 25, 'dead': 0, 'path': 'RRRRDDLRLDD'}
8 oracle     the strait's layout is the only one of 256 that matches the numerals; it joins S to G
obols        "the Mourner's stone" with a stone at (2,1): 6 swipes (URUUUR) + 1 to drop the coin
```

## 5. Notes for whoever builds the chosen one

- **The rules come from the solver.** Port each `move()` as it is, as was done with level 6.
  - In idea 1, the check that a sea cell is lit **before** the step is the whole mechanic. Do not compute light after
    the move.
  - In idea 2, only the brazier *orthogonally* beside her destination changes, by her heading. Stones read the 8
    neighbours.
- **The boards were found two ways.**
  - "The Mourner's stone", "the strait" and "the handover" came from annealing about templates, scoring
    one way, every piece needed, the key tricks used and dead states, then trimmed by hand.
  - The lessons were laid by hand.
  - As the gears tower found, a good floor of a great structure is best designed by hand around one idea and then
    proven. The search scripts are in `design/` (`search3.py`, `search_sun2.py`).
- Nothing in `/home/user/game` was changed and no paid API was called.
