extends "res://main.gd"
## Nobody plays: one stands by a fire that never goes out and watches the animals for some days. creatures/bake/life.sh span=4 [x= z=]   prints what they did, how many there are, what they cost
var _acts := {}
var _wasact := {}
var _nxt := 0.0
var _cost: Array = []
var _worst := 0.0
func _ready() -> void: super(); game.input.bot = self; game.happened.connect(func(w: String, _a: Variant) -> void: _acts["!" + w] = _acts.get("!" + w, 0) + 1)
func setup(_g: Node, _a: Dictionary) -> void: pass
var did := {}
func drive(inp: Node, _dt: float) -> void:
	inp.move = Vector2.ZERO; if game.state != "play": return
	var me: RefCounted = game.me
	if _nxt == 0.0 and args.has("herd"):
		for h: Dictionary in game.creatures.mind.herds.values(): if h.kind == "thatcher": me.p = game.on_land(h.at.x + 12.0, h.at.z)
	if _nxt == 0.0: me.p = game.on_land(me.p.x + float(args.get("x", "0")), me.p.z + float(args.get("z", "0"))); _nxt = game.world.clock + 120.0; for i in int(args.get("crowd", "0")): game.creatures.spawn(["skulk", "hopkin", "filch", "clinker"][i % 4], game.on_land(me.p.x + cos(i * 2.4) * (6.0 + i * 0.35), me.p.z + sin(i * 2.4) * (6.0 + i * 0.35)))
	if _from_ == 0.0: _from_ = game.world.clock
	me.dark = -5.0; me.meters.health = 70.0; me.meters.hunger = 60.0; me.meters.mind = 60.0
	for b: Object in game.creatures.all.values():
		if _wasact.get(b.id, "") != b.act: _wasact[b.id] = b.act; var k: String = b.kind + ":" + (b.act if b.act else "goes"); _acts[k] = _acts.get(k, 0) + 1
	_cost.append(game.heavy.get("creatures", 0.0)); game.heavy.creatures = 0.0
	if game.world.clock > _nxt:
		_nxt += 120.0; var n := {}; var l := {}; for b: Object in game.creatures.all.values(): n[b.kind] = n.get(b.kind, 0) + 1
		for t: Object in game.world.all().values() if game.world.has_method("all") else []: if t.kind.get_slice(":", 0) in ["hopkin_hole", "clinker_heap", "filch_hoard"]: l[t.kind] = l.get(t.kind, 0) + 1
		print("LIFE day %d %s awake %s homes %s herds %s" % [game.time.day(game.world.clock), game.time.part(game.world.clock), n, l, game.creatures.mind.herds.values().map(func(h: Dictionary) -> String: return "%s %d" % [h.kind, h.get("alive", h.get("n", 0))])])
	if game.world.clock > _from_ + 480.0 * float(args.get("span", "3")): _cost.sort(); print("LIFE cost of a frame (no picture): middle %.2f ms, one in a hundred %.2f, highest %.2f" % [_cost[_cost.size() / 2], _cost[_cost.size() * 99 / 100], _cost[-1]]); print("LIFE did ", _acts); get_tree().quit()
var _from_ := 0.0
