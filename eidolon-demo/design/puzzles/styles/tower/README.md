# The Mourners' Way (the Veils as one sanctuary)

A sanctuary of four terraces climbing out of the sea, like Lindos or Praeneste. Each terrace is a pool of stepping
stones between two marble quays, with a grand stair at each end of every terrace. Each terrace is 7 places wide and
3 deep, set 3 places further back and one storey higher than the one below. The whole climbs away from the eye, so
she is never hidden.

## Rules
1. **One swipe, one place.** A stair is one swipe: up from its foot (↗) or back down (↙).
2. **Sinking.** The stone she leaves sinks. Quays, her start and the ring never do.
3. **Falls (link).** A sunk stone is carried down the cascade and rises at the same place on the terrace below, if
   open water lies there. Otherwise it is lost; from the shore it goes to the sea.
4. **Passing.** On every arrival, the one Mourner beside her answers:
   - with her hands empty, she lifts a veiled Mourner's veil;
   - holding a veil, she lays it on a bare Mourner.
   She carries at most one veil.
5. **Carries (link).** The veil goes with her up and down the stairs.
6. **Shared (link).** A Mourner on a terrace's front edge also answers whoever passes below her, on the back row of
   the terrace under it.
7. **Goal.** Theron's choice turned over: every Mourner he veiled stands bare, and every one he left bare is veiled.
   Then the ring on the summit opens.

## Floor by floor (play order)
- **The shore: three in a row.** Bare, veiled, bare, beside the start.
  - Walked from the start, the first one is passed with empty hands and stays bare for good. That is the obvious
    local walk, and it is dead after two swipes.
  - She must climb first, bring a veil down from terrace 2, and walk the shore from the other side: lay, lift, lay.
- **Terrace 2: a veil for below.** Its front-row stones lift a veil, which she carries down the right-hand stair.
- **Terrace 3: the stones fall.**
  - Its back row of stones, once walked, falls into terrace 2's back row, which is open water at first.
  - Terrace 3's Mourner stands on its front edge with only water around her on her own terrace. She can be answered
    only from that new back row below.
  - So it goes: down the right-hand stair, along terrace 2's back row from the right (she passes terrace 2's Mourner,
    already bare, with empty hands), and the veil comes down from above.
  - From the left, she would lay it straight back on terrace 2's Mourner.
- **The summit: the ring.** She carries the edge Mourner's veil up two terraces, lays it from the one stone beside
  the last bare Mourner, and the ring opens.

## What crosses between terraces
- **Veils, down:** terrace 2 to the shore.
- **Veils, up:** terrace 3 to the summit, via terrace 2.
- **Stones:** terrace 3's walk builds terrace 2's walk.
- **Sight:** terrace 3's edge Mourner is answered from terrace 2.

She goes back down twice. Five stones fall.

## Proof
Solver: `tower_trial.py`; its output is in `proof.txt`.
- **49 swipes**, exactly **one shortest way**: `UUURRRRRRDDDLLLLLLUUUUUUUURRRRRRDDDLLLLLLUUUUURLU`.
- **States:** 11,036, of which 10,841 (98%) are dead.
- **Each link needed:** cut falls, carries or shared, and there is no way at all.
- **Obvious local walk wrong:** walking the shore from the start (`RR`) is dead because of terrace 2.
- **Random player:** 1.4% of 4,000 tries get through (400 swipes each).

## Page
`play_tower.html`: isometric, the eye following her, an "Όλο το ιερό" button for the whole sanctuary.
- Every cross-terrace effect is drawn as it happens:
  - a falling stone with a streak of water, a ring of light where it rises, and the eye drawn toward it;
  - the veil flying between an edge Mourner and her hands below;
  - the ring lighting.
- A line under the board says what changed where, and the gauge shows every Mourner's state.

**Check** (`check_tower.js` against `tower_cases.py` → `check_tower.json`):
- 6,000 random move strings: 0 state mismatches, 0 dead-flag mismatches (2,131 of them end dead, 111 win).
- The solution plays to the win through Λύση.
- No horizontal scroll at 390 px, no console errors.

**Screenshots** (`final_shots.js`): `shot_tower_whole.png` (the whole sanctuary after 38 moves, the edge Mourner's
veil just taken from below) and `shot_tower_moment.png` (a stone falling from terrace 3 to terrace 2).

Design notes: a skeleton search (`tower_search*.py`) was tried and dropped. The tower was laid by hand and checked
with `design.py` / `checkfwd.py` / `cont.py`.
