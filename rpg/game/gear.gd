extends RefCounted
## What one wears and what it can do, all of it out of its id, so that the same id is the same thing on every machine. Runs no fight: what happens at the moment of a blow is in game/powers.gd.
##   weapon "w:<family>:<fire|frost|spark|rot|->:<rare 0..4>:<seed 0..9999>" (four parts = seed 0)      armour "a:<helm|chest|hands|feet>:<set>:<rare>:<seed>"
##   The thousands of the seed say how deep it was found: level 0 below 3000, 1 below 6000, 2 below 9000, then 3.
##   look name lines card against roll melt price as agreed; weapon(id) the dictionary the heroes read (kit.weapon); piece(id) the same for armour; traits(id) keys of TRAITS or WORN
## To add a trait: a line in TRAITS (weapons) or WORN (armour). pre / of = its word before or behind the name; text at most 30 letters; way = only for "blade" (swung) "shot" (flies) "beam";
##   add vs on = as in game/items.gd (more of them: see kit.gd); reach arc pierce home fast wide = changed on the weapon itself. A line without any of these is done in game/powers.gd by its key.
const Items := preload("res://game/items.gd")
const T := preload("res://game/table.gd")
const RARE := ["common", "uncommon", "rare", "epic", "legendary"]
const COLOUR := [Color("b9b2a0"), Color("5fae55"), Color("4f8fe0"), Color("a65be0"), Color("ff8a24")]
const SLOTS := ["weapon", "helm", "chest", "hands", "feet"]
const PARTS := ["helm", "chest", "hands", "feet"]
const GLOW := {"fire": Color("ff6a1e"), "frost": Color("7fd0ff"), "spark": Color("c9b4ff"), "rot": Color("a6c23a")}
const ELEM := {"fire": "Burning", "frost": "Frozen", "spark": "Crackling", "rot": "Rotten"}
const UP := [1.0, 1.14, 1.28, 1.44, 1.62]                      # how much harder a weapon hits, by rarity
const DEEP := 0.25                                             # and for every floor deeper
const MANY := [0, 1, 2, 3, 3]                                  # traits, by rarity
const SPLIT := 4096                                            # a bit of a blow: splits armour, for six seconds more gets through
const ARMOUR := {"helm": 0.03, "chest": 0.045, "hands": 0.02, "feet": 0.025}      # less hurt, common; together 12 percent
const BETTER := [1.0, 1.5, 2.05, 2.65, 3.33]                   # times so much by rarity: a legendary set 40 percent
const TOUGHEST := 0.6                                          # more never helps
const MELT := [2, 4, 8, 15, 30]
const PRICE := [30, 48, 75, 115, 175]
const WAY := {"sword": "blade", "mace": "blade", "spear": "blade", "flail": "blade", "axe": "blade", "greatsword": "blade", "censer": "blade", "bell": "blade", "candlestick": "blade", "mace2": "blade",
	"bow": "shot", "crossbow": "shot", "knives": "shot", "longbow": "shot", "repeater": "shot", "chakram": "shot", "wand": "shot", "staff": "shot", "skulls": "shot", "beads": "shot", "orb": "beam", "tome": "beam", "lantern": "beam", "icon": "beam"}
const NOUN := {"sword": ["Sword", "Blade", "Falchion"], "mace": ["Mace", "Hammer", "Cudgel"], "spear": ["Spear", "Pike", "Lance"], "flail": ["Flail", "Chain", "Thresher"], "axe": ["Axe", "Hatchet", "Cleaver"], "greatsword": ["Greatsword", "Slab", "Zweihander"],
	"bow": ["Bow", "Hornbow", "Shortbow"], "crossbow": ["Crossbow", "Arbalest", "Stockbow"], "knives": ["Knives", "Daggers", "Shivs"], "longbow": ["Longbow", "Yew", "Warbow"], "repeater": ["Repeater", "Stinger", "Rattler"], "chakram": ["Chakram", "Ring", "Halo"],
	"wand": ["Wand", "Twig", "Finger"], "staff": ["Staff", "Crook", "Pole"], "tome": ["Tome", "Psalter", "Ledger"], "skulls": ["Two Skulls", "Two Heads", "Twins"], "orb": ["Orb", "Eye", "Globe"], "lantern": ["Lantern", "Lamp", "Cage"],
	"censer": ["Censer", "Thurible", "Smoker"], "bell": ["Hand Bell", "Bell", "Chime"], "candlestick": ["Candlestick", "Taper", "Candelabrum"], "beads": ["Prayer Beads", "Beads", "Rosary"], "mace2": ["Star", "Morning Star", "Thorn"], "icon": ["Icon", "Saint", "Panel"]}
const WORN_OUT := ["Old", "Bent", "Dull", "Borrowed", "Chipped", "Tired", "Cheap", "Honest", "Crooked", "Late", "Damp", "Someone's", "Second", "Plain", "Rusty", "Sad"]

const TRAITS := {
	# ------------------------------------------------ any weapon
	"hungry": {"pre": "Hungry", "of": "of Hunger", "text": "Hits give life back", "add": {"steal": 0.05}},
	"thirsty": {"pre": "Thirsty", "of": "of Thirst", "text": "Kills heal you", "on": {"kill": {"heal": 3}}},
	"restless": {"pre": "Restless", "of": "of Unrest", "text": "Kills make you quicker", "on": {"kill": {"quick": [3.0, 0.3]}}},
	"keen": {"pre": "Keen", "of": "of Keenness", "text": "Often hits twice as hard", "add": {"crit": 0.14}},
	"cruel": {"pre": "Cruel", "of": "of Cruelty", "text": "Lucky hits hurt far more", "add": {"crit": 0.05, "luckier": 0.8}},
	"spiteful": {"pre": "Spiteful", "of": "of Arson", "text": "More against the burning", "vs": {"burn": 0.4}, "likes": "fire"},
	"heartless": {"pre": "Heartless", "of": "of Winter", "text": "More against the slow", "vs": {"slow": 0.4}, "likes": "frost"},
	"merciless": {"pre": "Merciless", "of": "of No Mercy", "text": "More against the stunned", "vs": {"stun": 0.55}},
	"rude": {"pre": "Rude", "of": "of First Words", "text": "The first hit hurts most", "vs": {"full": 0.7}},
	"final": {"pre": "Final", "of": "of Last Words", "text": "More against the nearly dead", "vs": {"low": 0.7}},
	"quiet": {"pre": "Quiet", "of": "of Whispers", "text": "More against the unaware", "vs": {"unaware": 0.7}},
	"cowardly": {"pre": "Cowardly", "of": "of Bad Manners", "text": "More from behind", "vs": {"away": 0.45}},
	"envious": {"pre": "Envious", "of": "of Giants", "text": "More against the big ones", "vs": {"big": 0.4}},
	"clingy": {"pre": "Clingy", "of": "of Close Talk", "text": "More from very near", "vs": {"near": 0.3}},
	"distant": {"pre": "Distant", "of": "of Far Away", "text": "More from far away", "vs": {"far": 0.45}, "way": "shot"},
	"lonely": {"pre": "Lonely", "of": "of Loneliness", "text": "More against who stands alone", "vs": {"alone": 0.4}},
	"crowded": {"pre": "Crowded", "of": "of the Crowd", "text": "Stronger the more are near"},
	"bursting": {"pre": "Bursting", "of": "of the Fifth Blow", "text": "Every fifth hit bursts"},
	"messy": {"pre": "Messy", "of": "of Loud Ends", "text": "Who dies of it bursts"},
	"greedy": {"pre": "Greedy", "of": "of Small Change", "text": "Kills pay you", "on": {"kill": {"gold": 1.5}}},
	"clever": {"pre": "Clever", "of": "of Practice", "text": "Hits bring skills back", "on": {"hit": {"cool": ["both", 0.14]}}},
	"stubborn": {"pre": "Stubborn", "of": "of Cover", "text": "Kills give you guard", "on": {"kill": {"guard": 7}}},
	"learned": {"pre": "Learned", "of": "of Study", "text": "A skill: next hit twice as hard", "on": {"skill": {"next": 1.0}}},
	"nimble": {"pre": "Nimble", "of": "of Side Steps", "text": "A dodge: next hit is harder", "on": {"dodge": {"next": 0.8}}},
	"slippery": {"pre": "Slippery", "of": "of Escape", "text": "A dodge makes you quicker", "on": {"dodge": {"quick": [2.0, 0.3]}}},
	"bitter": {"pre": "Bitter", "of": "of Grudges", "text": "Hurt you: next hit is harder", "on": {"hurt": {"next": 1.3}}},
	"nervous": {"pre": "Nervous", "of": "of Nerves", "text": "Some hits jump to others", "on": {"hit": {"bits": [0.25, T.SPARK]}}, "not": "spark"},
	"oily": {"pre": "Oily", "of": "of Lamp Oil", "text": "Some hits set fire", "on": {"hit": {"bits": [0.25, T.FIRE]}}, "not": "fire"},
	"chilly": {"pre": "Chilly", "of": "of Cold Feet", "text": "Some hits slow", "on": {"hit": {"bits": [0.35, T.FROST]}}, "not": "frost"},
	"foul": {"pre": "Foul", "of": "of Old Cheese", "text": "Some hits rot", "on": {"hit": {"bits": [0.25, T.ROT]}}, "not": "rot"},
	"loud": {"pre": "Loud", "of": "of Headaches", "text": "Some hits stun", "on": {"hit": {"bits": [0.1, T.STUN]}}},
	"sticky": {"pre": "Sticky", "of": "of Glue", "text": "Some hits nail them down", "on": {"hit": {"bits": [0.16, T.HOLD]}}},
	"heavy": {"pre": "Heavy", "of": "of Weight", "text": "Hits push and open shields", "add": {"push": 0.8}, "bits": T.HEAVY},
	"splitting": {"pre": "Splitting", "of": "of Cracks", "text": "Some hits split armour", "on": {"hit": {"bits": [0.2, SPLIT]}}},
	"patient": {"pre": "Patient", "of": "of Patience", "text": "Rest a moment: harder hit"},
	"frantic": {"pre": "Frantic", "of": "of Haste", "text": "Quicker with every hit"},
	"grinding": {"pre": "Grinding", "of": "of the Mill", "text": "Same victim: harder each hit"},
	"desperate": {"pre": "Desperate", "of": "of Despair", "text": "Less life, harder hits"},
	"proud": {"pre": "Proud", "of": "of Pride", "text": "Unhurt you hit harder"},
	"double": {"pre": "Double", "of": "of Seconds", "text": "Every fourth hit lands twice"},
	"gossiping": {"pre": "Gossiping", "of": "of Gossip", "text": "Every third hit is passed on"},
	"smouldering": {"pre": "Smouldering", "of": "of Ashes", "text": "Who dies of it leaves fire"},
	"wintry": {"pre": "Wintry", "of": "of Frostbite", "text": "Who dies of it chills others"},
	"lucky": {"pre": "Lucky", "of": "of Luck", "text": "You find better things", "add": {"luck": 0.6, "crit": 0.04}},
	"thundering": {"pre": "Thundering", "of": "of Bad Weather", "text": "Every eighth hit: lightning"},
	"wide": {"pre": "Generous", "of": "of Plenty", "text": "Everything reaches further", "add": {"area": 0.22}},
	# ------------------------------------------------ what flies
	"queue": {"pre": "Pushing", "of": "of the Queue", "text": "Goes through one more", "way": "shot", "pierce": 1},
	"twin": {"pre": "Twin", "of": "of Two Minds", "text": "Every third shot is two", "way": "shot"},
	"splintered": {"pre": "Splintered", "of": "of Splinters", "text": "Every third hit splinters", "way": "shot"},
	"nosy": {"pre": "Nosy", "of": "of Nosiness", "text": "Shots turn after them", "way": "shot", "home": 2.6},
	"swift": {"pre": "Swift", "of": "of Swiftness", "text": "Flies faster, hits harder", "way": "shot", "fast": 1.4, "add": {"attack": 0.1}},
	"fat": {"pre": "Fat", "of": "of Fat Shots", "text": "Fat shots, hard to miss", "way": "shot", "wide": 0.45, "add": {"attack": 0.08}},
	"bouncing": {"pre": "Bouncing", "of": "of Bouncing", "text": "Shots bounce to one more", "way": "shot"},
	# ------------------------------------------------ what is swung
	"long": {"pre": "Long", "of": "of Long Arms", "text": "Reaches further", "way": "blade", "reach": 0.7},
	"sweeping": {"pre": "Sweeping", "of": "of Elbow Room", "text": "Swings wider", "way": "blade", "arc": 28.0},
	"dramatic": {"pre": "Dramatic", "of": "of Drama", "text": "Every third blow is harder", "way": "blade"},
	"windy": {"pre": "Windy", "of": "of Draughts", "text": "Every fourth blow flies on", "way": "blade"},
	# ------------------------------------------------ what shines, reads, hangs
	"bright": {"pre": "Bright", "of": "of Long Light", "text": "Reaches much further", "way": "beam", "beam": 1.35},
	"insistent": {"pre": "Insistent", "of": "of Nagging", "text": "Often pushes them back", "way": "beam", "on": {"hit": {"bits": [0.3, T.HEAVY]}}, "add": {"push": 0.8}}}

## One for every family: a name, a dry line, and what nothing else can do
const LEGEND := {
	"sword": {"key": "promise", "name": "Yesterday's Promise", "dry": "It was going to stop.", "text": "Third cut: three ghosts repeat it"},
	"mace": {"key": "landlord", "name": "The Landlord", "dry": "He comes up in person.", "text": "Third blow: the shock walks on"},
	"spear": {"key": "goodbye", "name": "The Long Goodbye", "dry": "Still leaving.", "text": "Every second thrust goes 12 metres"},
	"flail": {"key": "reunion", "name": "Family Reunion", "dry": "Everybody has to come.", "text": "Third swing pulls everyone in"},
	"axe": {"key": "headache", "name": "Old Headache", "dry": "One cure.", "text": "Kills the nearly dead. Hits the King twice."},
	"greatsword": {"key": "funeral", "name": "Funeral Weather", "dry": "Bring a coat.", "text": "Great swings shake the whole room"},
	"bow": {"key": "unfinished", "name": "Unfinished Business", "dry": "It has a list.", "text": "An arrow that kills flies on"},
	"crossbow": {"key": "argument", "name": "The Argument", "dry": "You think it is over.", "text": "Bolts stay in, then blow up"},
	"knives": {"key": "cutlery", "name": "Nobody's Cutlery", "dry": "Counted after dinner.", "text": "Every knife comes back through them"},
	"longbow": {"key": "moonwidow", "name": "Moonwidow", "dry": "She waits for the arrow.", "text": "A full pull calls down a rain"},
	"repeater": {"key": "wasp", "name": "Paper Wasp", "dry": "It did not start this.", "text": "Hits keep the burst going"},
	"chakram": {"key": "moons", "name": "Both Moons", "dry": "One was never enough.", "text": "Throws two, and both come back"},
	"wand": {"key": "murmur", "name": "Little Murmur", "dry": "Then it says it aloud.", "text": "Every tenth bolt is all ten"},
	"staff": {"key": "grandmother", "name": "Grandmother", "dry": "Come here. Closer.", "text": "Orbs pull them in and burst again"},
	"tome": {"key": "chapter", "name": "The Last Chapter", "dry": "Everybody dies.", "text": "Reads to three more at once"},
	"skulls": {"key": "parents", "name": "The Parents", "dry": "They brought them along.", "text": "Four skulls instead of two"},
	"orb": {"key": "sun", "name": "Small Sun", "dry": "Do not look at it.", "text": "Orbs burn around them, then burst"},
	"lantern": {"key": "bluehour", "name": "The Blue Hour", "dry": "Nobody goes home.", "text": "Who dies in it freezes the rest"},
	"censer": {"key": "house", "name": "Breath of the House", "dry": "It has been a long house.", "text": "Third swing: smoke that burns them"},
	"bell": {"key": "curfew", "name": "Curfew", "dry": "You heard.", "text": "Third ring stuns all who hear it"},
	"candlestick": {"key": "vigil", "name": "The Vigil", "dry": "Somebody stays up.", "text": "Whoever burns near you heals you"},
	"beads": {"key": "sorry", "name": "A Hundred Sorrys", "dry": "None of them meant.", "text": "Every tenth bead brings ten more"},
	"mace2": {"key": "morning", "name": "Morning, Finally", "dry": "It gets everyone up.", "text": "Every kill drops a star on the next"},
	"icon": {"key": "saint", "name": "Saint Nobody", "dry": "Eyes follow you.", "text": "Seen long enough, they kneel"}}

const SETS := {
	"oath": {"name": "The Broken Oath", "for": "knight", "pieces": ["Oath Helm", "Oath Mail", "Oath Gauntlets", "Oath Greaves"], "two": "A parry heals you", "four": "After a parry or bash you strike twice", "add2": {}, "on2": {"parry": {"heal": 6}}},
	"siege": {"name": "Siege Plate", "for": "knight", "pieces": ["Siege Helm", "Siege Plate", "Siege Fists", "Siege Boots"], "two": "Nothing pushes you. Less hurt", "four": "Stand still: half hurt, heavy blows", "add2": {"hide": 0.06, "firm": 1.0}},
	"moss": {"name": "Moss Warden", "for": "ranger", "pieces": ["Moss Hood", "Moss Coat", "Moss Gloves", "Moss Boots"], "two": "They notice you late", "four": "Stand still: they lose you, next shot triple", "add2": {"sly": 0.5}, "vs2": {"unaware": 0.35}},
	"crow": {"name": "Crow Feathers", "for": "ranger", "pieces": ["Crow Mask", "Crow Coat", "Crow Claws", "Crow Boots"], "two": "Kills make you fast", "four": "Every fifth hit sends out a crow", "add2": {"move": 0.05}, "on2": {"kill": {"quick": [2.5, 0.25]}}},
	"ash": {"name": "Ashen Robes", "for": "mage", "pieces": ["Ashen Hood", "Ashen Robe", "Ashen Gloves", "Ashen Shoes"], "two": "Your fires burn hotter", "four": "The burning burst when they die", "add2": {"fire": 0.6}},
	"star": {"name": "Starless Night", "for": "mage", "pieces": ["Starless Cowl", "Starless Robe", "Starless Hands", "Starless Shoes"], "two": "Skills come back sooner", "four": "After a skill five hits hit all around", "add2": {"cool": 0.12}},
	"candle": {"name": "Candle Vigil", "for": "cleric", "pieces": ["Candle Crown", "Vigil Vestment", "Wax Gloves", "Vigil Sandals"], "two": "You heal more", "four": "Skills light candles that walk with you", "add2": {"heal": 0.3}},
	"bone": {"name": "Bone Saint", "for": "cleric", "pieces": ["Bone Mitre", "Bone Cope", "Bone Fingers", "Bone Shoes"], "two": "More life", "four": "Third kill: a bone that stops one blow", "add2": {"life": 0.15}},
	"rag": {"name": "Grave Rags", "for": "", "pieces": ["Grave Hood", "Grave Wraps", "Grave Mitts", "Grave Sandals"], "two": "You are quicker on your feet", "four": "Once a room the rags die instead of you", "add2": {"move": 0.07}},
	"king": {"name": "The King's Own", "for": "", "pieces": ["King's Crown", "King's Coat", "King's Gloves", "King's Boots"], "two": "You hit harder", "four": "Every kill crowns you: harder all room", "add2": {"dmg": 0.08}},
	"drown": {"name": "Drowned Guard", "for": "", "pieces": ["Drowned Helm", "Drowned Mail", "Drowned Gloves", "Drowned Boots"], "two": "Some hits slow", "four": "Whoever hurts you freezes, and so do all", "add2": {}, "on2": {"hit": {"bits": [0.2, T.FROST]}}},
	"gold": {"name": "Tax Collector", "for": "", "pieces": ["Taxman's Hat", "Taxman's Coat", "Taxman's Gloves", "Taxman's Shoes"], "two": "More gold", "four": "Your purse bleeds before you do", "add2": {"gold": 0.4}}}

## Traits of armour: `for` = where they are found (else everywhere). Numbers grow with the rarity
const WORN := {
	"hale": {"pre": "Hale", "of": "of Life", "text": "More life", "add": {"life": 0.05}},
	"light": {"pre": "Light", "of": "of Errands", "text": "Quicker feet", "for": ["feet", "chest"], "add": {"move": 0.035}},
	"wise": {"pre": "Wise", "of": "of Study", "text": "Skills come back sooner", "for": ["helm", "chest"], "add": {"cool": 0.045}},
	"springy": {"pre": "Springy", "of": "of Leaps", "text": "A longer dodge", "for": ["feet"], "add": {"dodge": 0.14}},
	"ready": {"pre": "Ready", "of": "of Readiness", "text": "Dodge again sooner", "for": ["feet", "helm"], "add": {"ready": 0.16}},
	"thorny": {"pre": "Thorny", "of": "of Thorns", "text": "Who hurts you is hurt", "for": ["chest", "hands", "helm"], "add": {"thorns": 10.0}},
	"rich": {"pre": "Rich", "of": "of Pockets", "text": "More gold", "add": {"gold": 0.12}},
	"kind": {"pre": "Kind", "of": "of Kindness", "text": "Healing does more", "for": ["helm", "chest", "hands"], "add": {"heal": 0.12}},
	"sharp": {"pre": "Sharp", "of": "of Sharp Eyes", "text": "Lucky hits more often", "for": ["helm", "hands"], "add": {"crit": 0.04}},
	"quick": {"pre": "Quick", "of": "of Quick Hands", "text": "You strike quicker", "for": ["hands"], "add": {"haste": 0.06}},
	"strong": {"pre": "Strong", "of": "of Strength", "text": "You hit harder", "for": ["hands", "chest"], "add": {"dmg": 0.05}},
	"roomy": {"pre": "Roomy", "of": "of Elbows", "text": "Everything reaches further", "for": ["hands", "helm"], "add": {"area": 0.06}},
	"padded": {"pre": "Padded", "of": "of Padding", "text": "Guard in every new room", "for": ["chest", "helm"], "on": {"enter": {"guard": 9}}},
	"fed": {"pre": "Fed", "of": "of Crumbs", "text": "A cleared room feeds you", "for": ["chest", "feet"], "on": {"clear": {"heal": 6}}},
	"lucky": {"pre": "Lucky", "of": "of Luck", "text": "You find better things", "add": {"luck": 0.25}},
	"sore": {"pre": "Sore", "of": "of Sore Points", "text": "Pain brings skills back", "for": ["helm", "chest"], "on": {"hurt": {"cool": ["both", 0.8]}}},
	"soft": {"pre": "Soft", "of": "of Soft Steps", "text": "They notice you late", "for": ["feet"], "add": {"sly": 0.5}},
	"warm": {"pre": "Warm", "of": "of Embers", "text": "Your fires burn hotter", "for": ["hands", "chest"], "add": {"fire": 0.15}},
	"schooled": {"pre": "Schooled", "of": "of the School", "text": "First skill hits harder", "for": ["helm", "hands"], "add": {"skill1": 0.12}},
	"trained": {"pre": "Trained", "of": "of Training", "text": "Second skill hits harder", "for": ["helm", "hands", "feet"], "add": {"skill2": 0.12}},
	"firm": {"pre": "Firm", "of": "of Firm Ground", "text": "Blows push you less", "for": ["feet", "chest"], "add": {"firm": 0.5}},
	"thick": {"pre": "Thick", "of": "of Thick Skin", "text": "Less hurt still", "for": ["chest", "helm"], "add": {"hide": 0.015}}}

## Named legendary armour: two for each slot, by its seed; one power each (game/powers.gd)
const RELIC := {
	"helm": [{"key": "oldking", "name": "Hat of the Old King", "dry": "Slightly bitten.", "text": "Nearly dead, you hit twice as hard"}, {"key": "bucket", "name": "The Good Bucket", "dry": "It was a bucket first.", "text": "The first blow in a room does nothing"}],
	"chest": [{"key": "hedge", "name": "The Hedge", "dry": "Nobody hugs it.", "text": "Blows are given back threefold"}, {"key": "oven", "name": "Oven Door", "dry": "Still warm.", "text": "Hurt you, and they catch fire"}],
	"hands": [{"key": "debts", "name": "Hands Full of Debts", "dry": "They take, too.", "text": "Every tenth hit heals you"}, {"key": "applause", "name": "Slow Applause", "dry": "One clap at a time.", "text": "Every twelfth hit claps like thunder"}],
	"feet": [{"key": "errand", "name": "Last Errand", "dry": "It was milk.", "text": "Dodging burns the ground behind you"}, {"key": "guest", "name": "The Late Guest", "dry": "Do not get up.", "text": "A dodge knocks down who stands near"}]}

# ------------------------------------------------------------------ reading an id
static var _memo := {}
static func is_gear(id: String) -> bool: return id.begins_with("w:") or id.begins_with("a:")
static func level(id: String) -> int: var s := id.split(":"); return clampi(int(s[4]) / 3000, 0, 3) if s.size() > 4 else 0
static func _dice(id: String, what: String) -> RandomNumberGenerator: var g := RandomNumberGenerator.new(); g.seed = hash(id + what); return g
## The weapon as the heroes read it: its line of Items.WEAPONS, changed by traits, with fam elem rare id name traits legend up (how much harder than its line) crit
static func weapon(id: String) -> Dictionary:
	if _memo.has(id) and id.begins_with("w:"): return _memo[id].duplicate()
	var s := id.split(":"); var fam: String = s[1] if s.size() >= 4 and s[0] == "w" and Items.WEAPONS.has(s[1]) else "sword"
	var w: Dictionary = Items.WEAPONS[fam].duplicate(); w.fam = fam; w.elem = s[2] if s.size() >= 4 and ELEM.has(s[2]) else "-"; w.rare = clampi(int(s[3]), 0, 4) if s.size() >= 4 else 0
	w.id = id; w.seed = clampi(int(s[4]), 0, 9999) if s.size() > 4 else 0; w.level = level(id); w.way = WAY[fam]; w.up = UP[w.rare] * (1.0 + DEEP * w.level); w.crit = 0.0; w.legend = LEGEND[fam].key if w.rare == 4 else ""
	var t: Array = []; var g := _dice(id, "traits"); var can := TRAITS.keys().filter(func(k): var l: Dictionary = TRAITS[k]; return l.get("way", w.way) == w.way and l.get("not", "") != w.elem and l.get("likes", w.elem) == w.elem)
	if w.rare == 4 and fam == "axe": can.erase("final")
	while t.size() < MANY[w.rare]: var k: String = can[g.randi() % can.size()]; can.erase(k); t.append(k)
	w.traits = t
	if w.seed > 0:                                                 # no two are quite alike
		var a := g.randf_range(-0.08, 0.08); w.dmg *= 1.0 + a; w.every *= 1.0 + a * 0.6 + g.randf_range(-0.05, 0.05); w.crit = g.randf_range(0.0, 0.05)
	_fit(w)
	w.name = _call(w)
	if _memo.size() > 300: _memo.clear()
	_memo[id] = w
	return w.duplicate()
static func _fit(w: Dictionary) -> void:                       # what traits and a legend change on the weapon itself
	for k in w.traits:
		var l: Dictionary = TRAITS[k]
		if l.has("bits"): w.bits = int(w.get("bits", 0)) | int(l.bits)
		if l.has("reach"): w.reach += l.reach
		if l.has("arc"): w.arc = minf(180.0, w.arc + l.arc)
		if l.has("beam") and w.has("beam"): w.beam *= l.beam
	if w.legend == "parents": w.count = 4
## One made by hand, for tests and pictures: just these traits, no dice
static func forged(fam: String, elem := "-", rare := 0, with := [], legend := false) -> Dictionary:
	var w: Dictionary = Items.WEAPONS[fam].duplicate(); w.merge({"fam": fam, "elem": elem, "rare": rare, "id": "w:%s:%s:%d" % [fam, elem, rare], "seed": 0, "level": 0, "way": WAY[fam], "up": UP[rare], "crit": 0.0, "legend": LEGEND[fam].key if legend else "", "traits": with, "name": NOUN[fam][0]}, true); _fit(w); return w
static func _call(w: Dictionary) -> String:                     # at most 28 letters
	if w.rare == 4: return LEGEND[w.fam].name
	var n: String = NOUN[w.fam][w.seed % 3] if w.seed > 0 else NOUN[w.fam][0]; var e: String = ELEM.get(w.elem, ""); var t: Array = w.traits
	if t.is_empty(): return " ".join([e if e != "" else WORN_OUT[w.seed / 3 % WORN_OUT.size()] if w.seed > 0 else "", n]).strip_edges()
	var a: String = TRAITS[t[0]].pre; var b: String = TRAITS[t[1]].of if t.size() > 1 else ""
	for l in [[a, e, n, b], [a, n, b], [e, n, b], [a, e, n], [a, n], [n]]:
		var s := " ".join(l.filter(func(x): return x != ""))
		if s.length() <= 28: return s
	return n
## A piece of armour: {id slot set rare seed level name traits legend hide add vs on}
static func piece(id: String) -> Dictionary:
	if _memo.has(id) and id.begins_with("a:"): return _memo[id]
	var s := id.split(":"); var slot: String = s[1] if s.size() > 1 and s[1] in PARTS else "helm"; var set_: String = s[2] if s.size() > 2 and SETS.has(s[2]) else "rag"; var rare := clampi(int(s[3]), 0, 4) if s.size() > 3 else 0; var seed_ := clampi(int(s[4]), 0, 9999) if s.size() > 4 else 0
	var g := _dice(id, "worn"); var can := WORN.keys().filter(func(k): return slot in WORN[k].get("for", PARTS)); var t := []
	while t.size() < MANY[rare]: var k: String = can[g.randi() % can.size()]; can.erase(k); t.append(k)
	var p := {"id": id, "slot": slot, "set": set_, "rare": rare, "seed": seed_, "level": level(id), "traits": t, "legend": "", "hide": ARMOUR[slot] * BETTER[rare], "add": {}, "on": {}}
	if rare == 4 and seed_ % 2 == 1: p.legend = RELIC[slot][seed_ / 2 % 2].key; p.relic = RELIC[slot][seed_ / 2 % 2]
	if p.level > 0: p.add["life"] = 0.025 * p.level
	var k_: float = [0.8, 1.0, 1.15, 1.35, 1.6][rare]
	for k in t:
		for a in WORN[k].get("add", {}): p.add[a] = p.add.get(a, 0.0) + WORN[k].add[a] * k_
		for a in WORN[k].get("on", {}): p.on[a] = WORN[k].on[a]
	var n: String = SETS[set_].pieces[PARTS.find(slot)]; p.name = n
	if p.has("relic"): p.name = p.relic.name
	else:
		for l in [[WORN[t[0]].pre, n], [n, WORN[t[0]].of]] if t else [[WORN_OUT[seed_ % WORN_OUT.size()], n]]:
			var x := " ".join(l); if x.length() <= 28 and (seed_ % 2 == 0 or p.name == n): p.name = x
	if _memo.size() > 300: _memo.clear()
	_memo[id] = p
	return p
static func traits(id: String) -> Array: return piece(id).traits if id.begins_with("a:") else weapon(id).traits

# ------------------------------------------------------------------ the agreement
static func look(id: String) -> Dictionary:
	var g := _dice(id, "look"); var o := {"slot": "weapon", "fam": "", "set": "", "elem": "-", "rare": 0, "cut": g.randi() % 3, "metal": g.randi() % 5, "cord": g.randi() % 5, "glow": COLOUR[0], "legend": ""}
	if id.begins_with("a:"): var p := piece(id); o.slot = p.slot; o.set = p.set; o.rare = p.rare; o.legend = p.legend; o.glow = COLOUR[p.rare]
	else:
		var w := weapon(id); o.fam = w.fam; o.elem = w.elem; o.rare = w.rare; o.legend = w.legend; o.glow = GLOW.get(w.elem, COLOUR[w.rare]); o.cut = w.seed % 3
		if w.seed == 0: o.metal = 0; o.cord = 0
	return o
static func name(id: String) -> String: return piece(id).name if id.begins_with("a:") else weapon(id).name
static func lines(id: String) -> Array:
	var o := []; var arm := id.begins_with("a:"); var p := piece(id) if arm else weapon(id); var t: Array = p.traits.map(func(k): return (WORN if arm else TRAITS)[k].text)
	if arm: o.append(p.relic.text if p.has("relic") else SETS[p.set].name)
	elif p.rare == 4: o.append(LEGEND[p.fam].text)
	elif p.rare < 3: o.append(p.text)
	if t.size() + o.size() > 3: t = [t[0], t[1] + " · " + t[2]] if o.size() == 1 else t
	return o + t
static func card(id: String) -> Dictionary:
	var arm := id.begins_with("a:"); var p := piece(id) if arm else weapon(id); var l := lines(id)
	var say: Array = l if not arm or p.has("relic") else l.slice(1) if l.size() > 1 else ["Better than bones"]
	var text := " ".join(say.slice(0, 2).map(func(x): return x.trim_suffix(".").replace(" · ", ". ") + "."))
	return {"id": id, "name": p.name, "text": text, "rare": p.rare, "kind": "armour" if arm else "weapon", "slot": p.slot if arm else "weapon", "lines": l, "dry": p.relic.dry if arm and p.has("relic") else LEGEND[p.fam].dry if not arm and p.rare == 4 else "", "set": p.get("set", ""), "legend": p.legend}
static func worth(id: String) -> float:                          # one number to compare two of the same slot
	if id == "" or not is_gear(id): return 0.0
	if id.begins_with("a:"): var p := piece(id); return p.hide / ARMOUR[p.slot] * (1.0 + 0.06 * p.traits.size()) + 0.25 * p.level + 0.3 * int(p.legend != "")
	var w := weapon(id); var line: Dictionary = Items.WEAPONS[w.fam]; return w.up * (w.dmg / line.dmg) / (w.every / line.every) * (1.0 + 0.06 * w.traits.size() + 0.2 * int(w.rare == 4) + 0.04 * int(w.elem != "-"))
static func against(id: String, kit: RefCounted) -> Dictionary:
	var slot: String = look(id).slot; var mine: String = kit.weapon.id if slot == "weapon" else kit.worn.get(slot, "")
	if mine == "": return {"up": 2}
	var k := worth(id) / maxf(0.01, worth(mine))
	return {"up": 2 if k > 1.28 else 1 if k > 1.05 else 0 if k > 0.95 else -1 if k > 0.78 else -2}

# ------------------------------------------------------------------ finding
const CHANCE := [[61, 26, 10, 3, 0], [47, 30, 16, 6, 1], [29, 32, 25, 11, 3], [11, 27, 36, 19, 7], [0, 14, 40, 33, 13]]      # percent of each rarity, by luck 0..4
static func rarity(rng: RandomNumberGenerator, luck: float) -> int:
	luck = clampf(luck, 0.0, 4.0); var c: Array = CHANCE[int(luck) + (1 if rng.randf() < luck - int(luck) else 0)]; var x := rng.randi_range(1, 100)
	for i in 5: x -= c[i]; if x <= 0: return i
	return 0
static func seed_for(rng: RandomNumberGenerator, level_: int) -> int: return clampi(level_, 0, 3) * 3000 + rng.randi_range(1, 2999 if level_ < 3 else 999)
static func sets_for(cls: String) -> Array: return SETS.keys().filter(func(s): return SETS[s]["for"] in ["", cls])
## slot "" = any (two in five are weapons). but: families that shall not come. kit: whoever finds it, then a set he has begun comes more often
static func roll(rng: RandomNumberGenerator, cls: String, slot := "", luck := 0.0, level_ := 0, but := [], kit: RefCounted = null) -> String:
	if slot == "": slot = "weapon" if rng.randf() < 0.4 else PARTS[rng.randi() % 4]
	var r := rarity(rng, luck); var s := seed_for(rng, level_)
	if slot == "weapon":
		var f := Items.families(cls).filter(func(x): return not but.has(x)); if f.is_empty(): f = Items.families(cls)
		return "w:%s:%s:%d:%d" % [f[rng.randi() % f.size()], ELEM.keys()[rng.randi() % 4] if rng.randf() < [0.12, 0.6, 0.7, 0.8, 0.85][r] else "-", r, s]
	var sets := sets_for(cls); var own := sets.filter(func(x): return SETS[x]["for"] == cls); var set_: String = own[rng.randi() % own.size()] if own and rng.randf() < 0.45 else sets[rng.randi() % sets.size()]
	if kit and rng.randf() < 0.4: var begun: Array = kit.sets().keys().filter(func(x): return sets.has(x) and SETS[x].pieces); if begun: set_ = begun[rng.randi() % begun.size()]
	return "a:%s:%s:%d:%d" % [slot, set_, r, s]
static func melt(id: String) -> int: return roundi(MELT[look(id).rare] * (1.0 + 0.3 * level(id))) if id != "" else 0
const DEARER := 0.8                                            # so much more everything costs with every floor: purses are twice as heavy down there
static func price(id: String, floor_: int) -> int: return roundi(PRICE[look(id).rare] * (1.0 + DEARER * floor_))

## Four numbers for the line: what a friend has on. In player.state() as field 13; other.gd: worn = Gear.unpacked(...), then figure.wear(worn)
static func packed(worn: Dictionary) -> Array: return PARTS.map(func(s): return _number(worn.get(s, "")))
static func _number(id: String) -> int:
	if id == "": return 0
	var p := piece(id); return 1 + p.seed + 10000 * (p.rare + 5 * SETS.keys().find(p.set))
static func unpacked(l: Array) -> Dictionary:
	var o := {}
	for i in 4: var n: int = int(l[i]) - 1 if i < l.size() and (l[i] is int or l[i] is float) else -1; o[PARTS[i]] = "" if n < 0 or n >= 50000 * SETS.size() else "a:%s:%s:%d:%d" % [PARTS[i], SETS.keys()[n / 50000], n / 10000 % 5, n % 10000]
	return o
