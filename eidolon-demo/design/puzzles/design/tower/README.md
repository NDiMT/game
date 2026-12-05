# Hero's Tower: Leander's Lamp as a whole tower

A lighthouse sanctuary in four tiers over the strait. The lamp's rules don't change: light lies on water as still glass,
her own body casts a shadow (so she walks on light only toward its source), bronze mirrors turn, and a Mourner stands
only while lit. One rule is new. Each tier's front wall has two **light-shafts**. A beam going back (↗) into a shaft
climbs to the tier above, and a beam going forward (↙) falls to the tier below. Two lamps cross the tower, each from
the other end:

- **the beacon** (silver) on tier II climbs.
- **Hero's lamp** (gold) on the summit falls.

## Files

| File | What it is |
|---|---|
| `tower_trial.py` | The solver and proof. `--trace` prints the way, `--json` the tower data, `--sigs F` the page check |
| `proof_tower.txt` | Its output |
| `play_tower.html` | The playable page |
| `check_tower.js` | The page check: `node check_tower.js 6000` |
| `shot_tower_whole.png`, `shot_tower_moment.png` | The two screenshots |
| `look.js` | Review screenshots |

## Structure

Each tier is 6 × 4 places and stands 3 places left of and 4 behind the tier below, one storey higher. On every line the
eye looks along, the tiers only get lower toward the eye. Every stair is the same: it runs from a tier's back-left
corner up to the landing of the tier above. Tall things that stand between her and the eye fade.

| Tier | What she does there | Swipes |
|---|---|---|
| I, the quay (the lesson) | A statue's lamp shines down the channel. She walks the slabs, then crosses on the light toward the lamp to the stair. | 9 |
| II, the keeper's beacon | At the start the beacon's mirror sends the beacon up its shaft to III, where a Mourner stands in it. Tier II can't be crossed this way. To lay the beacon across II, she steps into its beam beside the mirror. Her body takes the beacon from III, so the Mourner up there sinks to a stone. She turns the mirror, steps out, crosses on the silver light and climbs. | 12 |
| III, the gallery | Hero's light comes down from the summit and runs along III's front, over the landing. The beacon is now on II, so III can't be crossed. She turns the landing's mirror and goes back down. As she leaves the landing, Hero's light falls down the shaft into II. | 2 |
| II again | Hero's light now lies beside the mirror's far side. She steps into it and turns the mirror again, which sends the beacon back up to III. Then she climbs. | 4 |
| III again | The beacon lies across III, past the Mourner's stone, by III's own mirror. She crosses on the beacon and on Hero's light. Before she leaves, she turns III's mirror to send the beacon on up to the summit. | 8 |
| IV, Hero's lamp | She walks Hero's light toward the great lamp and steps onto the ring, which only the beacon from below can light. | 3 |

## What crosses between tiers on the way

| Swipe | Where | What changes on another tier |
|---|---|---|
| 12 | Her body on II | The beacon leaves III, and the Mourner there sinks |
| 23 | Leaving III's landing | Hero's light falls into II |
| 25 | Turn on II | The beacon climbs to III |
| 27, 29, 30, 34 | Climbing and walking on III | Her body cuts Hero's light from II, then lets it through again |
| 32 | Turn on III | The beacon reaches the summit's ring |
| 36 | Her body on the summit | Hero's light is cut from III and II |

On the page, each of these effects is drawn as it happens:

- The new light runs out along its beam, up or down the slot in the wall.
- The changed places on the other tier are outlined.
- When that tier is not fully in view, the eye pulls back for a moment.
- A line says what changed and where, for example "Ο φάρος ανέβηκε στον 3ο όροφο".

## Proof (`tower_trial.py`)

- **The way:** 38 swipes, one shortest way, 117 states, 16 of them dead. She goes down once (III → II), and turns II's
  mirror twice.
- **Each link cut, no way:**

  | Link cut | States left | Result |
  |---|---|---|
  | II–III shaft for Hero's light | 62 | No way |
  | II–III shaft for the beacon | 73 | No way |
  | III–IV shaft for Hero's light | 60 | No way |
  | III–IV shaft for the beacon | 113 | No way |

- **The local solution is wrong:** the obvious way to solve III is to walk across it to its stair. That is wrong
  because of the summit. In the 4 states with her at III's stair foot, 2 are dead, and in both of them III's mirror
  still lays the beacon across III. Once she has walked off Hero's light, her own shadow won't let her walk back down
  it to the mirror. The same pull works on II: laying the beacon across II is right for II, but it takes the beacon
  from III. That is why she comes back down.
- **A random player** never reaches the gate: 0 of 4,000 tries of 150 swipes, and 0 of 2,000 tries of 400 swipes.

## Page check (`check_tower.js`)

- **Random move strings:** 6,001 run through `window.__game.simulate` and compared with the solver. There were
  0 mismatches. The strings ended in 5,774 states, 166 drownings and 61 wins.
- **The page's own survey:** 117 states, 16 dead, the same as the solver.
- **Λύση:** reaches the gate in 38 moves.
- **No page errors,** and no sideways scroll at 390 px.
