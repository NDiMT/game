# Wake her (22/12): the sea idea made anew, in real 3D

The owner, of the first 3D version (`eidolon-tide/`): "the idea is good but what you made makes no sense" (what the water
does; nothing to solve; the scenery; why; "the flow is as if badly staged; it was more impressive when it was a picture").
Then, of the painted one with moving pieces: "it does not look very 3D", "I want it in 3D, but of very high quality".

## The game
- One figure, one still framing, from the front, toes to crown, the sea's line always in the picture.
- **One law**: what the sea covers lives and floats; what it leaves is stone, as it was.
- **One limit**: the sea stops at the small one's feet. **One wish**: "Wake her." (the sea over her eyes).
- **One gesture**: hold and drag, and the sea comes to the finger with all that floats on it; let go, and it falls and all is
  stone where it was. A tap: the small one walks (so she always walks on stone).
- **An arm rises only from the joint that is wet.** The elbow alone takes the hand to her breast; the shoulder is still dry
  stone. The small one steps off onto the sash, walks up to the neck, and from there the sea reaches the shoulder: the whole
  arm wakes, the hand comes for her and lifts her to the eyes.
- **The lock of hair** hangs before the sash and bars the way. Lifted from as high as the hand goes and left there, it is
  stone in the air; then, with the sea low, the elbow alone brings the hand down (the hair above stays) to the sash's end.
- The rules in one place: `tools/rules.js`. Harder boards for later (two puzzle makers' ten, solver-minded): laid from above;
  high water first; what carries you; the bridge behind her.

## The 3D, for nothing
1. The paintings (`paint/`, prompts in `prompts/`): the woman in marble; the same without her near arm and the lock; both
   alive under the sea ("NOTHING MOVES": they lie on one another within 2 to 4 px of 1536); each as a flat colour map without
   light; the empty sea and sky.
2. `normal.py`: the marble painting's surface normals by the open Lotus weights (Apache-2.0, `jingheya/lotus-normal-g-v1-1`),
   the whole at 960 wide, face, arm and lock closer; about a minute each on the processor. Red is to the left: flip x.
3. `bini.py`, `geo.py`, `geo_lock.py`: normals to depth (bilateral normal integration, which lets a fold end in a break).
4. `scene.py`: Blender: the relief as a true body with sides, seen from the painting's own eye so all lies as painted; the
   arm bent at elbow and wrist by its own bones; the lock along its line; the small one; sun, sky, light through the waves.
5. `comp.py`: the sea laid between the marble and the living picture.
The arm as a painted cut-out (`cut.py`, `parts.py`, `page.html`) was the step before; its page was never shown.
