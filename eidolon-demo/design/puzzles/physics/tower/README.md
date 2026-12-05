# The Sanctuary of the Bronze Voices (the Singing Bronze as a tower)

Play: `play_tower.html` (isometric, the eye follows her; "Όλος ο πύργος" shows the whole tower). Solver and proof:
`python3 -I tower_trial.py` (add `-t` for the way traced floor by floor). Check: `node check_tower.js 6000`.
Screenshots (390x844, scale 2): `shot_tower_whole.png` (the whole tower after the descent, move 26),
`shot_tower_moment.png` (the voice of floor 4 sends its note down two stairs into floors 3 and 2).

The rule is unchanged. A strike swings every bronze piece touching the land she stands in, except the one under her.
The one new thing is that the stairs are bronze too: lowered, a stair is walked and carries the note to the next floor;
raised, it is a wall. Some cymbals hang beside a stair and can only be struck from the stair, so her weight holds it.

## The structure, floor by floor (5 tiers, each set 2 places left and 4 back of the one below, so she is never hidden)
1. **The voice.** One strike lowers the bridge in front of her. Teaches the rule.
2. **The stair carries the note.** Floor 2 has no cymbal. She stands on the bronze stair and strikes the cymbal hung
   beside it: her weight keeps the stair down, and the note goes up and lowers floor 2's bridge (floor 1's bridge rises
   behind her). The same trick takes her up to floor 3: the note lowers floor 3's first bridge and shuts floors 1–2 behind her.
3. **The way below.** Floor 3 has no voice. Two bronze stairs rise from it (left and right). Its left bridge E
   can only be lowered from above.
4. **The two halves.** Floor 4 is split: the right half (the right stair's head) and the left half (the left stair's
   head and the stair to the summit) meet only through floor 3. Its voice, two cymbals between the halves, is struck
   from either side. From the right half, the first strike sends the note down the right stair into floor 3 (E comes
   down) and as far as floor 2. Her own stair rises with it. The second strike sends the note up to the summit (its
   bridge H comes down) and brings both loop stairs back down. Then she **goes back down** the right stair, crosses E
   and climbs the left stair to the left half. A third strike from there brings the summit stair down.
5. **The great bell.** She walks over H to the bell. Its land is everything still joined; it opens the gate's bridge.

What crosses between floors: 6 of the 7 strikes swing bronze on another floor. The note goes up stairs (floors 1→2,
2→3, 4→5) and down them (floor 4→3→2). Floor 3 is set from floor 4. She goes down a floor to use it, then comes back up.

## Proof (`tower_trial.py`)
- Way: **41 swipes**, `ULLUUURULLUUURULLUUUUUUDDLLUUURUUULLLULUU`. **One shortest way.** 11,136 states, 0 dead.
- 7 strikes (6 cross floors), 2 holds, one strike repeated running (the voice of floor 4, struck once for each direction).
- The note cut at each link between floors (the stairs still walk, but carry no note):
  - floors 1–2: no way
  - floors 2–3: no way
  - floors 4–5: no way
  - every stair: no way
  - **floors 3–4: still a 39-swipe way.** Floor 3's bridge E can also be lowered from below, by striking the cymbal on
    the floor 2–3 stair three times running. So that link is needed by the intended way, but not strictly. I did not
    find a layout where all four links are strictly needed before the time ran out.
- The tempting strikes, listed with `tempt.py`: every other strike she can make along the way costs 2–3 swipes more.
  The clearest trap is the voice on floor 4. Struck once, it opens floor 3 below, but the stair she stands by rises
  with the note. She needs the second strike, which carries the note up to the summit.
- Random player (400 tries of 200 swipes): 0%.
- Page check: 6,042 move strings through `window.__game.simulate` against `tower_sig.py`: **0 mismatches**. The state
  and dead counts match (11,136 / 0). The solution wins through the Λύση button ("Ο πύργος σε 41 κινήσεις").

## What I learned about towering this rule
A strike's effect depends only on the land she stands in and what she holds, not on which cymbal she strikes. With one
stair between floors, the tower is a chain, and a floor once left never matters again, so she never needs to go back.
The tower therefore has two stairs between floors 3 and 4. The note goes round the loop, and the floors depend on each
other. Searches and scratch: `tsearch*.py`, `explore*.py` (the free choices of this hand-laid layout enumerated),
`fast.py`, `tempt.py`, `hand.py`/`towers.py`.

## The Chisel as a tower (described, not built)
Stacks stand on tiers. A block struck off a stack at a tier's edge falls onto the stack beneath that edge on the
floor below, making it one higher. So carving down up here builds up down there: every block she cuts to make her
way on an upper floor lands as a step, or a wall, on the floor beneath. The crossing: to climb from floor 1 she needs a
stack there one higher, and the only block that can raise it is one she strikes off floor 2. She reaches it by another
way up, then comes back down over the step she made. The trap: carving the obvious stair on floor 2 drops its blocks
onto the very path floor 1 still needs.
