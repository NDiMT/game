# DEAD PARTY (working title)
A first-person, real-time, online co-op ROGUELITE dungeon RPG for phones, 1 to 4 players, made in Godot 4.8. English text. The look is that of SENTENCE: four tones, big pixels, Bayer dither, skull heroes and its monsters.

Asked for, in the player's words: "a coop multiplayer dungeon rpg with the graphics that sentence had, in godot"; then chosen by them: real-time action, online with a room code, classic RPG ground (classes, weapons, loot; no spell-combining system between players), first person. They dislike poor or boring prototypes, walls of text and rule pages.

## THE THIRD ROUND (the player has played the second; this section wins over everything else in this file)
In their words: "The shield as it is now is a bit of a cheat: you hold block and release when it is full, and that is all you do, broken. Also the ranger makes a strange movement when you prepare the bow, and is slow to start shooting. I also want the enemies to drop a great variety of loot, weapons and armour, the whole set separately, helmet, gloves, armour, boots. And every so often it takes you to a room where you fill up some health and can buy 3 random weapons from a blacksmith. The weapons shall have 5 levels of rarity and, as I said, enormous variety."
Also settled: the picture in pixels at 844 across (`pixels=1`) is THE look; the two other styles stay in the settings.

### A. Two mends (first, on their own, quickly)
- **KNIGHT: "Take the blow, give it back" must be earned.** One gauge, five notches; they are guard AND power. A room begins with two lit.
  - HOLDING the shield lights nothing. Every plain blow it stops PUTS OUT one notch. With none left the next blow breaks the guard: the shield flies aside, half the blow gets through, two seconds without it. Heavy blows (Table.HARD) break the guard at once unless parried.
  - Notches are lit by fighting: a PARRY two (raised in the last 0.3 s; the button says PARRY), every third sword blow that hits one, a kill one. They do not fade in a fight.
  - Letting go only LOWERS the shield and keeps the notches. It is a BASH only within 0.8 s after a parry (the button says LET GO), or when all five are lit (the button says so, the shield burns): then all notches go into it. So a bash is the answer to a good parry, never to waiting.
  - A raised shield can be held up again and again but raising it costs 0.35 s in which nothing is parried, so that tapping quickly is no parry either.
  - Bash strength comes down so that five notches hurt a crowd badly and empty no room by themselves. Lessons, cards, items (ironjaw, saw, mirror, brace, embered, ricochet ...), bots, straw man and texts follow.
- **RANGER: one PULLS the string.** (Corrected: the pull had been taken away; it is what the class is about.) Bow and longbow only; crossbow, knives, repeater and chakram shoot when pressed and go on while held.
  - PRESS: in that very frame the right hand begins to pull. HELD: back to the cheek, full after 0.45 s (bow) or 0.7 s (longbow), divided by haste, and it STAYS there: one aims with it, it never shoots by itself and never falls back. LET GO: the arrow leaves in that very frame, whatever was pulled.
  - A TAP is a quick arrow, at once, as fast as one every 0.3 s; one a little too early is remembered. Strength grows with the pull, from the plain arrow to 3.4 times that (longbow 2.6); only a full one is heavy and goes through everybody. A second of either is worth about the same against one who stands still; full pulls are for rows, giants and far away.
  - Full: a small sound, a glint on the arrowhead, the ring round the button is closed and says LET GO. A dodge, a snare or a volley eases the string, no arrow is lost, and whoever still holds goes on pulling. A lost finger or death lets the string go slack; nothing flies.
  - Nothing swings across the picture and nothing is raised first: the bow stands in one calm place, the string and the hand move.

### B. LOOT
1. **Five rarities for everything one finds**: 0 COMMON (bone grey), 1 UNCOMMON (green), 2 RARE (blue), 3 EPIC (violet), 4 LEGENDARY (burning orange). Name, colour, border, light and sound are the same everywhere: beam on the floor, card, shop, hero page, rim of the thing in the hand. Items and skills take the same scale (old plain/odd/fine = 0/1/2, old cursed = 4 when it changes everything, 3 otherwise; their price stays in the text).
2. **Weapons, enormous variety.** A weapon = family x element x rarity x traits x look, all from its id `w:<family>:<element>:<rare>:<seed>` (the same id is the same weapon on every machine). Six families for each class (new: knight `axe` `greatsword`, ranger `repeater` `chakram`, mage `orb` `lantern`, cleric `mace2` (a morning star, name Star) `icon`), each really used differently. Traits by rarity 0/1/2/3/3 out of at least 40, short and felt in the hand (goes through one more, every fifth blow bursts, more against the burning, kills give speed, hits steal life, two shots at once, longer reach, the last blow twice ...), plus rolled numbers (damage, quickness, crit). A LEGENDARY has its own name, one dry line and ONE power nothing else has: four per class at least. Name from traits ("Hungry Frozen Axe of the Queue"), at most 28 letters. Three visible makes a family (blade, metal, cord, glow) by seed; element and rarity show on the weapon.
3. **Armour, four pieces**: HELMET, ARMOUR, GLOVES, BOOTS, each found on its own: id `a:<slot>:<set>:<rare>:<seed>`. Slots `helm chest hands feet`. Twelve SETS (two for each class, four for everybody), each with a name, a look (metal, cloth colour, shape of helmet), an idea; two pieces of a set give a small thing, four a great one that changes how one plays. A piece gives armour (less hurt) by slot and rarity and 0 to 3 traits (life, step, cooling, a longer dodge, thorns, gold, kinder healing ...). One sees it: gloves on one's own hands, helmet and body on friends and on the class screen.
4. **Monsters drop it.** Each hero has loot of his own, only he sees it (rolled on his machine from seed, step, monster id and himself: nothing travels). About one in four ordinary monsters, always an elite (better), the King three (one at least epic), chests, urns rarely; about 2 to 4 things in a large place. It lies on the floor with a beam of its colour and hums; legendary: a bell and a longer beam. Walking near shows a small card beside the thing: name, what it does in at most three short lines, and against what one wears: arrows up or down for damage or armour, no table of numbers. USE = wear it, the old one is melted into gold at once. Walk on = it stays; when the room is left all that lies there is melted into gold by itself (rarity decides how much). No bag, no sorting.
5. **Hero page** in the pause: the figure with the five things worn, their rarity, traits and the sets one has begun. Reads at a glance on a phone.
6. **THE FORGE.** Twice a floor, whatever door one takes: in the middle and right before the King. A safe, warm room of its own: a great fire (kneel at it once: 40 percent of life back), a dead blacksmith at the anvil who works, looks up, says one dry line, and THREE WEAPONS of the hero's class on the wall, random, of different families, at least one rare or better, to be bought with gold by walking up to them; each hero sees his own three. A floor has 9 steps now: large, small, quiet, large, FORGE, hard, large, FORGE, King.
7. **Balance**: what one finds deeper is stronger (floor 2 and 3 have their own level), monsters keep step; a hero with good things feels it at once; nobody without luck is lost. Gold is enough for one weapon in two forges, and one saves for the better one.

## THE SECOND ROUND (wins over everything below, except about looks)
In their words: "Can we make it less pixelized? Also the rooms, maybe larger, like Deadzone? With a variety of enemies scattered about? And maybe some of them exterior? And not all rooms with killings, maybe some random encounters? And basically I want more classes, and also for them to have more meaning, e.g. the warrior's shield, I do not understand exactly how it works."

**First step now (the player wants it soon): 1 to 5 with fewer pieces (five large places, two of them outside; three encounters), and of 6 only the KNIGHT.** The other three classes stay as they are, the four new ones come later.

1. **FINER.** The picture is no longer coarse. About 1266 art pixels across on a good phone (px 2 at 2532), 844 in the middle, 600 at the lowest. Surfaces get finer texels to match (about 96 to 128 a metre near the eye; filtered, no shimmer), colours run in many more steps, no visible dither, no staircase edges on hands and faces. It stays painted, dark, sharp and rich, the same places and figures; it must not become plastic or blurred. The interface keeps its size on the glass and gets finer with the picture.
2. **BIG PLACES.** A fighting place is 36 to 60 m across, not 18: several parts that flow into each other (hall and side aisles, gallery above, broken bridge, court with a crypt under it), two or three ways round, three heights, long views with something worth walking to, cover all along. Small rooms remain for quiet things. The hero is quick enough that it never feels like walking (dodge, a run after 1.5 s out of a fight).
3. **SCATTERED ENEMIES.** No more "all in one room, then waves". Eight to eighteen monsters live there in PACKS of one to five, mixed kinds, each pack in a place of its own doing something of its own (sleeping, feeding, praying, patrolling between two points, standing guard on a height, hanging under a bridge, digging). They notice by sight and noise, one pack at a time; a loud thing calls the next. One may sneak, choose the order, use a height, a keg, a bell. What clears a place varies: all packs; three roots to cut; the bearer of the key; hold out at a gate; bring the light across. Never more than about 7 awake at one player.
4. **OUTSIDE.** About a third of the places lie under the open sky: the graveyard of the cathedral under the moon, a ruined cloister in rain, the battlements and a bridge over the abyss in wind and snow, a dead wood with hanging lanterns. Far silhouettes, clouds before the moon, mist between graves, weather. As beautiful as the nave, and light enough for a phone.
5. **NOT ALL KILLING.** A floor is 8 steps: 4 or 5 fights, the rest something else, the King last. Besides shrine, merchant, treasure there are ENCOUNTERS: short scenes one plays with the hands, with a real choice and a price, dry words, no menus of text (see list). Some doors only show an eye: one does not know.
   A Hollow in chains who begs (free him: he fights beside you this floor, or he does not). A game of bones with a dead gambler. A well that wants something and gives something. A giant asleep on treasure: take what you dare, every piece is a noise. A bridge that falls behind you. A choir of candles to be lit in the order they sing. A grave with your own name and what you lost last time. A blood altar: life for something better. The carrier who asks you to bring his lantern through the dark unbroken. A mirror: one short fight with yourself.
6. **CLASSES THAT MEAN SOMETHING.** Eight, four of them new. Each has ONE IDEA that fits in a sentence, one gauge one sees in the hands and on the button, and three buttons that feed that idea. Whoever has never played understands it from the first fight: the class screen says the sentence and shows it happen; the buttons carry a word (HOLD, READY, the count); the first fight teaches exactly that one thing; doing it right is seen, felt and heard.
   - `knight` KNIGHT. *Take the blow, give it back.* Gauge: GUARD, five notches glowing on the shield. SHIELD: hold it up as long as you like (you walk slowly), nothing from the front gets through; every blow it takes lights a notch. Raised in the last quarter second before the blow: PARRY, a bright ring and a bell, the attacker reels wide open, two notches. Let go: BASH, as wide and hard as notches are lit (none: a shove; five: the room falls over). Heavy blows push a shield aside unless parried. LEAP: land with a shock. The thrown shield is no longer the tap, it is a card.
   - `ranger` RANGER. *Mark it, and everything hurts it.* A held shot MARKS (one at a time, seen by all through walls): hits on the marked are critical for everybody; when it dies the mark jumps on, and each jump without being hurt grows the reward (gauge: up to five feathers). SNARE holds one or a group. VOLLEY rains on the mark wherever it is.
   - `mage` MAGE. *Burn high, then freeze it off.* Gauge: HEAT, up the arms. Every bolt and FIREBALL makes hotter, hotter hits harder; at the top the hands catch fire and hurt you. FROST RING throws all heat off at once: the hotter, the wider and longer it freezes. Frozen things shatter from fire.
   - `cleric` CLERIC. *Every blow is a prayer saved up.* Gauge: EMBERS in the censer, filled by hitting. CIRCLE spends them all: heals and shields friends in it, burns the dead in it, longer with more embers. LIGHT blinds and stuns, and shows weak ones. Alone she is as good as with friends.
   - `butcher` BUTCHER (new). *Your own blood is the price.* The less life, the harder the cleaver (gauge: blood up the blade). HOOK pulls one to you, or you to a giant. FRENZY costs life by the second, everything is fast, and every hit gives some back.
   - `thief` THIEF (new). *Never from the front.* Two knives; from behind or on the unaware three times as much (a small eye over the monster shows whether it looks at you). SHADOW: throw a knife, press again to stand behind whom it hit. VANISH: nobody sees you for three seconds, the next stab is the worst. Robs whom she stabs in the back.
   - `digger` GRAVEDIGGER (new). *The dead work for you.* Shovel, wide and slow. RAISE: dead monsters leave a glowing grave for a while; up to three get up and fight for you (gauge: three small skulls). SEND: they run at what you look at and burst.
   - `doctor` PLAGUE DOCTOR (new). *Let it spread, then pull it out.* Needles make ROT that is counted on the monster and jumps when it dies. FLASK: a cloud that spreads it and hides friends. CURE: tears all rot out of everything near at once: harm for them by the count, life for the party.
   Deeds the hands and figures must know, besides those there are: knight `parry`, `bash` with strength 0..5; mage `overheat`, `vent`; ranger `mark`; cleric `bless`; butcher `chop` `chop2` `hack` (third, heavy) `hook` `reel` `frenzy` `frenzyend`; thief `stab` `stab2` `backstab` `knifethrow` `shadow` `vanish`; digger `shovel` `shovel2` `dig` (third, heavy) `raise` `send`; doctor `needle` `needle2` `flask` `cure`. The gauge goes to the hands as `hands.gauge(k)` 0..1 and to a friend's figure as `gauge(k)`. New classes stand at the END of `Table.CLASSES`, the number travels.
   Families of weapons: butcher `cleaver` `axe` `hooks`; thief `knives` `sickle` `needle`; digger `shovel` `pick` `lantern`; doctor `syringe` `scalpel` `bellows`.
   A party is still at most four; two of the same class are allowed.
7. A floor should take 12 to 16 minutes. The first fight of a new player is easy.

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
