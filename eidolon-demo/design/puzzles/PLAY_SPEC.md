# Playable preview spec (the owner plays these on his phone)

The owner chooses ideas by playing them ("make them as previews I can play"). Turn your idea into ONE self-contained
playable HTML page, the same kind as the existing previews. Read these first and copy their look and controls:
- `/home/user/game/eidolon-demo/design/level6/back/play.html` (statues behind her back): the page shell, palette, fonts,
  chips for boards, buttons Πίσω / Από την αρχή / Λύση, the win card, swipes on the stage + arrow keys.
- `/home/user/game/eidolon-demo/design/level6/turn/play.html` (the turning island): the isometric drawing.

Rules for the page:
- **Isometric, always** (the owner insists): the board drawn as the game's eye sees it, diamond cells, slabs as thick
  marble blocks on dark rock, sea around, the heroine a small pale marble figure, the ring before the gate a white ring,
  the gate an arch. Use the same projection idea as `scr(x, y, z)` in back/play.html. Heights (if your idea has them) as
  block courses. Draw in painter's order so she is never hidden; if anything could come between her and the eye, draw it
  lower or fade it.
- Swipe directions match the screen: on the isometric screen, board up (y-1) is ↗, right (x+1) is ↘, down ↙, left ↖ —
  exactly as back/play.html maps them. Arrow keys too.
- All the idea's boards from your file, the lesson ones first, as chips; the proof board last. Every board must be the
  exact board your solver proves (same layout, same solution).
- Buttons: Πίσω (undo, one swipe), Από την αρχή (restart), Λύση (plays the proven solution step by step, ~0.5 s a step).
- Every effect of a move must be visible and animated briefly (a stone flying, a bridge swinging, a beam drawn, water
  breaking...) — the owner judges by what he sees. Show what matters at a glance (e.g. the beam, the drift line, which
  hole belongs to which stone).
- A short rules box in **Greek** (the owner reads Greek): 3–6 lines, plain, what a swipe does and what wins. Then one
  line "Το κόλπο:" with the aha, phrased without giving the solution away. Title in Greek: the idea's name.
- A line under the board saying the board's name, its swipes count ("Λύση σε N κινήσεις") and how many moves made.
- If the board can be lost (dead state), dim the ring and say so ("Δεν βγαίνει πια — Πίσω"), as the solver knows.
- Expose `window.__game = { boards: [...names], simulate(boardIndex, movesString) }` returning a signature string of
  the state after the moves (or 'win N'), so it can be checked against your Python solver.
- **Check it**: write a Playwright script (Node; `require('playwright')` works from any directory, `chromium.launch()`
  needs no options) that runs ≥ 3,000 random move strings across the boards through `simulate` and compares each with
  your Python solver's state after the same moves (have the solver print the same signature). 0 mismatches required.
  Also play each board's solution to the win. Take one phone-size screenshot (390x844, deviceScaleFactor 2) of the
  proof board halfway through its solution and save it as `<subfolder>/shot_<idea>.png` (for a painting later).
- No external resources except Google Fonts (as back/play.html). Must work at 390 px wide, no horizontal scroll.
- Write the page as `<your subfolder>/play_<idea>.html`. Do not publish it; do not touch /home/user/game.

Reply when done: the page path, the screenshot path, the check's numbers (cases, mismatches, solutions win), anything
you had to change in the boards.
