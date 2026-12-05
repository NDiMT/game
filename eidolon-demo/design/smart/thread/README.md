# Ο μίτος της Αριάδνης (Ariadne's thread), 5/12/2026

Family: one line laid as you go (The Witness's lines, Snakebird, rope and path puzzles).
Page: `play_thread.html` (isometric, swipes and arrow keys, Πίσω / Από την αρχή / Λύση). Not published.

## The rules (as on the page)

- **Κίνηση:** σύρε διαγώνια, όπως τρέχουν οι δρόμοι (ή τα βελάκια: πάνω ↗, δεξιά ↘, κάτω ↙, αριστερά ↖). Ένα σύρσιμο, ένα βήμα.
- **Ο μίτος:** είναι δεμένος στο μπρούντζινο καρφί της αρχής σου και μένει απλωμένος σε κάθε πλάκα που αφήνεις. Δεν πατάς πάνω του, εκτός από την πλάκα απ' όπου μόλις ήρθες: εκεί τον τυλίγεις πίσω (κι αυτό είναι μια κίνηση).
- **Ο Μινώταυρος:** μετά από κάθε κίνησή σου κάνει δύο βήματα προς εσένα, το καθένα πρώτα προς τη μεριά που απέχει περισσότερο (αν απέχει ίσα, πρώτα ↘↖), αλλιώς προς την άλλη. Ποτέ πάνω σε μίτο, νερό ή κολόνα. Αν πατήσει εκεί που στέκεσαι, σε παίρνει.
- **Πλάκες και γέφυρες:** μια πλάκα κρατά ψηλά τις γέφυρες του χρώματός της όσο κάτι είναι πάνω της: εσύ, ο Μινώταυρος ή ο μίτος. Γέφυρα που βουλιάζει παίρνει ό,τι στέκεται πάνω της· τον μίτο τον κόβει, και πέρα από το κόψιμο δεν τυλίγεται πια.
- **Σκοπός:** ο λευκός κύκλος. Όπου υπάρχει η χρυσή καρδιά του λαβυρίνθου, πρώτα στην καρδιά και μετά πίσω στο καρφί.
- **Το κόλπο:** ο ίδιος μίτος είναι ταυτόχρονα ο τοίχος σου, ο φράχτης του Μινώταυρου και το βάρος στις πλάκες· όταν τον τυλίγεις, τα παίρνεις πίσω και τα τρία μαζί.

In English, with the decisions the rules imply:
- Her thread is the path from the pin to her. Every place she has left carries it. A step onto thread is refused,
  except onto the place she just came from, which winds that last stretch up. Winding is a swipe: the Minotaur moves.
- One swipe: she moves (or winds); bridges whose plates are no longer held sink at once (before he moves); if she has
  reached the gate, she wins; then the Minotaur takes his two steps, one at a time, the bridges settling after each.
- A plate is held by her, by the Minotaur, or by thread lying on it (live or cut loose). Plates and bridges of one
  letter share a colour (blue a/A, violet b/B).
- A bridge that sinks takes whoever stands on it: her (start again, or Πίσω), the Minotaur (gone for good). Thread on a
  sinking bridge is cut there: the stretch from the pin to the cut stays where it lies for good (still a wall, still a
  weight), and she can no longer wind back past the cut. With the gate at the pin, a cut thread is a lost board.
- A swipe into the Minotaur is refused. He never steps onto thread, water or a column; he may stand on a plate (and
  hold its bridge) or a bridge.
- The heart (H): where a board has one, the gate is the pin itself, shut until she has stood in the heart. She can
  only stand on the pin again by winding the whole thread back (Theseus). Landing on the gate wins before he moves.

## The boards (all hand-chosen; each proven by `thread_trial.py`)

Rows: `o` slab, `~` sea, `#` column, `S` start and pin, `G` gate ring, `H` heart, `M` Minotaur, `a`/`b` plates,
`A`/`B` bridges. Board up (y-1) is ↗ on the screen.

| # | Name | Rows | Swipes | Shortest ways | States | Dead | Random wins /400 |
|---|---|---|---|---|---|---|---|
| 1 | Ο μίτος | `~~G~~ ~~A~~ oooo~ o~~a~ Sooo~` | 8 | 1 | 20 | 0 | 149 |
| 2 | Ο κύκλος | `oooo o~~o S~~o o~~o oooo ~M~G` | 10 | 1 | 13 | 2 | 7 |
| 3 | Τρία σε ένα | `Moo~ ooSo ~aoo ~o~~ ~oA~ ~~G~` | 8 | 1 | 11 | 3 | 3 |
| 4 | Το τύλιγμα | `GoM~ ~~A~ ~~oo ~~aS` | 12 | 1 | 15 | 1 | 63 |
| 5 | Ο ταύρος στην πλάκα | `ooHoM A~o~o obSaB` | 14 | 1 | 29 | 12 | 5 |
| 6 | Ο λαβύρινθος | `ooH~~ o~o~~ o#aoo o~o~o MAo~o o~o~~ oSo~~` | 22 | 1 | 86 | 3 | 0 |

States: every state reachable (her live thread, the cut stretch, the Minotaur, the heart). Dead: states from which the
gate can no longer be reached (most mistakes here are not slow dead ends but an immediate catch: a lost move). Random
wins: a player swiping at random, 200 swipes a try, a try ending at a win or a loss.

What each rule does for each board (`proofs.py`, `proofs.txt`): with the thread no wall for him, boards 2-6 have no
solution at all; with no weight in the thread, boards 1, 3, 4 and 6 have none; with no weight in the Minotaur, board 5
has none. Without the Minotaur the shortest way is shorter on boards 2-6, and that way, played with him, is caught or
stuck. No board leans on the tie rule: each solved with "equal, along ↙↗ first" has the same unique way (`tie.py`).

1. **Ο μίτος** (no Minotaur). The plate holds the bridge only while something lies on it, so walk *through* the plate
   and on. The near way (up the left to the bridge, then to the plate) ends on a dead-end plate: going back winds the
   thread off it and the bridge sinks. Way: RRRUULUU.
2. **Ο κύκλος** (no plate). He guards the gate and moves twice as fast; the short way down the left runs into him. Go
   the long way round the ring: he follows up the left behind you and your own trail stops him there; by the time he
   runs round the bottom you are at the gate. *You cannot outrun him, but he cannot cross your line.* UURRRDDDDD.
3. **Τρία σε ένα.** The plate lies one step below his room. The direct way (down, then onto the plate) puts you beside
   him. Go round, arrive on the plate just as he arrives above it, and leave it downward: the same stretch of thread
   holds the bridge up, shuts his only way down, and still leaves you the way to the bridge. RDLLDDRD.
4. **Το τύλιγμα.** He stands between you and the gate. Lay the corner so that you reach the plate *last*: the bridge
   rises, he steps onto it and is held there by your thread on the corner. Wind back one step off the plate: the
   bridge sinks with him. Then lay the corner the other way round (plate first) and cross. *Undoing is a weapon.*
   ULD U RD LUUULL.
5. **Ο ταύρος στην πλάκα** (heart; gate at the pin). The heart is two steps up a straight stem, and the stem is death.
   The way round needs the left bridge, whose plate sits beside your pin where you cannot both hold it and be gone.
   Call him down (a step onto the plate and back), then step onto the left plate: the far bridge rises, he walks over it
   onto the plate by your pin, and your pin's thread pens him there. *He becomes your weight*, holding the bridge you cross,
   in and out. If he ever leaves it while your thread lies over the bridge, the thread is cut and the pin is lost.
   RL L LUURR LLDDRR.
6. **Ο λαβύρινθος** (heart; gate at the pin; the hard one). He shadows you row by row along his corridor, and the top
   passage gives him a second way into the heart: straight up the stem, he meets you there. Walk up over the plate
   (his bridge rises behind you), go out into the hook to pull him down to the bridge's row: he steps onto the bridge
   and your thread on the stem pens him there. Wind back, go to the heart, and on the way out, unwinding the plate
   sinks the bridge with him. Theseus slays the Minotaur on his way out, by following the thread. The same stretch of
   thread holds the bridge under him, fences him on it, and leaves her way to the heart. RUUUU RRDD UULL UU DDDDDDL.

How they were found: 1 and 4 laid by hand; 2 from an enumeration of ring layouts (keeping only boards that do not lean
on the tie rule); 3, 5 and 6 from searches over small labyrinths (random walks, or placements on hand-drawn
labyrinth skeletons) filtered for a unique way and for needing the thread's wall, its weight, or his weight; then cut
down by hand: every cell removed that changed nothing was removed (board 6 keeps the bottom of his corridor, which adds
danger; board 5 drops a ring above it that only added noise). Each board kept has one idea, named above.

## The check (`check.js`, cases from `mkcases.py`)

- 12,006 move strings through the page's `window.__game.simulate` against the solver's state after the same moves:
  1,501 for each of the 6 boards (random strings and strings wandering off the solution) and 750 on each of 4 small
  rule boards that reach what the shown boards rarely do (a cut thread, a fall, a drowning), run through the page's
  `simulateRows`: **0 mismatches**. (The cut is reached on board 5 too: 15 of its strings end with a cut thread.)
- Each of the 6 solutions played in the page, animated: each ends on the win card.
- 88 random strings played in the page with its animations: the page's state equals the rules' after each, 0 apart.
- No page errors; at 390 px no horizontal scroll.
- Screenshots (390x844, scale 2): `shot_thread.png` (board 6 halfway: the Minotaur penned on the bridge),
  `shot_whole.png` (board 6 at its start, for a painting). `boards.png`: every board at its start and at its idea.

## Files

`thread_trial.py` (the rules and the solver), `boards_src.json` → `build.py` → `boards.json` + `play_thread.html`
(from `page_tpl.html`), `mkcases.py` → `cases.json` → `check.js`, `proofs.py` → `proofs.txt`, `tie.py`, `sheet.js` +
`mksheet.py` → `boards.png`, `shot.js` (one still). The searches: `gen*.py`, `ringsearch.py`, `findcut.py`, their
output in `search/`.

## What is weak (honestly)

- Boards 1-4 are small lessons (8-12 swipes). A random player wins board 1 149/400 and board 4 63/400.
- Board 6 has only 3 dead states of 86: nearly every mistake is an immediate catch, so the "Δεν βγαίνει πια" banner
  seldom shows; Πίσω carries the learning. Board 5 has many (12 of 29).
- The way back on boards 5 and 6 is winding, one swipe a place (6 and 7 swipes). On board 6 the return holds the
  climax (the drowning); on board 5 it is a formality once he is penned.
- The Minotaur's two greedy steps are exact but not shown ahead: the page animates each step and lights the thread
  where it stops him, but a player has to learn his rule by watching. A faint "where he will step" marker may help.
- The cut is defined, drawn (a frayed end, the loose stretch darker) and reachable on board 5, but no solution uses it;
  it is a danger, not yet a tool.
- Boards 3, 5 and 6 came out of searches. Their ideas are clean and named, but their shapes are the search's, pruned,
  not drawn as architecture.

## How it grows into a whole game

- **One labyrinth per map, one thread for all of it.** The pin at the labyrinth's door; rooms (puzzles) in a row
  toward the heart, and the thread runs through all of them, so what you laid in the first room is still a wall and a
  weight in the fourth, and winding back to fix the fourth undoes the first. The way out is the last puzzle of every
  map (the myth's shape), with the Minotaur loose behind the receding thread.
- **New pieces that act on the line, one a map:** a second pin to tie off (the stretch behind it stays forever, a
  deliberate cut); a bronze blade on a slab that cuts the thread as you pass; a clew of fixed length (N places);
  rings the thread must pass through (a needle's eye) to open a door; the thread drawn taut between two pins as a rope
  across the water; columns the thread wraps round; the sixth level's statues (behind her back), which the thread
  fences as it fences him; plates that need two weights.
- **The story:** Chapter VI of the script is "Ο Γυάλινος Λαβύρινθος". The Minotaur is a fine shape for the Guardian
  in it (a man made a beast by what he would not let go), the thread is the one line she lays herself, and coming
  back out by it is "letting go": winding up what held him.
- **Next:** build board 6 (or 5 and 6 as two rooms of one labyrinth) in the game: the cord as a spline mesh lying on
  the slabs, wound back into a clew in her hand; the Minotaur a dark bronze statue (a Tripo model, with the owner's OK).
