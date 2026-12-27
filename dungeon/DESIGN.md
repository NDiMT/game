# DEAD PARTY (working title)
A first-person, real-time, online co-op ROGUELITE dungeon RPG for phones, 1 to 4 players, made in Godot 4.8. English text. The look is that of SENTENCE: four tones, big pixels, Bayer dither, skull heroes and its monsters.

Asked for, in the player's words: "a coop multiplayer dungeon rpg with the graphics that sentence had, in godot"; then chosen by them: real-time action, online with a room code, classic RPG ground (classes, weapons, loot; no spell-combining system between players), first person. They dislike poor or boring prototypes, walls of text and rule pages.

## THE LOOK CHANGED (added by the player; this section wins over everything below and above about looks)
In their words: "In general I would like it in colour, extremely detailed, with 3D pixel graphics, and awesome pixel lighting that makes atmosphere, and slightly more serious monsters, Dark Souls style."

So the four tones, the Bayer screen and SENTENCE's cartoon monsters are over for this game. What replaces them:

- **Colour and detail in real pixels.** Real 3D drawn at a low resolution with hard pixels, but finer than before (about 560 to 640 art pixels across a phone in landscape). Every surface has a painted pixel texture at one common pixel density (about 32 to 48 texels a metre, nearest filtering, no blur, no shimmer): cracked masonry, wet flagstones, rust, chain mail, rotten cloth, bone, moss, old gold. Cold, desaturated ground colours; warmth only from fire; one rare strong colour per place.
- **Light is the main actor.** Darkness is real. Torches, candles and embers throw warm, flickering light that falls off in visible pixel steps and catches edges through normal maps; cold moonlight comes in as shafts through broken windows with dust in it; shadows move; fog lies on the floor and swallows the far end; wet stone answers with glints and smeared reflections; bright things glow into the air around them. Light steps are few and clean (a painter's ramp with shifted hue: shadows cold, lights warm), never a smooth plastic gradient and never noisy.
- **Places**: ruined gothic architecture with weight and height: ribbed vaults, tall windows, statues without faces, tombs, roots, hanging chains, tattered banners, piles of armour. Lonely, sad, beautiful.
- **Monsters are serious**: tall, wrong, tired, dangerous. Armour, cloth, bone, ragged silhouettes that read at once against light. Slow threat, then sudden weight. No googly eyes, no jokes in their shape. What they DO in the game stays (hop and split, steal, charge, beam, roll, stamp, IT): only bodies change:
  SLIME = the Bloat (a drowned heap of bodies in one skin that drags itself and lunges; splits into Crawlers). BATS = Wretches hanging under the vault. IMP = the Grave Robber, hooded, thin, with a sack. HOUND = the Flayed Hound. WATCHER = the Lantern Saint, robed, its head a burning eye in an iron cage. BOULDER = the Penitent, a giant in stone plates who curls up and rolls. CLERK = the Executioner, blindfolded, with a seal as large as a gravestone on a haft. IT = the King Below: crowned, vast, a mouth where the chest should be, dragging a robe sewn from the dead. New: the HOLLOW, a dead soldier with sword and shield, the common enemy of a corridor.
- Our own designs and names in the game. The mood is that of Dark Souls; nothing of its characters, places, names, symbols or interface is copied.
- The heroes stay skeletons, dignified: real armour, cloth, weight. Dry humour lives in the words, not in the shapes.
- It must still run on a phone in a browser (gl_compatibility, no compute, few passes) and a fight must be readable at a glance: monsters are separated from the ground by rim light, value and warnings on the floor.

**Approved by the player** after the first pictures of the proof ("yes, this style, make the whole game like this"). The pictures of `dark/proof.tscn` are the measure for everything that follows; nothing of the old look stays in the finished game.

Bodies, in metres (what is drawn and what is hit are the same size; GAMEPLAY keeps the numbers in `game/table.gd`, the drawn figures follow them):

| kind in the code | in the game | height | radius | where |
|---|---|---|---|---|
| `slime` / `slimelet` | the Bloat / a Crawler | 1.5 / 0.6 | 0.75 / 0.36 | drags itself |
| `bats` | Wretches | 0.9 | 0.35 | hang, then fly at 1.25 |
| `imp` | the Grave Robber | 1.55 stooped | 0.4 | runs |
| `hound` | the Flayed Hound | 1.2 | 0.55 | |
| `watcher` | the Lantern Saint | 2.4 | 0.5 | glides just over the floor |
| `boulder` | the Penitent | 2.5 standing, a ball of 1.7 | 0.85 | |
| `clerk` | the Executioner | 2.9 | 0.8 | elite |
| `hollow` (new) | the Hollow | 1.8 | 0.42 | common |
| `it` / `grave` | the King Below / a Root of his | 4.2 / 2.0 | 1.7 / 0.7 | boss |

Triangles near / far (from about 9 m): common ones 9 / 2.5 thousand, big ones 14 / 4, the King 24 / 8, a friend 9 / 2.5. A whole picture in a fight stays under about 130 thousand.

## World
The four of you died down here yesterday. You are skeletons now, it is embarrassing, and the thing at the bottom of the dungeon is wearing your bodies. Go down and get them back. Dry, funny, short lines.

## It is a ROGUELITE (added by the player; this section wins over anything older)
In their words: "I would like it rogue, with per class items and skills. You choose which room you go to. It should also remind a little of Deadzone" (Deadzone: Rogue, a fast co-op first-person roguelite). Taken from it: pace, room after room, builds that change how you fight, individual loot, reviving friends under pressure. Not taken: its setting, names, look or texts. What its reviewers missed and we must have: items that TRANSFORM abilities, and rooms that do not repeat a handful of layouts.

- **A run** is a chain of rooms, not a maze. After every cleared room two or three DOORS open. Over each door you see what waits (the monster's silhouette, or a sign for elite, shrine, merchant, treasure, unknown) and what it pays (a skill, a class item, a weapon, gold, life). The party chooses by WALKING UP to a door: it opens when all living players stand at it, or after a short count when most do. No menus, no map screen; a small map shows the way so far and how far the boss is.
- First version: floor 1 = about 8 rooms and the boss IT, 10 to 12 minutes; floors 2 and 3 use the same machinery with new palettes, harder mixes and stronger bosses' forms if time allows, otherwise they repeat deeper.
- **Rooms start quiet.** The monsters have not noticed you: look, plan, place yourselves, strike first (a hit on an unaware monster hurts much more). Being seen, or the first blow, wakes the room and shuts the doors. Then one or two waves, 40 to 80 seconds. At least ten room shapes with height, cover, pits, pillars, traps and things that break or explode, mixed by seed.
- **Rewards are personal.** Each player sees and takes their own; nobody steals. A ping gives an item you do not want to a friend.

## Classes, each with its own skills AND its own items
Fast, snappy, first-person. Everybody can reach a target at range somehow. Each class: a main attack (hold to repeat), two skills on cooldown, a dodge, one role, one number to manage at most.
- **KNIGHT**: sword arcs; SHIELD (hold: block and push, and it can be thrown and returns), LEAP (land with a shock). Stands in front.
- **RANGER**: quick bow, holding draws a piercing shot; SNARE, VOLLEY. Kills from afar, loves unaware targets.
- **MAGE**: rapid bolts; FROST RING, FIREBALL. Crowds.
- **CLERIC**: a swinging censer that also throws embers; CIRCLE that heals friends and burns the dead, LIGHT that stuns. Keeps the party standing.
- **Skills change shape in a run.** For every class each of the four slots (attack, two skills, dodge) has at least three upgrades that visibly change it (the shield bounces between three monsters; the arrow splits; the frost ring follows you; the healing circle can be thrown on a friend), and two upgrades of one slot work together.
- **Class items**: at least eight per class that only that class finds, plus about twelve for everybody, in four rarities; the best ones bend a rule ("Your shield never comes back. You have six shields."). Weapons of a class come in three to four families that feel different, with elements: fire (burns, spreads), frost (slows, then shatters), spark (jumps between wet or close monsters), rot (weakens).
- Choosing: one of three cards after a room, short text (max 10 words), the game does not stop for the others. Things seen once are in the book.
- Between runs: teeth you brought back unlock new items and one starting choice per class. Light; a run is never won by grinding.

## Play
- Landscape phone, two thumbs: left half floating stick, right half drag to look, big attack button, two skill buttons, dodge, use. Generous aim help towards the nearest monster near the centre. Desktop: WASD, mouse, 1 2, space, E.
- **When you die your skull stays on the floor.** You still see from it. A friend picks you up and carries you under the arm; you look out from there and may BITE whatever comes close. When a friend holds you for three seconds, or the room is cleared, your body grows back with part of your life. All skulls on the floor: the run ends. Alone you get one second chance per floor.
- Pings instead of typing: hold use to choose HELP, HERE, LOOT, RUN.
- Monsters scale with the number of players. Joining happens at the next door; leaving is handled.

## Monsters (from SENTENCE; sources sentence2/src/creatures-*.js)
SLIME (splits), BATS (swarm, dive), IMP (steals gold and runs), HOUND (charges, flanks), WATCHER (eye that shoots from afar), BOULDER (rolls), CLERK or CENSOR as an elite. Boss: IT, the pile with the mouth, wearing pieces of you. Every attack is told clearly in advance. Unaware monsters sleep, chew, count, polish: each has a quiet habit worth watching. ELITES carry one rule (armoured, splitting, thieving, loud).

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

## Seen by the lead in a real run (Knight, film of 108 pictures): must be fixed before the game is shown

Whoever works on the game next owns this list; the checks at the end look for it by name.

1. **The camera goes inside monsters.** Fighting IT as a Knight, most pictures are huge flat pieces of its cloak: one sees neither the mouth, nor the hands, nor the warning. Sword range must leave the whole upper body of the monster in view: keep heroes out of the body (a solid radius that fits the drawn figure, with a push outwards), fade or cut what is closer than the eye can use, and let the sword reach far enough from there. From sword range one must see IT's mouth and both hands.
2. **Close slimes fill the screen with plain white.** At sword range a slime is a white area without a face. More distance, and less lamp light on things right in front of the eye, so that all four tones stay in use.
3. **In a corner nothing is readable.** Five slimes press the hero against a wall and overlap each other. Monsters must keep apart, only two or three attack at once, and the rest wait where they can be seen.
4. **The shield stands in the middle of the picture** while it is not raised, and hides exactly the thing being hit. Lower and further to the side when at rest.

Proof wanted: `tools/film.tscn` with `cls=knight` in a slime room and in IT's room (`path=1,1,1,1,1,1,1,1,1`); in at least 9 of 10 pictures of the fight the target's face or its warning can be seen.
