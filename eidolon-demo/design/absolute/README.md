# The absolute idea for mobile, from the script (22/12/2026)

The owner: "find me, based on the script, the absolute idea for mobile". One idea:

**The great one lives only in the water, the small one only out of it, and the sea is your thumb.**

- A colossal veiled woman lies in the sea; her body is the whole map. Under the water she is alive, out of it marble.
- The small one (Ione's image, the heroine) lives in the air; when the water covers her she is stone.
- Drag up or down, anywhere: the sea. A tap: the small one's step. Nothing else in the whole game.
- The wish that makes it a puzzle and not a slider: under the water her hand always comes to the small one, as far as
  the water lets it. Where the small one stands calls the hand; how high the sea stands says how far it can go; pull the
  sea down and the hand is a stone bridge, a step, a roof.
- They can never be alive together: when one holds the other, one of them is stone. Only in one place could they meet, the
  surface itself, and it is never still, because you keep moving it. The ending: you take your finger off. The sea goes
  still as glass (the script's day without a wave), the small one leans over it and sees her face, and it is alive.
- No levels: four poses of one woman (lying, sitting, kneeling, standing), each a new map; about 25 puzzles laid by hand.

How it was found: ten ideas by five designers, three judges, then one fused idea attacked by five helpers. The first
law ("what you uncover is stone") was broken by its critic: the small one walked uncovered on the first screen, and
the puzzle fell to one fall of the sea with pauses. The law above is the critic's repair.

Nearest games (web search, 22/12): the drag as a tide: Pull Moon, Moontether Tides, Tide Shift (small games, no body, no
life and stone); a woman of stone and a small figure in her palm: Gris (scenery there, never the map); riding a thing
that moves unseen: Outer Wilds; a small one helped by a giant's hands: Hands of the Colossus (jam). None found with
the law, or with a waterline that chooses which part of one body lives. Do not lead with the palm (Gris): lead with the
island that is a head and the living face under the line.

Risks: the arm and the face must move beautifully in full view; puzzles that truly need the height are rare (17 of 264
random maps in the critic's test), so each is laid by hand; the body at any sea height needs foam that is not baked.

`sheet.jpg` the idea in nine pictures. `toy/`: the first minute, playable (`sea_toy.html`, one file, its music in it),
published as https://claude.ai/artifact/K5AZL2jWpEPQ8vPEpKNNzy. It is the paintings themselves: each pose painted in
marble and alive (`stone_*`, `alive_*`, edits of one picture, so they lie on each other), its height over the sea from a
depth estimate (Depth Anything V2 small, onnx; `depth.py`, `prep2.py`), the small one rendered from our model
(`ione2.py`), a shader that lays the sea at any height, the living woman under it, the marble setting behind it
(`tpl.html`, put together by `build_toy.py`, which wants the textures and 100 s of music/theme.ogg as `theme.mp3` in a
folder `ptoy/`). `play.js` plays it through and logs its state. The scripts name the takes as they were before the
keepers were renamed (A_veil_1 is stone_A_asleep, and so on).
