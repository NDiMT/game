# The five towers of cunning (Metis), 4/12/2026

The owner, after the first five whole towers: "can you find more complex, more compound, smarter ones? On your own,
five, and gather them with the previous five in one artifact." Each of these towers is designed by hand, one idea per
floor. Each binds two or three mechanisms the game already has: level 6's statues that move behind her back, level 3's
light and mirrors, level 5's Gorgon gaze (here it turns statues to stone, as in the stone-gaze trial), and the wells. One
mechanism's danger becomes another's tool, from floor to floor: the cunning of Odysseus.

## The rules (one engine, `tools/go/metis_trial.py`)

- **Movement.** She moves one place per swipe and faces the way she last swiped.
- **Turning.** A swipe into a mirror, a lantern or a Gorgon's head turns it a quarter. She does not move, but time passes.
- **Stairs.** A stair is one swipe up or down.
- **Statues.** After each unblocked swipe, every statue on her floor that she does not see takes one step toward her.
  - She sees the half of the world she faces. The light also sees what it falls on: a lit statue keeps still.
  - Statues on other floors wait.
  - A statue that steps into a well falls to its landing on the floor below and waits there.
- **Lines.** Lines (light, gaze) run straight over slabs and water.
  - Mirrors turn them a quarter.
  - Bronze shafts carry them to another floor: a line entering one mouth comes out of the other.
  - Columns, statues, stones and she stop them. Her shadow is part of the puzzle.
- **Gaze.** The gaze turns the first statue it falls on to stone, for good.
  - A stone holds a plate and stops lines and feet.
  - Falling on her, it takes her.
  - Turned back onto its own head, it turns the head to stone.
- **Plates, rings and bridges.** Plates (held by her, a statue or a stone) and lit rings hold up the bridges of their
  letter, on any floor. A bridge that sinks takes whatever stands on it.

## The towers

| Tower | Floors | Swipes | States (dead) | Cut a rule → | A random player |
|---|---|---|---|---|---|
| Ο φάρος των άγρυπνων (lighthouse) | 4 | 37 | 3,513 (830) | light holding: no way | 0 of 400 |
| Η κεφαλή της Γοργούς (gorgon) | 4 | 46 | 10,731 (9,863) | stone: no way | 0 of 400 |
| Το φρέαρ των πεσόντων (well) | 4 | 42 | 1,509 (1,234) | (wells and plates only) | 0 of 400 |
| Η ασπίδα του Περσέα (perseus) | 3 | 35 | 1,282 (230) | light, stone or shadow: no way | 0 of 400 |
| Αυτός που πέφτει (fall) | 3 | 34 | 523 (191) | light, stone or shadow: no way | 0 of 400 |

Each tower has one plan. The several shortest ways (4 to 36) differ only in the order of free steps. On cutting the shadow:
the lighthouse then has a shorter way (36), because her shadow there is a constraint, not a tool.

### The ideas, floor by floor

**Lighthouse.** One beam from the fire in the base must climb the whole tower to the lens.

1. Turn the lantern up from the side where the statue it lit stays in front of her. Then step back so the statue wakes
   and leaves its plate.
2. That plate held the bridge under the "plug" statue on floor 2. The plug drowns and the light climbs.
   - The plug cannot be freed on its own floor: her shadow wakes it, but it comes straight at her.
3. The light holds the keeper still while she passes it. Only after that is the light sent up.
4. On the summit she turns the lens mirror, so she does not stand in her own light on the bridge.

**Gorgon.** One head on floor 2. Turned, its gaze falls on floor 1, floor 3 or its own floor, through bronze shafts.

1. Lead the statue into the gaze exactly on the plate. It becomes stone, shield and key in one.
   - Turned to stone one place further on, it lets her pass floor 1 but leaves floor 3's bridge down forever.
2. Turn the head once, to turn the plate's statue to stone, then once more, to look up.
3. The gaze is now her tool: it turns the third statue to stone on its plate. Then she tilts the mirror: the gaze goes
   round, back down the shaft onto its own head, and the Gorgon turns to stone (Perseus).

**Well.** The summit's bridges are held by plates on lower floors. The weights are the statues.

1. Drop floor 2's statue down the well onto floor 1's plate.
2. Drop floor 3's statue onto floor 2.
3. Go back down and lead it into a corner where it stays on the second plate. Climb without waking it again.

**Perseus.** On each floor a mirror stands between a lantern's light and a Gorgon's gaze. Whichever way it tilts, one
line falls on its own floor and the other climbs.

1. Floor 1: the gaze turns the statue on the plate to stone, and the light goes up.
2. Floor 2: the light holds the statue on its plate, but the mirror is left as it is.
3. Summit: the gaze arrives and turns the third statue to stone.
4. Back down: tilt floor 2's mirror. The gaze turns the second statue to stone and the light climbs.
5. Summit: turn the light onto the lens.

The trap: sending the light up first, which is the natural move.

**Fall.** One statue used on three floors. The gate is at the foot, at sea level.

1. Drop the statue down the well.
2. On floor 2 it lands in the light and stays still while she passes.
3. Her shadow, stepping into the beam between the lantern and the statue, wakes it, and it falls down the second well.
4. On floor 1 it lands in the Gorgon's gaze and becomes the stone that holds the gate's bridge and hides her from the gaze.

## The pages

- **Template.** `page_tpl.html` is one isometric engine for all five: floors as basins, stairs, shafts (α, β, γ at both
  mouths), wells, mirrors, lanterns, heads, and the lines drawn at eye height.
- **Events.** Statues stepping and falling, stones, and bridges sinking are animated. A line under the picture says what
  changed on which floor.
- **Build.** `build.py` writes `play_<tower>.html` from `towers.json`.
- **Check.** `mkcheck.py` + `check.js` compared each page's `simulate()` with the solver on 6,001 move strings, with
  0 mismatches in all five.
- **Paintings.** `paint/` holds each whole-tower view (`frame_*`), its prompt, and the image model's painting in the second
  level's style. The Gorgon's first take had two heroines and was painted again with "only ONE figure".
- **Published.** All ten towers are gathered in `../towers10/`: https://claude.ai/artifact/JvMHN3mhGjbyKSwxNitq2C.
