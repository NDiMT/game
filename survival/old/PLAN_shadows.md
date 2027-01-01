# PLAN: the first playable round of OLD NOON
01.01.2027. WHAT is in VISION.md (section 14), ON WHAT it stands is in TECH.md. Written for look 1, STITCHWORK. With look 2 or 3 only the art rows change.

**Done means:** up to four people, each on a phone in the browser, play the 20 minutes of VISION section 11 without a freeze longer than 0.2 s and without a page of rules. Alone it works too.

## Gate 0: on the real phone, before anything else
One page: the key scene of look 1, live camera and sink camera, stick, a lamp that walks, a line with picture time, tier, longest freeze.
- **Go:** 30 pictures a second in the live camera on the player's phone. Shadows clean. Night readable in daylight.
- **No go:** first a 1024 x 512 lamp picture every 2nd frame, then half the tufts, then coarse figures from 20 m, then no sink camera on that tier. If that is not enough: look 2, the smallest lamp picture.
- **Known gap:** the key scene counts 96,918 triangles (dusk) and 83,264 (from above); the goal is 60,000. Nothing has run on a phone or in a page yet.
- **In the same test:** two of the friends open the page and try to meet in a room. The artifact's room lets in only people of the organisation or invited guests. If they cannot, somebody must decide on a hosted relay (`relay.js`, TLS, a small server, monthly cost, somebody who looks after it).

## Folders and owners (nobody writes in another's files; wishes go to the owner)
| builder | owns | delivers |
|---|---|---|
| **A Ground** | `main.gd project.godot core/ tools/ web/` | copies from `dungeon/` and `rpg/` (TECH 1), loop, input, page, warm-up, bots, test runs. The only one who merges |
| **B Line** | `net/ server/ save/` | ids, change log, chunk checksum, `net/parcel.gd`, joining late, host leaves, saving |
| **C Picture** | `look/` (shaders, lamp picture, fire light, sky, last pass, tiers) | at most 25 programs, at most 90 draws, 60,000 triangles |
| **D Country** | `world/` (seed, height, chunks, ways, plants, houses, footing) | 100 x 100 m from a seed in pieces of 1 ms; the patchwork ground of look 1 made by rule, not by hand |
| **E Shadow** | `shade/` (cutting, cloth in the hands, sewing, line, hosts, traits) | the 6 x 4 pairs; the heart of the game |
| **F Noon** | `noon/` (walk, stand, look, beam, bell, roof, pocket, wall scene) | the day as a figure; gives everybody `lamp_at(time)` |
| **G People** | `people/` (bones, four figures, walks, unsewn state, three bodies) | one draw, at most 4,000 triangles, at most 16 bones each |
| **H Life** | `life/` (belly, cold, heels, stump, makeables, seeds, creatures) | 8 makeables, 3 creatures |
| **I Ear and hand** | `sound/ ui/` | steps, snip, hum, mumbled voices; stick, two buttons, four pockets, lines over heads, the coat |

**Agreed on the first day, by A, and then fixed:** `lamp_at(time)`; `light_at(place)` (day, rim, night); `world.near(place, r)`; `log.change(kind, thing, what)`; `host.trait(thing)`; `act(name)` for figures. Each has a stand-in, so that nobody waits.

## Order
| round | who | proof at the end |
|---|---|---|
| 0 | A, C | Gate 0 |
| 1 The joke | A B C D E F, grey figures | two phones, a walking lamp, cut a boulder's shadow, drop it on a wheelbarrow. **Somebody laughs, or we stop and rethink** |
| 2 The evening | G H I join | a whole lap: fire, food, cold, heels, washing line, dog, Offcut. **The ten minutes without Noon are not boring** |
| 3 The mystery | F E D | village, bell, wall scene, roof, pocket, coat |
| 4 Finish | all | 20 minutes with strangers, one death each, one host who leaves, one who comes late; sound, freezes, first minute again and again |

B goes before the second thing that can be gathered: ids and the change log cannot be added later.
G starts with one figure with bones (Tuck) and takes her through the whole chain before the other three.

## Cut from the first round
Kite, other lamp states, Mrs. Under, Chapel, Undermill, Hook, endings, next worlds, doors and fences, net, Woolmoths, Geese, shadows of ladder, cat, dog and river, standing and burning hosts, unlocked characters, the Android app, a map.
**If it gets tight, next to go:** hare, seed bed, Ladderback (the village then stands empty, which also works), the pumpkin body. **Never cut:** the walk of the day, swinging shadows, the boulder joke, the wall scene.

## Checks that run from round 1
- `tools/check.sh`; net test; `coop.mjs` with four and a bad line, one late, the host leaving: bad 0, chunk checksums equal.
- Count per picture: triangles, draws, programs. Over budget = not merged.
- 200 seeds: everything reachable, nails and straw near the poles.
- Every round on the player's phone: longest freeze, tier, heat after 20 minutes.

## What can go wrong
| risk | sign | answer |
|---|---|---|
| phone too slow | Gate 0 | steps above, then look 2 |
| friends cannot get in | Gate 0 | relay, or play inside the organisation first |
| the patchwork was laid by hand for one scene | round 1 | D makes it by rule from cells; until then bigger and fewer fields |
| figures are statues, no bones yet | round 2 | one figure first; stiff scarecrow walk is allowed, it suits them |
| cutting with the thumb is fiddly | round 1 | line catches the thumb within 40 px; shorter line, never a rhythm game |
| sewn world looks like somebody else's | every picture | VISION section 16: silk only for shadows, one button per face |
| saves get lost | round 2 | each player has the whole world on his phone, plus copy as text |
