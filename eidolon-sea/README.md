# The sea game in its new look (Godot 4.5.1, Compatibility)

One great woman of stone in a square of sea. The first level, from start to end.

**The logic, in three lines.** To wake her the sea must cover her eyes. The sea never rises over Ione's feet, so Ione must get
high first. Her hands float as anyone's do in the sea: they rise and sink with it while it is held, and stay where they are, as
stone, once the thumb lets the sea go.

**The way** (3 holds, 2 taps): balcony -> hold: her hand floats level with it -> let go -> tap the hand -> hold: it carries Ione as
high as it reaches -> let go -> tap the temple on her head -> hold: the sea goes over her eyes, she wakes.

- `main.gd` everything; `Arm` bends each arm by two bones to where the palm must be (`KL`, `KR`: the palm's place by its height).
- `shaders/`: `great` (stone over the sea, alive under it, by the water's height at each point), `sea` (the cut block of water: its
  top, its two sides, the light in the deep; what is under it is seen blurred, more with depth), `back` (sky, sun), `hero`.
- `models/great.glb` is ONE model made by Tripo from one picture (`../eidolon-demo/design/kore/ref.jpg`), 110k triangles. The three
  textures: `stone`, `alive`, `open` (alive, eyes open), all on the same surface, so nothing shifts as the water passes.

**How the model was made** (Tripo CLI, V3): picture -> `image-to-model` H3.5 detailed (65 credits) -> `model texture` with the
picture painted alive (20), and again with the eyes open (20). Then on this machine, in this order: `tools/thin.py` (the balcony a
little larger and open at the front, on the full mesh; then thinned), `uv.py` (new unwrapping), `ao.py` (soft shade), `live.py`
(the three pictures onto the new unwrapping, by the nearest place on the surface: a retextured model's points are in another
order), `soft.py` (hollows calmed, doors dark), `rig.py` (two bones and a hand each side) -> `models/great.glb`, `joints.json`.
What `rig.py` needs (`kore_thin.npz`, `kuv.npz`, `alive.png`) is kept in `../eidolon-demo/design/kore/src/`; the full mesh (2.5 million
points, 113 MB) is not: the tools before `rig.py` need it made or downloaded from Tripo again.

**Run**: `./run.sh 540x1170` ; `-- auto` plays itself; `LOOK='[{"n":"a","sea":3,"l":3,"r":3,"at":"hand"}]' SHOT_DIR=dir` takes
chosen stills. **Web**: `tools/deploy.sh <version> <site worktree>`; check with `node tools/page_check.js <url> <dir> <w> <h> <dpr>`
(it does only what the page's own words say), at dpr 1 and 3.
