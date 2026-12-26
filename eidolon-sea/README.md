# The sea game in its new look (Godot 4.5.1, Compatibility)

One great woman of stone in the sea. The first level, from start to end.

**The logic, in three lines.** To wake her Ione must go in at the gate on her head. The great one's hands float on the sea, up and
down, and Ione can stand on one. If the sea goes over Ione, or the hand goes down under her, she is lost in the water.

**The sea is the thumb's** (the owner, 26/12: "I shouldn't have to take my finger all the way up", "I'd like some control of the water, it
shouldn't behave like rubber"): it moves as the finger moves, 1.8 times as far on the screen (`KEEN`; the whole way is about a third of
the screen), at once and without a spring (`SWIFT`; at rest 0.12 s after a flick), turns when the finger turns, and stays where it is left. One stroke never passes the
balcony's floor: it stops there, level with the hand, and a ring opens at Ione's feet; to go on, a new stroke. Over her feet it rises slowly and
only while the finger pushes, and it waits while she steps over to the hand: so nobody loses her by doing what the screen says. With Ione on the hand nothing
stops it on the way down: under the balcony's level it goes slower, she leans, and then she falls.

**To be lost** ("if I do something stupid Ione dies and it resets, for instance if the hand goes down again she falls into the water"):
`slip` (on the hand, its palm under -0.32: it turns down and she slides off), `drown` (the sea to her breast on the balcony), `gap` (the
hand leaves while she steps over). She falls, drops and rings, sinks and melts into the water (`lostp` in the sea's shader: dots, as she
faded first, read as noise); the sea goes back by itself; she comes out of her door; 2.4 s from the fall to the next stroke.
`tools/rules_check.gd` proves all this with real touches (`--fixed-fps 60`, `15`, `120`).

**The way** (2 strokes, 2 taps): up, her hand comes level with the balcony -> tap the hand -> up: it carries Ione to the gate -> tap the
gate -> she goes into its light, and the great one opens her eyes.

- `main.gd` everything; `Arm` only looks up, by the palm's height, the arm made ready for it (`models/arm_l.bin`, `arm_r.bin`: every
  point of sleeve, forearm and hand at 40 and 20 heights, read by the shader from two small pictures; `arms.json`: the joints).
- `shaders/`: `arm` (coloured by the way each point faces, from `tex/ball.png`, taken from her own robe and skin), `great` (stone over the
  sea, alive under it), `gate`, `sea`, `back` (sky, sun), `hero` (Ione; at the gate its light takes her).
- **The sea is one sheet without end** (the owner, 26/12: "more seamless, not like a cube of water"; it was a block cut out, with sides):
  it runs off every screen and melts into the pale air far behind her, its foot never level (`haze`), so no line shows; her height in it
  is told by the white line, the glow of paler water about her and the stone turning alive. She is seen under it blurred, more with depth,
  and lost through rose and mauve. The sun rises with it. Of three made side by side, the calmest. The blur's four neighbours share their
  looks by `dFdx`: a browser takes these roughly, so what comes out is held between nothing and white (else: white dots at her edge).
- **That it is water** (the owner, 26/12, of the first seamless sea, which read as mist: "can we make it a little clearer that it goes in
  and out of water?"). On the sea: a soft swell lying flat, its slopes taking the sky or the deep; the sun's broken road; a white hem of
  foam where the water meets her, a paler lace beside it, rings that leave her while it moves (`rip_t`, `rip_k`), all livelier for some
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

**Her arms** (the owner, of the first ones, bent by two bones: "the pose with the arms lowered looks completely unnatural"): `pose.py` says
how an arm stands when its palm is at a height (at rest nearly straight, the palm to the thigh, the fingers softly bent; at the balcony
the elbow at 60 degrees and the hand offered; at the top the hand bent over toward the temple, as one steadies a jar on the head); `cloth.py`
hangs a real sleeve on it (cloth by its lengths and weight, 25 s); `arms.py` joins sleeve, forearm and Tripo's hand and shades them (5 s).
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
Ione lands, stands and is lost in the light (`GATE_ON`, `GATE_AT`, `GATE_IN` in `main.gd`). `door()` in `gate` and `hero` must stay the same.
What always looks away from the eye is left out. A gable with columns, tried beside it, still read as a temple.
