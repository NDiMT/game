# The sea game in its new look (Godot 4.5.1, Compatibility)

One great woman of stone in a square of sea. The first level, from start to end.

**The logic, in three lines.** To wake her the sea must cover her eyes. The sea never rises over Ione's feet, so Ione must get
high first. Her hands float as anyone's do in the sea: they rise and sink with it while it is held, and stay where they are, as
stone, once the thumb lets the sea go.

**The way** (3 holds, 2 taps): balcony -> hold: her hand floats level with it -> let go -> tap the hand -> hold: it carries Ione as
high as it reaches -> let go -> tap the temple on her head -> hold: the sea goes over her eyes, she wakes.

- `main.gd` everything; `Arm` only looks up, by the palm's height, the arm made ready for it (`models/arm_l.bin`, `arm_r.bin`: every
  point of sleeve, forearm and hand at 40 and 20 heights, read by the shader from two small pictures; `arms.json`: the joints).
- `shaders/`: `arm` (coloured by the way each point faces, from `tex/ball.png`, taken from her own robe and skin), `great` (stone over the sea, alive under it, by the water's height at each point), `sea` (the cut block of water: its
  top, its two sides, the light in the deep; what is under it is seen blurred, more with depth), `back` (sky, sun), `hero`.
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

**Run**: `./run.sh 540x1170` ; `-- auto` plays itself; `LOOK='[{"n":"a","sea":3,"l":3,"r":3,"at":"hand"}]' SHOT_DIR=dir` takes
chosen stills. **Web**: `tools/deploy.sh <version> <site worktree>`; check with `node tools/page_check.js <url> <dir> <w> <h> <dpr>`
(it does only what the page's own words say), at dpr 1 and 3.
