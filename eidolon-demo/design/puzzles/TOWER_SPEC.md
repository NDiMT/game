# From a puzzle to a whole tower (the owner, 4/12)

The owner played the ten and said: "I'd like them as whole towers and great structures, and the floors to be played
in combination with each other." So: your idea becomes ONE great structure, a tower (or a sanctuary in tiers), whose
floors are not separate puzzles but one puzzle, each floor's state mattering to the others.

## What the tower must be
- **One structure, one board, one solver**: 4 to 6 floors (tiers) stacked, joined by stairs. The whole tower is one
  state space and one proof. 30 to 60 swipes for the whole, one way (unique shortest solution, or one plan if your idea
  counts plans), no padding walks, no action repeated twice running except where the idea needs it.
- **The floors play in combination** (the point of the request). Your mechanism must cross floors in its own natural
  way (examples: a note that runs up a bronze stair to the floor above; a beam a mirror sends up to the next floor; a
  stone whose second home is on another floor; a veil that drifts down a spout into the basin below; a slab that sinks
  on one floor and rises on another). Then:
  - what she does on one floor changes at least one other floor, visibly;
  - she must go back down at least once (or use an upper floor to fix a lower one), and the order of the floors' moves
    matters;
  - prove it: the solver shows there is NO way if the links between floors are cut (each link needed), and at least
    one place where the obvious local solution of a floor is wrong because of another floor.
- **Laid by hand around one idea per floor**, the first floor teaching, each next floor adding one consequence, the
  summit combining them. (Lesson from the gears and cistern towers: annealed floors read as noise; search may help
  fill a hand-laid skeleton, then prune and check it reads clean.)
- **The player is never hidden**: the eye looks down the board's diagonal; on every line the eye looks along, floors
  only get lower toward the eye, so every higher floor stands further back (e.g. each floor 3 places back along the
  eye's line, as in the vertical cistern tower). Stairs at a floor's sides or back. Anything that could still come
  between her and the eye fades.
- **Greek, monumental**: think of it as a real ancient structure (a sanctuary in tiers, a lighthouse, a quarry rising
  to a temple, a harbour of moles climbing a hill), not a stack of boxes.

## The playable page (as before, plus a whole tower)
- Read and copy: `/home/user/game/eidolon-demo/design/level7/gears/tower/play.html` (a whole tower: the eye follows
  her, a button shows the whole tower) and `/home/user/game/eidolon-demo/design/level7/cistern/play.html` (floors
  stacked straight up, identical stairs drawn readably). Keep your own page's look for your idea's things.
- Isometric; swipes and arrows as before; Πίσω, Από την αρχή, Λύση; Greek rules and "Το κόλπο:"; the line under the
  board with the floor she is on, "Λύση σε N κινήσεις" and the moves made; dead state dims the ring.
- **Every cross-floor effect is shown as it happens**: if an action on floor 2 changes floor 4, animate it travelling
  there (a ripple up the stair, a beam climbing, a stone flying up) and, if the eye is following her, pull back briefly
  or flash a small marker so the player sees the far floor change. A short line under the board says what changed
  where ("Ο ήχος ανέβηκε στον 3ο όροφο").
- `window.__game = { simulate(movesString) }` (one board) returning the state signature; check ≥ 5,000 random move
  strings against your Python solver, 0 mismatches; the solution plays to the win through Λύση.
- Two phone screenshots (390x844, scale 2): `shot_tower_whole.png` (the whole-tower view, partway through) and
  `shot_tower_moment.png` (a cross-floor effect as it happens).
- Write `<your subfolder>/tower/` : the solver `tower_trial.py` (prints the proof: swipes, ways, states, dead states,
  each link cut → no way, a random player's rate), `play_tower.html`, the check, the screenshots, and a short
  `README.md` (the structure, floor by floor, what crosses between floors, the proof numbers).
- Do not publish; do not touch /home/user/game.

Reply when done: the page path, the screenshots, the proof numbers, and in two or three sentences the tower's arc
(what each floor teaches and where the floors combine).
