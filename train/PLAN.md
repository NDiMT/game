# PLAN for the next round (DIRECTOR, 2 January 2027)
Order of what counts: BRIEF > VISION > this. The game stands whole: title, depot, ten columns, stops, boss, 1 to 4 players, the page in `build/web`.

## Measured at the end of this round
- Bots at skill .5, runs won: alone 3 of 7, two 6 of 12, three 3 of 4, four 3 of 7; winners 6.8 to 15.7 min of game time. Small numbers: PLAY's 79 runs before (21/30, 8/15, 8/15, 12/19) weigh more. Lost most often in long_bridge, gate_lane, market_day and at the boss. Ram is 29 to 42% of all harm.
- Lazy play (alone, skill .7, 3 runs each): standing still or coaling only 1 to 4 cogs, guns only 4 to 5, mending only 8 to 20, shovel only 12 to 20, all lost; a win brings 44 to 64. One gun alone: 3 of 3 won at .7, none of 2 at .5.
- Fullest fight, four players, tier high: 58,464 triangles and 71 draws for the eye, 30,961 and 35 more in the sun's picture; 12 programs. Tier low saves hardly any triangles (56,244), only redraws of the sun's picture.

## What to do next, the worst first
1. **A real phone in the hand.** Nobody has seen speed, heat, size of the pixels, thumbs or sound there. Before anything new.
2. **People instead of bots**: three first-timers, no help. Is TAKE, LOAD, AIM clear in the first 30 s? Is a run too long or too hard? Balance only after that.
3. **Four at one gun** still stand in a heap, the gunner half hidden. Two guns far apart from the first fight on, or the gunner drawn in front with a light rim.
4. **The boss on the near side** pushes the train under the bars: hats and the roof hide behind her life bar. Camera 1 m further for that act, or her bar at the lower edge.
5. **Mr Spare** is pale and reads as washing; give him one strong colour. Gaskell's back is one white area.
6. **Ropes** (washing line, lanterns) break into dashes: .07 thick in train/make and land/make, or drawn as a row of pixels.
7. **Tier low**: models at half the triangles, not 10 to 15% less.
8. Single frames with a piece of 4 to 8 ms of script in the page when the machine is busy (train, land, eye): find out which part, spread it.
9. `crew.talk` is there and nobody calls it: the crew should comment on what happens.
10. A second land and boss only when 1 to 4 are done.

---
# History. PLAN: from grey skeleton to the first round (CLOSE, 2 January 2027)
Order of what counts: BRIEF > VISION > this. Picture: `looks/kit/LOOK.md`. Parts and calls: ARCHITECTURE.md.

## What the skeleton is like (bots alone, two and four players, own orders, the built page with real touches)
- **Firing is good already**: star in the next picture, smoke, white flash, pieces, a short stop, a red ring for the wait. It is fun in grey. **Loading is not yet**: one reads TAKE and LOAD on the button but sees no shell in the hands, none going in, no clunk in the gun; the gun is as small as a boot and hides under its gunner.
- **Busy?** Two: yes (a bot run of 7.5 minutes: each loads 56 to 70 times, shoots about 200 times, mends 26, coals 10). Alone: a bot has nothing to do for 10% (clumsy, skill .3) to 28% (handy, .6) of the time, as far as I can see because foes come in single file. Four: 350 shots, lost in column 6; too hard for middling hands, and the crew stands in one heap.
- **Does one see what happens?** Near side: yes. Far side: hardly, foes are cut off by the upper edge and only arrows tell. Words lie across the crew ("DUCK! Stand still"), the hint "Shovel it off" stands there while one aims, names overlap.
- A run is 6 to 8 minutes for a bot that never reads; people will need perhaps 12 (a guess). VISION says 15 to 18.

## The ten most important changes
1. **The DRAWN look into the game**, whole: picture/, meshes, rolling land with a horizon, smoke. Yellow pumpkins on yellow sand go.
2. **Loading one can see and feel**: shell over the head, big; it goes into the gun with a clunk, the barrel swells and nods, loads left stand as shells on the gun foot (two places). Out of ammunition: the barrel hangs its head. Two shells for Pim.
3. **Guns 1.3 times larger**, their gunner behind and beside, never in front; the barrel kicks .35 m, the wagon leans 2 degrees.
4. **The far side belongs to the picture**: pitch 40 (done in core/eye.gd), foes on side `l` never further than z -7.5 when they show a sign, the camera leans up when most are there. Far foes drawn 1.15 times larger.
5. **Words off the crew**: announcements at the upper edge, in two words at most, .9 s; hints one at a time, only when that thing can be done now, gone once done. Names only for 2 s after joining and when somebody is far off; my own figure gets a cream ring on the deck.
6. **Foes come in pairs and from two sides** more often: alone 2 at once from the second wave on (the signs stay one at a time). Less waiting between waves: the next comes at 2 left, not at 1.
7. **More than ram and gate**: these do 42 and 51% of all harm in two runs of a bot alone. Bumpkin harm -20%, Gatecrasher -25%; forks one and a half times as thick, turning, with a whistle, so one dares to bat them; a batted one always hits somebody.
8. **Four players**: foe table 150% down to 135%, guns spread over both sides at the start, 15 cm push between bodies, two bins to take from (each end of the larder).
9. **Loot one wants**: crates drop with a picture of what is in them as large as a player; choosing = swinging at it. A new trinket jumps on the washing line and the next shot shows what it does. The shop and the strangers get their figure (Madame Lint, Cow, Piano).
10. **The depot**: 16 equal posts with red numbers say nothing. Three things in a light at a time (the cheapest not yet bought of each corner), the thing itself in large, price under it, the rest as grey shapes behind.

## The building round: who owns what
| builder | folder | makes | needs |
|---|---|---|---|
| **LOOK** | `picture/`, `core/mesh.gd`, `core/eye.gd` | kit shaders behind the old calls, warming under the title, tiers, hours, mesh packing | first |
| **TRAIN** | `train/` (meshes `train/mesh`) | engine, larder, hatstand, canteen, hen house, guns, crates, trinkets on the line, damage one sees; points 2, 3 | kit |
| **CREW** | `crew/` | all four, every act in `ids.acts`, Mr Tipple and Mr Spare new, faces, falling off, handcar | kit |
| **FOES** | `foes/looks.gd`, `foes/mesh`, later `foes/foes.gd` | nine foes, signs by body, bursting; points 6, 7 | kit |
| **BOSS** | `foes/boss*.gd`, `foes/mesh/thresher*` | Aunt Thresher in three acts | after three foes stand |
| **LAND** | `land/` | fields, horizon, evening, tunnel, bridge, curve, beam, points, the Gulp; platform and depot (10) | kit |
| **FX** | `fx/` | muzzle, hit, kill, fire, coal, coins, marks on the ground, all with puff and bang; fork and egg | kit |
| **FACE** | `face/`, `data/words.json` | buttons drawn by pen (thumbs.gd), map in crayon with pictures instead of ! $ ?, loot, points 5, 9 | |
| **SOUND** | `sound/` | boom first, then clunk, feet, voices, music that knows wave, calm, boss | |
| **PLAY** | `play/`, `core/` (without eye, mesh), `data/` numbers, `net/`, `main.gd` | points 4, 6, 7, 8, first minutes, spikes over 4 ms, checks | |
Nobody edits another's folder: a line in SEAMS.md, the owner does it. looks/kit stays as it is: copy from it.

## Order
1. **LOOK alone** puts the kit's train, badger, bumpkin and ground into the real game: First Furrow plays in the new look, in the page, at most 60 k triangles. Everybody waits for that, nothing else is as sure to break.
2. TRAIN, CREW, FOES, LAND, FX at once (four drawing processes are all this machine has: two builders render, the others model). PLAY, FACE, SOUND beside them.
3. **Look and play together: First Furrow alone must be something one wants to play again.** If not, stay here.
4. Six more foes, boss, stops, depot. 5. PLAY balances with new sizes, three rounds of mending, slow phone, page.

## Cuts, in this order, if it gets tight
Express - Hen House - Wirewalker - Runaway Bale's own mesh (barrel stays) - In the Gulp as a place of its own (first field at night) - Ticket Inspectors - the luncher (not in VISION's nine; a guest in hard fights, only if there are triangles left) - curve. **Never cut**: gun and shell, four crew, the boss, two players by code.

## What may go wrong
- Triangles: kit 65 k with one giant. Four crew (15 k), ten foes (22 k), three wagons (17 k), land (6 k) make 60 k without room for the boss: FOES need a plain mesh of 1.2 k each from the start, the hull only outside.
- No real phone has run any of this. The kit starts in Chromium's software WebGL2; that says nothing of speed.
- Two drawn pages at once on this machine differed in belief (phase, holes) for more than .7 s in one test; without drawing never. Probably the slow machine; PLAY looks at it with `via=room draw=1`.
- Balance knows bots only.
