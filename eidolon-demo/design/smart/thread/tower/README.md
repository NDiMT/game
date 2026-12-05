# Ο πύργος του μίτου (the tower of the thread), 5/12/2026

Ariadne's thread as one structure: a labyrinth tower of four floors rising back and up out of the sea, one thread from
the bronze pin at its foot through every floor and every stair to the golden heart at the summit, and the way out by
winding all of it back down to the pin. Page: `play_tower.html` (isometric, the eye following her, "Όλος ο πύργος" for
the whole structure; swipes and arrows, Πίσω / Από την αρχή / Λύση). Not published.

## Rules

The thread's rules are unchanged (see `../README.md`): a place a swipe; the thread stays on every place she leaves and
is a wall for her and the Minotaur; stepping back onto the place she came from winds it; thread on a plate holds the
plate's bridges up; a sinking bridge takes what stands on it and cuts thread lying on it. In the tower:
- A stair is one swipe up or down; the thread lies on the stairs too.
- A plate holds the bridges of its letter on any floor (this is the same rule, now reaching across floors).
- **The one rule added: the Minotaur lives on one floor and never takes a stair; he moves only while she is on his
  floor, and while she is elsewhere he waits where she left him.**
- The heart is at the summit; the gate is the pin itself, so she leaves by winding the whole thread back.

## The floors

The way (46 swipes): `LUUUUUUUUURDDDRRUUUULUU` up (floor 1: moves 1-3; the well: 4-8; floor 3 first crossing: 9-14, down to the landing; the landing: 15-17; floor 3 second crossing: 18-22; the heart: 23), then `DDRDDDDLLUUULDDDDDDDDDR` back down by the thread (the landing again: 29-32; plate a unwound: 36; the pin: 46).

| # | Floor | Idea |
|---|---|---|
| 1 | Το καρφί | Two ways round the pin to the stair: the straight one, and the one over plate **c**. Only the second holds bridge **C** two floors up. |
| 2 | Ο Μινώταυρος | His corridor runs beside her stair-well and he follows her row by row. Bridge **A** joins his corridor to the top of the well, and he can also reach its foot through a side passage. Walked up early, the well is safe; walked down late, with him shadowing her, he takes her at its foot. |
| 3 | Το διπλό πέρασμα | A floor crossed twice. First crossing: round plate **a**, not straight at it (straight at it strands her), and **down a stair back to floor 2**. Second crossing: from the other stair, over bridge **C** (held by floor 1) to plate **b**. |
| 4 | Η καρδιά | The heart, beyond bridge **B** (held by plate **b** on floor 3). |

**The run.** Round the pin over c, then up the well past the Minotaur, who shadows her and stays at the top of his
corridor. On floor 3 she goes round plate a, which raises bridge A on floor 2, and takes the back stair down to a landing
on floor 2. There he wakes, steps onto A and is penned by her thread at the top of the well. She climbs back to floor 3
by the other stair, over C to b, and up to the heart. **The way out:**
1. She winds everything back. Passing the landing again, she finds him still penned on A.
2. On floor 3 the thread comes off plate a, and A sinks on floor 2 with him on it.
3. She winds down a well he no longer guards and back to the pin.

**The links (more than two kinds, each needed):**
- **Weight across floors, three times:**
  - c on floor 1 holds C on floor 3 (up);
  - a on floor 3 holds A on floor 2 (down);
  - b on floor 3 holds B on floor 4 (up).
- **Back down:** a stair from floor 3 back down to floor 2. How she leaves floor 3 sets floor 2: it puts the Minotaur on A.
- **A state left behind:** the Minotaur waits, penned on A by thread laid on floor 2, while she is on floors 3 and 4. The summit's way out needs him there.
- **The thread itself, wound in reverse:** unwinding floor 3 kills him on floor 2 before she reaches his floor.

## Proof (`tower_trial.py`, `proofs.py`, `proofs.txt`)

- **Plan:** 46 swipes, exactly 1 shortest way. The only step taken straight back is at the heart, where she turns for home; no pacing.
- **States:** 724 reachable, 241 dead (no way out from them any more), 12 losing moves.
- **Random player:** 0 wins in 400 tries of 200 random swipes.
- **Every link cut leaves no way at all:**
  - plate c holds nothing;
  - plate a holds nothing;
  - plate b holds nothing;
  - any one of the five stairs removed (including the stair back down from floor 3 and the one up from the landing);
  - the thread no wall for the Minotaur.
- **Equal-distance rule:** with "equal, along y first" in place of "along x first", the way is the same and still unique, so no board leans on it.
- **Never hidden:** on every line the eye looks along, a higher floor is further back (checked over all cell pairs). Every stair rises toward a floor further back.

## Check (`mkcases.py` → `cases.json` → `check.js`)

- **Rules:** 7,001 move strings through the page's `window.__game.simulate`, compared with the solver: 0 mismatches. About 45% of them follow the solution for a while, then wander; 1,195 end with the thread 16 or more places long.
- **The solution:** played in the page, animated, it ends on the win card.
- **Animations:** 102 random strings played with the page's animations leave the page in the same state as the rules.
- **Page:** no horizontal scroll at 390 px; no page errors.

**Pictures:**
- `shot_whole.png`: the whole tower at its start, 390x844 at scale 2.
- `frame.png`: the stage alone, whole view, at move 15 (the Minotaur penned on A, she on the landing).
- `boards.jpg`: the way in ten whole-tower stills, Greek captions in FreeSerif.

## What is weak (honestly)

- **The way out is forced.** It is 23 swipes of pure winding, with no choice in it. The tension is in watching: the landing passed with him penned, then the drowning. Lots of swipes, few decisions.
- **Floors 1 and 4 are thin.** Floor 1 is a choice of side; floor 4 is a bridge and the heart. The thinking is on floors 2 and 3.
- **The Minotaur's floor rule is new.** It is easy to read ("he waits where you left him"), but it is one more rule.
- **The timing on floor 2 is tight.** His shadowing works because he starts two places above the top of the well, so he reaches the foot only on the way down.
- **The cut is not a tool here.** It is not even reachable: no bridge in this tower can sink under her thread. In a tower left by the thread, a cut is always a lost run.
- **The drawing is a preview.** Piers of ashlar under every place make tall walls. Floors 2 and 3 sit close in height, and the plates under the cord are small.

## Files

- `tower.json`: the tower and its way.
- `tower_trial.py`: the rules and the solver.
- `proofs.py` → `proofs.txt`.
- `build.py`: `page_tpl.html` → `play_tower.html`.
- `mkcases.py`, `check.js`.
- `stills.js` + `mksheet.py` → `boards.jpg`.
- `shot.js`: a single still.
- `scratch/`: the drafts the solver broke. In the first, the solver went straight to the heart and lured him on the way out by a step down and back. In the second, the two crossings of floor 3 touched, so the landing could be skipped. Separating them made the stair back down part of the only way.
