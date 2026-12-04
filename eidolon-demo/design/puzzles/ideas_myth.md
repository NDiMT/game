# Ideas: the rule is the story (myth angle)

Designer 5 of 5. Angle: each idea has one rule that *is* a myth's own logic, so the player understands it from the
story, and the "aha" is the myth's own twist. Read first: the brief, and the whole script
(`eidolon-world/dev/EIDOLON_SCRIPT.md`: the truths, the goddess's three answers, the laws of the world, the runes, the
objects, the Mourners).

Solvers and outputs: `/tmp/claude-0/-home-user-game/9db9e6f7-f322-58a8-a673-ecffb8a05976/scratchpad/agents/myth/`
(`veil_trial.py`, `graeae_trial.py`: the two proofs; `others_check.py`, `atalanta_check.py`: quick checks of the other
example boards; `random_play.py`; the `*_out.txt` files are their printed output).

Coordinates are (x, y): x to the right, y down. U D L R are swipes. "Start again" is what level 5 does when the
Guardian sees her.

## Summary, ranked

| # | Idea | One line | Why this rank |
|---|---|---|---|
| 1 | **Leucothea's Veil** | The veil that keeps her from drowning goes back into the sea behind her when she comes ashore, and drifts out until something stops it: she steers it by the way she lands. | One rule, a real reversal ("swim away from where you want it"), strong story (the veil, the sea that took Ione), and the veil is literally the thing carried from puzzle to puzzle. Proven: unique plans, traps, 0% for a random player. |
| 2 | **The Grey Sisters' Eye** | Three veiled sisters share one eye and hand it on after each of her steps; whoever holds it sees. Stand between two as it passes and it is yours, and the gate opens only to the eye. | The myth's own trick as the solution, and a counter-intuitive move (step into the look as it is handed on). Proven, unique. But it is a periodic look, close in feel to level 5's Guardian. |
| 3 | The Pool that Keeps | Still water keeps whoever stops at its edge looking into it (Narcissus, and the script's mirror that kept Theron). Pass pools sideways, then lead the veiled statues to look in for you. | The purest story law of all, readable at a glance; alone it is a directional maze. Its strength is with level 6's statues: untested. |
| 4 | The Seabed | "Marble needs no breath" (the Weight rune): she can sink anywhere and walk the seabed, where islands are walls and the open sea is floor; she climbs back only up what stands in the sea. | A whole second level under the first, from the script itself. Risk of a maze, and she must stay visible under water. |
| 5 | Lethe's Spring | Drink, and the world forgets everything since the start (sunk ways rise, gates shut); she alone keeps her place. | A clean "reset all but me" with a sting (it forgets your deeds too); a strong underworld frame. It can feel like an undo button. |
| 6 | The Clashing Rocks | The Symplegades clash on whatever enters the strait, then part slowly; make them clash on nothing, slip through as they part, and they stand open for ever. | The myth's trick (the dove) as the aha, but it is a rhythm gimmick on its own. |
| 7 | Atalanta's Race | A veiled runner twice her speed races her to the ring; Aphrodite's three golden apples, dropped where the runner has yet to run, each stop her a swipe. | A race is a new kind of goal here, but it leans on an inventory: contraption risk. |
| 8 | The Sirens' Song | On a Siren's line the song draws her over the water toward the rock; only a column beside the line ("the mast") holds her. | Forced movement is well known; the story tie is weak. Included for range. |

Considered and dropped: Penelope's unweaving (no clean grid rule came out of it); Ariadne's thread (rope that may not
cross: too close to the rejected ropes); Hermes' backward cattle tracks (needs a tracker: reads as a follower); Echo,
Medusa's reflection, Narcissus as a gaze (rejected families); Proteus' shapes and the Sphinx's gaits (only timing);
Theseus' ship (no aha); Theron's plaster cast (its natural form is "your trail becomes a bridge": rejected); Laelaps
and the fox (needs chasers); Arethusa's twin springs (a portal; kept as a growth of idea 1).

---

## 1. Leucothea's Veil

**Hook.** In the Odyssey (book 5) Ino-Leucothea, a mortal woman who leapt into the sea and became a sea goddess, gives
the drowning Odysseus her veil: "bind it under your breast and you cannot drown; when you touch land, throw it back
into the sea, and turn your face away." The veil goes back to the sea the way you came.

**Rules.**
- She walks on land. The sea does not bear her, except where the veil floats: she steps from land onto the veil and
  puts it on.
- Wearing the veil she swims: every sea cell is open to her (rock stops her).
- When she steps from the sea onto land, the veil goes back into the sea behind her: it drifts from the sea cell she
  left, straight back the way she came (opposite her last stroke), until the next cell is not water. It stops against
  rock, land or a statue standing in the water.
- An arch is a bridge: land to her (she walks over it, or comes ashore onto it), water to the veil (it drifts under).
  So the veil passes from one basin to the next only under an arch, and only as it drifts.
- Win: stand on the ring. Lose (dead end, not a fail): the veil comes to rest where she can never reach it again (or
  drifts out of the world).

**Board 1, "Face away" (teaching).** `'.'` land, `~` sea, `#` rock, `A` arch, `V` the veil, `S` start, `G` the ring.

```
   x 012345678
   0 #########
   1 #~~~#~~~#
   2 #~G~#~~~#      the ring on an islet in the north basin
   3 #~~~~~~~#
   4 #S..A...#      a mole; the arch at (4,4) joins the two basins under it
   5 #~~V~~~.#      the veil in the south basin
   6 #.......#      the south quay (joined to the mole by (7,5))
   7 #########
```
Solution (17 swipes): `RR D` (puts the veil on) `R D`: she comes ashore on the south quay **going south, her back to
the arch**: the veil drifts north from (4,5), under the arch, and stops against the rock at (4,2), at (4,3), just
beyond the arch. `RRR UU LLL` (round by land onto the bridge) `U` (from the bridge, step down onto the veil) `L U L`
(swim, come ashore on the ring).

**Board 2, "Two moles" (the proof board).**
```
   x 012345678
   0 #########
   1 #~G~~~~~#      the ring at (2,1), at the north basin's edge
   2 #~~~~~~~#
   3 #.A.A...#      north mole: arches at (2,3) and (4,3)
   4 #.~#~~~~#      a rock at (3,4)
   5 #.~~~~#~#      a rock at (6,5)
   6 #..AA...#      south mole: two arches side by side at (3,6), (4,6)
   7 #.~V~~~~#      the veil at (3,7), right under the first arch
   8 #.S.....#      the south quay
   9 #########
```
Solution (19 swipes, the only shortest): `R U D`: put the veil on and step straight back ashore, going south: it
drifts back north under the arch behind it and stops against the rock, at (3,5). `L L U U R R` (round by the west
causeway onto the bridge) `U` (onto the veil from the bridge) `L D`: come ashore on the south mole at (2,6) going
south: the veil drifts north under the north mole's arch (2,3) and stops at (2,2), under the ring. `L U U U R` (onto
the north bridge) `U U` (onto the veil, then ashore onto the ring).
The traps: the second arch (4,6) looks the same, but a veil sent through it drifts under *both* moles in one line and
out into the open north water at (4,1), where nothing reaches it (dead). Sending it north from the middle basin
through (4,3) does the same.

**Proof** (`myth/veil_trial.py`; a "plan node" is the land she can walk to and where the veil rests, so a plan counts
only the decisions, not the swim strokes):
```
== face away  (9x8)
   states 219, dead states 75 (reachable, cannot win any more)
   minimum swipes 17, shortest swipe sequences 2
   plans (a node = the land she can walk + where the veil rests): 13 reachable, 5 dead; fewest crossings 2, plans of that length 1
   plan nodes every win must pass: veil at (4, 3)
     land (4, 6) from (4, 5) going D -> veil rests (4, 3)
     land (2, 2) from (1, 2) going R -> the ring
   one shortest way: RRDRDRRRUULLLULUL
     lands (4, 6) going D: the veil drifts back to (4, 3)
     lands (2, 2) going L: the veil drifts back to (3, 2)

== two moles  (9x10)
   states 533, dead states 144 (reachable, cannot win any more)
   minimum swipes 19, shortest swipe sequences 1
   plans (a node = the land she can walk + where the veil rests): 21 reachable, 6 dead; fewest crossings 3, plans of that length 1
   plan nodes every win must pass: veil at (2, 2), veil at (3, 5)
     land (3, 8) from (3, 7) going D -> veil rests (3, 5)
     land (2, 6) from (2, 5) going D -> veil rests (2, 2)
     land (2, 1) from (1, 1) going R -> the ring
   one shortest way: RUDLLUURRULDLUUURUU
     lands (3, 8) going D: the veil drifts back to (3, 5)
     lands (2, 6) going D: the veil drifts back to (2, 2)
     lands (2, 1) going U: the veil drifts back to (2, 5)

$ python3 random_play.py   (a player swiping at random, 2000 tries of 100 swipes)
veil  face away: 0.3% of random tries of 100 swipes come through
veil  two moles: 0.0% of random tries of 100 swipes come through
```
Solvable; one plan of fewest crossings on each board (the swim strokes between landings may vary, the decisions do
not); every win must pass the forced veil positions; dead states exist and are honest (the veil lost in open water),
the kind a player sees coming once taught.

**The aha.** "It goes back the way I came, so to send it *there* I must swim *away* from there": turn your face away,
as Ino said.

**Growth into a great structure (3–6 puzzles).** The harbour sanctuary of the White Goddess: concentric moles and
arches round a temple islet (Delos' sacred harbour, Carthage's round port), the gate on the central islet. The veil is
the thing carried from puzzle to puzzle, basin to basin, one arch at a time.
1. Face away (one arch).
2. Two moles (a decoy arch, the long drift through two arches that loses it, boarding from the bridge).
3. Islets: land only with something right behind you, or the veil drifts off and leaves you stranded (the "parked"
   veil stays at your heel).
4. Theron's thousand statues stand half sunk in the harbour: the veil catches on them, so they are the stoppers that
   decide where it rests.
5. Arethusa's spring (the script's own law: only still water lets things pass between worlds): a still pool where the
   veil sinks and rises from its twin in another harbour.
6. The way out: the veil must go back out through every arch in the reverse order to reach the outer sea where the
   gate is.

**Story.** The veil is the game's central object: Theron veiled Ione so no one would see her face; she lifted it on
the still sea and the sea took her. Leucothea's veil is the one veil that keeps you *from* the sea, and it must be
given back without looking. Possible opening line (to be settled with the owner): "She lifted her veil, / and the sea
took her." The puzzle never asks her to look back.

**Risks.**
- Physics close to the rejected boats ("glide until they strike"). The difference: the veil is not a vehicle that
  moves under her; it moves only when she lets it go, and the decision is where and how she lands. The owner did say
  "the boat was a good direction".
- Inside one basin she can swim anywhere: the puzzle lives only in the landings. Good for a phone (few decisions),
  but a basin must never offer a landing that wins by accident.
- A lost veil is a dead end: show the drift line on the water as she comes ashore, and keep an undo.
- Cloth on water must read at phone size: a pale shimmering square, with foam where it stops.

---

## 2. The Grey Sisters' Eye

**Hook.** The Graeae, sisters of the Gorgons, grey from birth, share one eye and pass it from hand to hand. Perseus
took it in the moment it was passed, when none of them could see, and would not give it back until they told him the
way.

**Rules.**
- Three veiled sisters sit on their pedestals (they never move). There is one eye between them.
- The sister who holds the eye looks straight ahead along her line, over floor and water, until a column or a
  pedestal.
- After each of her steps, the holder hands the eye to the next sister (1 → 2 → 3 → 1), and that one looks. She is
  seen if, once her step is done, she stands on the giver's line or the receiver's line: start again.
- The eye flies straight from hand to hand (along a row, a column or a diagonal). If she stands between the two as it
  passes, it lands in her hand, and all three are blind.
- The ring lights only for the eye: she wins standing on the ring holding it.

**Board 1, "The hand-over" (teaching).** Sisters `1 2 3`; on the right, each one's line (a, b, c) and where the eye
passes (`*`).
```
   #########     #########
   #...S...#     #...S...#
   #.......#     #.......#
   #.1...2.#     #a1***2b#      1 looks left, 2 looks right, 3 looks down: the court is safe
   #...G...#     #..*G*..#
   #...3...#     #...3...#
   #.......#     #...c...#
   #########     #########
```
Solution (5 swipes): the hand-over row is two steps away, but she would arrive as 2 hands to 3. Wait a beat (`D U`),
then `D D`: she stands between 1 and 2 as 1 hands it on, and takes the eye; `D` onto the ring.

**Board 2, "The court" (the proof board).**
```
   #########     #########
   #.S~....#     #.S~....#
   #~......#     #~......#
   #.1...2.#     #.1***2.#      1 and 2 look at each other along their row; 3 looks down, away
   #...G...#     #..*G*..#      the ring in the middle of the three
   #..~3...#     #..~3...#
   #.......#     #...c...#
   #.......#     #...c...#
   #########     #########
```
Solution (13 swipes, the only shortest): `D RRRRR DD LL` (round the east, behind sister 2; at (5,4) she stands on the
2→3 diagonal, but on the wrong beat: the eye is going from 1 to 2) `L` (across the dark ring) `L` (onto the 3→1
diagonal just as 3 hands it to 1: the eye is hers) `R` (back onto the ring, which lights).
The row between 1 and 2 can never be used: they look along it as they pass the eye. Waiting for the 2→3 beat costs
two more swipes (15).

**Proof** (`myth/graeae_trial.py`):
```
== the hand-over  (9x8)
   facings: 1 looks L, 2 looks R, 3 looks D   (right: a/b/c each sister's line, * where the eye passes)
   states 144, dead states 0; minimum swipes 5, shortest swipe sequences 15
   the nearest place the eye passes is 2 steps away if no one looked
   shortest: DUDDD
   shortest: DDUDD
   shortest: DDDUD
   shortest: DDLRD
   shortest: DDRLD
   shortest: DLDRD
   takes the eye at (4, 3) as it passes from sister 1 to sister 2
   fewest swipes if the eye is taken only at ...  (3, 3): 9 swipes; (3, 4): 7 swipes; (4, 3): 5 swipes; (5, 3): 9 swipes; (5, 4): 9 swipes

== the court  (9x9)
   facings: 1 looks R, 2 looks L, 3 looks D   (right: a/b/c each sister's line, * where the eye passes)
   states 156, dead states 0; minimum swipes 13, shortest swipe sequences 1
   the nearest place the eye passes is 3 steps away if no one looked
   shortest: DRRRRRDDLLLLR
   takes the eye at (3, 4) as it passes from sister 3 to sister 1
   fewest swipes if the eye is taken only at ...  (3, 3): never; (3, 4): 13 swipes; (4, 3): never; (5, 3): never; (5, 4): 15 swipes

$ python3 random_play.py   (seen = start again)
eye   the hand-over: 66.6% of random tries of 100 swipes come through
eye   the court: 1.4% of random tries of 100 swipes come through
```
No dead states: the only failure is being seen, which sends her to the start (as level 5). The ring cannot be won
without taking the eye.

**The aha.** "I can't get past their eye, so I take it: the only moment no one sees is the moment it is handed on;
step into the place where it will pass, on its beat."

**Growth (3–6 puzzles).** The Court of the Grey Sisters: a hill sanctuary in three or four terraces, a trio on each.
1. The hand-over (wait a beat).
2. The court (the two who face each other can't be robbed; the diagonal on its beat).
3. The ransom: the gate of a terrace opens only when she gives the eye back (swipe into a sister); the round goes on
   from the one she chose, so she chooses who looks next.
4. They grope: holding the eye, she must never pass beside a sister, or she takes it back and looks.
5. Two trios with one eye between six, the hand-over crossing between terraces (the eye carried up).
6. The eye shows the true world (the script's Shard): holding it she sees ways that exist only in Ione's world.

**Story.** In EIDOLON: three Mourners Theron carved with one face between them; he could not make three right, so they
share one, and pass it round. It is the script's "prosopon" (face and mask, the role passed from hand to hand), and
the gate that opens only to one who sees ties to the Shard and to the dead who are known by their faces.

**Risks.** A look that changes on a beat is close in feel to level 5 (the Guardian turns a quarter each move). The
rule "the giver and the receiver both look after your step" must be drawn clearly (the eye in hand, the next sister's
hands raised, the eye flying). Rhythm puzzles on a grid have a parity trap: a 3-beat round on a two-colour grid is
fine (detours of 2 shift the beat), a 2-sister round would not be.

---

## 3. The Pool that Keeps

**Hook.** Narcissus looked into still water with longing and could not leave it. The script's own law: Aphrodite's
mirror "keeps whatever looks into it"; Theron looked into it with longing and it kept him (level 5's line); Ione saw
her face in the still sea and the sea took her.

**Rules.** She faces the way she last stepped (as in level 6). If a step ends with her beside still water and facing
it, the water keeps her: start again. She never steps into the pools. Everything else as usual.

**Board** (`o` a still pool; she starts facing down):
```
   #######
   #S.o.G#
   #.o...#
   #.....#
   #######
```
Solution (8): `D D R R R U U R`. The direct `R` from the start ends facing the pool at (3,1): kept. Going up the
middle, `U` onto (3,2) faces the pool at (3,1): kept. She must come at each pool's edge sideways or with her back to
it. (`others_check.py`: fewest 8, three shortest ways.)

**The aha.** First "never walk up to the water"; then, with level 6's veiled statues (they glide toward her behind
her back): **the pools keep them too**. Lead a statue so that its glide ends facing a pool, and it is kept there for
good, a stone where you need one.

**Growth.** The water garden of Narcissus (the script's north wing, "the Garden"): terraces of still basins.
(1) Pass the pools sideways. (2) Narrow walks where a cell can be entered only from one side. (3) Level 6's statues,
kept by the pools. (4) A stone dropped or water poured (the script's III.13) stirs a pool for one swipe, and she may
face it. (5) The Guardian (level 5) looks into a pool and is kept. (6) The last basin: she must look into it, the
game's ending in small.

**Story.** The rule is the story's central law, said in one line.

**Risks.** Facing must be obvious (she turns, her look drawn as level 6's). Alone it is a one-way maze; it needs the
statues or the Guardian to be clever. Close kin of "seen vs unseen" (level 6), but the agent here is the water.

---

## 4. The Seabed

**Hook.** The script's Weight rune: "marble needs no breath": she sinks and walks the bottom of the sea (chapter III,
the drowned court, where the Observer stands on the seabed looking up).

**Rules.** Two layers. She can step off any edge: she sinks to the seabed at that cell. On the seabed the open sea
is floor and every island is a wall (its rock base). She climbs back only up what stands in the sea (a column, a
statue, a raised stone): swipe into it from beside it and she is on its top. From a top she steps onto land or into
the sea again.

**Board** (`P`, `Q` columns standing in the sea; the land at x=5 is a reef):
```
   ##########
   #S.~~.~~.#
   #..~P.~QG#
   #..~~.~~.#
   ##########
```
Solution (8): `D R` then `R` (off the edge: she sinks to the seabed at (3,2)) `R` (climbs P) `R` (onto the reef) `R`
(sinks on the far side; the reef was a wall below) `R` (climbs Q) `R` (onto the ring). (`others_check.py`: fewest 8,
one way.)

**The aha.** "Where I can't walk above, I walk below; what is a road above is a wall below; I go down anywhere but up
only where something stands in the sea."

**Growth.** The Drowned Court, a sanctuary half under the sea. (1) Down and up a column. (2) A reef that is a wall
below. (3) Level 1's winch stones: raised, a stone is a step above and a wall below, so the winch trades one layer for
the other. (4) Level 2's cube pushed into the sea becomes a ladder. (5) Theron's drowned statues as ladders. (6) The
Observer: climb the colossus from the seabed to the gate.

**Story.** From the script itself (the rune, the drowned court, Ione's body kept by the deep).

**Risks.** She must stay visible under water: the sea must let the eye see her there (islands never hide her, since
she can't be under them). Two layers can read as a maze unless the winch or statues make them interact.

---

## 5. Lethe's Spring

**Hook.** The dead drink of Lethe and forget. At the oracle of Trophonius the seeker drank of Lethe, then of
Mnemosyne (Memory); the Orphic gold tablets warn: Lethe on the left by the white cypress, Memory on the right.

**Rules.** Cracked slabs sink when she steps off them. A bronze plate opens the gate for good. Stepping into Lethe's
spring, the world forgets everything since the start: every sunk slab rises, every gate shuts, everything goes back;
only she stays where she is.

**Board** (`=` cracked, `K` the plate, `L` the spring, `D` the gate):
```
   #########
   #S=====K#
   ####=##L#
   ####D####
   ####G####
   #########
```
Solution (14): `RRRRRR` (out over the causeway, which sinks behind her; the plate opens the gate; she is stranded)
`D` (Lethe: the causeway rises, and the gate shuts again: the world forgot her deed too) `U` (the plate again) `LLL DDD`.
Stepping down to the gate on the way out strands her before a shut gate (a dead end). (`others_check.py`: fewest 14.)

**The aha.** "Forgetting gives me back the way" and then "it forgets what I did as well: do again what must stay
done".

**Growth.** The road down to Hades. (1) Forget to come back. (2) It forgets your deeds. (3) Mnemosyne's spring: the
next thing you do is remembered through Lethe (one deed kept). (4) Level 6's statues forget where they were. (5) Both
springs in one room: drink in the right order (Trophonius).

**Story.** Ione's soul cannot cross to Hades without her face (the dead are known by their faces); Theron's guilt
(chapter IV): "I wish I could turn it back".

**Risks.** It can feel like an undo button; what reverts must be drawn (the slabs rising, the gate closing).

---

## 6. The Clashing Rocks

**Hook.** The Symplegades clashed on anything that passed between them. Jason sent a dove first: they clashed on its
tail feathers, and the Argo rowed through as they drew apart. Once a ship had passed unharmed they stood still for
ever.

**Rules.** The strait is two cells between two great rocks. If anything ends a swipe inside the strait while they
stand open, they clash at the end of the next swipe on whatever is inside (her: start again). Then they stay shut two
swipes, and part over two (passable, and deaf: they don't feel what enters). Once she has come out on the far side
unharmed, they stand open for ever.

**Board** (`X` the strait, a niche above (2,2)):
```
   #########
   ##.######
   #S.XX..G#
   #########
```
Solution (10): `R R` (into the strait: they begin to close) `L` (out: they clash on nothing) `U D` (wait out the two
shut swipes in the niche) `R R` (through while they part) `R` (out: they stand still for ever) `R R`. Straight
through, she is crushed. (`others_check.py`: fewest 10.)

**The aha.** "Make them clash on nothing, and go while they draw apart", the dove made by her own feint.

**Growth.** A strait sanctuary through a cliff: (1) the feint; (2) Aphrodite's doves (a dovecote: the dove flies
through and triggers them); (3) two pairs in a row, one feint giving the beat for the next; (4) level 6's statues as
the dove; (5) once passed they stand open, a way back for the later tiers.

**Story.** Weak: the Argonauts, not Theron; the tie is the goddess's doves.

**Risks.** A rhythm gimmick (Lara Croft GO traps); a two-swipe wait needs a niche (on a two-colour grid one swipe can't
be wasted).

---

## 7. Atalanta's Race

**Hook.** Atalanta, the fastest runner, raced her suitors; Hippomenes won with three golden apples Aphrodite gave
him, dropping them where she would run: she stopped for each.

**Rules.** A veiled runner runs her course two cells a swipe after each of hers; reaching the ring first, she shuts the
gate (start again). Swipe into Aphrodite's tree: she takes its three apples (once). Carrying apples, each course cell
she steps onto gets one. The runner, coming onto an apple, stops there and spends the next swipe picking it up. The
runner and she pass through each other (they never collide).

**Board** (`A` the runner, the course: right, down the east side, then west along the bottom to the ring `G`;
`T` the tree):
```
   ##########
   #######A.#
   ########.#
   ##S..T##.#
   ####.###.#
   #G.......#
   ##########
```
Solution (8): `R R R` (the third into the tree: three apples) `D D` (onto the course, an apple) `L L` (two more, all
ahead of the runner) `L` onto the ring. Without the tree there is no way. (`atalanta_check.py`: fewest 8, one way.)

**The aha.** "I can't outrun her, so I make her stop, and the apples are wasted anywhere she has already passed."

**Growth.** A stadium round the terraces of a hill sanctuary; two runners; a course that crosses plates (level 6).

**Story.** Aphrodite's gift; the runner could be the Mourner "who never leaves". Weak-to-medium.

**Risks.** An inventory and a race: the kind of contraption the owner dislikes; a runner two cells a swipe must read.

---

## 8. The Sirens' Song

**Hook.** The Sirens' song drew every sailor to their rocks; Odysseus had himself tied to the mast.

**Rules.** On a Siren's line over the water, the song bears her and draws her toward the Siren until a column beside
the line (a mast) holds her; drawn to the Siren's rock, she is lost (start again). Water off the line does not bear
her.

**Board** (`Y` the Siren, `|` a mast):
```
   #########
   ###.G####
   #S~~~~~Y#
   ####|####
   #########
```
Solution (2): `R` (drawn east past the islet's edge, held by the mast at (4,2)) `U` onto the ring. Without the mast
she is drawn onto the rock. (`others_check.py`.)

**The aha.** "The song is a road over the sea if you know where to hold on."

**Growth.** Crossing songs from several Sirens; masts as the only stops; songs that change as the Sirens turn.

**Story.** Weak (Odysseus); the wordless female voice of the music.

**Risks.** Conveyor belts are well known; it is mostly a hazard.

---

## Notes for whoever builds on these

- Ideas 1, 3 and 4 share one world: the veil, the pools that keep, the seabed. A harbour level can teach the veil,
  and a later garden the pools, without contradiction (the veil floats on the sea; the pools are still basins).
- The two proofs are small; both solvers are plain BFS with full state, so larger boards (a whole harbour of 4–5
  basins) stay tiny for the veil (her cell, the veil's cell). An annealer over arches and rocks, scored by "one plan of
  fewest crossings, every crossing forced, decoy arches that lose the veil", found the "two moles" family quickly
  (`veil_search3.py`); good boards were then chosen by hand.
- Not done: playable pages, paintings (the brief forbids paid APIs), and the growth steps above (untested).
