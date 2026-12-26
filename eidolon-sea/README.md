# The sea game (Godot 4.5.1, Compatibility)

Two levels: **the great woman** (simple, as the owner wants the first) and **the drowned house** (five puzzles up one great building).

**The files.** `world.gd` is what every level shares: the sea and the thumb, the eye that turns, Ione (her ways, how she is lost and comes back), the
words and marks, stills. `woman.gd` and `tower.gd` say only what stands in the sea, what floats, which ways there are. One sea for all:
`shaders/sea.gdshaderinc` (`sea.gdshader` the woman's, `sea_tower.gdshader` a building's), its foam from a map made by `tools/shore.py`.

**The hand** (the owner, 26/12): up and down the sea, sideways the eye ("the camera should turn too"), a tap sends Ione. **The sea never stops for
anything** ("the water should not stop where Ione does something, it gets nailed"): no notch, no stop at the balcony, no waiting. What keeps her from
being lost by it: where a door is beside her she goes in as the water comes and out again as it goes; told to go somewhere too early she waits at the
edge and steps over as it comes level; under the water she holds out for 0.7 s; and when the finger is lifted close to where something floats level with her, the
sea settles there. The first way the finger goes (18 px) says whether it is the sea or the eye. Let go, the eye glides on and rests at a quarter.
**The sun** is whole and clear of the sea at every height ("the water should not look as if it swallows the sun"): it stands behind what she climbs and goes up before the sea.

**One world goes round** (the owner: "design it much better, in the rotation especially it looks strange": things turned, but the sun, the sky, the water's pattern and the light stood still on the screen). Now all of it goes round with the eye:
- *The sky* is one whole round of it (`tools/sky.py` -> `tex/sky.png`, `shaders/sky.gdshaderinc`): rose and lilac about the sun, violet, over against it the blue with the moon, coral. What is far goes into it by the same words, so nothing
  pale is left standing where the sky has changed. The banks of cloud lie nearer than the sky and pass a little quicker (`R_SKY`, `R_BANK`: how far off, in metres; `_far`). Each level says where its sun stands (`sun_by`).
- *The water's* pattern lies in the world: one picture without a seam (`tools/water.py` → `tex/water.png`, 21 m a piece: a wide net of light, as on a still clear sea, over large soft tones, all ways alike), drifting 3 cm a second. It only turns: **no shard, streak or spark of the water that is there from one side and not from another** (the owner, 26/12: things that appear and vanish are annoying). The sheen of the sun or the moon is one broad light under it, never broken into bits.
- *The light* belongs to the world (`shaders/light.gdshaderinc`, `_light`, `SIDE`: where it stands for each way one looks, easing), so from each side forms have a light side and a shade side. What was painted by
  another light, her pictures and the gate, has it turned by the ball it was painted with (`relit`).
- *The finger* holds the world by its near side: a thing five metres before the axis stays under it (`GRIP`). Let go, it glides on, slower and slower, to a quarter of the round (`HEAVY`, `_glide`); a touch takes it at once wherever it is.

**The movements** (the owner: "in the movements it looks strange"). `ione.gd` is her body over her two clips: a foot that stands stays where it stands, her steps are paced by the ground she covers, she leans into her way, looks toward where she
means to go, gathers herself and leaps, loses her footing, sinks. What floats and hangs (`world.gd`, "what floats and hangs", class `Ride`) lives a few centimetres and degrees about the place the rules give it: it rides the sea's own swell (`swell()`
must stay the same as `level()` in `common.gdshaderinc`), dips under her weight, lags and swings as it is moved, its wheels turned by its own rope. The rules know nothing of all this.

**Steady things** (the owner, 26/12: "bro, water lilies appear and disappear, it is annoying; it wants steadier things"). Lilies floated, so each had to go away wherever the turning brought it before a drowned wall: that is what came and went. They are gone from
both levels, and **nothing in this game may fade in or out because the eye turns**: what stands round about is stone on the sea's floor or far off with the sky, there at every bearing and every height of the sea; only the water covers it.
- *Near* (`python3 tools/rocks.py models tools/rocks_woman.py`, seconds, only numpy): she stands on what is left of one round temple. Two pieces of its colonnade, slender fluted columns of her own pale stone, are both behind her as the game begins (bearings 186 and 270, midway between the
corners the eye rests at); its round floor of three steps lies whole under the water, her hem on it, paved, so its joints turn with the world (open in the middle and plain it read as a swimming ring, and seemed not to turn at all); one shaft fallen over the stump of another. All within 5.12 m of the middle, so that the picture's
side never cuts them, and all that is new under -2.6, where her arms never come. More stumps made a fence of them, before her windows and her door.
- *Far*, in the first level alone (`python3.11 tools/isles.py` -> `tex/isles.png`, then `--import`; `isles` in `world.gd`): four small isles, one for each corner the eye rests at (a round temple, a stair to two columns, a veiled statue, what is left of a colonnade), as far off as the sky, so they go by with the sun and never come nearer
to it; more of them only flitted by. No red roof on them: only her gate is a gate. They are models seen by the game's own eye, from 30 degrees above, lit from where the sun stands for that bearing. The haze where the sea is lost stands still in the world (`haze()` in `common.gdshaderinc`; `isles.py` has the same sum), and each isle's foot is
set in it by its own height there (`UP`, `DOWN`): it stands in the sea, never over it, and drowns a little as the sea comes up.
- *The words* stay till what they say is done (`shown`, `_long` in `woman.gd`): a look round, or a stroke that is not yet enough, neither takes them away nor brings them again. The deeper blue at the foot of the drowned house goes with the sea alone (`_deep`), never over dry stone; there the words' own shadow is deeper (`_dry`).
- *The eye* is still when no finger moves it (it swayed a degree or so by itself).
The foam round the stones is the sea's own: `tools/shore.py` puts them into the same map as her, so after `rocks.py` run `python3 tools/shore.py models tex/shore.png`, then `--import`.

**Round the drowned house**: `python3 tools/rocks.py models tools/rocks_tower.py tower`, then `tools/shore.py` for the house, then `--import` (run them again whenever the house or `models/tower.json` changes). The house is nearly as broad as the picture, so nothing tall stands free there: three low columns at its foot, and no far isles (tried: behind the house and its machines they only came and went, and slid up and down with the sea).

## The drowned house (`tower.gd`, `tower.tscn`; the page's address with `#2`; `#2t3` at its third puzzle, `#2auto` plays itself; here `LEVEL=2`, `TRIAL=2`)

**The logic.** What the sea covers is whole again, what it leaves is a ruin. What floats goes with it; what hangs from a float over a wheel goes the other way; a cistern
keeps the sea that came over its rim until its chain is pulled; under a bell there is air. Over her head the sea drowns her, but not behind a door.

| | the door to reach | what stops her | what one sees at last |
|---|---|---|---|
| 1 the raft | above the broken step | the raft stops at its foot | the raft stops, the sea does not: with it at her waist the step is whole |
| 2 the two scales | up where the lift hangs | it comes to her walk only when that is six metres under | meet it half way, on the raft, and let the ebb carry her up |
| 3 the cistern | the arch right above her | no raft, and the lift hangs from the cistern, not from the sea | full it holds the lift down for her; emptied it throws her up, and the sea is free to stand over the bridge |
| 4 the bell | the door in the broken gallery | when the gallery is whole the bell is at its lowest | let it take her down: a door opens beside it under six metres of sea, straight through the house to the raft |
| 5 the whole house | the gate | its last stair is whole only with the whole house under the sea | the way to the roof is down, to the lowest door, while the sea closes over everything |

3, 5, 6, 8 and 8 moves, each proven, from every state she can come to there is a way on, and as one house no way passes a door by. `tools/tower/rules.py` are the rules
and a solver; `parity.py models/tower.json` asks game and solver the same in 1500 random states (they must agree); `-- auto` plays the
solver's own moves in the game. **After any change of a height, a way or a mover: `house.py`, then parity, then `-- auto`.**

**How it is made.** `python3.11 tools/tower/house.py` (`quick`: rough shade; `json`: only what the game reads) builds the house with the kit (`tools/tower/kit.py`: masses with
real openings, stairs, low walls, columns, wheels, basins, rafts, bells; all colours and shade in the points, no textures) -> `models/tower.glb`,
`models/tower.json` (places, ways, movers, pools, the puzzles with their words), then `prove.py` writes each puzzle's shortest way and `help`: the next move from every state.
**How it is to be read, 6 cm wide:** large bare walls; one light way winding up them; a terracotta brow over each door; and one blue, dry and under the sea, that is only what moves or can be worked (rafts, scales,
floats, bells, chains, wheels, the pulls, the lions). Each part has its own stone: the great tower from rose sand by cream to a lilac white, the wing honey, the little tower rose, what keeps the sea lilac. Each lift and its float
hang from the two sides of one great wheel (`pulley`), as broad as they stand apart. One idea a side: the veiled woman in her niche, the round window, the hanging garden, the cistern tower (plain below, one shallow blind arch near its top: tall ones broke into stripes under the water).
**Only what the puzzle in hand needs is blue** (`USE` in `house.py`: a bit for each puzzle; 64 and more in uv.y of the blue faces; `wake` in `tower.gdshaderinc`, set in `tower.gd` `_more`): the rest sleeps in the stone's own grey, and wakes over
a second as its puzzle begins; in the first far look and at the end all are awake. **A raft goes up a post** that stands on its stone arm, and the cap on the post is where it stops: seen before it is tried. The bell is tall and thin-rimmed, so that her head
is seen under it. The veiled woman is the great woman's stone over the sea; under it her robe is red, her veil gold (`veiled_parts.py` says which face is what). The gate's terrace is cut back to the drum over the last stair: nothing hangs over her head.
A thing said by bearing b (0 the +z way, 90 +x, the eye at home at 45), distance r and height y. `with K.whole():` is seen only under the water, `with K.ruin():` only over it. Then the foam:
`python3.11 -I tools/shore.py models/tower.glb tex/shore_tower.png -2.5 30.5`, and `--import`. **A new `.glb` must be `importer="keep"` in its `.import` and in the preset's include filter.**

**What helps the player.** The level opens on the whole house, then comes to her. At each new puzzle the eye looks into the door to reach, a ring in its opening and its words, then goes to where the
puzzle is best seen, she herself in plain sight (`bearing` of the trials: 45, 166, 218, 318, 98); it follows her round the house; the finger always wins, and the eye never leaves her once she has set out. At the second puzzle a stroke shows, once, that the house turns; after a loss the puzzle's line comes again, and help comes sooner. One line says what there is to work with. Only who has been stuck for long (`wait`) is shown the next step.

**She is never lost from sight, and every touch answers** (a fresh player looked for her for 35 of their first 53 moves, and tapped ledges that kept silent): where a wall hides her she shows
through it, pale before a warm glow (`shaders/ghost.gdshader`; the depth is asked at ten heights of her, so a post before her does not do it), next to nothing while the house turns, also while she walks inside the house; deep under the sea the same glow is a small lamp behind her; a fine warm light at her edge parts her from the red walls (`shaders/edge.gdshader`); the doorway she stands in lights up; at a drowned
door she stays in its light. Sent where she cannot go, the way shows in dots, in red what is missing of it (`_dots`: a ledge in ruins, a floor too high or low, a place under water). A small quiet light stands wherever she can step now, and comes as a floor comes level. A white ring about her
fills as the water climbs on her and turns red when she cannot hold out longer; when she is lost one line says why (`_why`). What her hand works (the
ring, the wheel) and the lion's mouth that it opens are the blue of all that moves, and nothing else is; a tap on the lion is a tap on its chain. No help comes while one is trying things: only after 7 s of
stillness (2.2 s for one who does as it shows).

**Checks that play badly on purpose** (`tools/tower/play/`, each `LEVEL=2 NO_MUSIC=1 godot --headless --path . --fixed-fps 30 -s tools/tower/play/<name>.gd`): `monkey.gd` (`SEED=1`: a careless finger; it found twelve faults the
autoplay never could), `marks.gd` (a tap on a shown mark goes where the mark says; prints WRONG), `stroke.gd` (the drawn stroke, made by a finger once, never drowns her). `node tools/tower_check.js <url#2auto> <dir> [w h dpr]`: the house plays itself in a browser.

## The great woman

**The logic, in three lines.** To wake her Ione must go in at the gate on her head. The great one's hands float on the sea, up and
down, and Ione can stand on one. If the sea goes over Ione, or the hand goes down under her, she is lost in the water.

**The sea is the thumb's** (the owner, 26/12: "I shouldn't have to take my finger all the way up", "I'd like some control of the water, it
shouldn't behave like rubber"): it moves as the finger moves, 1.05 times as far for a slow one, 2.1 for a quick one, at once and without a spring (`SWIFT`),
turns when the finger turns, and stays where it is left. (Its notch at the balcony is gone: see "The hand" above.)

**To be lost** ("if I do something stupid Ione dies and it resets, for instance if the hand goes down again she falls into the water"):
`slip` (on the hand: its palm begins to turn at 0.15, and under -0.10 (`TIPS`), or after half a second of slipping, she slides off), `drown` (the sea to her
breast on the balcony). She steps on only while the palm lies above 0.08 (`FLAT`) and the sea is calm (under 3 m/s); a hand that rushes away before she has leapt far
leaves her at the balcony's edge (`_misses`: she never flies after it), and at the edge or in her door she goes in as the sea comes. She falls, drops and rings, sinks and melts into the water (`lostp` in the sea's shader: dots, as she
faded first, read as noise); the sea goes back by itself; she comes out of her door; 2.4 s from the fall to the next stroke.
`tools/rules_check.gd` proves all this with real touches (`--fixed-fps 60`, `15`, `120`).

**The drawn stroke is as long as the stroke that is wanted** (a player who copied it overshot for ever, up and down): `reach` is what is left to go, divided by how far the
sea went the last time a finger did what was drawn (`takes`), and it never changes under a finger. `tools/copy_check.gd` (the same way of running; `COPY_PART=1`, `2`, `3`) is a
player who only copies: strokes of 0.5 to 1.6 s, even and easing, from the start, after a loss and from behind her; each must reach the balcony and then the gate. `LEN=1.3` copies them longer.

**The way** (2 strokes, 2 taps): up, her hand comes level with the balcony -> tap the hand -> up: it carries Ione to the gate -> tap the
gate -> she goes into its light, and the great one opens her eyes.

- `woman.gd`; `Arm` only looks up, by the palm's height, the arm made ready for it (`models/arm_l.bin`, `arm_r.bin`: every
  point of sleeve, forearm and hand at 40 and 20 heights, read by the shader from two small pictures; `arms.json`: the joints).
- `shaders/`: `arm` (coloured by the way each point faces, from `tex/ball.png`, taken from her own robe and skin), `great` (stone over the
  sea, alive under it), `gate`, `sea`, `back` (sky, sun), `hero` (Ione; at the gate its light takes her).
- **The sea is one sheet without end** (the owner, 26/12: "more seamless, not like a cube of water"; it was a block cut out, with sides):
  it runs off every screen and melts into the pale air far behind her, its foot never level (`haze`), so no line shows; her height in it
  is told by the white line, the glow of paler water about her and the stone turning alive. She is seen under it blurred, more with depth,
  and lost through rose and mauve. The sun rises with it. Of three made side by side, the calmest. The blur's four neighbours share their
  looks by `dFdx`: a browser takes these roughly, so what comes out is held between nothing and white (else: white dots at her edge).
- **That it is water** (the owner, 26/12, of the first seamless sea, which read as mist: "can we make it a little clearer that it goes in
  and out of water?"). On the sea: a wide soft net of light over large quiet tones, lying in the world; the sun's sheen; a white hem of
  foam where the water meets her, a paler lace beside it, rings that leave her while it moves (`rip_t`, `rip_k`; none while it is still), all livelier for some
  3 s after (`stir`). On her: `wet.gdshaderinc`, the stone wet from the sea up to `wet_y`, drying from the top, a few lines of water in the folds
  (none on her face or breast: tears, seams), a dark lip at the water; `drip.gdshader`, drops from cuffs, fingers, balcony and veil,
  a small ring where each lands. Under the water she sways and is seen a little raised, nothing of it at the line. **Nothing of the water's light ever lies over her under it.**
  The foam follows her true outline: `tex/shore.png`, how far each place on the sea is from her at 64 heights, by `tools/shore.py`
  (`python3 tools/shore.py models tex/shore.png`, 40 s, then `--import`): **run it again whenever her body, arms, `GAP` or the gate change.** It is
  read with `texelFetch` and mixed in the shader: filtered by the machine its steps showed as grain. Awake, her hand sinks: then the
  foam goes by the gate's round steps alone (`sunk`). Turned down on the way: drawn white crests (dashes), bars of sun, a wet stone of warm tone (it
  read as bare skin). `-- sway` plays the sea up, down and up again. It costs about a tenth more to draw than before.
- `models/great.glb` is ONE model made by Tripo from one picture (`../eidolon-demo/design/kore/ref.jpg`), 110k triangles. The three
  textures: `stone`, `alive`, `open` (alive, eyes open), all on the same surface, so nothing shifts as the water passes.

**How the model was made** (Tripo CLI, V3): picture -> `image-to-model` H3.5 detailed (65 credits) -> `model texture` with the
picture painted alive (20), and again with the eyes open (20). Then on this machine: `tools/thin.py` (the balcony and its door taken
out of the skirt, made larger, set under her belt, its side toward her left hand open; thinned), `cut.py` (the old arms, one lump with
her sides, cut off along their folds; her sides closed; the hands kept), `door.py` (a clean arch), `uv.py`, `ao.py`, `paint.py` (the
three pictures; the belt one band; new cloth coloured by how it faces), `body.py` -> `models/great.glb`.

**Whole from every side** (26/12, since the eye turns), in this order after `body.py`; each may be run again on its own work: `python3.11
tools/built.py models/great.glb models/great.glb` takes the model's own balcony and door away and builds them anew, with the stair's 28 steps
and the small door at her right hip, in the same places and sizes (the balcony's side toward her left hand had been torn and patched, the
steps' edges were splinters). The stair begins and ends somewhere: its lowest step closes with an eased corner against the fold (`END`, `foot()`; the frayed tail that wandered off over the folds is gone, her robe laid over it), at her back it comes to a landing with an
arched door (`TOP`, `LAND`, `BACK`), and the wall under it goes back into the robe at both ends (`ends()`, once: its points are marked with `COLOR_0` red 0). What it builds has its colours on its points: `COLOR_0` alpha 0, its rgb over the sea, `UV` and `UV2.y` under it
(`great.gdshader`). The rail is open toward her left hand, where Ione steps out (`OPEN`; `None` closes it). `python3.11 tools/calm.py
models/great.glb tex tex` takes the specks and smears out of the skirt's pleats in the four pictures. Then `shore.py`, then `--import`.
**Since 26/12, evening**: `built.py` also closes the five small windows of the stair's wall with flat dark panes, flush, their sides led 10 cm into the wall (the foam broke into splinters in the open niches);
fills her right side where the model's own arm had been cut away, round as her left side is (`shoulder.py`: `Form`), and evens the light along the veil's edge (`Edge`). `ends()` and `fill()` work once: to change any of it, start from the
`great.glb` of before them (`git show 320479d:models/great.glb`) and write over `models/great.glb`. `python3.11 tools/hem.py models/great.glb <pictures> tex` then makes the edge of the veil on the robe clean in the four pictures, over the sea
and under it, and takes the treads' pale dots off the wall round the stair's end; always from the pictures without it (`git show e5d9fad:tex/stone.webp`, `alive`, `open`, `shade`), never on its own work; `built.py` too reads those, so lay them in `tex/` first. The order: those pictures, `built.py`, `hem.py`, `arms.py`, `shore.py`, `--import`.

**Her arms** (the owner, of the first ones, bent by two bones: "the pose with the arms lowered looks completely unnatural"): `pose.py` says
how an arm stands when its palm is at a height (at rest nearly straight, the palm to the thigh, the fingers softly bent; at the balcony
the elbow at 60 degrees and the hand offered; at the top the hand bent over toward the temple, as one steadies a jar on the head); `cloth.py`
hangs a real sleeve on it (cloth by its lengths and weight, 25 s) and brings its upper end onto her shoulder at every height, closed (`meet`); `arms.py` joins sleeve, forearm and Tripo's hand and shades them (5 s);
`joint()` in it lays a soft hollow between sleeve and robe at every height, from the front over the shoulder to the back (`RA`, `RB` how far out over each, `LC` how far down), led evenly from one height to the next; it takes her robe's own colour
as it nears her (`tint` in `arms.json`, after the last point in the `.bin`; `mine` in `arm.gdshader`), and what of the sleeve lies under it is pressed in (`under`). It reads `great.glb` and the pictures, so it runs after `built.py` and `hem.py`.
The forearm begins well up in the sleeve and keeps within it (`within`), and the sleeve lies clear of the skin (`over`): no skin through the cuff.
They run from what is kept in `../eidolon-demo/design/kore/src/` (`body.npz`, `hands.npz`, `hand_points.npz` in the place of `kore.npz`):
`cloth.py body.npz l sl.npz`, the same for `r`, then `arms.py body.npz hands.npz hand_points.npz sl.npz sr.npz models`. The full mesh (2.5
million points) is not kept: `thin.py`, `cut.py` and `paint.py` need it made or downloaded from Tripo again.

**Run**: `./run.sh 540x1170` ; `-- auto` plays itself (`fall`, `drown`, `gap`: first lost, then the way; `monkey`: a careless thumb until the
end; with `godot --headless --fixed-fps 30` they take seconds); `LOOK='[{"n":"a","sea":3,"l":3,"r":3,"at":"hand"}]' SHOT_DIR=dir` takes
chosen stills. **Web**: `tools/deploy.sh <version> <site worktree>`; check with `node tools/page_check.js <url> <dir> <w> <h> <dpr>`
(it does only what the page's own words say; `LOSE=1` first has her fall), at dpr 1 and 3.

**The gate on her head** (the owner, 26/12: "the temple at the very top, I would rather it were a gate that Ione enters"):
`tools/untemple.py <great.glb with the temple> models/great.glb` takes Tripo's small temple off her; `tools/gate.py models/great.glb
models/gate.glb` (python3.11, seconds) makes the gate: one arch under a red curved roof on three low round steps, a real way in, its light
white low in the middle and golden at the jambs, spilling on the floor; all colours, shade and light are in its points. It prints where
Ione lands, stands and is lost in the light (`GATE_ON`, `GATE_AT`, `GATE_IN` in `woman.gd`). `door()` in `gate` and `hero` must stay the same.
It is whole all round since the eye turns: behind the arch a round apse under a red half dome, with three lit windows; blind arches on the
piers' sides. `door()` goes by `EYE`, so the light is right wherever it is seen from. A gable with columns, tried beside it, still read as a temple.
