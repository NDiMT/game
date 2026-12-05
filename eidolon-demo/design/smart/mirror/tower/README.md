# Ο πύργος του καθρέφτη (The tower of the mirror)

The mirror-in-the-mirror game as one whole structure: four terraces stepping back and up out of the sea. The tower is
itself a world inside its own bronze mirror, Ν (the goddess's mirror; in the script the temple is drawn into the glass).
Its threshold is the sea-door on the quay. The small worlds α and β are inside their own mirrors. Playable:
`play_tower.html` (isometric; swipes or arrow keys; Πίσω / Από την αρχή / Λύση; "Όλος ο πύργος" shows the whole
structure, otherwise the eye follows her). Solver: `tower_trial.py`. Not published.

## Rules (as on the page)

- **Κίνηση:** one swipe, one step.
- **Οι καθρέφτες:** swipe into a mirror from the step in front of it: you go into its world, at its threshold, with
  whatever you hold.
- **Το κατώφλι:** step out over a threshold and you come out on the front step of that world's mirror, wherever it
  stands now. The tower's threshold is the sea-door. If you hold that world's mirror, the threshold leads nowhere.
- **Στα χέρια:** swipe into a mirror from behind or from the side and you take it (one at a time). With a mirror in
  your hands, swipe into an empty stand from any side: you set it there.
- **Τα στηθαία (no new rule, only placement):** a stand on a terrace's lip is reached from the terrace below too,
  from behind it. With walls at both its sides, from above you can only go through it; its mirror is taken only from
  below.
- **Τα πηγάδια (the one small rule added):** a well drops you to the quay beside the sea-door. Nothing goes back up.
  Without it there is no way back to the sea-door, and so no second climb.
- **Το κόλπο:** the sea-door opens wherever the tower's mirror stands, or the world that holds it. What you leave on a
  ledge decides where you come out next time.

## Why the structure works this way

Every world has exactly one threshold, and every world's mirror stands in exactly one place. So at any moment there
is exactly one link between two places of the tower: the sea-door and the front step of the box holding the tower's
mirror. (A "box" is the mirror of a world that holds the tower's mirror, here α or β.) The step-out runs through the
worlds that hold the mirror. You cannot carry the door you are using, so:
- the tower's mirror never crosses a gap in your hands;
- it rides up inside a box that you set on a ledge from below;
- above, you take it out of the box as you pass through.

## The floors, one idea each (39 swipes, one plan)

1. **The quay (Η αποβάθρα): the door goes where the tower's mirror is.** The tower's mirror stands inside α, and α
   stands on the ledge of the first terrace. Step out of the sea-door: you are inside α. Step out of α: you are on the
   first terrace (moves 1 to 6).
2. **The first terrace: from above, only through.** Take α from beside its ledge and set it on the ledge of the
   second terrace from below. That ledge has walls at both sides, so from above it can only be gone through. Drop down
   the well and step out of the sea-door again. This time, passing through α, take the tower's mirror out of it; you
   come out on the second terrace holding it (moves 7 to 18).
   - The obvious local move is to set the tower's mirror on that ledge itself. That fails because of the floor above:
     up there you could only go through it, never take it.
3. **The second terrace: a second box.** Carry the tower's mirror into β (its stand is right here), take β, and set it
   from below on the summit's one-way ledge. The obvious move, the tower's mirror itself on that ledge, fails for the
   same reason (moves 19 to 25).
4. **The summit (Η κορυφή): the tower inside itself.** Down the well and out of the sea-door once more: through β,
   where you take the tower's mirror again, you come out on the summit holding it (moves 26 to 34). Set it on the
   sanctum's stand: the tower now stands inside itself (move 35). Down the well, out of the sea-door, and you are in
   the sanctum at the top (moves 36 to 39).

**Going back down:** she drops to the quay three times. Each climb starts at the sea-door, and where it leads depends
on what she left on the ledge of the floor she just quit: how she leaves one floor sets the next.

## The links between floors (each cut proven fatal by the solver)

| Link | Kind | Cut → |
|---|---|---|
| The sea-door: stepping out of the tower | a door that leads to wherever its mirror's box stands (state left behind) | no way |
| The ledges: reaching a stand on the lip above from the terrace below | something set on one floor, used on another | no way |
| The wells: down to the sea-door | a one-way drop | no way |
| Carrying through: going through a mirror holding a mirror | the tower carried up, floor to floor | no way |
| The tower's mirror inside a small world (α, β) | nesting | no way |
| The tower's mirror on the tower itself | the summit's state | no way |

## Proof numbers (`proof.txt`)

- **The way:** shortest 39 swipes, exactly 1 shortest way.
- **States:** 545 reachable, 302 of them dead. Every move into a dead state is a drop down a well: dropping too early,
  or holding the wrong mirror, leaves the sea-door unable to reach the floor she needs. Dead states dim the ring on
  the page and say "Δεν βγαίνει πια — Πίσω".
- **Link cuts:** each of the six cuts above leaves no way at all.
- **Random player (200 swipes):** 0 of 400, and 0 of 4,000.

## The check (`check.js`, `check_output.txt`)

- **Cases:** 8,440 move strings through the page's `window.__game.simulate`, against the solver's signatures, with
  **0 mismatches**. Of these, 6,000 are random strings from the start, and 2,400 follow the solution to each of its
  points and then go random. 171 of them end in a win; their final states lie in all three worlds.
- **The solution:** played through the Λύση button, it reaches the win card in 39 moves.
- **Phone:** the page is 390 px wide at 390 px, with no page errors.

## Pictures

- `shot_whole.png`: the whole tower at its start (390x844 at 2x).
- `frame.png`: the stage alone, whole view, at move 25. β (holding the tower's mirror) is on the summit's ledge, α on
  the second terrace's ledge, and the door's bronze thread runs from the sea-door to the summit. For the painting.
- `boards.jpg`: the way in eight whole-tower stills with Greek captions (FreeSerif).

## On the page

- **Mirrors:** each mirror floats over its stand as a bronze disc showing its world, marked with its colour and
  letter (Ν gold, α rose, β blue). In the whole view they are plain discs with their letters.
- **Thresholds:** drawn as bronze arches, never as discs. Through the arch you see the world it leads into, with a
  ring on the step where you would arrive. It is dark, with an ✕, when you hold its mirror.
- **The door's thread:** a dashed bronze line runs from the sea-door to wherever it leads on the tower. When a ledge
  changes it, the eye pulls back to the whole tower, the thread pulses, and a line under the picture says which floor
  the door now opens on.
- **Moving between worlds:** entering, the small world grows out of its disc. Leaving, it shrinks into its mirror,
  wherever that stands.
- **Wells:** a well shows her drop to the quay.
- **The state line:** chips say where each mirror stands and where the sea-door leads.

## What is weak (honest)

- **One link at a time.** The mechanic allows only one cross-floor link at any moment: the sea-door to the box. So
  every climb starts at the quay, and the rhythm "set on a ledge, drop down the well, step out of the sea-door" comes
  three times. It escalates (a box; a box through a one-way ledge; a second box; no box), but a player may feel the
  repetition.
- **A new rule.** The wells were needed: without a way back to the sea-door there is no second climb.
- **Two floors share an idea.** The second terrace (a second box) builds on the first's (only through, from above)
  rather than bringing a new one.
- **The paradox is not here.** The paradox of the boards' finale (carrying a world into itself) is not in the tower.
  Its summit is the tower inside itself, the boards' fourth idea. I could not make the β-inside-β trick necessary
  without making the tower unreadable.
- **Small terraces.** The floors are 2 to 3 rows, with pools in their corners; the tower reads as one stepped
  structure, but its floors are compact rather than grand.
- **Small worlds on the phone.** Inside α and β the view switches to a tiny world, and in the follow view the discs'
  miniatures are only hints. Reading relies on the letters, the arches, the thread and the chips.

## Files

- `tower_trial.py`: the rules, the proof, the link cuts, the random player, the cases.
- `tower_tpl.html` → `play_tower.html` via `build.py`.
- `check.js`, `cases.json`, `check_output.txt`: the check.
- `proof.txt`: the solver's output.
- `pictures.js`, `mkboards.py`: the pictures. `shot.js`, `frames.js`: review shots.
