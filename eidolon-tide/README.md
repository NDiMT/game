# EIDOLON: the sea that is your thumb (3D)

The great one lives only in the water, the small one only out of it. Drag: the sea. Tap: Ione's step. One body, one journey:
up her to the tree on her head, and back down.

- **The hand**: under the water it comes to Ione's feet; with Ione on it, it lifts her as high as the water goes; where the water
  leaves it, it is stone. Her arm reaches no higher than her shoulder. When Ione is in the boat it comes under the boat.
- **The boat** stands on the water at its own mooring: whoever is in it is never covered.
- Three puzzles, proven by `tools/puzzle/legs.py` with the game's own rules: the hand, the boat, letting go.

`main.gd` is the whole game; `shaders/` marble or alive exactly at the waterline, the live sea at any height, the small one.
`models/` is made by `tools/`:
1. `tools/sculpt/` the body and the arm from paintings (`eidolon-demo/design/absolute/model/`), then its living skin: `portrait.py`
   renders the sculpture from the game's eye (turn -24, pitch 27), the image model paints it alive (`prompt_living.txt`),
   `lay.py` checks and lays it.
2. `tools/finish_body.py` (fewer faces, the shade of her folds, the skin's places), `tools/glb.py`, `tools/finish_arm.py` (two bones).
3. `tools/build_stage.py` finds by rays where everything built on her stands: temple, stair, terrace, landing, quay, jetty, boat,
   the hand's places, `stage.json`. Another body only needs its few places set and a new run.

Play itself: `godot --path eidolon-tide -- auto` (`SHOT_DIR` keeps stills, `LEG=1|2` begins later; on the web `#2`, `#3`). Chosen
moments: `LOOK='[{"n":"a","sea":10,"at":"palm","u":1}]' SHOT_DIR=... godot --path eidolon-tide`. The web build: preset "Web",
checked by `node tools/page_check.js <address> <folder>`, which does only what the hints say. After a new picture: `--import`.
