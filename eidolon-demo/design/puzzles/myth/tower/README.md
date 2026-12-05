# The sanctuary of Leucothea (the veil as a whole tower)

Leucothea's veil (Odyssey 5) as one structure: the White Goddess's sanctuary, four tiers of still basins climbing a
hill out of the sea, with moles, arches, a spout and Arethusa's twin springs between them. It is one board, one state
space and one proof.

Files:
- `tower_trial.py`: the solver and the proof.
- `play_tower.html`: the playable page.
- `check_tower.js`: the page checked against the solver.
- `shot_tower_whole.png`, `shot_tower_moment.png`: phone screenshots.
- `proof_out.txt`, `check_out.txt`: printed results.

## The rules

**One basin (the veil's own rules):**
- She walks on land. The water bears her only where the veil floats. She steps onto it from land and puts it on, then
  swims anywhere in her tier's water.
- When she steps ashore, the veil goes back into the water behind her. It drifts straight back, opposite her last
  stroke, until the next place is not water.
- An arch is a bridge to her and water to the veil.

**What crosses between tiers:**
- **A spout:** an opening in a basin's front wall. A veil that drifts into it falls with the water into the pool at
  its foot on the tier below. It only goes down.
- **Arethusa's springs:** two still pools, one water, marked in a shared colour. A veil that drifts into a spring, or is
  let go in one, sinks and rises in its twin on another tier. This is the script's own law: only still water lets
  things pass between worlds.
- **Stairs:** one swipe up, one down. The veil never goes up a stair.

**Goal:** the ring on the summit.

## The structure, tier by tier

The tiers zigzag up the hill. Every higher tier stands further back along every line the eye looks along, so nothing
ever hides her; the solver asserts this.

1. **The harbour** (sea level). She starts on the front quay with the veil in the harbour. The back quay holds the stair
   up, and it can only be reached by swimming. The lesson: land with your back to the spring P, so the veil drifts
   into it and rises on tier 2.
   - The obvious crossing, the shortest swim to the back quay, leaves the veil in the harbour, so tier 2 can never be
     crossed: a dead state.
   - Behind a wall at the back left is the spring-house: a small pool at the spout's foot, holding the spring Q. It can
     only be reached by the stair down from tier 2.
2. **The fall.** She takes the veil where it rose (P's twin) and crosses the basin to the long mole. She must land
   with her back to the spout, so the veil falls back down to tier 1's spring-house.
   - The obvious landing (the shortest crossing) sends it into P's twin and back to the harbour. The two other
     landings leave it where she can't reach it. All three are dead.
   - Then she goes back down the long mole and its stair to the spring-house.
3. **The spring-house (tier 1 again).** She puts on the veil where it fell and steps ashore with her back to the spring
   Q. The veil sinks and rises on tier 3. She climbs back up through tier 2 to tier 3.
4. **The arch** (tier 3). The spring R that leads to the summit lies in a pool sealed behind a mole. Only the veil can
   pass under the mole's arch. She lands on the quay with her back to the arch, so the veil drifts under it into R
   and rises at the summit.
   - Walking straight to the stair without the veil is the obvious move. It is not a dead end, but the summit cannot
     be crossed without the veil, so she has to come back.
   - Letting the veil go in its own spring sends it back down to the spring-house.
5. **The summit, the bridge.** The ring stands on a rock in a pool beyond a mole with a bridge-arch. She sends the veil
   under the bridge (turning her back to it), walks over the bridge herself, steps down onto the veil and lands on the
   ring.
   - Letting it go in R's twin sends it down into the sealed pool on tier 3, a dead state.

Where the tiers combine:
- Tier 1's landing feeds tier 2 (spring P).
- Tier 2's landing feeds tier 1 (the spout), and tier 1 then feeds tier 3 (spring Q).
- Tier 3 feeds the summit (spring R).

She has to send the veil down in order to climb, and go down after it once.

## The proof

From `python3 tower_trial.py`; full output in `proof_out.txt`.

**The way through:**
- 47 swipes, `LURRURUULUUULLLULDDDDRLUUULDLLLDLLLULURUULLDDLL`.
- There are 8 shortest swipe sequences. They differ only in equal swim strokes; the decisions are the same.

**The plan** (a plan node is the land she can reach plus where the veil rests):
- 27 plan nodes, 12 of them dead.
- The fewest landings is 6, and only one plan has that many:
  1. Harbour: back to P, so the veil goes to tier 2.
  2. Fall: back to the spout, so the veil goes to the spring-house.
  3. Spring-house: back to Q, so the veil goes to tier 3.
  4. Arch: back to the arch, so the veil goes under it into R and up to the summit.
  5. Summit: back to the bridge, so the veil goes under it to the ring's pool.
  6. The ring.

**The state space:** 551 states, 207 of them dead.

**Every link is needed.** With each one cut, there is no way through:
- the spring P;
- the spout;
- the spring Q;
- the spring R.

**The obvious local move is wrong on tiers 1 and 2.** On each, the fewest swipes from arriving on the tier to the stair
the way leaves by end in a dead state:

| Tier | Obvious move | Swipes |
|---|---|---|
| 1 | `LURRUUU` | 7 |
| 2 | `ULLLLD` | 6 |

**A random player** gets through 0.0% of 1,000 tries of 200 swipes.

## The page

`play_tower.html` is drawn isometric.
- **Camera:** the eye follows her. During a cross-tier effect it follows the veil, then comes back to her.
- **"Όλο το ιερό"** shows the whole sanctuary.
- **Spout:** the veil slides down the channel, over the lion's head and down with the water.
- **Spring:** the veil sinks with ripples, a light in the springs' colour arcs up the hill to the twin, and the veil
  rises there.
- **What changed where:** a short line under the board and a toast on it, e.g. "Το πέπλο πέφτει από τον κρουνό στη
  λεκάνη από κάτω, στον 1ο όροφο."
- **Dead end:** the ring dims and the board says "Δεν βγαίνει πια — Πίσω".
- **The rest:** Greek rules and "Το κόλπο:", Πίσω, Από την αρχή and Λύση.

## The check

From `node check_tower.js`; output in `check_out.txt`.
- **States:** 6,000 random move strings went through the page's `simulate` and through the solver. 0 mismatches.
- **Mix of strings:** 3,000 were purely random and 3,000 were a piece of the way plus a random tail. 132 of them win.
- **Dead ends:** the page and the solver agree on every dead end; 1,056 strings end in one. 0 disagreements.
- **The way:** it wins through `simulate`, and through the Λύση button it reaches the win card in 47 moves.
- **Page errors:** none.
