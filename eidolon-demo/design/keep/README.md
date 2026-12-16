# The mirror that keeps (16/12/2026)

The owner, after the scope question: "can you think of unique puzzles and gameplay that are ours?" Three rules drawn
from the script were put to him, each searched for on the web first. Of these he said "yes, make it" to the first.

## The rule, from the story

The goddess's mirror "keeps whatever it looks at" (the script's eighth truth). That is how Theron became the Guardian:
he looked into it with longing, and it kept him. Nothing in these boards is pushed: the mirrors move things.

- **The look.** A mirror stands on its own place and looks one way. Its look runs over slabs and sea and stops at the
  first thing it meets: a column, another mirror, a statue or her.
- **Turning.** She swipes into a mirror to turn it, and it looks the way she pushed it. So she is never in its new
  look, and a mirror on a rock in the sea can be turned only from inside.
- **Keeping.** An empty mirror keeps whatever comes into its look:
  - she walks into it;
  - it is turned onto a statue;
  - a thing is set down in its look;
  - what stood behind something is uncovered.

  The kept thing leaves the board and shows in the mirror's disc. What was already in its look when the move began
  does not "come in". So a mirror never takes back what it has just set down, as long as that thing stays where it is.
- **Setting down.** A full mirror, when it is turned, sets what it keeps down as far as it now sees: on the farthest
  free slab before whatever stops its look.
  - If its look stops at an empty mirror, it gives the thing to that mirror.
  - If there is no place, it keeps it.
- **Kept.** While she is kept, she is the mirror's image. Her swipe turns the mirror that way and sets her down as far
  as it sees, or passes her into the empty mirror its look stops at.
- **Plates.** Plates hold the bridges of their letter up while she or a statue stands on one.

The nearest known game is Viewfinder, where a photograph captures part of the world and lays it down elsewhere. That
one is first-person and plays with perspective. A web search found no game where a mirror keeps what it sees and
gives it back as far as it sees.

## The boards

Each board below has one shortest way. The engine is `tools/go/keep_trial.py`, which proves the boards, and the
boards are laid by hand.

| # | Board | Swipes | What it teaches |
|---|---|---|---|
| 1 | Η ματιά (the look) | 5 | Walk into its look; it keeps you. Swipe where you want to come out. |
| 2 | Το άγαλμα (the statue) | 12 | Turn it onto the statue, then toward the plate. It sets the statue down as far as it sees. |
| 3 | Γέμισέ τον (fill it) | 13 | A statue set down in the rock mirror's look is kept by it. A full mirror keeps nothing more, so the way under it is safe. |
| 4 | Καθρέφτης σε καθρέφτη (mirror to mirror) | 8 | A look that ends at an empty mirror gives what it holds to it. |
| 5 | Ό,τι αφήνεις πίσω (what you leave behind) | 9 | It sets you down before the statue that blocks the way. Step aside: the statue, uncovered, is kept. |
| 6 | Ως εκεί που βλέπει (as far as it sees) | 14 | Set a statue where her flight must stop, then cross by two mirrors. |
| 7 | Ο φύλακας (the guard) | 17 | Turn the guard away from inside (it can be turned only by its image), then bring the statue onto the plate under its old look. |
| 8 | Η πύλη που κοιτάζει (the gate that watches) | 27 | See below. |

How hard they are, measured by a player who swipes at random (150 swipes a try, 400 tries): boards 1 to 7 are won 13 to
173 times, board 8 none.

**Board 8 needs every lesson before it.** It was found by annealing (`anneal_k.py` in the scratchpad's way; it
rewards the kinds of mechanism used on the one way) and pruned of everything that changed nothing.

1. A mirror on a rock beside the gate watches it. Whatever lands on the gate comes into its look and is kept, her too.
2. So the statue must fill it first. Steps 1 to 4 fill it:
   1. Be kept by the right mirror and come out below it, so it looks away from the way.
   2. Turn the left mirror away before standing in front of it, then turn it onto the statue.
   3. Pass the statue from the left mirror to the right one.
   4. Throw the statue onto the gate, where the watcher takes it.
3. Then be kept by the left mirror, pass into the right one, and fly onto the gate.

It takes 27 swipes. The way is unique and 84 of its 737 states are dead.

A ninth board, "Από μέσα" (`aim`, 10 swipes: leave the rock mirror into your own, and it looks at that one), is
kept in the solver but not on the page.

## The page

- `play.html` is built by `build.py` from `page_tpl.html`. The build takes each board's way from the solver.
- The page draws the boards isometric. Each mirror's look is a band of light: bright while the mirror is empty, faint
  while it is full. What a mirror keeps shows in its disc. Things fly into and out of the discs.
- A line under the picture says what happened.

**Check.** `mkcheck.py` and `check.js` compare the page's rules with the solver's: every prefix of each way, and random
move strings from points along it. Run them as:

```
python3 -I design/keep/mkcheck.py <cases.json> 1000
node design/keep/check.js design/keep/play.html <cases.json>
```

**Sheet.** `sheet.py` lays the boards' starts (shots of the page) into `boards.jpg`.
