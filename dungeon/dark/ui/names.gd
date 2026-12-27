extends RefCounted
## Every word the screens know about people and monsters that the rules do not.
const CLASS := {
	"knight": {"name": "The Knight", "line": "Take the blow, give it back.", "skill0": "Blow", "skill1": "Shield", "skill2": "Leap", "does0": "Every third hits hard", "does1": "Blocks. In time: parry and bash", "does2": "Jump. The landing shocks them"},
	"ranger": {"name": "The Ranger", "line": "Kills from far away. Leaves early.", "skill0": "Shot", "does0": "Hold: many. Rest: one great one", "skill1": "Snare", "skill2": "Volley", "does1": "Holds whoever steps in it", "does2": "Arrows rain where you look"},
	"mage": {"name": "The Mage", "line": "Freeze them, then burn them.", "skill0": "Bolt", "does0": "Hold to keep throwing", "skill1": "Frost", "skill2": "Fireball", "does1": "Freezes all around you", "does2": "One big bang, far away"},
	"cleric": {"name": "The Cleric", "line": "Keeps everybody alive, and says so.", "skill0": "Censer", "does0": "Swings wide, throws embers", "skill1": "Circle", "skill2": "Light", "does1": "Heals whoever stands in it", "does2": "Burns and stuns all around"}}
const MON := {"slime": "Bloat", "slimelet": "Crawler", "bats": "Wretches", "imp": "Grave Robber", "hound": "Flayed Hound", "watcher": "Lantern Saint", "boulder": "Penitent", "clerk": "Executioner", "hollow": "Hollow", "it": "King Below", "grave": "Root"}
const RULE := {"armoured": "Ironclad", "splitting": "Twofold", "thieving": "Greedy", "loud": "Howling"}
const DOOR := {"skill": "A new trick", "item": "Something useful", "weapon": "Something sharp", "trade": "What have you got?", "pray": "It wants something"}
const HOW := {"skill": "Take one. The rest stays here", "item": "Take one. The rest stays here", "weapon": "Your hands are full. Choose", "trade": "He has no other customers", "pray": "Nothing is free down here"}
const SLOT := {"knight": {"attack": "blow", "skill1": "shield", "skill2": "leap", "dodge": "dodge"}, "ranger": {"attack": "shot", "skill1": "snare", "skill2": "volley", "dodge": "dodge"},
	"mage": {"attack": "bolt", "skill1": "frost", "skill2": "fireball", "dodge": "dodge"}, "cleric": {"attack": "censer", "skill1": "circle", "skill2": "light", "dodge": "dodge"}}
const PLACE := ["the crypt", "the cistern", "the archive"]
static func monster(m: Node) -> String: return ("The %s %s" % [RULE.get(m.rule, ""), MON.get(m.kind, "Thing")]).replace("  ", " ")
static func by(kind: String) -> String:                           # "A Bloat did it"
	var n: String = MON.get(kind, "")
	if n == "": return "Nobody saw what did it"
	return ("The %s did it" if kind in ["it", "bats", "clerk"] else "An %s did it" if n[0] in "AEIOU" else "A %s did it") % n if kind != "it" else "The King Below did it"
static func whose(id: String, cls: String, card: Dictionary) -> String:   # for whom it is
	var i: Dictionary = preload("res://game/items.gd").ALL.get(id, {}); var f: Variant = i.get("for", "")
	if id.begins_with("w:"): f = preload("res://game/items.gd").weapon(id)["for"]
	if card.kind == "deal": return "You alone"
	if card.kind == "armour": var g: String = preload("res://game/gear.gd").SETS[id.split(":")[2]]["for"]; return "%s, %s" % [g.capitalize() if g != "" else "Everybody", preload("res://dark/ui/find.gd").WHAT[card.slot]]
	if f is Array: f = cls if cls in f else f[0]
	if f == "" or f == null: return "Everybody"
	return "%s, %s" % [str(f).capitalize(), "weapon" if card.kind == "weapon" else SLOT[f].get(card.get("slot", ""), "")] if card.get("slot", "") != "" else str(f).capitalize()
