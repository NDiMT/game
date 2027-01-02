extends RefCounted
## Which picture stands for what in the dark look. The game goes on asking art/*; with look=dark those files ask here.
## Every entry is a list of files, the first one that exists is taken; "" or none = the old picture, drawn grey by art/shade.gdshaderinc until its successor is there.
## The files keep the calls written in ARCHITECTURE.md ("Pictures"); what throws a shadow has capsules() and is found by dark/light.gd through the group "dark_bodies".
const D := "res://dark/"
const MONSTERS := {"slime": ["beasts/bloat.gd"], "slimelet": ["beasts/crawler.gd"], "bats": ["beasts/wretch.gd"], "imp": ["beasts/robber.gd"], "hound": ["beasts/hound.gd"], "watcher": ["beasts/saint.gd"],
	"boulder": ["beasts/penitent.gd"], "clerk": ["beasts/executioner.gd"], "hollow": ["hollow/hollow.gd"], "it": ["king/king.gd"], "grave": ["king/root.gd", "king/grave.gd"]}
const HANDS := ["hands/hands.gd", "arms/hands.gd"]
const HERO := ["heroes/hero.gd"]
const SKULL := ["heroes/skull.gd"]
const FX := ["magic/fx.gd"]
const SPELLS := ["magic/spells.gd"]                              # static shot(kind) zone(kind, r) flash(play, kind, from, to, size) burst(home, fx, light, kind, from, to, size), as art/spells.gd
const SIGNS := ["things/signs.gd"]                               # static make(offer, door)
const PROPS := ["things/props.gd", "things/things.gd"]            # static make(thing) fires(kind), as art/props.gd; make may give null: then the old one
static var _known := {}

static func find(list: Array) -> GDScript:
	var key: String = str(list)
	if not _known.has(key):
		_known[key] = null
		for f: String in list:
			if FileAccess.file_exists(D + f): var s: Variant = load(D + f); if s is GDScript and s.can_instantiate(): _known[key] = s; break
	return _known[key]
static func cast(n: Node) -> Node: n.add_to_group("dark_bodies"); return n
static func monster(kind: String, id: int) -> Node3D:
	var s := find(MONSTERS.get(kind, []))
	if s == null: return null
	var n: Node3D = s.new(); n.setup(id, 1.0); return cast(n)
