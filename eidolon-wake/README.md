# Wake her (Godot 4.5.1, Compatibility)

The first level of the sea idea: a colossal veiled woman of marble kneels in a still sea. One law: what the sea covers
lives and floats, what it leaves is stone as it was. One limit: the sea stops at Ione's feet. One wish: the sea over the
great one's eyes. Hold and drag up lifts the sea, letting go drops it, a tap sends Ione to the other hand.

Play: https://ndimt.github.io/game/eidolon-waking/wake/

## Run and check
- `./run.sh 540x1170` on a screen that is not there; `-- auto` plays itself (`NO_MUSIC=1 ./run.sh 330x716 --fixed-fps 10
  --write-movie x.avi -- auto`); on a desktop `godot --path eidolon-wake`.
- `./shots.sh out.jpg look.json [WxH]`: stills of chosen moments, side by side (keys `n sea l r on wake zoom clear yaw tx t`).
- `tools/deploy.sh <version> <site worktree>`: web build, stamped, into the site's `eidolon-waking/wake/`.
- `node tools/page_check.js <url> <shots dir> [w] [h] [dpr]` plays the built page with real touches, doing only what it says.
  Run it at dpr 3 too: some of what breaks on a phone breaks only there.

## How it is made
- **Her body** is the painting itself in relief: `paint/marble.png` (no arms) and `paint/alive.png` (the same woman alive,
  an edit in which nothing moves), her surface's directions read from it by the open Lotus weights, joined into a depth,
  meshed (`tools/body.py`; her sides turn back round, so the eye may sway a little). `tools/looks.py` makes the pictures.
  `alive_red.png` is a repaint without the pale hem, used from her waist down.
- **Her arms** are real 3D with 24 bones, posed by the height of the palm through key places in `models/stage.json`
  (`tools/arm_build.py`, `tools/arm.py`); lit by the paintings' own light (`cap_marble`, `cap_skin`: for each way a surface
  faces, the colour the painting gives it there); veins from `paint/vein.png`. Her left arm comes from behind the mantle:
  what lies behind it is not drawn (`from`).
- **The sea** (`shaders/sea.gdshader`): she under it, blurred, fading by depth toward her foot and, at low water, toward
  her outline; the marble's reflection only on open water, never over her; hands are reflected only close to the water.

## Phones: what must stay so
- Never `scaling_3d_scale` in a browser: the sea loses the depth it reads and turns to blotches (4.5.1, WebGL2). The canvas
  itself is kept to 1080 across (`web/head.html`), and a slow phone gets a smaller one (`window.wakeQ`, `_pace`).
- An iPhone numbers its touches at random, never from 0: follow the finger that pressed, whatever its number.
- The music in a browser is the page's own streamed player (`web/still_sea.mp3`, begun in the first touch), not Godot's:
  decoding it held the first frame and took some 180 MB. After changing `web/head.html` copy it into `export_presets.cfg`
  (`html/head_include`).
- The noise is a picture (`tex/noise.png`), one look in place of four hashes; every surface that asks for the sea's height
  must read the same.

## Whose
Arms' anatomy: MakeHuman/MPFB assets (CC0), as packed in `anny` (Apache-2.0). Surface directions: Lotus (Apache-2.0).
Type: Cormorant Garamond (OFL). Paintings, Ione and the music are our own.
