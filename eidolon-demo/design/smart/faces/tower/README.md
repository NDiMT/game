# The tower of faces (5/12/2026)

The owner, after the four families: "I want big, whole structures with floors that combine with each other." Faces
becomes one tower of four floors, one puzzle each, played together. The rules are the boards' own (`faces_trial.py`),
over floors:

- **Carrying a face.** Her face goes with her up and down the stairs. Statues never take a stair.
- **The Faithful.** It steps toward Ione's face only while that face is on its own floor. Elsewhere it waits where it
  stands.
- **Shafts.** A bronze shaft carries the Gorgon's gaze to another floor: a line falling into one mouth comes out of the
  other.
- **Plates.** A plate holds up the bridge of its letter on any floor.

## The tower (`tower_h.py`, `TOWER`; engine `tools/go/faces_tower.py`)

1. **The Gorgon.** Her gaze crosses the walk. Faceless, she is only marble and passes.
2. **The Faithful.** The gaze of a Gorgon on floor 3, set on a pedestal in the water and looking into a shaft, falls
   through the shaft onto floor 2, along the row with the plate. The Faithful sleeps below that row. It wakes only when
   Ione's face comes to its floor.
3. **Ione.** She takes Ione's face. But the summit's bridge is sunk, and its plate is on floor 2.
   - She goes back down with Ione's face. The Faithful wakes and comes for her.
   - She walks to the far end of the top row, so that it comes up onto the plate, inside the gaze. It turns to stone
     there, for good, and the stone holds the bridge.
   - If she lingers at the near end, it comes up at the wrong place and turns to stone there: no way on.
4. **The gate.** The bridge is up, and she passes wearing Ione's face.

## Proof

| | |
|---|---|
| Swipes | 44 |
| Plans | 1 (2 shortest ways, differing only in a route on floor 3) |
| States | 1,141 (744 dead) |
| Random player | 0 of 400 |

Cutting any link leaves no way at all: the shaft, the plate holding a bridge on another floor, or carrying a face on
the stairs.

**Why the gaze falls from the start.** In the first design the player gave the Gorgon's face to the statue at the
shaft. The solver then found a 90-swipe second plan. She lures the Faithful onto the plate, leaves it asleep there,
comes back faceless and takes its face, so it stays on the plate as plain marble. With the gaze falling from the start,
anything that steps on the plate turns to stone at once, and only a stone can hold it.

## The page

- `play_tower.html`, built by `build_tower.py tower_h TOWER proof_H.json` from `head.html` and `body.js`.
- It is the Metis tower engine's drawing with the faces' masks. The eye follows her, and "Όλος ο πύργος" shows the
  whole tower.
- The gaze is drawn floor by floor through the shaft. A line under the picture says what changed on which floor.

**Check.** `mkcheck_tower.py` + `check_tower.js` ran 6,500 move strings against the solver (every prefix of the way,
and random strings from points along it), with 0 mismatches. The solution plays to the gate, with no horizontal scroll
at 390 px.

**Pictures.** `frame.png` and `paint/` (the image model's painting of the whole tower, its prompt).

## What is weak

- Floors 1, 3 and 4 are mostly passage. The thinking is on floor 2 and in the round trip.
- The Gorgon's face is never worn here. The boards' best idea (when she takes a face she looks at whoever takes hers)
  is not in the tower.
