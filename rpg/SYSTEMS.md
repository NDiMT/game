# SYSTEMS: the hero in numbers
Everything here is written and tested in `rules/` (no nodes, no drawing). `tools/gd.sh 58 -s tests/rules_test.gd` = `0 bad`; with `-- only=hour talk=1` it prints an hour of the chapter step by step.
What is NOT done yet is said in section 9 and in the column **state** of the stars.

| file | holds |
|---|---|
| `rules/rules.gd` | the one object of a game: skills, level, stars, bag, two hands, gold, `save()` `load_()`. Everybody talks to this one |
| `skills.gd` | curves, what a foe is worth, the guards against tricks |
| `stars.gd` `stars.json` | 8 constellations of 9 perks |
| `arms.gd` `arms.json` | what a weapon family brings with it; what spells and acts cost |
| `bars.gd` | life, stamina, magic, gauge, waits |
| `craft.gd` `things.json` | flasks, stuff, tempering, breaking, named gear of the story |
| `trade.gd` | merchants |
| `foes.gd` `foes.json` `loot.gd` | levels of places, strength of foes, what they leave, chests |
| `classes.json` | the four who can be buried |

## 1. Bars: the gauge pays first
- **Life** comes back by itself only up to a third, and only 8 s after the last blow, out of a fight. **Stamina** 30 a second, 0.6 s after it was last used (12 a second behind the shield). **Magic** 3 a second in a fight, 14 outside.
- A plain blow, a tap of the bow, a bolt are always **free**. Stamina is for: dodge 18, sprint 11 a second, a strong blow (third blow, great sweep, full pull; table in 2), LEAP, SNARE, VOLLEY, and blows on the shield.
- Stamina may go below nothing once: who has any at all may do anything, then waits a little longer. Without any the strong blow is a plain one, never "nothing happens".
- **The gauges of Dead Party stay and are asked first.** Notches: a stopped blow takes a notch; none left, 10 + 0.8 for each point of damage from stamina (less with skill Shield); no stamina, the guard breaks. Heat (mage) and embers (cleric): filled by plain hits in about 5.5 s whatever one holds; the next spell of their kind costs that much less magic and is up to half stronger. The string: a full pull costs stamina.
- So with a weapon in use one hardly looks at a bar; the bars tell when one has lived beyond one's means.
- Honest: heat and embers did **not** exist in Dead Party's code (only in its documents; `gauge()` of mage and cleric is 0). `bars.gd` makes them; the hands must learn to show them (`arts.gauge()` -> `rules.bars.gauge`).

## 2. Any weapon for anybody
The class is a head start and nothing else. **What is held decides**: skill that learns, stance (= `game/heroes/<stance>.gd`), gauge, the OTHER button, the left hand (`left` in arms.json).

| stance | gauge | OTHER | skill | families (number: stamina of a strong blow or full pull) |
|---|---|---|---|---|
| knight | notches | SHIELD | blade | sword 7, axe 9, mace 11, spear 7, flail 8, greatsword 16 |
| ranger | string | SNARE | bow | bow 11, longbow 16, crossbow, repeater, knives, chakram |
| mage | heat | FROST | fire | wand, staff, tome, skulls |
| mage | heat | FROST | frost | orb, lantern |
| cleric | embers | CIRCLE | light | censer, bell, candlestick, mace2, beads, icon |

A mage's thing of fire or frost teaches its element (`Arms.skill_of(id)`); all others what the table says.

| id | button | stance.slot | skill | costs | wait s | gauge that pays |
|---|---|---|---|---|---|---|
| shield | SHIELD | knight.skill1 | shield | - | 0 | - |
| leap | LEAP | knight.skill2 | blade | 30 stamina | 3 | - |
| snare | SNARE | ranger.skill1 | bow | 22 stamina | 5 | - |
| volley | VOLLEY | ranger.skill2 | bow | 36 stamina | 5 | - |
| ring | FROST | mage.skill1 | frost | 32 magic | 3 | heat |
| fireball | FIRE | mage.skill2 | fire | 28 magic | 1.2 | heat |
| circle | CIRCLE | cleric.skill1 | light | 44 magic | 7 | embers |
| light | LIGHT | cleric.skill2 | light | 38 magic | 5 | embers |

### Buttons on the phone (one more than before, and only later)
| button | what | when it is there |
|---|---|---|
| ATTACK | plain attack of what is held | always |
| OTHER | comes with the weapon: shield, snare, ring, circle | always |
| SPELL | one of the spells one has learnt, chosen for this hand | always |
| DODGE | tap: dodge. Keep holding: sprint | always |
| USE | only when there is something to use (`world.near`). Held in a fight with the star Old Habit: play dead | when needed |
| SWAP | small, above ATTACK, shows the other weapon. **Tap**: other hand. **Hold**: ring with the spells of this hand and the flasks, the game at a quarter of its speed, let go over one = taken | from the second weapon on; the ring from the first flask on |
| WORD | shout, waits 20 s, no cost | from the first word on |

- **Two hands full, no wheel to learn**: `rules.sets = [{w, spell}, {w, spell}]`. Weapon and spell go together: sword + LEAP here, wand + FIRE there, one tap. A wheel for eight weapons is slower and hides what one has.
- Sneaking has no button: the stick less than 45 % out walks quietly.
- A spell can be cast whatever is held; the gauge pays only for spells of the stance that is in the hand.
- SPELL is never what OTHER is already (`rules.spells()` leaves it out).

### What to change in the code (TECH, HANDS)
1. `player.gd become(cls)`: `me.stances = {}`; `func stance_of(s)`: makes `load("res://game/heroes/%s.gd" % s).new()` once, `setup(me)`, keeps it. `me.arts = stance_of(rules.stance())`. Objects stay alive, so notches and snares survive a swap.
2. On `rules.changed("worn")`: `kit.weapon = rules.weapon()`, `kit.worn` = the ids of `rules.worn` (without `ring`), `kit._count()`; if the stance is another: `arts.stop()`, `arts = stance_of(..)`, `arts.enter()` only when it is new, `hands.setup(rules.stance())`, else `hands.act("switch")`. Swap takes 0.35 s in which one cannot strike (`arts.swing = 0.35`).
3. `base.gd tick`: `skill1` = OTHER of this stance as now. `skill2` = `var id = rules.spell(); if rules.ready(id): var c = rules.cast(id); var a = me.stance_of(Arms.spell(id).stance); a.harder = 1.0 + c.harder; a.call(Arms.spell(id).slot)`. `spend()` no longer waits by itself; `ready/left(slot)` ask `rules.ready(id)`, `rules.bars.left(id)`. OTHER goes through `rules.cast(rules.other())` too (the shield costs nothing).
4. `learned()` for a spell: weapon `up` if the weapon is of the spell's stance, else 0.75 x `up`; times `rules.power(<skill of the spell>)`. For blows: `kit.power(src) * rules.power()`.
5. `play.cls` is asked in many places and means two things now. Who one IS (portrait, `Gear.SETS` luck, title): stays `play.cls`. What one HOLDS (hands, shield, teach.gd, straw.gd `_shield`, hud.gd shield button and bow place, sound.gd OF_CLASS and hit sounds, bot.gd): `rules.stance()`. Found in: `dark/ui/hud.gd` 196 301 304 316, `dark/ui/teach.gd` 28 30 37 40, `game/straw.gd` 27, `game/bot.gd` 78 161 169 221, `sound/sound.gd` 174 274 302, `dark/hands/hands.gd setup`. Sounds of all four stances must be warm, and so must their shaders.
6. Effects of a dodge belong to the person, not to the class: move `ram` (knight.gd dodging), `coldfeet decoy blink` (mage.gd dodged), `halo lefton mercy` (cleric.gd), `ghost` (ranger.gd) to `base.gd dodged/dodging`; `parting` stays with the bow. `quiver` in play.gd killed: only `if "gift" in me.arts`.
7. `kit.has(id)` = `ids.has(id) or rules.kit().has.has(id)`. `kit._count()`: at the end `_line(rules.kit())`, and `_line(Items.ALL[id])` for each id of `rules.kit().has`. `pow.refresh()`: put all of `rules.kit().pow` into `has`. `kit.gold` = `rules.gold` (get and set), then `world._purse()` can go. `player.fit()`: `most = rules.bars.most.life`.
8. `player._walk`: a dodge needs `rules.bars.pay("dodge")`; without it a half dodge (0.5 of its way). Dead Party's wait between dodges stays. Sprint: x 1.45 while DODGE is held after the dodge, `pay("sprint", dt)`.
9. Every frame: `rules.tick(dt, {"fight": fallen.danger(), "up": arts.raised()})`.

## 3. Skills rise by use
Eight: blade shield bow fire frost light shadow craft. 5 at first, 50 the end; the chapter ends at 30 to 37 for one's own. From n to n + 1: `2 + 0.054 n²` use. By itself a skill gives 1.2 % a rise on what it strikes or heals; the rest are stars.

**What the game says to the rules** (`foe = {id: "nave/pews/3", kind, level, elite, again, harmless}`; the id must be the same after loading):
| when | call |
|---|---|
| a blow took `n` of its life | `rules.hit(foe, n / m.most, {"skill": of the spell, else nothing, "unseen": not m.aware()})` |
| it lies | `rules.killed(foe)`, then `rules.loot(foe)` -> `{gold, things: [[id, n]]}` |
| a blow stopped / parried | `rules.stopped(foe, parried)` |
| it hurt me / my spell healed me | `rules.wounded(foe, n)` / `rules.healed(really gained)` |
| I was within 6 m of one who did not notice, and am further than 9 m now | `rules.passed(foe, nearest)` -> with Light Fingers {gold, things} |
| a plain hit landed (once a blow) | `rules.warm()` |
| a lock | `rules.unlock(id, hard)` |

**One guard against all tricks: a foe has only so much to teach.** Its worth lies in four pools (its life 1.0, its blows on my shield 0.6, healing what it did 0.5, being unseen 0.8), and an empty pool is empty, whatever one does. Besides:
- walls, urns, roots, friends teach nothing; who cannot hurt teaches a quarter;
- whoever gets up again teaches 0.3 of the time before, and has no second purse; the rules count that themselves;
- more than two levels below one's own: 14 % less a level;
- healing teaches only what foes have done; falling into a pit and praying does not;
- the straw man teaches up to 16; the same flask brewed again half, then a quarter; selling what was bought teaches nothing;
- **the first of a kind teaches 2.5 times**: new things are the fastest way, not more of the same.
- **For talk** (`skill:x>=n`): ask `rules.skill_said(id)`, so that the star A Good Word counts (+8). What people have when: after the graveyard 12 in their second skill; in the nave 13 to 20; at the end 30 to 37 in the best, 22 to 30 in the second.
- Selling found things and brewing raise Craft; walking past the dead is worth nearly as much as laying them to rest.

## 4. Level
- A rise gives the level what it cost, so one skill or five is all the same. Level l to l + 1: `13 + 30 (l - 1)`.
- **The first one laid to rest is the first level, whatever one did it with** (Gaffer Lunt): first star within 5 minutes for everybody. The scene under the sky gives no point of its own (it did once: then one had two). The choice of life, stamina or magic of this first level is not asked there; it waits, lit, on the hero page.
- A level gives a star point at once and a choice to be made when there is time (`rules.ups`, `rules.pick("life" | "stamina" | "magic")`: +10 / +12 / +12, and that bar is full).
- Played by the test over the packs and chests of `story/places.json`, five seeds each: knight 9 to 10, ranger 8 to 9, mage 8 to 9, cleric 9, a bit of everything 9, a thief 9, one who runs past a third of all 7 to 8. The last star of one's own constellation can just be reached.

| id | in the book | life / stamina / magic | skills | gift | buried with |
|---|---|---|---|---|---|
| knight | Soldier | 120 / 110 / 60 | blade 15, shield 12, others 5 | **Turned Edge**: Once in a fight, a blow that should end you does not. | w:sword:-:0:0, a:chest:oath:0:0, a:feet:oath:0:0; red_flask x2; knows LEAP |
| ranger | Hunter | 105 / 125 / 70 | bow 15, shadow 12, others 5 | **Early Riser**: Nobody notices you until you have moved twice. | w:bow:-:0:0, a:helm:moss:0:0, a:feet:moss:0:0; red_flask x1, green_flask x1; knows VOLLEY |
| mage | Scholar | 90 / 90 / 120 | fire 15, frost 12, others 5 | **Banked Fire**: What you set alight, you can put out, and it pays you back. | w:staff:-:0:0, a:chest:ash:0:0, a:hands:ash:0:0; red_flask x1, blue_flask x1; knows FIREBALL |
| cleric | Almoner | 105 / 95 / 105 | light 15, craft 12, others 5 | **Half a Loaf**: Whatever heals you heals a little longer. | w:censer:-:0:0, a:chest:candle:0:0, a:helm:candle:0:0; red_flask x1, soup x1; knows LIGHT |

## 5. Stars
`rules.why_not(id)` -> `""` can be lit, `"full" "far" "skill" "points"`; `rules.light(id)`; `rules.lit` {id: rank}. Lines of a figure = `needs` (ANY one of them). x, y -1..1, y up. Names of the figures are those of the WRITER's `story/stars.json`, and `order` 1..9 is his `n`: name and line of the dead come from there.
Stars marked "may sleep" change a button: touching a lit one puts it to rest and wakes it (`rules.rest_star(id)`), so that a perk never takes away a button somebody likes.
Steps: 5 (the first one, at once) 12 15 18 20 22 24 30.
**State**: *there* works in Dead Party's code as soon as `kit.has` / `pow.has` answer (2.7) · *move* there, but bound to one class's dodge (2.6) · *small* a few lines · *new* must be written · *rules* done here.
New code asks `me.rules.hook("name")`; hooks and names are in `does`.

**The Scythe** (`blade`)

| star | skill | after | name | what one reads | state | where |
|---|---|---|---|---|---|---|
| on | 5 | - | The Cut Goes On | Teaches LEAP. Your third blow flies on across the room. · only with it in hand | there | game/heroes/knight.gd _cut _sweep |
| through | 12 | on | Straight Through | You dodge through them. They mind. | there | game/heroes/knight.gd dodging -> game/heroes/base.gd; player.gd _bodies |
| short | 15 | on | Short Goodbye | Who is nearly dead dies at your next blow. · only with it in hand | there | game/powers.gd landed |
| skittles | 15 | on | Skittles | Heavy blows throw them into each other. Both fall. | there | game/monster.gd struck _apart |
| round | 18 | through | All the Way Round | Every third blow goes all the way round you. · only with it in hand | there | game/heroes/knight.gd _cut _sweep |
| here | 22 | round | While I Am Here | After a kill every blow lands twice, for three seconds. · only with it in hand | there | game/powers.gd told "kill": twice = 3.0 |
| down x2 | 18 | through | Coming Down | LEAP pulls them in first. Then a second shock follows. | there | game/heroes/knight.gd _land |
| thing | 24 | down | And Another Thing | Every blow falls again, a little late. · only with it in hand | there | game/heroes/knight.gd attack _sweeps |
| hand | 30 | here, thing | The Other Hand | A second sword for your shield: SHIELD becomes a storm of cuts. · only with it in hand · may sleep | there | game/heroes/knight.gd skill1 _flurry |

**The Door** (`shield`)

| star | skill | after | name | what one reads | state | where |
|---|---|---|---|---|---|---|
| edge | 5 | - | Mind the Edge | A blow you stop cuts the one who struck it. · only with it in hand | there | game/heroes/knight.gd block |
| back | 12 | edge | Return to Sender | Shots you stop fly back, harder with every notch. · only with it in hand | there | game/heroes/knight.gd block _back |
| way | 15 | back | Make Way | Shield up, hold DODGE: you run them over. · only with it in hand | there | game/heroes/knight.gd _hold; player.gd _walk _bodies |
| yours | 20 | way | Not Yours | A parry throws his weapon away. No weapon: he falls. · only with it in hand | there | game/heroes/knight.gd _parry; game/monster.gd harm |
| memory | 15 | edge | Long Memory | A bash leaves two notches lit. · only with it in hand | there | game/heroes/knight.gd _hold |
| stand | 18 | memory | Here I Stand | Heavy blows cost one notch. They no longer break your guard. · only with it in hand | there | game/heroes/knight.gd block: the T.hard branch |
| rude | 20 | way | Rude Shield | A bash throws the shield. One of them for each notch. · only with it in hand · may sleep | there | game/heroes/knight.gd _hold _throw |
| loud | 24 | stand | Loud Door | A parry stuns everyone near you. · only with it in hand | there | game/heroes/knight.gd _parry |
| no | 30 | yours, loud | Not Today | Once a fight you refuse to die. Everyone near falls over. | there | game/player.gd hurt: _refused = the number of the fight, not of the room; with notoday also bits STUN|HEAVY within 5 m and five notches |

**The Heron** (`bow`)

| star | skill | after | name | what one reads | state | where |
|---|---|---|---|---|---|---|
| wood | 5 | - | Cheap Wood | Teaches VOLLEY. Arrows splinter into three where they hit. · only with it in hand | there | game/heroes/ranger.gd _hits |
| nail | 12 | wood | Nailed Down | A full pull pins him to the wall behind him. · only with it in hand | there | game/heroes/ranger.gd _hits; game/monster.gd struck |
| gift | 15 | nail | Parting Gift | Your dodge shoots three arrows at the nearest. · only with it in hand | there | game/heroes/ranger.gd dodged |
| drawn | 15 | nail | Already Drawn | After a kill the next three pulls are full at once. · only with it in hand | there | game/play.gd killed (only if "gift" in me.arts) |
| spider x2 | 18 | gift | Spider Manners | SNARE pulls in who is near. Then it blows up. | there | game/heroes/ranger.gd skill1; game/zones.gd |
| weather x2 | 18 | nail | Bad Weather | VOLLEY follows its victim. Then it freezes, too. | there | game/heroes/ranger.gd skill2; game/zones.gd |
| list | 22 | there | It Has a List | An arrow that kills flies on to the next. · only with it in hand | there | game/powers.gd _dead |
| there | 20 | weather, spider | Somebody There? | Where an arrow lands, the sleeping go to look. · only with it in hand | there | game/shots.gd where one ends; game/monster.gd hears |
| rain | 30 | list | What Goes Up | Every full pull calls down a rain of arrows. · only with it in hand | there | game/powers.gd shape |

**The Hearth** (`fire`)

| star | skill | after | name | what one reads | state | where |
|---|---|---|---|---|---|---|
| carpet | 5 | - | Burnt Carpet | Teaches FIREBALL. It leaves the floor burning. | there | game/heroes/mage.gd _burst |
| feet | 12 | carpet | Hot Feet | Your dodge leaves fire behind you. | there | game/powers.gd told "dodge" |
| breath | 12 | carpet | Deep Breath | FIREBALL sucks them in before it bursts. | there | game/heroes/mage.gd _burst |
| stutter | 15 | feet | Stutter | Two weaker bolts fork off each one. · only with it in hand | there | game/heroes/mage.gd attack _orb _shine _read |
| stove | 15 | breath | Somebody's Stove | Stand near the burning, and they heal you. | there | game/powers.gd tick |
| run | 20 | stutter | Good Reason to Run | The burning run, and light whom they touch. | there | game/monster.gd _suffer think (states "flee") |
| loud | 20 | stove | Loud Ends | The burning burst when they die. | there | game/powers.gd _dead |
| fry | 22 | run | Small Fry | Three smaller fireballs instead of one. · may sleep | there | game/heroes/mage.gd skill2 |
| twice | 30 | loud | Say It Twice | FIREBALL and FROST happen twice. They cost half more. | there | game/heroes/mage.gd _twice (without the item's "cool") |

**The Winter Hare** (`frost`)

| star | skill | after | name | what one reads | state | where |
|---|---|---|---|---|---|---|
| winter | 5 | - | Own Winter | Teaches FROST. Its ring stays around you for a while. | there | game/heroes/mage.gd _ring |
| feet | 12 | winter | Cold Feet | Your dodge leaves ice. They slow down on it. | there | game/heroes/mage.gd dodged -> game/heroes/base.gd |
| glass | 15 | feet | Glassware | The frozen shatter into those beside them. | there | game/play.gd _dies |
| shoulder | 15 | feet | Cold Shoulder | You throw the ring where you look. · may sleep | there | game/heroes/mage.gd skill1 |
| still | 18 | shoulder | Hold Still | FROST stops arrows and bolts in the air. | there | game/heroes/mage.gd _ring; game/shots.gd list |
| double | 20 | still | Someone Like Me | Your dodge leaves a double. They strike it. It bursts. | there | game/heroes/mage.gd dodged -> game/heroes/base.gd |
| spring | 20 | glass, still | Till Spring | The frozen stay frozen until somebody touches them. | there | game/monster.gd struck: ice = 9.0 instead of 2.0 |
| touch | 24 | spring | Do Not Touch | Who hurts you freezes, and so do all near. | there | game/powers.gd hurt |
| hour | 30 | spring | The Blue Hour | With frost in hand, whoever dies freezes the rest. · only with it in hand | there | game/powers.gd _dead |

**The Lamplighter** (`light`)

| star | skill | after | name | what one reads | state | where |
|---|---|---|---|---|---|---|
| amen | 5 | - | Amen | Teaches CIRCLE. It ends with a blast. | there | game/heroes/cleric.gd skill1; game/zones.gd _over |
| warm | 12 | amen | Warm Light | Teaches LIGHT. It heals you as well. | there | game/heroes/cleric.gd flash_light |
| call | 15 | plate | House Call | You throw the CIRCLE where you look. · may sleep | there | game/heroes/cleric.gd skill1 |
| plate | 15 | warm | Collection Plate | Healing you do not need hurts somebody else. | there | game/player.gd heal |
| halo | 18 | call | Halo | After a dodge the next blow misses you. | there | game/heroes/cleric.gd dodged -> game/heroes/base.gd |
| verdict | 20 | plate | Verdict | Whom LIGHT has stunned takes half more from everything. | there | game/heroes/cleric.gd flash_light; player.gd strike |
| lie | 20 | plate | Let Them Lie | Your dead stay down. Each thanks you with some life. | there | game/monsters/hollow.gd died_here; game/play.gd killed |
| night | 22 | halo | Night Light | LIGHT stays where it is and flashes twice more. | there | game/heroes/cleric.gd skill2; game/zones.gd |
| walk | 30 | verdict | Procession | Every spell lights a candle that walks with you. | there | game/powers.gd told "skill" |

**The Cat on the Wall** (`shadow`)

| star | skill | after | name | what one reads | state | where |
|---|---|---|---|---|---|---|
| fingers | 5 | - | Light Fingers | Slip past a sleeper: his purse comes with you. | there | rules.passed() + game/monster.gd _unaware: within 1.6 m |
| tiptoe | 12 | fingers | Tiptoe | They notice you late, and never hear you walk. | there | game/player.gd bits; game/monster.gd _unaware |
| word | 15 | tiptoe | One Word Less | From hiding, small ones die at once, without a sound. | there | game/player.gd strike; game/host.gd wake |
| nobody | 15 | tiptoe | Nobody Here | After a dodge they lose you for two seconds. | there | game/heroes/ranger.gd dodged -> game/heroes/base.gd |
| wall | 18 | word | Part of the Wall | Stand still and they lose you. | there | game/powers.gd tick |
| step | 18 | tiptoe | Skip a Step | Your dodge puts you six metres further, at once. · may sleep | there | game/heroes/mage.gd dodged -> game/heroes/base.gd |
| habit | 20 | nobody, word | Old Habit | Hold USE in a fight: you play dead. They believe it. | there | game/player.gd tick; me.unseen |
| stories | 24 | habit | Stories Travel | Kill one from hiding, and those beside him run. | there | game/play.gd killed; game/monster.gd states "flee" |
| never | 30 | habit, stories | Never Here | Every kill from hiding hides you again. | there | game/play.gd killed: me.unseen = 4.0 |

**The Kettle** (`craft`)

| star | skill | after | name | what one reads | state | where |
|---|---|---|---|---|---|---|
| under | 5 | - | Under the Counter | Merchants show you what they keep under the counter. | rules | rules/trade.gd stock |
| word | 12 | under | A Good Word | In talk you pass for better at everything than you are. | rules | rules/rules.gd skill_said |
| brew | 15 | under | Strong Brew | Every flask works again eight seconds later. | rules | rules/craft.gd drink |
| secret | 15 | word | Smith's Secret | Your second tempering wakes a new trait in it. | rules | rules/craft.gd temper |
| arm | 18 | secret | Good Arm | You can throw a flask. It works on them instead. | there | rules/things.json "thrown"; game/shots.gd |
| dip | 20 | brew, waste | Dip It | Dip your weapon in a flask: twelve blows carry it. | there | rules/things.json "dip"; game/kit.gd |
| waste | 18 | secret | Waste Nothing | Break gear apart anywhere, for twice the iron. | rules | rules/craft.gd break_ |
| money | 20 | arm | Money Talks | Your purse bleeds before you do. · may sleep | there | game/powers.gd eased (kit.gold = rules.gold) |
| master | 30 | money | Masterpiece | Once: one weapon you own becomes a legend. | rules | rules/craft.gd masterpiece |

### The new hooks in one line each
| hook | what must happen |
|---|---|
| skittles | HEAVY on a light one gives it a throw (5 m/s); whoever it touches gets HEAVY and 30 % of the blow, once |
| disarm | a parry: the foe's weapon mesh flies off, its blows do half; one without a weapon falls (stun 1.6 s) |
| rush | shield up and DODGE held: speed x 1.8, `pay("rush", dt)`, whoever is in front gets HEAVY once each |
| pin | full pull and a wall within 3 m behind the light one: held 4 s at the wall |
| lure | an arrow that meets no foe calls `hears(p, 10 m)` for all who are not awake |
| panic | burning ones are in state `flee` while they burn; touching another sets it alight |
| hush | while the ring grows, shots within its r lose their speed and fall |
| longice | ice lasts 9 s instead of 2, until the first blow |
| staydown | risen kinds do not rise; each kill gives 4 life |
| silent | unseen blow on tough < 0.5: dead, and `wake()` of the pack is not called |
| playdead | USE held in a fight: `pay("dead")`, one lies, `unseen` until one moves, at most once a fight |
| scare | a kill while unseen: those within 6 m flee 3 s |
| vanish | a kill while unseen: `unseen = 4` |
| throw, dip | the numbers are in `things.json` `thrown` and `dip` |
| killtwice, stand, notoday | see the column "where" |
| warmcoat, moved, longer, putout | the coat and three gifts: `rules.moved() arrive() unnoticed() longer(n) put_out(foe)` say when and how much |

## 6. Foes, loot, money
A place has one level and keeps it; a pack may have its own (`Foes.level(place, pack)`).

| place | level | luck |
|---|---|---|
| graveyard | 1 | 0.0 |
| town | 2 | 0.3 |
| nave | 3 | 0.5 |
| cistern | 4 | 0.7 |
| stacks | 5 | 1.0 |
| cloister | 5 | 0.9 |
| basilica | 7 | 1.4 |
| forge | 7 | 1.6 |
| hall | 8 | 2.2 |

`town/square` is 6, `graveyard/late_risers` 2. Life `Foes.life(kind, level)` = Dead Party's x 1.45 x (1 + 0.17 a level), harm `Foes.harm(kind, move, level)` x 0.72 x the same. **These replace `Table.tougher()` and `harder()`**. By the estimate of the test a hollow takes 2 to 5 s of blows and one stands 7 to 13 of its hits; `tests/fight_test.gd` plays the first packs with all four and says how long it really takes.
- Everything found follows from the seed of the game and the id of the foe or chest: loading again changes nothing.
- Rarity goes up to 1 at level 2, 2 at 5, 3 at 8, legendary only after (the King and the story give more). Half of all weapons are for what is in the hand; after three useless finds the next is a better one.
- `gear:2` of the story: `rules.Loot.gift(rules, "<place>/<chest>", level, 2)` gives the id. `Loot.chest(rules, id, level, luck)`: what lies in a chest besides what the story puts there.
- `grows` in foes.json: stuff for brewing that lies about in a place.

| id | name | does | price | carried | made of (Craft) |
|---|---|---|---|---|---|
| red_flask | Red Flask | 34 % life in 2 s | 12 | 6 | moss + milk (5) |
| green_flask | Green Flask | 100 % stamina, stamina costs nothing 12 s | 9 | 6 | moss + feather (5) |
| blue_flask | Blue Flask | 100 % magic | 12 | 6 | wax + salt (5) |
| soup | Wednesday's Soup | 20 % life in 14 s | 3 | 4 | only bought or found |
| lamp_oil | Wenna's Lamp Oil | weapon burns for 12 blows | 20 | 3 | only bought or found |
| still | Quiet Milk | nobody sees one 10 s | 28 | 3 | milk + tooth + wax (10) |
| again | Second Thoughts | back to this place and this life after 6 s | 28 | 3 | feather + salt + tooth (14) |
| knock | Bottled Knock | thrown: they go and look, 14 m, 8 s | 22 | 4 | iron + salt + feather (8) |

`Craft.drink(rules, id)` gives back what the game must do and when; `throw`, `dip`, `brew`, `temper(rules, u, smith)`, `break_`, `masterpiece` likewise; "" = done, else why not in plain words.
- **Tempering** three times (iron 1, 3, 6; at the smith also 18, 45, 110 gold; with one's own hands Craft 5, 15, 25): +8 % each, armour +15 % of its own.
- **Merchants**: what they sell stands in `story/items.json` `shops`; `Trade.stock(rules, who, level)` adds iron or stuff. `Trade.buy(rules, who, level, key)`, `Trade.sell(rules, who, u)`. `rules.friend("josse")` when he likes one (10 % less). `rules.new_day()` at every stage of the main quest: new table, full purse. Hesper buys gear and iron only.
- **No gold out of nothing**: nobody sells above 45 % of the worth or buys below 100 %, whatever skill, star or friend; brewing, tempering and breaking give less than they take. The test tries 400 pieces at every skill, and 1000 greedy deals end with 1 gold of 1000.
- Quest things have no price: nobody can sell the key of the cathedral.
- Named gear of the story (boots, coat, Agnes) and the two rings are real pieces (`things.json` `worn`); there is a fifth place, `ring`.

## 7. Death and rest
Dead: one wakes at the last place where one knelt, bars full, with everything, only the undertaker takes a tenth of the purse, at most 40 (`rules.fell()` gives the sum: "The undertaker charges by the visit."). Who lies stays there, chests stay open. Kneeling (`rules.kneel()`) fills the bars, empties the gauge and saves. Nothing comes back because one rests; so there is nothing to farm.

## 8. Saving
`rules.save()` is the part `rules` of TECH's one file (`rpg/save.gd`): plain dictionary with `v`, whole through JSON, 1.2 kB at the beginning, about 4 kB after the chapter. `load_()` takes anything: whole numbers become whole again, nonsense is left out, stars that no longer exist are paid back in points. A change of a name or a meaning: `V` + 1 and one step in `older()`. TECH's own `V` should not throw an older file away but do the same.

Bag: `[{u, id, n, t, plus, b, s}]`: u its number for good, t tempered, plus a trait added, b how many of them were bought, s its name in the story. Two swords are two entries; flasks lie on one heap.

## 9. Wired, not done, weak
- **Wired** (`play.rules` in the RPG; `null` in Dead Party's tests, where all stays as it was): blows, costs, teaching `game/player.gd` (`strike`, `_by_the_rules`) and `game/heroes/base.gd` (`press`, `lands`, `strong`); stars and gifts `game/kit.gd`, asked with `me.hook(name)`; flasks `game/flasks.gd`; loot `game/drops.gd` (`lay`, `chest`); foes `game/monster.gd` (`foe()`), `game/host.gd`; late risers `game/monsters/riser.gd` with `dark/hollow/riser.gd`.
- All 26 stars that were *move*, *small* or *new* have code; the rules test looks for it. **Played** by `tests/fight_test.gd` are only: Skittles, One Word Less, Good Reason to Run, Not Today, While I Am Here, Let Them Lie. The others are written, not tried.
- Strength of foes is tuned with a bot (`-- only=classes`, `green=1` = a beginner), never yet by a person. Hunter and mage have it easier than knight and cleric.
- `tests/rules_test.gd` simulates how fast one rises, not how anybody fights: it assumes who fights wins.
- Gold: about 700 come in during the hour, and the test hardly spends it. If the purse is fat in real play, raise the smith's price before lowering what is found.
- `LIFE` of Dead Party's table is no longer asked; its balance tests do not hold for this game.
