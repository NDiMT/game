extends "res://game/events/scene.gd"
## The forge, twice a floor (game/run.gd COURSE): a dead smith who works, a fire to kneel at once, and three weapons on the wall, others for each hero. Nothing here is decided by the host but who has knelt.
##   play.wall is filled here and sold by game/drops.gd; the pictures are dark/things/smithy.gd
const Gear := preload("res://game/gear.gd")
const Items := preload("res://game/items.gd")
const HEAL := 0.4                                               # of all one's life, in WARM seconds
const WARM := 1.7
const LINES := ["\"Mind the anvil. It was here first\"", "\"I died at this anvil. Nobody told the anvil\"", "\"You break them, I make them. We are both busy\"", "\"The last one who bought that never complained\"", "\"The King owes me for four hundred swords\"", "\"Pointed end towards them. You would be surprised\"", "\"Kneel, if you must. The fire does not mind\"",
	"\"I shoed his horse once. The horse was polite\"", "\"No refunds. Look around you\"", "\"It is good steel. It is only tired, like everybody\"", "\"You again. That is more than most manage\"", "\"I would sleep, but then who would hammer\"", "\"Somebody brings the coal. I have stopped asking who\"", "\"I made your friend's helmet. I am sorry\"",
	"\"They bury them with my work. Then they come back with it\"", "\"Cheap ones are on nobody's wall. They are in somebody\"", "\"My wife wanted a baker\"", "\"He pays in promises. You pay in gold\"", "\"It gets no colder down there. It gets no kinder\"", "\"Forty years I sweated here. I miss it\""]
var knelt := {}                                                 # who has been at the fire
var _smithy: Node3D
var _spots := {}
var _side := 1.0
var _greet := 0.0                                               # s he still looks at me
var _met := false
var _kneel := -1.0
var _sold := [false, false, false]
var _made := false
var _breath := 0.0

func radius() -> float: return 3.0
func plan(play_: Node, s: Dictionary, r: Dictionary) -> void:    # the middle of the far wall, not the middle of the room
	play = play_; spec = s; room = r; var i: Rect2 = r.inner; at = Vector3(i.get_center().x, 0, i.position.y); position = at; rotation.y = 0.0
	for d in r.doors: if d.id > 0 and d.dir in [0, 2]: _side = 1.0 if d.x > at.x else -1.0      # the weapons hang where no door is
	_spots = spots(_side, i.size.x * 0.5)
	r.things = r.things.filter(func(t): return t.kind == "pillar" or t.kind == "candles" and t.z > at.z + 7.5)
	for k in r.things.size(): r.things[k].id = k
	for w in r.walls: if w.in == 0 and w.kind != "door" and (w.dir == 3 and absf(w.x - at.x) < 5.0 or w.dir == (2 if _side > 0.0 else 0) and absf(w.z - at.z - _spots.rack.z) < 3.4): w.kind = "blank"
	r.torches = r.torches.filter(func(t): return t.in > 0 or t.z > at.z + 9.4)
	r.liked = []; r.blocks = [Transform3D(Basis.from_scale(Vector3(3.9, 3.0, 0.9)), at + Vector3(0, 1.7, 0.45)), Transform3D(Basis.from_scale(Vector3(1.2, 2.9, 1.6)), at + Vector3(1.62, 1.45, 0.8)), Transform3D(Basis.from_scale(Vector3(1.2, 2.9, 1.6)), at + Vector3(-1.62, 1.45, 0.8)), Transform3D(Basis.from_scale(Vector3(3.6, 3.4, 1.5)), at + Vector3(0, 4.7, 0.75)), Transform3D(Basis.from_scale(Vector3(0.6, 0.35, 0.3)), at + _spots.smith + Vector3(0, 0.80, 1.0)), Transform3D(Basis.from_scale(Vector3(1.4, 0.6, 0.8)), at + _spots.bellows + Vector3(0, 1.0, 0))]
static func spots(side: float, half: float) -> Dictionary: return load("res://dark/things/smithy.gd").spots(side, half)
func walls(so: RefCounted) -> void:
	super(so)
	for x: float in [-1.55, -0.55, 0.55, 1.55]: wall(Vector3(x, 0, 0.92), 0.95, 6.0)
	var s := Basis(Vector3.UP, _spots.turn); wall(_spots.smith, 0.42, 2.3); wall(_spots.smith + s * Vector3(0, 0, 1.0), 0.45, 1.0); wall(Vector3(0.95 * _side, 0, 2.62), 0.35, 2.3)
	for x: float in [-0.7, 0.0, 0.7]: wall(_spots.bellows + Vector3(x, 0, 0), 0.48, 1.6)
	wall(_spots.tools + Vector3(0.62, 0, 0.52), 0.40, 0.9)
func build() -> bool:
	if _made: return true
	_made = true
	if play.bare: return true
	_smithy = load("res://dark/things/smithy.gd").new(); _smithy.fx = play.fx; add_child(_smithy); _smithy.setup(_side, room.inner.size.x * 0.5); _smithy.smith.struck.connect(_struck); return true
func enter() -> void:
	play.wall = []; var ids := offers(play.seed_, play.step(), play.link.me, play.me.kit, int(spec.floor), int(spec.get("visit", 0)) % 2)
	for i in ids.size(): play.wall.append({"key": "wall%d" % i, "id": ids[i], "p": to(_spots.hooks[i]) * Vector3(1, 0, 1) + Vector3.UP * at.y, "price": Gear.price(ids[i], int(spec.floor)), "sold": false})
	if _smithy: _smithy.lit(play.view.light); _smithy.hang(ids)
## Three for this hero alone: other families than each other and than the one in his hand while there are enough, one of them rare or better, better ones deeper down
static func offers(seed_: int, step: int, me: String, kit: RefCounted, floor_: int, second: int) -> Array:
	var g := RandomNumberGenerator.new(); g.seed = hash([seed_, step, me, "forge"]); var o := []; var but := []; var luck := 1.1 + 0.7 * floor_ + 0.3 * second
	if Items.families(kit.cls).size() > 3: but.append(str(kit.weapon.id).get_slice(":", 1))
	for i in 3:
		var id := Gear.roll(g, kit.cls, "weapon", luck, floor_, but); but.append(Gear.look(id).fam); o.append(id)
	if not o.any(func(id): return Gear.look(id).rare >= 2): var k := g.randi() % 3; var s: PackedStringArray = o[k].split(":"); s[3] = str(3 if g.randf() < 0.15 + 0.15 * floor_ else 2); o[k] = ":".join(s)
	return o
static func line(seed_: int, visit: int) -> String:              # never the same twice in a run: the six visits walk through one shuffled list
	var l := range(LINES.size()); var g := RandomNumberGenerator.new(); g.seed = hash([seed_, "smith"])
	for i in range(l.size() - 1, 0, -1): var j := g.randi() % (i + 1); var x: int = l[i]; l[i] = l[j]; l[j] = x
	return LINES[l[visit % l.size()]]
func hearth() -> Vector3: return to(_spots.kneel)
func smith_at() -> Vector3: return to(_spots.smith)

func _struck(p: Vector3, _k: float) -> void: sound("clang", p, 0.0, 0.92 + 0.10 * randf())
func tick(dt: float) -> void:
	super(dt); var me: Node = play.me
	if not _met and far(smith_at()) < 6.2: _met = true; _greet = 5.5
	_greet -= dt
	if _met and _greet < 4.5: say(line(play.seed_, int(spec.get("visit", 0))), "hello")
	for i in play.wall.size(): if i < 3 and play.wall[i].sold and not _sold[i]: _sold[i] = true; _bought(i)
	if _kneel >= 0.0:                                                # warm for a moment
		var was := _kneel; _kneel = minf(WARM, _kneel + dt)
		if me.alive(): me.heal(me.most * HEAL * (_kneel - was) / WARM, true, true)
		if _kneel >= WARM: _kneel = -1.0
		elif not play.bare and me.alive(): var k := smoothstep(0.0, 0.35, _kneel) * (1.0 - smoothstep(WARM - 0.5, WARM, _kneel)); play.look.cam.position.y -= 0.62 * k
	if _smithy == null: return
	var close := far(smith_at()) < 3.4; _smithy.smith.look_at_eye(me.eye(), 1.0 if _greet > 0.0 and me.alive() else 0.0)
	if close and _greet < -14.0: _greet = 1.8                            # now and then he looks up again
	var b: float = _smithy.smith.breath
	if b > 0.75 and _breath <= 0.75: sound("it_breath", to(_spots.bellows), -7.0, 0.62)
	_breath = b
func _bought(i: int) -> void:
	tell(["bought"]); sound("coin", to(_spots.hooks[i]), 2.0)
	if _smithy: _smithy.sold(i)
func near() -> Dictionary:
	if knelt.has(play.link.me) or far(hearth()) > 2.3 or absf(play.side_of(to(Vector3(0, 1.2, 1.0)))) > 1.1: return {}
	var o := {"ask": ["kneel"], "icon": "pray", "words": "Kneel"}
	if play.me.life > play.me.most - 1.0: o.no = "You are warm enough. It will keep"
	return o
func asked(from: String, a: Array) -> void: if Pack.text(Pack.at(a, 0), 8) == "kneel" and not knelt.has(from): knelt[from] = true; tell(["kneel", from])
func deed(from: String, a: Array) -> void:
	match Pack.text(Pack.at(a, 0), 8):
		"kneel":
			var who := Pack.text(Pack.at(a, 1), 64); knelt[who] = true; sound("swing", hearth(), 0.0, 0.5); sound("it_breath", hearth(), -4.0, 0.8)
			if _smithy: _smithy.warm(); play.fx.throw("ember", to(Vector3(0, 1.0, 1.6)), 16, Vector3(0, 1.6, 0.5), 0.8, 0.06, 1.8)
			if who == play.link.me: _kneel = 0.0; play.flash("heal", play.me.p, play.me.p, 1.0); play.feel.emit("heal", 1.0)
		"bought": if _smithy: _smithy.smith.act("nod", 1.0); if from == play.link.me: _greet = maxf(_greet, 2.2)

func bot(b: RefCounted, input: Node, dt: float) -> bool:         # mends, buys what is better and can be paid, and goes
	if b._door_t > 40.0: return false
	if not knelt.has(play.link.me) and play.me.life < play.me.most * 0.8 and b._door_t < 20.0:
		if go(b, input, hearth(), dt): b._aim(input, to(Vector3(0, 1.2, 1.0)), dt); if not near().is_empty() and b.rng.randf() < 0.15: b._tap(input, "use")
		return true
	if _kneel >= 0.0: return true
	var i := bargain() if b.loot else -1
	if i < 0: return false
	var p: Vector3 = play.wall[i].p
	if far(p) > 1.3: b._walk(input, p + Vector3(_side * 0.8, 0, 0), 0.25, dt); return true
	b._aim(input, p + Vector3.UP * 1.5, dt)
	if play.usable() == "buy" and b.rng.randf() < 0.15: b._tap(input, "use")
	return true
func bargain() -> int:                                          # the best he can pay, or -1
	var best := -1; var bv := 0
	for i in play.wall.size():
		var w: Dictionary = play.wall[i]; if w.sold or w.price > play.me.kit.gold: continue
		var v := int(Gear.against(w.id, play.me.kit).up); if v > bv: bv = v; best = i
	return best
