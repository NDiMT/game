# DEAD PARTY (working title)
A first-person, real-time, online co-op dungeon RPG for phones, 1 to 4 players, made in Godot 4.8. English text. The look is that of SENTENCE: four tones, big pixels, Bayer dither, skull heroes and its monsters.

Asked for, in the player's words: "a coop multiplayer dungeon rpg with the graphics that sentence had, in godot"; then chosen by them: real-time action, online with a room code, a CLASSIC RPG (classes, weapons, levels, loot; no spell-combining system), first person. They dislike poor or boring prototypes, walls of text and rule pages.

## World
The four of you died down here yesterday. You are skeletons now, it is embarrassing, and the thing at the bottom of the dungeon is wearing your bodies. Go down and get them back. Dry, funny, short lines.

## Play
- Landscape phone, two thumbs: left half floating stick, right half drag to look, big attack button, two ability buttons, dodge, use. Generous aim help towards the nearest monster near the centre. Desktop: WASD, mouse, 1 2, space, E.
- A run: a generated floor of rooms and corridors with a minimap, chests, doors that lock while a fight lasts, one shrine, a merchant corner, a boss. First version: one full floor plus boss, about 8 to 10 minutes; floor number scales so it can repeat deeper with a new palette.
- Four classes, each one attack, two abilities and one role: KNIGHT (sword and shield; block, shove), RANGER (bow; volley, snare), MAGE (bolt; frost ring, fire burst), CLERIC (mace; heal circle, holy light that stuns). Fun alone, better together.
- Classic progress: experience shared by the party, level up picks 1 of 3 simple perks, weapon / armour / ring slots, loot in four rarities that visibly changes the weapon in hand, gold and a merchant.
- **When you die your skull stays on the floor.** You still see from it and can still talk. A friend picks you up and carries you under the arm; you look out from there and may BITE whatever comes close. At a shrine, or when the fight ends and a friend holds you for three seconds, your body grows back with part of your life. All skulls on the floor: the run ends.
- Pings instead of typing: hold use to choose HELP, HERE, LOOT, RUN.
- Monsters scale with the number of players. Dropping in between rooms is allowed; leaving is handled.

## Monsters (from SENTENCE; sources sentence2/src/creatures-*.js)
SLIME (splits), BATS (swarm, dive), IMP (steals gold and runs), HOUND (charges, flanks), WATCHER (eye that shoots from afar), BOULDER (rolls), CLERK or CENSOR as an elite. Boss: IT, the pile with the mouth, wearing pieces of you. Every attack is told clearly in advance.

## Look
Rendered in real 3D at low resolution (art pixels about 2 CSS px on a phone), then one screen shader: 4 tones, Bayer 8x8, dark outlines by depth, a palette per floor (crypt `#0b0a10 #2b2838 #8d8699 #ece5d5`, cistern `#06110f #143a38 #5fa08f #e2f3df`, archive `#120708 #47181c #c0604a #f6dfc0`). Flickering torches, fog to black, skulls in the walls. It must be recognisable next to SENTENCE's pictures. Dither must not crawl unpleasantly when the camera turns. Interface in the same style: Jacquard-like blackletter for names, a legible pixel font for the rest, paper and teeth.

## Online
Host authoritative for monsters, loot, doors; every player moves themself (smooth, no waiting), others are interpolated; hits are claimed by the shooter and confirmed by the host. One message layer over interchangeable transports:
1. `offline`: alone.
2. `room`: the web page's own channel (`window.Net` in web/index.html, on top of `claude.use("room")`, `room.join(code)`): each peer keeps ONE state object, at most 4 KiB, sent about 20 to 30 times a second, messages may drop, no history. So: absolute state, delta-free, compact, reliable events carried in it with numbers and acknowledgements. Anyone signed in may set presence; do not use emit topics.
3. `relay`: a tiny WebSocket relay (server/relay.js, Node, no dependencies beyond `ws` or none) with room codes, for the phone app and any other host. It only forwards; it keeps nothing.
A 4 letter code opens a room; joining is typing it. Expected delay 50 to 250 ms: everything must feel right at 200 ms with 5% loss.

## Hard technical facts (proved)
- `godot` is on PATH (4.8 stable), export templates are installed for web (no threads), Android and Linux. Renderer: gl_compatibility. No GPU here: use xvfb-run and software GL for pictures.
- The web page may not load a `.pck` and may not eval strings. The web build therefore ships the untouched engine (`index.wasm`, `index.js`, audio worklets) plus the project as readable files in `game.json` (`[{path,text}]`), copied into the engine's file system at `/` before start, with no `--path`. A working example is the lead's proof page. So at run time NOTHING may depend on the editor's import step or on `.godot/`: no class_name, no .import resources; use preload/load of .gd, .tscn, .tres, .gdshader and JSON text, PNG through Image.load_png_from_buffer (base64 in JSON or separate .png files), sounds made in code or WAV read by hand, fonts through FontFile.data. JavaScriptBridge.eval is forbidden; use get_interface("Net") and create_callback.
- The same project must open and run normally in the Godot editor and export to Android.
