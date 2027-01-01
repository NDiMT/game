# ALL HANDS BELOW: the vision
DESIGN, 02.01.2027. BRIEF.md wins over this file, this file over opinions. Numbers live in `data/*.json`, not here. Text in the game is English and short. Parts marked **BUILDERS ONLY** never reach the player in words.

## 1. Title and pitch
**ALL HANDS BELOW.** Two web searches (02.01.2027) showed no game of that name ("All Hands", "All Hands on Deck" exist, so a real trademark check is due before any shop). It sounds like a shout on a ship, like a team, and it is the truth in plain sight. Alternatives, no game found either: **FIVE BY THE FIRE**, **LIGHT DUTIES**.
Pitch: *Four strangers from a night ferry wake in a beautiful country that is slightly wrong, and must gather, build, cook and keep a fire through the dark. Every night something out there counts them, gently, and every night it is one short.*

**The frame is the classic one**: empty pockets, day dusk night, hunger health mind, seasons, a base. Nothing has to be explained. Everything of our own lies in the contents and in the mystery. On top of it, met by walking into it and never needed to survive: people to learn from, paths that cost something, fights with weight, rites, defeats that go on (section 14).

## 2. The world
One island in a warm shallow sea, the same seed for everybody; 160 x 160 m in this round, 300 x 300 in the full game. Six lands; three now (*).
| land | what it is | what one comes for | what one fears |
|---|---|---|---|
| **Honeygrass*** | wide meadow, gold over green, coral edges | grass, berries, roots, petals, Thatchers | too far from wood when the light goes |
| **Tallow Wood*** | tall trees with lit leaves, mushrooms below | logs, resin, mushrooms, the Cots | Skulks, fire that spreads |
| **The Clatter*** | height of slabs, slate blue, coral lichen | stone, flint, salt, shells | Clinkers; no wood for the night |
| **Glimmerfen** | marsh of glass reeds, glowing water | reeds, slow fish, lamp-moss, medicine | ground that gives way; leeches with manners |
| **The Wrack** | long shore of things washed down: ribs of a ship, doors, bathtubs | brass, glass, planks for nothing | the tide, which comes from the wrong side |
| **The Kettles** | black chimneys of stone that smoke and whistle | heat in Frost, iron, blue clay | steam on a beat; the ground is thin |
Common to all: pale paths nobody walked. Things in the wrong size (a teaspoon seven metres tall). Roofs, hats, tree crowns perfect; the lower part guessed.
Sizes, colours, densities, places: `data/lands.json`. Three long sandbars under shallow water reach out from the island now; they are the later lands.

## 3. Day, dusk, night
- A day is 8 minutes: dawn 24 s, day 261, dusk 75, night 120 (longer in Frost).
- **Dawn**: a net of light ripples over the ground for 20 s. Nobody comments on it. Night damage is over, flowers open, footprints can be read.
- **Dusk**: coral and lilac; one low note. Skulks howl from the second day on. Somebody's fire is seen on the Clatter.
- **Night**: teal and deep blue, always readable. Light is a circle. Inside: cook, mend, sit, talk. Outside: **the hand.**
- **Full darkness**: 0 s one slow beat in the ground; 1.5 s lights the size of plums come down in a curve, one for each living player and one that is out; 5 s the first touch (-40); every 4 s again. Dead after 13 s. Any light makes it draw back, politely. It never breaks a thing. Cause of death on the screen: **"Counted."**
- **Deep night**, every third: fires burn 1.4 times as fast. Sign at dusk: all flames lean the same way.

## 4. Three meters (all about 100)
- **Hunger** -96 a day, a little more when working. Empty: -0.5 health a second, 200 s.
- **Health** comes back by food, sleep, poultice. Never by waiting.
- **Mind** falls at dusk, at night, in the dark, from raw and rotten food, near the dead. Rises with flowers, tea, cake, sleep, a stool by the fire, friends, dawn.
- **Low mind shows the truth** (own look, no monsters from nowhere): below 65 the ripple of light stays all day; below 45 bubbles leave your mouth, plants sway together and the list of friends has five names; below 25 silver fish swim between the trees and bite when you stand still; below 10 firelight protects to only 0.6 of its circle. Some secrets are seen only like that, so a clever player goes there on purpose.

## 5. Four seasons, four dangers, four rare giants
| season | days | danger | answer | giant (one, near its end) |
|---|---|---|---|---|
| **Still** (start, mild) | 12 | **fog** that closes the paths and moves the landmarks by a few metres | lamps on posts, shells in strings that clink | **The Furrower**: goes under the ground like a plough. Ruins a base, leaves the best soil |
| **Frost** | 10 | **cold**, long nights, fish and bushes frozen | thatch clothes, hot stones, pit, soup | **The Wickmoth**: a stag on moth's legs that drinks fires. Feed it a lamp and it leaves |
| **Spate** | 12 | **water rises** 2 m and takes the meadow for two days, twice | build high, posts, raft | **The Tenant**: a crab in a house with lit windows, looking for a better one. Yours |
| **Bloom** | 10 | **pollen**: everything grows, paths close, food rots twice as fast, who breathes it falls asleep | mask, clearing by fire, salt | **The Drowser**: a hill with flowers that walks in its sleep. Wake it and it is sorry; do not wake it |
Giants can be fought by four, fed, led or slept through. Each leaves one thing needed at the end.

## 6. What one does
- **Gather**: grass, twigs, berries, roots, petals, mushrooms by hand; trees with the axe, stone and salt with the pick, stumps and whole bushes with the spade. Bushes can be moved home.
- **Trees** grow sprout, young, grown, old; cut ones leave a stump; nuts and cones are planted. Tulipwood gives nuts, Wrackpine resin and burns like a torch. **Fire spreads** from tree to tree, tuft to tuft; burnt trees give charcoal, the best fuel and the heart of Ember Oil. It works as a weapon, once.
- **Two workshops.** *Crank Bench* (now): turn the handle, have ideas: spear, planks, chest, pot, farm bed, bed roll, lamp, clothes, pack; then knives, mauls, slings, shields, slate and hide, oils, traps; and mending. *Engine Bench* (later, from brass and glass of the Wrack): oven, cold box, raft, glass, diving gear, the machines of the mystery. What one has made once at a bench one can always make. **The list grows with the pockets**: what needs a thing one has never held is not in it (`shows` in `data/recipes.json`), so it begins with 13 lines and grows to 40.
- **Shell Pot**: three things in, one dish out, by their kinds (`data/dishes.json`, 12 now, 40 later). Bad mixes make **Regret**. The pot is worth 1.3 to 2 times the parts: needed by four, not by one.
- **Farm bed**: bury food, get three back; muck makes it quick. **Snare** near a hole, better with bait. **Rude Plank**: lies there, then it does not; friends too. **Drying frame, oven, fishing line, walls and gates, signs, beds**: full game.
- **Food rots** into muck; muck feeds beds and, in despair, people.
- **Clothes on four places** (head, body, hands, feet), a **pack** on the back, a thing in **each hand**. Each piece does something else than stop teeth: quiet, loud, warm, steady, loved by a bird (section 14.4).
- **Light**: torch 75 s; campfire (one filling never lasts a night); fire pit (holds a whole deep night); resin lamp; hand lamp for the other hand.
- **Falling by mistake is clear**: each has a sign at least 0.6 s (a blow; the heavy ones 1 to 1.5), 5 s (dark), 200 s (hunger) before.

## 7. Animals with lives of their own (`data/creatures.json`: also their signs, balance, weak sides)
- **Thatcher** (herd): a low beast with a roof of straw growing on its back and a sad mouth. Hit one and all turn round, slowly, together: for one person never a fight, always a mistake. At night they stand in a ring, heads inward, and hum. Thatch can be pulled off sleeping ones, 1 in 4 wakes. Who stands still among them for 20 s has made friends for good.
- **Clinker** (nest): a fist of slate on six legs that folds into a stone. Blades slide off; a maul, a hatpin or brine does not. Its heap grows; leave it three days and it is a fortress.
- **Filch** (thief): a bird on stilts, bill like two spoons, walk of a landlord. Strolls through camp, takes one thing from the ground, never from a chest or a closed trunk. Everything lies in its hoard. Wear its feathers and you are a colleague.
- **Skulk** (hunter): fox's legs, pike's head. From the second dusk, by twos. Circles the light; one holds your eye, one walks round. Jaw opens sideways = snap; lies flat and is silent = leap. Takes thrown meat and may leave. Drags who falls to its Larder.
- **Hopkin** (pest and supper): a pear on one leg, one leaf for an ear. Buried it looks exactly like a root. Eats farm beds.
- **Nib** (pest below): a thumb of grey moss on too many feet; eats what you wear, not you. Fears light. Lives in lost luggage.
- **The Attendant** (boss, below): twice a man, four patient arms, a brass bell where the heart would be, your hat on its hat rack. Sorts what comes down. Asks before it takes (section 14.9).
- **Bystander** (uncanny): a good hat and good shoulders, standing with its back to you at the edge of the light, each night three metres nearer. Walk round it and it has turned. Touch it: a wet patch and a small present, sometimes the hat. Build five stools and it sits on the fifth. It has no voice yet; it is listening to yours.
- Later: *Lantern Drifts* (harmless, float in by the hundred on one night), *Old Bailiff* (a heron that walks the tide line and weighs things), leeches with manners, the four giants. (The Mumblers that repeat your last remark are gone: that is now what the Bystander learns to do.)

## 8. People: passengers of one ferry, none of them a hero
Four now; the other four lie asleep in the full game and are woken, one in each later land and one in Frost. All 644 remarks of this round: `data/people.json`; there too where each one leans (`leaning`: learns that path at half price) and the three sentences he can give away (`words`).
**Odile Marrow, undertaker*.** Tall, purple cape. *Good*: night hardly touches her mind, wakes friends for free. *Bad*: little life. *Voice*: serene, measures people.
"Five foot ten, with handles." / "A very small headstone." / "It went peacefully." / "Everyone still here? How unusual." / "I would rather not be my own next appointment." / "Vacant possession." / "Bad for business. Give it here." / "A return. In my trade we only sell singles." / "Mourners. No. Listen again." / "Four strokes. Whoever kept count was not finished."
**Barnaby Pell, night postman*.** Blue cap, sandy beard, red satchel. *Good*: four more pockets, quick. *Bad*: always hungry, Skulks pick him first. *Voice*: resigned, official.
"No letterbox. I checked. Force of habit." / "I am not signing for that." / "He's queueing. There's no queue." / "Final notice from the stomach." / "I'm marked 'damaged in transit'." / "Night shift. Overtime. Who do I write to?" / "It had my number. Nobody has my number." / "It's raining luggage. Finally something in my field." / "I've licked better envelopes." / "I knocked. It knocked back. Then once extra."
**Tuva Brandt, ship's stoker*.** Broad, soot, copper plait. *Good*: chops and mines half as fast again, her fires last longer. *Bad*: afraid of the dark. *Voice*: four words.
"Wet boots. No ship. Fine." / "You or me, stone. Me." / "Light the fire. Now, not soon." / "No. I have a fire to look at." / "Smoke, but no draught. That chimney is lying." / "Things don't fall like that. Not in air." / "Crab. No. Stone. No. ...Supper." / "Who was on watch?" / "Smells like work." / "Who's on the bridge? Somebody is on the bridge."
**Lucian Fosk, restaurant critic, dismissed*.** Mustard coat, monocle. *Good*: sees what the pot will make, his dishes feed a fifth more. *Bad*: weak arms, bad food offends him twice. *Voice*: acid.
"One star, for the silence." / "Under-dressed." / "I have been served this. As bread." / "Thread count: one." / "I have ended careers for less." / "That man has not ordered." / "I have been felt like a melon!" / "A pear that screams. Serve pink." / "I am, I fear, medium rare." / "I said nothing. That IS the review."
**Perpetua Lund, card sharp, 79.** Lace, steel, sleeves. *Good*: one find in six is double. *Bad*: slow, no running. *Voice*: sweet, and lying.
"Pick a tree, dear. Any tree." / "I have an ace for this. Several." / "Oh, I never gamble. I know." / "My knees folded in spring." / "That bird deals from the bottom." / "Somebody here is bluffing. It's the house." / "Five at the table. I count four. I always count." / "Grandmother needs that log more than you." / "I've been robbed by better." / "Night is only the back of the card."
**Magnus Ode, tenor without a voice.** Enormous, silk scarf, whispers. *Good*: conducts: herds calm, friends near him work faster. *Bad*: every blow makes noise and draws things. *Voice*: whispered grandeur.
"Ssh. I am saving it." / "This meadow has terrible acoustics." / "They hum in B flat. Amateurs." / "I died eleven times in Milan. Applause each time." / "A house with no stage door. Barbaric." / "Darkness. And nobody coughs. Eerie." / "I shall eat for two octaves." / "That was a five-knock cue." / "My public is mostly grass." / "Exit, pursued by a fish."
**Dr. Imre Salt, vet, struck off.** Long gloves, kind, unshaven. *Good*: tames, heals, reads tracks. *Bad*: loses mind for each harmless creature killed. *Voice*: gentle, unprintable anecdotes.
"Say aah. All of you. Which end is it?" / "I only treat those who cannot complain." / "One leg. I have done more with less." / "It is not angry. It is badly designed." / "That is a pike on a fox. Who signed for that?" / "I would prescribe rest. And a door." / "Healthy pulse. That was the ground." / "Never operate on a friend before tea." / "It bit me. We are making progress." / "They struck me off. The cows wrote letters."
**Hesper Vane, clock mender.** Small, magnifier on the brow, pockets that tick. *Good*: builds with a third less, mends machines. *Bad*: cannot sleep near a broken thing. *Voice*: exact, worried.
"It is ten past something." / "Eleven steps. It wants twelve." / "The night runs a hundred and twenty seconds. I checked." / "Who wound the birds?" / "This gear turns nothing. On purpose." / "Every tree, the same knot. That's tooling." / "I can fix that. I must fix that. Move." / "Four strokes and no fifth. That itches." / "Late. Everything here is exactly late." / "The ground ticks. Slowly. Every four seconds."

## 9. Falling and coming back, and why four are better than one
**Nobody is dead for good and no world ends.** What one loses is time, things, pride and the evening's plan. All of it: `data/defeat.json`.
- **Down.** Health 0: you lie there, and with friends near you become an **Absent** for up to 60 s: pale, in stocking feet, tied to within 20 m of yourself. Sees hidden things, blows on a fire (+6 s), shakes a last berry from a bush, costs the living a little mind, can let go.
- **Lifted**: a friend's two hands, 5 s, health 15, longer each time that day. Smelling salts, 3 s, health 50: made *before* they are needed. (Carrying him on your back: full game.) Alone, salts in your own pocket go off once by themselves.
- **Nobody came**: then the story takes a turn that belongs to who beat you and where (section 14.7). The dark tucks you into a Cot. The Skulks hang you in the Larder. The herd stands round you all night, sorry. Your pack lies where you fell, for everybody to see.
- **A crease**: each such turn takes 10 off the most health you can have, three at most, a night on a bed roll or a Midnight Cake takes one away. **The time is lived**: alone, whoever falls at dusk or at night wakes at dawn, as hungry as the night would have made him. So falling is neither a carriage nor a way to skip the dark, and nobody wakes alone in the dark without a light.
- **The Cots** are no longer lives. Five of them; four fit; each is good for one tucking in and then has a crack. After that one wakes on the bare stone.
- **Better together by nature, never by a lock**: one holds the lamp while one swings a maul with both hands; Skulks go round, so somebody must stand behind you; a fire for four costs the same as for one; four hungers need the pot; a hand must lift you; two errands fall on the same dusk; four arms want four different presents; sleeping makes the night run only when all lie down; two knock at the house and it answers each. The four characters fill each other's gap, the paths do it once more.
- The night is for talking: everything to do at night is done sitting in the same small light.

## 10. The mystery. BUILDERS ONLY
**The one answer.** The ferry *Patience* went down. Something vast and kind that lives at the bottom caught one lifeboat in its open hand, closed the sea over it like a lid, and grew a country on its palm so that the guests would be comfortable. You are not dead and not punished. **You were rescued, and nobody has told the rescuer how to stop.**
- It knew our world only from far below and people only from above. So it guessed: roofs perfect, houses solid; hats perfect, no faces; one tree, copied; a teaspoon in the size it thought important.
- The boat had **five seats**. It finds four. Every night, when its own lights are out and it cannot see you, it feels for you and counts. It will not carry up four of five.
- **The fifth**: Maud Iver, purser. She took the ship's signal lamp into the boat, the ship struck in the dark, and she takes the counting for a judgement. She has hidden ever since, always one camp ahead, feeding your fire when you sleep. The machines are hers.
- **The island is the hand**: the meadow is the palm, the Clatter the thumb, the Wood the forefinger, the later lands the others, the paths its lines, the slow beat its pulse. The raised view from above is its view: that is why people sometimes look up at the camera and frown.
- **Above** only one night has passed, and a ship is searching.

**The chain** (now = this round). Each link is useful to a survivor; none needs reading.
1. *now* Every tree has the same knot, every berry five seeds. 2. *now* Light ripples over the ground at dawn as on the floor of a pool. 3. *now* The count: one, two, three, four. ...five? 4. *now* Five cots; four fit your four shapes. 5. *now* The house that is solid, the painted door that knocks back once too often. 6. *now* Tallies of four, cut three metres high, without the fifth stroke. 7. *now* Somebody's camp, soup hot, five stools, one without dust. 8. *now* A fish in a dry place. Things that do not fall but sink. 9. *now* The suitcase: five return tickets, BACK not punched; by morning somebody has dragged it off and sorted it. 10. *now* The Bystander has a perfect hat and no face. 11. *now* The anchor comes down out of the sky and its chain is taut; five knocks. 12. *now* One pair of footprints too many, from nowhere to the shore.
13. The Wrack: the ferry's ribs, upside down; the lamp room is empty, unscrewed from inside. 14. A heartbeat under every bed; in the Kettles it can be seen in the steam. 15. In Spate the water leaves salt and a tide mark on the inside of the sky: on the highest hill a thrown stone splashes above you. 16. Maud's lamps: they burn red, and the hand does not mind red. 17. The sleepers, four more people, tucked in, dry, with numbers. 18. The map is finished: everybody sees the outline at the same moment. 19. Someone goes into the dark on purpose with a red lamp, and is not hurt: it lays a shell in his hand. 20. Maud is found, because she is cold in Frost and your fire is the last one burning. She does not speak; she puts five tickets on the stool.
**What the RPG side adds to the chain, and only confirms**: *now* hats on the grass with nobody under them (day 1, and every night); four people who talk like things once overheard, one of whom stops for ever at "There is absolutely no cause for"; five cups, one missing; a man who has given up sounding *upwards*; eleven steps with no bottom; five hooks, four hats like yours, half a number and a red thread; soup that comes back eaten; a clapper that is looking for its bell. What they are: the guests should not be lonely, so it grew company, from the two things it knew of people: hats, and a hundred years of voices that came down through the water. Each is one hat and one voice. Not ghosts, not prisoners: presents. That is why they pay so well for a sentence. They call it *the Management*, if at all, and know no more.
**How players put it together**: 1 to 12 ask *where are we*; 13 to 16 answer it; 17 to 20 ask *who is the fifth* and answer. Each link changes what one does at night.
**What must be built: the Bell.** A diving bell on the anchor's chain: hull from the Wrack, glass from the Fen's sand, air from the Kettles, something from each giant, the Signal's lamp in red, five seats. What it does: nothing by itself. On the longest night all five sit down in it, and then, after fifty nights of never letting it happen, **you put out every fire yourselves**. It comes. It counts. One. Two. Three. Four. *Five.* Long silence. The hand closes, very carefully, and lifts.
**After**: morning, real gulls, a searchlight, four people and a purser in a boat. Or one stays so that it will not be alone: then in the next world the camp that is always one ahead is *yours*.

## 11. This round: 30 to 45 minutes, four or five nights
In: lands 3; items 75 (32 of them from the RPG side); things 53; recipes 40 (13 in sight at the start); dishes 12; creatures 8 and the hand; people 4; folk 4; paths 3 with 11 skills, habits 4; weapons 11, shields 2, a hand lamp, clothes 12, packs 3; rites 3; defeats 8; errands 3; one ruin with a boss; one season; no giants, walls, fishing, drying.
**Places**: **Eaves** (hats on day 1, people from day 2), the **Cots** (lens), the **House** (crank, needs a pickaxe), **Somebody's Camp** (only alive at dusk: salts, the drawing of what the Signal lacks, the end of the soup), the **Larder** (by day, softly), the **Stairs** that go up to nothing (wick: dig at their foot).
**Night events**: 1 **The Count**; in Eaves the hats come off. 2 **The Sinking**: a spoon, a chair, a suitcase, a shoe come down out of the sky, slowly, and land without a sound; in the suitcase five tickets and an empty tin with a worm on the lid. By dawn it is gone, and drag marks lead into the wood and stay until somebody digs where they end. 3, at dusk (or the day after somebody first spoke in Eaves, if that is later): that evening's Skulks go to Eaves for the hats instead of to you, whether anybody stands there or not.
**Goal**: the **Old Signal** on its hill is seen from everywhere and has three holes: eye, bent arm, worm. Fit lens, crank, wick, two planks, three resin. Light it at night, for the first time possible on the third, which is a deep one; most will do it on the fourth. The beam goes up and ends on a flat, shining ceiling that moves. The hand comes to the edge of the light and looks up too. A chain is heard. **The anchor comes down, bigger than the house, and buries an arm in the meadow. The chain is taut. Five knocks.** *SOMEBODY IS STILL UP THERE.* Then: **Go on living.** The world stays, the chain answers knocks, and in the morning there is one pair of footprints too many round your own fire.
**The wick makes one game out of two.** It hangs on hook five, below. Three ways, all honest: beat the Attendant (ready), walk past it (quiet), or hand it a return ticket (clever, and the ticket is gone). So nobody is forced to fight, and everybody meets the other side.

### The round, minute by minute
| min | what happens |
|---|---|
| 0 | Title over the meadow. Choose one of four; he says something. Cold ground, ripples of light, get up. |
| 0-1 | Twigs, flint in sight; the axe lights up in the bar. First axe about 0:20 to 0:45. First tree: it falls with a long groan. |
| 1-3 | Berries, grass, petals. A root screams and hops away. The herd, far off. "This tree has the same knot." |
| 3-5 | Stones, bench (4 logs, 4 stone, 2 flint). The teaspoon. First hunger. Perhaps four roofs without a house, and four hats in the grass that will not be picked up. |
| 5-6 | Dusk: one low note, people say so. Two logs, three twigs, fire. Far off on the height somebody else has a fire. |
| 6-8 | Night 1. Roasting. Everything goes silent. "one. two. ...five?" A hat and shoulders at the edge of the light. |
| 8-10 | Dawn ripples. Pickaxe, spade. A Filch strolls in and leaves with the flint. In Eaves somebody stands under each hat. |
| 10-13 | The Clatter: salt, a heap that opens its eyes; the pot. First brass for resin and shells. **First skill and first thing bought (12:20; alone about 18).** |
| 13-14 | Dusk 2: soup in both hands up to the other fire, or home. Howl. Two behind you: big button, step aside. |
| 14-16 | Night 2. Skulks circle. Then a bubble as big as a cart, and a chair lands on its feet. Something glows out there. Go now? |
| 16-21 | Drag marks. Mark: "Eleven steps, and no bottom to them. Take a spade." Maul or spear, lid, oil, lamp; burn a tree for charcoal. The House: knock, ten blows, warm crank. The Cots: one lens. **First look below (16 to 24), first boss (17 to 25).** |
| 21-24 | Dusk 3: the hats or the hill. By four: the Signal tonight. Else: what is owed, a word given, a ring laid. |
| 24-30 | Day 4: back down, better: oil, presents, or simply a ticket. The wick. |
| 30-33 | Night 4: the Signal, the beam, the ceiling, the chain, the anchor, the knocks. |
| 33-45 | Go on living. Footprints. The clapper hums. The Captain says your sentence, and not badly. |

### What the sums say (`data/check.mjs`, `fight.mjs`, `play.mjs 200`; a bot, not people; five days, 200 worlds each)
- First axe 19 s on average, 23 s at worst over 200 worlds. Unchanged: the first ten minutes need nothing new.
- **Signal lit within five days**: alone 183 of 200 (middle 30 min), by two 199 (22 min), by four 195 (22 min); slow and alone 110 (38 min), slow by four 176 (30 min). Who is later lights it later.
- **Falls**: careful 0.3 to 0.7 each in five days; careless (no light, no food, picking fights) 4 to 18: they learn by it and lose by it, and go on.
- **First skill and first purchase** minute 12 (alone 18, slow and alone 20); 5 to 14 tags earned by selling, 8 by soup, 7 to 20 found.
- **Fights alone**, axe and no clothes against ready: 2 Skulks 88 % won with 46 life left / 100 % with 83. 3 Clinkers 83 % and 21 left / 100 % and 95. The herd of five: never / never (four friends: yes). The Attendant: **0 % / 100 % with 68 left**, half ready 3 to 86 %; by four unprepared 0 %, half ready 81 %.
- **Hammering against looking**: before, whoever only hammered won more often than whoever watched. Now a dodged beast stands open, a blow in the middle of your own swing hurts more, and empty arms hit at half. Two Skulks, no clothes: with a spear looking wins 86 against 63 of 100, with an axe it is even (88, 86); against three Clinkers the wide axe still favours hammering (83, 95): watch it on glass.
- Each needs about 96 food a day; the land offers at the start twice what four need in three days, roasted. Near the camp it is soon picked: walking further or the pot.
- A night is 120 s: a new campfire holds 60 and needs 2 more logs, a deep night 4, or 3 in a pit.
- **Weak points, honestly**: the bots aim perfectly and dodge by dice; whether steps and guards feel right on glass only a thumb can say. Alone stays harder than by four, and alone most take the ticket.

## 12. Ten hours
| hours | |
|---|---|
| 0-0.7 | This round. Eaves, the Left Luggage, the anchor. |
| 0.7-2 | Still: a real base, beds, fog, the Fen and the first sleeper. The Furrower ruins the garden, leaves soil and plants you in a row. The Sick Bay is taught in the reeds. |
| 2-4 | Frost: coats, pit, soup, the Kettles and the Stokehole's teacher. The Wickmoth drinks the fires on the coldest night. Somebody has fed yours. Second ruin: under the chimneys. |
| 4-6 | Spate: the meadow and Eaves are under water, the roofs float; the folk sit on them and complain. The base moves uphill, a raft, the Wrack lies open: the Galley, Steerage, the ferry itself as third ruin. Engine Bench. Red lamps. The second sentence can be given. |
| 6-8 | Bloom: too much of everything, masks, the Drowser, a theatre in the reeds (Front of House). The map closes: silence in the group, then shouting. |
| 8-10 | The fifth is found. The clapper finds its Bell. The folk ask for nothing and give back every sentence. The longest night, and all fires out. |
After that: other seeds, other fours, other paths, the one who stayed.

## 13. Rules for everyone who builds on this
1. No text that explains. A remark may wonder, never conclude. No builder writes "sea", "drowned", "hand" into anything a player reads, except what is in `data/`. The folk of Eaves least of all: they report, they never explain.
2. Uncanny = calm, beautiful, exact, and wrong in one thing. No blood, no screaming faces, no black.
3. From above everything is perfect; from the side look closer.
4. The same object again is a clue here, so let the knot and the crack be seen.
5. Five everywhere, and the fifth always missing: seats, stools, petals of the Glassbell (one fallen), seeds, knocks.
6. Hands come first: picking, chopping and hitting answer at once and sound right.

## 14. The RPG side
One sentence: **everybody in Eaves was made from something somebody once said, and they teach for more of it.** Data: `skills arms rites folk defeat ruin .json`. No points, no levels, no quest list, no arrow.

### 14.1 How one learns
- **From somebody, for brass.** Each teacher sells two lessons to anyone. Learning is one line of his and a small new thing your body does; no page opens.
- **For your word.** The third lesson costs **one of your own sentences**. You choose which of three. Your character never says it again; the teacher does, aloud, in your voice, every few minutes, for the rest of the world. With it comes a thing you give up for good. One word in this round, two in the full game.
- **For a deed**, the fourth: hold the square at dusk, let three be caught by what you left behind (the third deed comes with Wake the Light).
- **By habit**: three Regrets eaten (Iron Belly), twenty trees (Clean Cut), forty things made (Quick Hands), twenty seconds among sleeping Thatchers (Old Friend). Nobody announces that they can be had.
- **The four lean**: Tuva to the Watch, Barnaby to the Long Grass, Odile to the Small Hours (half price). Lucian is feared at the Sevens' table: better prices, until the Galley is taught.

### 14.2 The paths (full game eight, now *)
| path, teacher | six skills | what one gives up |
|---|---|---|
| **The Watch***, Captain Speaking | Stand Fast (what runs into your guard sits down), Mind the Gap, All Hands, Last One Off; Doorway, Iron Hat | light feet: a step aside takes half as much breath again |
| **The Long Grass***, Old Mark | Soft Foot, Trapwright, Sounding, Hare's Turn (your step goes through them); Bait and Switch, Small Companion | iron: heavy things weigh double |
| **The Small Hours***, Hush | Lay a Ring, Night Eyes, Say the Word, and the three rites; later Wake the Light, Two Rings in One, Long Watch | sleep: beds give no peace, a fifth less mind |
| **The Stokehole**, a work song in a boiler hat (Kettles) | Ember Hand, Banked Fire, Slag, Temper, Steam Up, Walk Through | the cold: Frost bites double |
| **The Galley**, a letter of complaint about the soup (Wrack) | Taste, Field Kitchen, Pepper, Carve, Long Simmer, Last Supper | raw food: never again |
| **Front of House**, twelve hats that applaud (Bloom) | Feint, Two Knives, Stage Voice, Encore, Exit, Understudy | silence: you are always heard |
| **The Sick Bay**, two doctors who never agreed (Fen) | Bedside, Splint, Leeches, Fine Stitch, Bitter Cup, Not Yet | the first blow: yours never does harm |
| **Steerage**, a porter's whistle (Wrack) | Mule, Rope, Pry, Stowaway, Long Haul, Drop Everything | the shield: no guard at all |
Two lessons of every path are open to all, so nobody is only one thing; the words make four friends truly different.

### 14.3 Fights on two thumbs (numbers: `arms.json` fight, `skills.json` touch)
Left thumb: the stick, never anything else. Right thumb, without moving the hand:
- **The big button, tap = strike.** It turns you to the foe you lean towards. **Hold 0.3 s and let go = the heavy blow** (full at 0.75 s); each family has its own.
- **Small button left of it, hold = guard.** In the last 0.25 s before the blow = a catch: free, and he staggers. A press that caught nothing gives no second catch for 0.8 s, so tapping it like a woodpecker is worth nothing.
- **Small button above it, tap = step aside**, 2.5 m where the stick points, else back. A beast whose blow you stepped out of stands open for a second: that is the moment.
- **None, one or two skill buttons** further out. Nobody can have more in this round, so there is nothing to choose or to arrange.
- **The count**: peace 3 (act, hit, pack), fight 3, later 4 or 5. Hare's Turn has no button: it changes the step.
- **When it is a fight**: when something that means you *and can come at you* is within 7 m; it ends 3 s later. Sitting in the firelight with Skulks walking round it is no fight: one must be able to cook and feed the fire. Grazing beasts, Filches, Bystanders and folk never open it. A press keeps the meaning it began with.
- Lift, Give, Take, Add fuel come to the big button only beside a fallen friend, an open arm, a pack or a dying fire, while no blow is on its way and after 0.6 s of rest. Give hands over one piece of what was touched last in the bar, never what is in the hands.
- **Breath** (stamina, 100, a thin curve round the big button): strikes, steps, guards take it; 22 a second back after 0.7 s. Work and walking cost none. Below 30 hunger there is less of it. Empty = slow and weak arms, and a guard that breaks.
- **Balance**: every blow shoves. Enough shove in 4 s and a beast staggers and takes 1.4 times as much. So do you; slate helps; after one stagger you are safe from the next for 1.2 s.
- **Signs, not speed**: no blow under 0.6 s of warning, each with a shape and a sound (`tells`). He who is hit decides, no blow waits for the line.
- **No safe killing**: a beast hit from inside the light forgets its fear of the light for 12 s; hit from out of its reach it comes, or folds and goes home; a sleeper wakes at the first blow, which counts double; the Attendant catches stones and files them by size.

### 14.4 Weapons and clothes
- **Spears**: a patient line; hold, and whatever charges runs onto it. Flint Spear, Boathook (pulls), Toasting Fork (roasts three, keeps oil).
- **Axes**: wide, generous, hits all in front. Axe, Boarding Axe.
- **Mauls**: slow, then very much; miss and have time to think. Stone Maul, **Bell Clapper** (rings: all stop for a second; everything hears it).
- **Knives**: poor from the front, dreadful from behind. Flint Knife, Fish Knife (Skulks are in part fish), Hatpin (through anything).
- **Slings**: both hands, no guard, somebody must stand in front. Sling.
- **The other hand**: Pot Lid, Saucer (rings at a catch), Hand Lamp. Two-handed weapons have no other hand: that is their price.
- **Clothes** are decisions: Straw Slippers quiet, Slate Clogs immovable and loud; a Slate Vest makes Clinkers take you for a heap; the Landlord's Hat makes the Filch a colleague; a Good Hat makes the dark unsure of you; Two Left Shoes step aside beautifully, to the left; Hide Gloves let nothing be snatched away.
- **Mending** at the bench for half the first material. **Bettering** (full game, the Stokehole's Temper): one fitting a piece, from what giants and ruins leave; it shows and has a side effect.

### 14.5 Pack, weight, oils, traps
- Pockets hold 12 kinds as ever. **Basket** +6 (grass, first day), **Hide Pack** +12, **Steamer Trunk** +20. It hangs on your back, filled as it is.
- **Weight is seen, not read**: light; laden (bent back, breath comes slower, steps cost more); groaning (slow, no stepping aside). A beginner's first ten minutes never get there.
- **Throw it off**: hold the pack button 0.3 s. It stands where it fell, anybody may open or wear it, Skulks nose out meat in it.
- **Oils**, one touch, 15 blows: **Ember** (burns, glows, frightens; mind your straw), **Brine** (no shell holds, nothing folds shut), **Yawn** (each cut slower, six and it lies down; the next blow wakes it, and counts double).
- **Traps**: Snare, **Rude Plank** (35, and what is light lies flat on its back; a friend gets 4 and the laugh). A beast held in a ring of roots in front of a plank is a plan.

### 14.6 Rites: three things, one place, and it costs you
Lay three things in a ring where something listens, kneel; friends who kneel halve the time. Same idea as the pot, on the ground. Wrong sets answer with small misfires, always the same ones, so trying is learning. Sworn to the Small Hours, one lays them beforehand and **says the word** later.
- Now: **Borrowed Light** (petals, resin, salt; fire; *Lend.*): the fire's light lives in your chest for 3 minutes. **Deep Roots** (root, cord, stone; tree or coat rail; *Stay.*): what steps in is held. **Old Tide** (shell, salt, log; open ground; *Under.*): for one breath there is water where there is none.
- Later: Warm Stones, Second Wind, Long Table, Nobody Home, Swap, Bell Hour, Soft Ground, Lantern Call, Red Lamp, Small Weather, Ask the Bed (`rites.json` later). Together 14.

### 14.7 Defeat is a turn
Rules: section 9. The dark: **tucked in**, much too tight, pockets sorted by size. Skulks: **the Larder**, next to a ham, at dawn, two of them asleep and glowing. Clinkers: **built in**, load-bearing. Thatchers: **ringed**, five sad faces. On the height at dusk, once: **somebody's blanket**, and nobody there. Hunger, bad food, fire: **spoon-fed** under glass, and owing for the soup. Below: **sorted**, with a number on. Anything else: **resold**: your pack is on the Sevens' table in the morning. "Hardly worn. Previous owner very careless."
Later: Moored, Low Shelf, Steamed, Snuffed (follow your own flame in the Wickmoth's belly), Bedded Out (planted in your own garden), Lodger, Overgrown, Captain's Hour, Understudy, Misfiled. Together 18. Never the same twice running.

### 14.8 Eaves
Four splendid roofs standing on the grass without walls, like hats somebody put down. On the first day four hats lie in the square; pull, and one is pulled back. From the second dawn somebody stands under each. At the night note they take the hats off, and there is nobody under them.
- **Captain Speaking**, a cap and the mouth of a speaking tube. "I am not your captain. I have the hat. In my experience that is enough."
- **The Sevens**, Harold and Irene, one coat, two hats, a menu between them. "Everything on the table is for sale." "Not the table, Harold."
- **Hush**, a deep bonnet with a small lamp in it. "You are thinner than last time. There was no last time. Sit."
- **Old Mark**, a sou'wester to the chin, a cord, a lead. "One fathom. Soft bottom. Talks. That is you done."
- **Talks**: at most two lines, then up to four short answers. Each has a greeting of his own for each of the four, and remembers.
- **Money**: brass cloakroom tags. They buy what you gathered (a small purse a day, never the tickets), sell seven things. There are no fives.
- **Errands**, three; nobody lists them, the thing in your hand is the reminder. **Hot Soup** (today, by the end of dusk, both hands: no lamp, no weapon, no hopping) to the fire where nobody is: eaten, somebody feeds your fire now and then; cold, no fire burns up there for two evenings. **The Square at Dusk** (day 3, or the day after you first came): hold it and the Skulks never come again; miss it and Old Mark's hat is gone, and he with it, until someone opens the Larder. **The Fifth Cup**: to Harold (the fork they all look at), to Irene (her hatpin, to be had nowhere else), or keep it, and they know. Soup and square can fall on the same dusk: friends split, one alone chooses.

### 14.9 The Left Luggage (`ruin.json`)
Eleven steps go up to nothing. Dig at their foot and they go on down. Five rooms: shelves of left shoes, wet coats one cannot see through (behind them runs the quiet way), a counter with a bell, and five hooks. No hand comes here; torches go out in the drip, so bring a lamp, an oiled blade or a borrowed light. Without one it is still deep teal and readable, never black, but the nibs are bolder.
**The Attendant** is blind and hears everything. An arm comes out, open: it asks. **Give it something and that arm is busy for 20 s.** It holds out as many arms as there are people before it, and never takes the same kind of thing twice. Four friends give four different things and it stands there, loaded, dignified and helpless. Refuse, and it snatches; coats swing before the sweep; the bell stops before the stamp. Wet coats burn. Nobody kills it: it sits, folds its arms one after another and gives everything back, your hat last. Then it keeps things for you. Leave before that and it dries its coats: it cannot be worn down by running up and down the stairs.
Full game: under the chimneys (heat and a beat), in the ferry (upside down), behind the theatre, each with a keeper that wants something before it wants a fight.

### 14.10 Travel
The map shows what was walked, never where you are: the Spoon, the roofs, the Signal and somebody's fire do that. No arrows, no marks for errands. Hints are drag marks, smoke, a hat, a sentence of Old Mark's.

### 14.11 Four, and one
- **By four**: one stands (Watch), one is not there (Long Grass), one has prepared the ground (Small Hours), one feeds, trades and holds the lamp (Lucian). All Hands gives everybody breath, Sounding marks for everybody, Borrowed Light is for all who knelt. The laughs are built in: planks, left shoes, an armful of presents, your own sentence over the loudspeaker.
- **Alone**: fewer Skulks, a smaller Attendant, salts that work from your own pocket, the clock jumps when you fall, the ticket always opens the way. What one has not learnt, one buys, oils, lays or avoids.

### 14.12 In this round, and in which order
Each step is playable by itself; whoever runs out of time stops at a line, not in the middle.
1. **Must**: body and breath (strike, heavy, guard, step, two families: axe, spear), pack on and off, load; defeats tucked in, larder, spoon-fed, resold; Eaves with hats, talk, shop, soup; lessons 1 and 2 of each path and the word; ruin with the Attendant, sorted, the wick.
2. **Then**: knives, mauls, sling, shields; oils and Rude Plank; the square at dusk; lesson 4; the other defeats; the rites Borrowed Light and Deep Roots; straw, slate and hide clothes.
3. **Last**: Old Tide, the cup, the habits, Landlord's Hat, Two Left Shoes, Steamer Trunk, mending.
- If step 1 does not get the ruin done: `ruin.json` `without_it`, and the wick is in the suitcase again.
- **Put off to the full game** (`"later": true` in the data: the id stays, nobody builds, draws or lists it): Steward's Jacket, Tea Tray, Harold's Garter, Oven Gloves, Wake the Light; the Hats room below is gone. Likewise bettering of gear (the player asked for it: first thing of the next round; until then oils and mending), carrying a friend on your back, a second word, seasonal stock.
- **Never cut**: the giving of things to the Attendant, the word, the hats at night, the resold pack, step and guard that answer at once.
