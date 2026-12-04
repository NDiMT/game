# Common brief: clever puzzles for EIDOLON

## The game
- EIDOLON is a turn-based puzzle game for phones, in the manner of Lara Croft GO: one swipe moves the heroine one square (node) on a grid of ways; everything else in the world takes its turn after hers.
- Seen from above, isometric (pitch 35°, yaw 45°), Greek marble ruins on chunky rock in a misty, glowing sea; dark orchestral music; one line of story at each level's start.
- The heroine is one of the statues the sculptor Theron carved to make his lost love Ione's face again (not Ione herself). The story is in `/home/user/game/eidolon-world/dev/EIDOLON_SCRIPT.md` (read its "truths" if your angle touches story).

## Mechanics already in the game (don't repeat them as "new")
- Level 1: a winch raises stepping stones from the water.
- Level 2: a cube pushed (it tumbles) into a gap to become the missing stone.
- Level 3: a beam of light from a statue, a mirror turned a quarter per swipe; the light must reach a ring to open the gate; her body and a stone block the light.
- Level 4: a glass wall; the block must stand where its *image* beyond the glass falls into a square of light; a pad at the start resets the block.
- Level 5: the Guardian turns a quarter every move; his red gaze sends her back to the start; a mirror turned to him so he sees himself.
- Level 6: veiled statues that glide one step toward her after each of her steps, but only those NOT in the half she faces (behind her back); plates hold bridges up while anyone stands on them.

## Ideas already proposed to the owner and set aside (don't propose them again, or anything close)
- The Faithful (a statue taking two steps toward her for each of hers); the gaze that turns statues to stone.
- A balance beam / scale; obedient statues copying her steps; "the eye" (sea hidden behind a pier is walkable); the island that turns a quarter so other gaps hide; boats gliding on still water (Newton's cradle); Orpheus (her soul one step behind, don't look back); swapping places with the statue she looks at.
- Hoists / counterweights; the Tower of the Winds (a wind pushes unseen statues); her failed tries carved as statues replaying her walk; her mirrored image moving opposite (kept for later); gears like the Antikythera mechanism (the owner liked the logic, not the solutions); a cistern tower of water pouring down; six water demos (a steerable cascade, a water mill, the cup of Pythagoras siphon, communicating vessels, carrying water in a jar, Hero's fountain); seven more water ideas (a float lift in a shaft, Archimedes screws, a well bucket, a water clock, a dam broken once, water as a key/counterweight, a float turning a dial).
- Also mentioned: falling light through floors, statues that fall through holes to the floor below, the tide, a music-box cam drum, a clock hand bridge, Hero's automata on tracks, peg solitaire statues, a trail hardening into marble, the sea wrapping round, ropes between columns.

## The owner's taste
- Wants a real "aha": few, clear rules whose consequences surprise. "Something very clever", "completely out of the box".
- Dislikes contraptions (many machines chained), "again stones you push", and anything resembling the soul following her, boats, obedient statues ("wtf no").
- Each map is "a series of clever puzzles on a great structure": one large built structure (a tower, a sanctuary in tiers, a ruin over islands), 5–15 minutes, 3–6 puzzles in a row, each opening the way to the next, the mechanism growing, something carried from one to the next. Not Monument-Valley impossible perspective.
- The heroine must never be hidden from the eye. It must read on a phone. It must look good as 3D Greek ruins in mist.
- It must be provable by a solver (finite state, turn-based) so we can check boards are solvable, unique, with no hidden dead end.

## Deliverable
- Write `ideas_<your angle>.md` in `/tmp/claude-0/-home-user-game/9db9e6f7-f322-58a8-a673-ecffb8a05976/scratchpad/agents/`.
- 8–12 ideas, each with:
  - a name and a one-line hook;
  - precise rules (what a swipe does, what moves after, what wins, what loses);
  - a small ASCII board with its solution;
  - the "aha" in one sentence;
  - how it grows into a great structure over 3–6 puzzles;
  - how it fits the story;
  - risks (readability on a phone, solver size, too close to something rejected).
- Rank them, best first, with a short honest reason.
- For your top 2, write a tiny BFS solver in Python in your own subfolder of that scratchpad folder and prove a small board (solvable, number of ways, minimum swipes, dead states). Put the solver's output in the file.
- Do NOT modify anything in /home/user/game (read only). Do not call any paid API (image, video, Tripo). Web search is fine.
- Your final reply: a brief list of your ideas (one line each), your top 2 with why, and the file's path.
