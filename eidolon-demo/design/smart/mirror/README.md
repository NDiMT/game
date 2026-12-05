# Ο καθρέφτης στον καθρέφτη (The mirror in the mirror)

Family: worlds inside worlds (recursion). Playable preview: `play_mirror.html` (five boards, isometric, swipes and
arrow keys, Πίσω / Από την αρχή / Λύση). Solver: `mirror_trial.py` (boards in `boards.py`). Not published.

## The rules (as on the page)

- **Κίνηση:** one swipe, one step.
- **Οι καθρέφτες:** every world is inside a round bronze hand-mirror, and so is the island (its mirror is Ν). Swipe
  into a mirror from the step in front of it: you go into its world, at its threshold, with whatever you hold.
- **Το κατώφλι:** step out over a world's threshold and you come out on the front step of that world's mirror,
  wherever it stands now. If you hold it yourself, the threshold leads nowhere.
- **Στα χέρια:** swipe into a mirror from behind or from the side: you take it (one at a time). With a mirror in your
  hands, swipe into an empty stand from any side: you set it there.
- **Σκοπός:** the white ring.
- **Το κόλπο:** the threshold does not take you back where you came from; it takes you to where the world's mirror
  stands now, and a mirror can stand anywhere, even inside its own world.

The paradox needs no rule of its own. It follows from the threshold rule: a mirror set inside its own world joins
its threshold to its own stand, both inside that world.

## Why the island has a mirror too (the rule that makes it work)

If only the small worlds had mirrors, the worlds would always form a tree rooted at the island. While she holds a
mirror, its world and everything inside it is cut off, so she can never be inside a world while its mirror moves. Then
every threshold brings her back exactly where she went in, and the worlds are only pockets, with nothing to solve.
Giving the island its own mirror (Ν, the goddess's mirror: in the script the temple is drawn into the glass, and the
mist is the mirror's surface seen from inside) allows loops. The island can stand inside α while α stands on the
island. From that one fact come all the ahas:

- going down leads home: inside α you enter Ν and come out at the island's threshold, somewhere else;
- going up leads wherever the mirror now stands;
- you can carry your own island;
- you can arrive inside the world you are holding.

In the solver's terms each mirror is a two-way door between a fixed end (its world's threshold) and a movable end (the
front step of the stand it is on), and she can carry one movable end at a time. You cannot walk through a door you are
carrying.

**Gestures (swipe only, no tap):** a stand's face looks one way (the bronze crescent on the step in front of it). From
the front you go in, from behind or from the side you take, and from anywhere you set on an empty stand. "Set it from
behind, come out of its face" is how a mirror carries you across water.

## The boards (each proven by `mirror_trial.py`; `proofs.txt`)

Each board's idea is checked: with its named move forbidden, no way wins (`needs` in `boards.py`).

| # | Board | Its idea in one line | Shortest | Shortest ways | States | Dead | Random wins (200 swipes) |
|---|---|---|---|---|---|---|---|
| 1 | Το νησί μέσα στον καθρέφτη | Inside the small mirror stands the mirror of your own island: enter it and you come out at the island's threshold, across the water. | 5 | 1 | 5 | 0 | 390/400 (a lesson) |
| 2 | Βγες από το νησί | The island's threshold leads into α (which holds Ν); α's threshold leads wherever α now stands: set α from behind on the stand in the strait. | 11 | 1 | 22 | 0 | 28/400 |
| 3 | Το νησί στα χέρια σου | You hold your own island (its threshold is shut). Set it inside α, and stepping out of the island brings you into α's closed side. | 14 | 1 | 15 | 0 | 96/400 |
| 4 | Το νησί μέσα στο νησί | Take Ν out of α and set it on the island itself: step out of the island and you come out on the island, across the strait. | 11 | 1 | 25 | 0 | 55/400 |
| 5 | Μέσα σε ό,τι κρατάς | (Starts where 4 ends, the island inside itself.) Put Ν into α, take α, step out of the island: you are inside the world you hold. Set α inside itself, and its threshold leads to its own stand, on the ring's side. | 21 | 1 | 59 | 0 | 2/400 (35/4000) |

Solutions (U = ↗, R = ↘, D = ↙, L = ↖): 1 `RRRRL`, 2 `URDRRLLLLLR`, 3 `RRURDRULLLLLLR`, 4 `URRLLRLLLLR`,
5 `RDLUURRRRLLLRRRDRULLR`.

**The finale's reasoning** (its two lures are the ideas of boards 3 and 4):

- The ring lies behind the stand X in α, so she must come out of X's face. Whatever stands on X, she must step out of
  its world.
- Lure (board 3): set the island Ν on X. That fails: the island's threshold is on the far side C, and the only way to
  C was Ν's own door.
- So α itself must stand on X, which means she must be inside α while holding α. Since Ν is inside α, stepping out
  of the island brings her into α, even with α in her hands.
- So Ν goes on the other stand, Y, which can only be faced: it locks there for good. Its door still takes her to the
  island's threshold on C. On C she takes α from behind, steps out of the island into α, sets α on X and steps out of α.

## The check

`check.js` (Playwright) runs `cases.json`: 6,067 cases from `mirror_trial.py cases` (6,000 random move strings across
the five boards, plus every prefix of every solution). Each goes through the page's `window.__game.simulate` and is
compared with the solver's signature: **0 mismatches**. Each board's solution was then played through the page's own
Λύση button to the win card: **5 of 5 win** in exactly the proven number of moves, with no page errors
(`check_output.txt`).

## Files

- `mirror_trial.py`: the rules, BFS proof, necessity check, random player, cases. `boards.py`: the boards.
- `play_mirror.html`: the page, built by `build.py` from `page_tpl.html` and the solver's `boards.json`.
- `check.js`, `cases.json`, `check_output.txt`: the check. `proofs.txt`: the solver's output.
- `shot_mirror.png`: the last board 12 of 21 moves in, holding α on the island's far side, the island's threshold
  showing α. `shot_whole.png`: the last board at its start (390x844 at 2x). `shot_win.png`: its win card.
- `boards.png`: each board at its start and at the moment its idea pays off. `shots_sheet.png`: the three shots
  side by side.
- `shots.js`, `sheet.js`, `mksheet.py`, `frames.js`, `shot.js`: the picture scripts. `dbg.py`: lists all shortest
  ways. `try5.py`: the two finale variants compared (holding Ν at the start with a front-only lure stand: 17 swipes,
  7/400. Kept: starting with the island inside itself, 21 swipes, 2/400).

## On the page

- The world she is in is drawn large, inside a bronze-rimmed frame (the inside of its mirror), with its name and where
  its own mirror stands.
- Each mirror on a stand floats over it as a bronze disc showing its world in miniature, with a pulsing mark where you
  would arrive. The miniatures nest two deep, so the island inside α shows a tiny island with her on it.
- The threshold is a bronze sill with a round frame over it, showing the world it leads to and where in it, or dark
  with an ✕ when you hold its mirror.
- Entering, the small world grows out of its disc to fill the frame. Leaving, it shrinks into its mirror wherever that
  stands, into itself if the mirror is inside its own world. Taking and setting fly the disc between stand and hands.
- A line under the board says what just happened ("Βγήκες από το Νησί. Ο καθρέφτης του στέκεται στον κόσμο α ...").
  A row of chips says where each world is (μέσα στο Νησί / στα χέρια σου / μέσα στον εαυτό του).
- The win card gives the board's idea in Greek.

## What is weak (honest)

- **Small worlds and miniatures:** on a 390 px phone a mirror's disc is about 30 px, so its miniature is a hint of
  shape, not a readable map. Understanding rests on the letters (Ν, α), the arrival mark, the nesting chips and the
  narrated line. In 3D each mirror would show a live view of its world, and that needs testing on a phone (a
  SubViewport per mirror; the canvas-texture limits noted for the film apply).
- **Only two worlds per board.** The nesting is always "the island and α, each inside the other or itself". It is
  clean, but it does not yet show chains of three or more worlds.
- **Boards 1 to 4 are short** (5 to 14 swipes) and a random player wins them 7 to 25% of the time (board 1: 97%).
  They are lessons, each with one idea, but none is hard.
- **Only the finale is hard:** 2 in 400, 35 in 4,000. It is close to 0, not 0.
- **No dead states anywhere:** every mistake can be walked back. A mirror set on a stand you can only face locks
  there for good, but no board makes that a trap. That is kind, but it gives less tension.
- **One device recurs:** "set it from behind, come out of its face" carries boards 2 to 5. It is the core, but a
  player may feel boards 2 and 3 are cousins.
- **The front/back gesture is a fourth thing to learn.** Taking needs a side or a back you can reach, so the designer
  must give every movable mirror such a side, and a fixed one none.

## What I would do next to make it a whole game

1. **One great structure per level:** a sanctuary whose side chapels are hand-mirrors on stands. Each puzzle opens the
   way to the next, and the mirrors carry over from one to the next, so the island you left inside α in puzzle 2
   is still there in puzzle 3.
2. **Grow the worlds one idea at a time:**
   - a third world, for chains (stepping out of the island lands you in α, then β, then back on the island);
   - two doors and one hand (carry α through β because you cannot carry a door through itself);
   - mutual nesting without the island (α inside β inside α, where the way home is lost unless Ν is inside one);
   - worlds split into parts that only a mirror inside them can join;
   - stands you can only face, used as one-way commitments (locks that make order matter, and real dead states).
3. **Bring back what is already in the game, only where needed:** a plate held by a mirror on its stand, so a world
   stood somewhere also holds a bridge; level 4's glass, whose image is a world you could enter; the Guardian, who
   frosts when he looks into a mirror that holds his own world.
4. **The story:** this is the script's truth 9 played. The temple is inside the goddess's mirror, and the mist is its
   glass seen from inside. The chapter "Κατώφλι" (you enter the great mirrors) and the Shard (a piece of the mirror
   that shows the true world) fit it directly. Possible line: "He stole the goddess's mirror. / It held the temple, /
   and the temple held it."
