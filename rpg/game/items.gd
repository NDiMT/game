extends RefCounted
## Everything one can find. To add one: a line here. Texts: ten words at most, dry.
##   for    a class, a list of classes, or missing = everybody          slot   attack skill1 skill2 dodge: an upgrade of that slot, else an item
##   rare   0 common, 1 uncommon, 2 rare, 3 epic, 4 legendary                           lock   teeth one must have brought home before it turns up
##   add    {stat: more}   dmg haste move life hide(less hurt) cool crit area push sly unaware gold heal luck fire(burns more) attack skill1 skill2 dodge taunt
##   vs     {condition: more damage}   stun slow burn ice held rot far away(looks at somebody else) full(unhurt) unaware
##   on     {when: {what: how much}}   when: hit kill hurt block parry dodge skill clear enter   what: heal guard next(more for the next blow) nova[r, dmg, bits] cool[slot, s] quick[s, more] gold bits[chance, bits]
##   stack  how often one can have it (1)
## Whatever is not said by these is done where it happens: look for kit.has("<id>") in game/heroes/*.gd, player.gd, zones.gd.
const T := preload("res://game/table.gd")
const RARE := ["common", "uncommon", "rare", "epic", "legendary"]

const ALL := {
	# ---------------------------------------------------------------- KNIGHT, upgrades
	"wave": {"for": "knight", "slot": "attack", "rare": 1, "name": "Long Cut", "text": "Your third blow flies on across the room."},
	"whirl": {"for": "knight", "slot": "attack", "rare": 1, "name": "Full Circle", "text": "Your third blow goes all the way round."},
	"echo": {"for": "knight", "slot": "attack", "rare": 2, "name": "Second Thought", "text": "Every blow falls again, a little late."},
	"ricochet": {"for": "knight", "slot": "skill1", "rare": 1, "name": "Rude Shield", "text": "The bash throws the shield. One monster a notch."},
	"saw": {"for": "knight", "slot": "skill1", "rare": 1, "name": "Saw Rim", "text": "Blocked blows cut back. Deeper with every notch."},
	"mirror": {"for": "knight", "slot": "skill1", "rare": 2, "name": "Good Mirror", "text": "Blocked shots fly back. Harder with every notch."},
	"embered": {"for": "knight", "slot": "skill1", "rare": 1, "name": "Long Memory", "text": "A bash leaves two notches lit."},
	"knell": {"for": "knight", "slot": "skill1", "rare": 2, "name": "Loud Shield", "text": "A parry stuns everyone near you."},
	"quake": {"for": "knight", "slot": "skill2", "rare": 1, "name": "Aftershock", "text": "A second, wider shock follows your landing."},
	"drag": {"for": "knight", "slot": "skill2", "rare": 1, "name": "Come Along", "text": "Landing pulls everyone in first."},
	"again": {"for": "knight", "slot": "skill2", "rare": 2, "name": "Once More", "text": "A kill with the leap gives it back."},
	"ram": {"for": "knight", "slot": "dodge", "rare": 1, "name": "Shoulder First", "text": "You dodge through them. They mind."},
	"brace": {"for": "knight", "slot": "dodge", "rare": 0, "name": "Stiff Neck", "text": "Dodge out of a blow: a notch, up to three."},
	"twice": {"for": ["knight", "ranger", "cleric"], "slot": "dodge", "rare": 1, "name": "Nimble Bones", "text": "Two dodges in a row."},
	# ---------------------------------------------------------------- RANGER, upgrades
	"split": {"for": "ranger", "slot": "attack", "rare": 1, "name": "Cheap Wood", "text": "Arrows splinter into three where they hit."},
	"thread": {"for": "ranger", "slot": "attack", "rare": 1, "name": "Needle Eye", "text": "Arrows turn and go on to the next one."},
	"mark": {"for": "ranger", "slot": "attack", "rare": 2, "name": "Three Is Plenty", "text": "Every third arrow in one monster bursts."},
	"web": {"for": "ranger", "slot": "skill1", "rare": 1, "name": "Spider Manners", "text": "The snare pulls in whoever is near."},
	"spring": {"for": "ranger", "slot": "skill1", "rare": 1, "name": "Loaded Spring", "text": "The snare blows up when it lets go."},
	"triplets": {"for": "ranger", "slot": "skill1", "rare": 2, "name": "Buy One", "text": "You throw three snares."},
	"weather": {"for": "ranger", "slot": "skill2", "rare": 1, "name": "Bad Weather", "text": "The rain of arrows follows its victim."},
	"hail": {"for": "ranger", "slot": "skill2", "rare": 2, "name": "Hail", "text": "The rain freezes whoever stays in it."},
	"allatonce": {"for": "ranger", "slot": "skill2", "rare": 1, "name": "All at Once", "text": "The volley leaves as one fan, straight ahead."},
	"ghost": {"for": "ranger", "slot": "dodge", "rare": 2, "name": "Nobody Here", "text": "After a dodge they lose you for two seconds."},
	"parting": {"for": "ranger", "slot": "dodge", "rare": 1, "name": "Parting Gift", "text": "Dodging shoots three arrows at the nearest."},
	"nails": {"for": "ranger", "slot": "dodge", "rare": 1, "name": "Loose Nails", "text": "Dodging leaves nails. They hold and hurt."},
	# ---------------------------------------------------------------- MAGE, upgrades
	"fork": {"for": "mage", "slot": "attack", "rare": 1, "name": "Stutter", "text": "Two weaker bolts fork off each one."},
	"jolt": {"for": "mage", "slot": "attack", "rare": 1, "name": "Bad Wiring", "text": "Every third bolt jumps between monsters."},
	"seeker": {"for": "mage", "slot": "attack", "rare": 1, "name": "Long Sight", "text": "Bolts turn after whoever they would miss."},
	"winter": {"for": "mage", "slot": "skill1", "rare": 1, "name": "Own Winter", "text": "The ring stays around you for four seconds."},
	"glassware": {"for": "mage", "slot": "skill1", "rare": 2, "name": "Glassware", "text": "The frozen burst when they die."},
	"toss": {"for": "mage", "slot": "skill1", "rare": 1, "name": "Cold Shoulder", "text": "You throw the ring where you look."},
	"carpet": {"for": "mage", "slot": "skill2", "rare": 1, "name": "Burnt Carpet", "text": "The fireball leaves burning ground."},
	"litter": {"for": "mage", "slot": "skill2", "rare": 1, "name": "Small Fry", "text": "Three smaller fireballs instead of one."},
	"breath": {"for": "mage", "slot": "skill2", "rare": 2, "name": "Deep Breath", "text": "The fireball sucks them in before it bursts."},
	"blink": {"for": "mage", "slot": "dodge", "rare": 1, "name": "Skip a Step", "text": "Dodging puts you six metres further. At once."},
	"decoy": {"for": "mage", "slot": "dodge", "rare": 2, "name": "Cardboard Me", "text": "You leave a double behind. It explodes."},
	"coldfeet": {"for": "mage", "slot": "dodge", "rare": 1, "name": "Cold Feet", "text": "Dodging leaves ice behind you."},
	# ---------------------------------------------------------------- CLERIC, upgrades
	"embers": {"for": "cleric", "slot": "attack", "rare": 1, "name": "More Smoke", "text": "Twice as many embers."},
	"guided": {"for": "cleric", "slot": "attack", "rare": 1, "name": "Guided Sparks", "text": "Embers find somebody by themselves."},
	"incense": {"for": "cleric", "slot": "attack", "rare": 1, "name": "Incense", "text": "Every fourth swing leaves healing smoke."},
	"housecall": {"for": "cleric", "slot": "skill1", "rare": 1, "name": "House Call", "text": "Throw the circle. It sticks to a friend."},
	"amen": {"for": "cleric", "slot": "skill1", "rare": 1, "name": "Amen", "text": "The circle ends with a blast."},
	"rising": {"for": "cleric", "slot": "skill1", "rare": 2, "name": "Early Rising", "text": "The circle heals more. Skulls inside it grow back.", "add": {"heal": 0.3}},
	"nightlight": {"for": "cleric", "slot": "skill2", "rare": 1, "name": "Night Light", "text": "The light stays and flashes twice more."},
	"verdict": {"for": "cleric", "slot": "skill2", "rare": 1, "name": "Verdict", "text": "Whoever the light stunned takes half more."},
	"warmth": {"for": "cleric", "slot": "skill2", "rare": 1, "name": "Warm Light", "text": "The light also heals everyone near."},
	"mercy": {"for": "cleric", "slot": "dodge", "rare": 1, "name": "Passing Mercy", "text": "Dodging heals you and friends you pass."},
	"lefton": {"for": "cleric", "slot": "dodge", "rare": 1, "name": "Left On", "text": "Dodging leaves a fire burning."},
	"halo": {"for": "cleric", "slot": "dodge", "rare": 2, "name": "Halo", "text": "After a dodge the next blow misses you."},
	# ---------------------------------------------------------------- KNIGHT, items
	"sixshields": {"for": "knight", "rare": 4, "name": "Six Shields", "text": "Let go always throws it. You have six a room.", "add": {"skill1": 0.6}},
	"secondsword": {"for": "knight", "rare": 4, "lock": 30, "name": "Second Sword", "text": "No shield. Two swords. A storm of cuts instead.", "add": {"haste": 0.25}},
	"heavyheart": {"for": "knight", "rare": 1, "name": "Heavy Heart", "text": "Much more life. You dodge half as far.", "add": {"life": 0.4, "dodge": -0.45}},
	"ironjaw": {"for": "knight", "rare": 1, "name": "Iron Jaw", "text": "Every blow you block heals you.", "on": {"block": {"heal": 6}}},
	"grudge": {"for": "knight", "rare": 1, "name": "Grudge", "text": "Hurt you, and your next blow hurts more.", "on": {"hurt": {"next": 0.7}}},
	"nailcrown": {"for": "knight", "rare": 0, "name": "Crown of Nails", "text": "Whoever hurts you regrets it.", "on": {"hurt": {"nova": [2.8, 20, 0]}}},
	"hood": {"for": "knight", "rare": 2, "name": "Headsman's Hood", "text": "You hit the stunned half as hard again.", "vs": {"stun": 0.55}},
	"temper": {"for": "knight", "rare": 1, "name": "Short Temper", "text": "Every kill brings the leap closer.", "on": {"kill": {"cool": ["skill2", 1.5]}}},
	"manners": {"for": "knight", "rare": 0, "name": "Good Manners", "text": "They all come to you first. You mind less.", "add": {"hide": 0.14, "taunt": 1}},
	"anvil": {"for": "knight", "rare": 2, "lock": 12, "name": "Anvil Boots", "text": "Your leap lands twice as hard.", "add": {"skill2": 0.9}},
	# ---------------------------------------------------------------- RANGER, items
	"onearrow": {"for": "ranger", "rare": 4, "lock": 30, "name": "One Arrow", "text": "One arrow. It hits hard and always comes back."},
	"cheapstring": {"for": "ranger", "rare": 4, "name": "Dead Man's String", "text": "The string is full at once. New arrows take longer."},
	"owleye": {"for": "ranger", "rare": 1, "name": "Owl Eye", "text": "Whoever has not seen you suffers for it.", "vs": {"unaware": 0.7}},
	"quiver": {"for": "ranger", "rare": 2, "name": "Borrowed Quiver", "text": "A kill: the next three pulls are full at once."},
	"longstory": {"for": "ranger", "rare": 1, "name": "Long Story", "text": "The further it flies, the more it hurts.", "vs": {"far": 0.45}},
	"gravedirt": {"for": "ranger", "rare": 1, "name": "Grave Dirt", "text": "The snared take half more.", "vs": {"held": 0.5}},
	"softshoes": {"for": "ranger", "rare": 0, "name": "Soft Shoes", "text": "They notice you late. You walk quicker.", "add": {"sly": 0.5, "move": 0.07}},
	"secondlook": {"for": "ranger", "rare": 2, "name": "Second Look", "text": "You hit harder while they look elsewhere.", "vs": {"away": 0.35}},
	"trapper": {"for": "ranger", "rare": 1, "name": "Trapper's Tooth", "text": "Every kill brings the snare closer.", "on": {"kill": {"cool": ["skill1", 2.0]}}},
	"hatfeather": {"for": "ranger", "rare": 0, "lock": 12, "name": "Hat Feather", "text": "You shoot quicker after a dodge.", "on": {"dodge": {"quick": [3.0, 0.35]}}},
	# ---------------------------------------------------------------- MAGE, items
	"allburns": {"for": "mage", "rare": 3, "name": "Everything Burns", "text": "Your frost sets fire. Yes, frost.", "add": {"fire": 0.7}},
	"twoleft": {"for": "mage", "rare": 4, "lock": 30, "name": "Two Left Hands", "text": "Skills happen twice. They also take longer.", "add": {"cool": -0.35}},
	"glasshead": {"for": "mage", "rare": 2, "name": "Glass Head", "text": "Much more damage. Much less you.", "add": {"dmg": 0.45, "life": -0.35}},
	"candlehat": {"for": "mage", "rare": 1, "name": "Candle Hat", "text": "Your fires burn twice as hot.", "add": {"fire": 1.0}},
	"borrowed": {"for": "mage", "rare": 1, "name": "Borrowed Time", "text": "Half dead, your skills come twice as fast."},
	"lastword": {"for": "mage", "rare": 0, "name": "Last Word", "text": "When you fall apart, so does everything near."},
	"sleeves": {"for": "mage", "rare": 0, "name": "Wide Sleeves", "text": "Everything of yours reaches further.", "add": {"area": 0.35, "cool": 0.05}},
	"socks": {"for": "mage", "rare": 1, "name": "Woollen Socks", "text": "Walk ten metres: the next bolt jumps."},
	"icedrink": {"for": "mage", "rare": 1, "name": "Ice in the Drink", "text": "The slow and the frozen take more.", "vs": {"slow": 0.3}},
	"homework": {"for": "mage", "rare": 2, "lock": 12, "name": "Homework", "text": "More damage for every different thing wrong with them."},
	# ---------------------------------------------------------------- CLERIC, items
	"casket": {"for": "cleric", "rare": 4, "name": "Open Casket", "text": "You heal when monsters burn. Nothing else heals you."},
	"opinion": {"for": "cleric", "rare": 3, "lock": 30, "name": "Second Opinion", "text": "Once in every room you refuse to die."},
	"plate": {"for": "cleric", "rare": 1, "name": "Collection Plate", "text": "Healing you do not need hurts somebody else."},
	"bread": {"for": "cleric", "rare": 0, "name": "Old Bread", "text": "You heal half more.", "add": {"heal": 0.5}},
	"choir": {"for": "cleric", "rare": 1, "name": "Choir", "text": "You hit harder for every friend near. God counts.", "add": {"dmg": 0.06}},
	"matchbox": {"for": "cleric", "rare": 1, "name": "Holy Matches", "text": "Your fires burn much hotter.", "add": {"fire": 0.8}},
	"thickair": {"for": "cleric", "rare": 1, "name": "Thick Air", "text": "Nobody hurries inside your circle."},
	"hairshirt": {"for": "cleric", "rare": 1, "name": "Hair Shirt", "text": "Pain brings your skills back sooner.", "on": {"hurt": {"cool": ["both", 1.6]}}},
	"bellrope": {"for": "cleric", "rare": 2, "name": "Bell Rope", "text": "Every skill gives you 12 guard.", "on": {"skill": {"guard": 12}}},
	"tithe": {"for": "cleric", "rare": 0, "lock": 12, "name": "Tithe", "text": "Every kill pays you back a little.", "on": {"kill": {"heal": 3, "gold": 1}}},
	# ---------------------------------------------------------------- everybody
	"rib": {"rare": 0, "stack": 4, "name": "Spare Rib", "text": "More life.", "add": {"life": 0.2}},
	"tooth": {"rare": 0, "stack": 4, "name": "Loose Tooth", "text": "Sometimes you hit twice as hard.", "add": {"crit": 0.09}},
	"shoes": {"rare": 0, "name": "Good Shoes", "text": "You are quicker on your feet.", "add": {"move": 0.09}},
	"tea": {"rare": 0, "stack": 3, "name": "Strong Tea", "text": "You strike quicker.", "add": {"haste": 0.11}},
	"thickbook": {"rare": 0, "stack": 2, "name": "Thick Book", "text": "Skills come back sooner.", "add": {"cool": 0.12}},
	"opinionated": {"rare": 0, "stack": 4, "name": "Sharp Opinion", "text": "You hit harder.", "add": {"dmg": 0.1}},
	"salt": {"rare": 1, "name": "Bag of Salt", "text": "You enter every room with 25 guard.", "on": {"enter": {"guard": 25}}},
	"matches": {"rare": 1, "name": "Dry Matches", "text": "Your hits sometimes set fire.", "on": {"hit": {"bits": [0.2, T.FIRE]}}},
	"wetfinger": {"rare": 1, "name": "Wet Finger", "text": "Your hits sometimes jump to others.", "on": {"hit": {"bits": [0.2, T.SPARK]}}},
	"coldcoin": {"rare": 1, "name": "Cold Coin", "text": "Your hits sometimes slow.", "on": {"hit": {"bits": [0.3, T.FROST]}}},
	"cheese": {"rare": 1, "name": "Old Cheese", "text": "Your hits sometimes make them rot.", "on": {"hit": {"bits": [0.2, T.ROT]}}},
	"luckyrib": {"rare": 2, "name": "Wishbone", "text": "You find better things.", "add": {"luck": 1.0}},
	"wallet": {"rare": 2, "name": "Fat Wallet", "text": "The richer you are, the harder you hit."},
	"smelling": {"rare": 1, "name": "Smelling Salts", "text": "You live longer. Friends in your arm wake quicker.", "add": {"life": 0.12}},
	"polish": {"rare": 2, "lock": 6, "name": "Skull Polish", "text": "As a skull you bite five times harder."},
	"crumbs": {"rare": 0, "name": "Crumbs", "text": "A cleared room feeds you.", "on": {"clear": {"heal": 14}}},
	"hollowleg": {"rare": 2, "lock": 20, "name": "Hollow Leg", "text": "Every kill heals you.", "on": {"kill": {"heal": 4}}},
	"lastbreath": {"rare": 3, "lock": 45, "name": "Last Breath", "text": "Nearly dead, you hit twice as hard."}}

## Weapons: a class has four families; their ids: game/gear.gd. Numbers are read by game/heroes/<class>.gd
const WEAPONS := {
	"sword": {"for": "knight", "name": "Sword", "text": "Three cuts. The third means it.", "every": 0.46, "at": 0.13, "reach": 2.7, "arc": 46.0, "dmg": 18.0, "third": 1.7, "act": "swing"},
	"mace": {"for": "knight", "name": "Mace", "text": "Slow. They fly. The third stuns.", "every": 0.78, "at": 0.22, "reach": 2.6, "arc": 48.0, "dmg": 32.0, "third": 1.5, "act": "heavy", "bits": T.HEAVY, "lock": 4},
	"spear": {"for": "knight", "name": "Spear", "text": "Long and narrow. Goes through a queue.", "every": 0.5, "at": 0.12, "reach": 4.3, "arc": 9.0, "dmg": 23.0, "third": 1.6, "act": "poke", "lock": 9},
	"flail": {"for": "knight", "name": "Flail", "text": "Hits everybody around. Not very hard.", "every": 0.62, "at": 0.13, "reach": 3.1, "arc": 125.0, "dmg": 16.0, "third": 1.6, "act": "swing2", "lock": 16},
	"axe": {"for": "knight", "name": "Axe", "text": "Hard cuts. The third splits armour.", "every": 0.68, "at": 0.13, "reach": 2.6, "arc": 52.0, "dmg": 27.0, "third": 1.7, "act": "swing", "lock": 2},
	"greatsword": {"for": "knight", "name": "Greatsword", "text": "Slow sweeps. Hold on: the next is great.", "every": 1.0, "at": 0.22, "reach": 3.5, "arc": 80.0, "dmg": 39.0, "third": 1.0, "great": 2.1, "act": "swing2", "lock": 12},
	"bow": {"for": "ranger", "name": "Bow", "text": "Tap: quick arrows. Hold: one through them all.", "every": 0.3, "dmg": 15.6, "speed": 36.0, "pull": 0.45, "fetch": 0.47, "full": 3.4, "pierce": 4},
	"crossbow": {"for": "ranger", "name": "Crossbow", "text": "One heavy bolt at a time. Goes through two.", "every": 0.92, "dmg": 47.0, "speed": 48.0, "pierce": 1, "lock": 4},
	"knives": {"for": "ranger", "name": "Knives", "text": "Many, quick, and only from close.", "every": 0.19, "dmg": 11.6, "speed": 25.0, "range": 11.0, "lock": 9},
	"longbow": {"for": "ranger", "name": "Longbow", "text": "A longer pull. Best when nobody saw you.", "every": 0.52, "dmg": 28.0, "speed": 48.0, "pull": 0.7, "fetch": 0.57, "full": 2.6, "pierce": 9, "unaware": 0.5, "lock": 16},
	"repeater": {"for": "ranger", "name": "Repeater", "text": "Five small bolts in one breath.", "every": 0.8, "dmg": 8.0, "speed": 42.0, "burst": 5, "gap": 0.07, "lock": 2},
	"chakram": {"for": "ranger", "name": "Chakram", "text": "Flies out and comes back. Through everybody.", "every": 0.72, "dmg": 20.0, "speed": 21.0, "range": 13.0, "pierce": 99, "out": 2, "lock": 12},
	"wand": {"for": "mage", "name": "Wand", "text": "Small bolts, many of them.", "every": 0.27, "dmg": 13.4, "speed": 25.0},
	"staff": {"for": "mage", "name": "Staff", "text": "Slow orbs that burst.", "every": 0.74, "dmg": 33.0, "speed": 17.0, "splash": 1.8, "lock": 4},
	"tome": {"for": "mage", "name": "Tome", "text": "Read aloud. It never misses, up close.", "every": 0.14, "dmg": 7.2, "beam": 8.5, "lock": 9},
	"skulls": {"for": "mage", "name": "Two Skulls", "text": "They find their own way. They complain.", "every": 0.6, "dmg": 15.2, "speed": 15.0, "home": 5.0, "count": 2, "lock": 16},
	"orb": {"for": "mage", "name": "Orb", "text": "Hangs in the air and shoots by itself.", "every": 0.85, "dmg": 9.5, "speed": 17.0, "hang": 5.0, "beat": 0.45, "most": 3, "beam": 9.0, "lock": 2},
	"lantern": {"for": "mage", "name": "Lantern", "text": "A cone of cold fire. Slows whoever stands in it.", "every": 0.12, "dmg": 6.0, "beam": 6.8, "cone": 24.0, "lock": 12},
	"censer": {"for": "cleric", "name": "Censer", "text": "Swings wide and throws embers.", "every": 0.56, "at": 0.13, "reach": 2.9, "arc": 62.0, "dmg": 16.0, "embers": 3, "ember": 5.5},
	"bell": {"for": "cleric", "name": "Hand Bell", "text": "Rings around whoever it hits. Slows them.", "every": 0.8, "at": 0.22, "reach": 2.7, "arc": 45.0, "dmg": 23.0, "embers": 0, "ring": 2.4, "lock": 4},
	"candlestick": {"for": "cleric", "name": "Candlestick", "text": "Long, narrow, and on fire.", "every": 0.5, "at": 0.13, "reach": 3.9, "arc": 12.0, "dmg": 16.0, "embers": 1, "ember": 7.5, "bits": T.FIRE, "lock": 9},
	"mace2": {"for": "cleric", "name": "Star", "text": "Heavy. Sparks fly on from whoever it hits.", "every": 0.92, "at": 0.22, "reach": 2.7, "arc": 48.0, "dmg": 32.0, "embers": 0, "sparks": 4, "ember": 8.0, "bits": T.HEAVY, "lock": 2},
	"icon": {"for": "cleric", "name": "Icon", "text": "Hold it up. Whoever it sees burns.", "every": 0.25, "dmg": 7.6, "beam": 13.0, "sight": 24.0, "eyes": 5, "bits": T.FIRE, "lock": 12},
	"beads": {"for": "cleric", "name": "Prayer Beads", "text": "Thrown one by one. They find the way.", "every": 0.36, "dmg": 14.5, "speed": 21.0, "home": 3.0, "lock": 16}}
const FIRST := {"knight": "sword", "ranger": "bow", "mage": "wand", "cleric": "censer"}

static func _gear() -> GDScript: return load("res://game/gear.gd")      # not preloaded: it reads this file
static func families(cls: String) -> Array: return WEAPONS.keys().filter(func(w): return WEAPONS[w]["for"] == cls)
static func weapon(id: String) -> Dictionary: return _gear().weapon(id)      # "w:mace:fire:2:17" -> its line, with elem, rare, id, traits; the first sword for nonsense
static func fits(id: String, cls: String) -> bool:
	if id.begins_with("w:"): var s := id.split(":"); return s.size() >= 4 and WEAPONS.has(s[1]) and WEAPONS[s[1]]["for"] == cls
	if id.begins_with("a:"): return _gear().SETS[_gear().piece(id).set]["for"] in ["", cls]
	if not ALL.has(id): return false
	var f: Variant = ALL[id].get("for", "")
	return cls in f if f is Array else (f == "" or f == cls)
## What a card shows: {id, name, text, rare, kind "skill" "item" "weapon" "armour", slot}; weapons and armour: also lines (three at most), dry, set, legend
static func card(id: String) -> Dictionary:
	if id.begins_with("w:") or id.begins_with("a:"): return _gear().card(id)
	var i: Dictionary = ALL.get(id, {})
	return {"id": id, "name": i.get("name", "Nothing"), "text": i.get("text", ""), "rare": i.get("rare", 0), "kind": "skill" if i.has("slot") else "item", "slot": i.get("slot", "")}
