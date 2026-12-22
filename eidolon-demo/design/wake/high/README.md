# Wake her from the first camera (22/12)

The owner, of the side view with the water's line across it (`../first_3d.jpg`): "I don't like it, I'd want it much more
smooth and with a view like the first camera, where the real one shows through the water; look at some details"; then "I also
want reflections and maybe more detail in the texture"; then "I just want what is under the water to look normal, blurred".

- The first painting he loved (`../../absolute/stone_D_to_temple.jpg`, `alive_D.jpg`) cleaned of its little buildings, her
  eyes shut (`paint/`, `prompts/`), read into relief (the normals of `../tools/normal.py`; `tools/geo.py`: seen from above at
  26 degrees, her waterline held to one level plane, her body rounded a little), lit softly in Blender (`tools/scene.py`):
  marble, alive, and the marble turned over for her reflection. The painting's own light stays in the colours (about two
  thirds), true light over it.
- `page.html`: the sea laid at any height in one shader (her height over the sea and her nearness to the eye as two maps):
  marble above, one soft white line, under it she herself in her true colours, only blurred; her reflection on the open water;
  the eye goes a little round her all the time. Published at https://claude.ai/artifact/96bhntgkxJWBnv1JXfaqz8.
- `tools/prep.py F` makes the page's pictures from the renders (`tools/all.sh 1080 20 F`); `tools/pgt2.js` tries the page with
  touches. The scripts work in the scratchpad's folder `wake/`.
- Not yet: her arm moves (here she holds one pose), the game itself in Godot, a phone's own speed (the page lowers its
  resolution by itself when frames come late).
