extends RefCounted
## The Attendant, on the host. Blind: it knows people only by what it hears. Asks before it takes; with all arms full it can only look reproachful. data/ruin.json boss, data/creatures.json attendant.
##   struck(...) -> may it be hurt so    beaten(b)    given(b, who, item) -> taken    rung()    noise(p, metres, who)    one(b, d, dt) its turn of a frame    think(dt) makes it when somebody is near the counter
const C := preload("res://creatures/creatures.gd")
const Body := preload("res://play/body.gd")
var game: Node
var all_: Node
var W: RefCounted
var heard := {}                                                 # who -> [clock, place]
var gifts := {}                                                 # kind -> true: never the same twice in one meeting
var _slow := 0.0
var _room := Rect2()
func setup(g: Node, c: Node) -> void:
	game = g; all_ = c; W = g.world; heard = {}; gifts = {}; var o: Array = g.data.ruin.get("offset", [400, 0])
	for r: Dictionary in g.data.ruin.get("rooms", []): if r.get("boss", "") == "attendant": _room = Rect2(r.rect[0] + o[0], r.rect[1] + o[1], r.rect[2], r.rect[3])
func him() -> Object:
	for b: Object in all_.all.values(): if b.kind == "attendant": return b
	return null
func inside(p: Vector3, more := 0.0) -> bool: return _room.grow(more).has_point(Vector2(p.x, p.z))
func _n() -> int: return clampi(game.players.size(), 1, 4) - 1
func _here(b: Object, r: float) -> Array: return all_.mind.people(b.p, r).filter(func(q: Array) -> bool: return not game.under(q[2]) or inside(q[2], 1.5))
func think(dt: float) -> void:
	_slow -= dt; if _slow > 0.0: return
	_slow = 1.0; var b := him(); var near: bool = game.players.values().any(func(q: Dictionary) -> bool: return game.under(q.p) and inside(q.p, 9.0))
	if b == null and near:
		var p := Vector2(_room.position.x + 6.0, _room.position.y + 1.6); b = all_.spawn("attendant", game.on_land(p.x, p.y)); ready(b); all_.set_act(b, "sleep" if W.fact("f:attendant") == null else "bow"); b.t = 9.0; b.yaw = 0.0
	elif b and game.under(b.p) and not near and not game.players.values().any(func(q: Dictionary) -> bool: return q.p.distance_to(b.p) < 42.0): all_.all.erase(b.id)
func ready(b: Object) -> void: var l: Array = game.data.beast("attendant").get("life_by_players", []); b.most = float(l[_n()]) if l.size() > 3 else 900.0; b.life = b.most; b.mem.arms = [0.0, 0.0, 0.0, 0.0]; b.mem.ask = 3.0; b.mem.awake = false
func wake(b: Object) -> void:
	if W.fact("f:attendant") != null or b.mem.get("awake", false): return
	if not b.mem.has("arms"): ready(b)
	b.mem.awake = true; gifts = {}; b.wait = 1.6; b.mem.ask = 2.0; all_.set_act(b, "look"); game.link.tell("m", ["attendant", "awake"])
func rung() -> void:
	var b := him(); if b == null: return
	wake(b); for k: String in game.players: if inside(game.players[k].p, 2.0): heard[k] = [W.clock, game.players[k].p]
func noise(p: Vector3, metres: float, who: String) -> void:
	var b := him(); if b == null or b.p.distance_to(p) > metres * 1.6 or not inside(p, 3.0) and game.under(b.p): return
	wake(b); heard["" if who == "" else who] = [W.clock + 1.0, p]
func struck(b: Object, who: String, fam: String, far: bool, from: Vector3) -> bool:
	if b.act == "bow" or W.fact("f:attendant") != null: return false
	wake(b); if who != "" and game.players.has(who): heard[who] = [W.clock, from]
	if far and fam == "sling" and b.busy & 15 != 15 and randf() < 0.8: b.flash = 0.0; return false                 # catches the stone, and files it
	return true
func beaten(b: Object) -> void: _ends(b, "won")
func _ends(b: Object, how: String) -> void:
	b.life = 1.0 if how == "won" else b.life; b.flags &= ~(C.CROSS | C.DOWN); b.busy = 0; b.open_arms = 0; all_.set_act(b, "bow"); b.speed = 0.0; W.tell("f:attendant", how); game.event("attendant", how); game.link.tell("m", ["attendant", how])
	if how == "won": game.later(3.4, func() -> void: if game.state == "play" and game.is_host(): game.host.scatter(game.data.beast("attendant").get("drops", []), b.p + Vector3(sin(b.yaw), 0, cos(b.yaw)) * 1.6, 0.0, 0.0))
func given(b: Object, who: String, k: String) -> bool:
	if b.open_arms == 0 or b.act != "wind" or b.tell != 0: return false
	if k == "ticket": _ends(b, "ticket"); return true
	if gifts.has(k): return false                                # never the same kind twice
	for i in 4:
		if (b.open_arms >> i) & 1:
			gifts[k] = true; b.open_arms &= ~(1 << i); b.busy |= 1 << i; b.arm = i; b.mem.arms[i] = float(game.data.ruin.boss.get("gift_secs", 20)); game.link.tell("m", ["gift", b.id, i, k]); game.link.tell("m", ["attendant", "given", who])
			if b.open_arms == 0: all_.set_act(b, "gift"); b.wait = 1.2
			return true
	return false
func _listen(b: Object, d: Dictionary) -> Array:
	               # -> [far, who, place] of the loudest it still knows of, or []
	var best := []; var most := -1.0
	for k: String in game.players:
		var q: Dictionary = game.players[k]; if q.dead or q.get("mercy", false) or game.under(b.p) and not inside(q.p, 1.2): heard.erase(k); continue
		var l: float = b.p.distance_to(q.p); var r := float(d.get("hears", 16)) * Body.loud(game, q) * (1.0 if float(q.speed) > 2.4 else 0.55 if float(q.speed) > 0.3 else 1.0); if l < r: heard[k] = [W.clock, q.p]
	for k: String in heard.keys():
		var h: Array = heard[k]; if W.clock - h[0] > 3.0: heard.erase(k); continue
		var v: float = 20.0 - b.p.distance_to(h[1]) - (W.clock - h[0]) * 3.0 + (4.0 if k == b.prey else 0.0); if v > most: most = v; best = [b.p.distance_to(h[1]), k, h[1]]
	return best
func one(b: Object, d: Dictionary, dt: float) -> void:
	if not b.mem.has("arms"): ready(b); if game.args.has("beasts"): wake(b)
	if W.fact("f:attendant") != null: if b.act != "bow": all_.set_act(b, "bow")
	if b.act == "bow": b.speed = 0.0; return
	var who := _listen(b, d); var any: Array = _here(b, 14.0)
	for i in 4: if b.mem.arms[i] > 0.0: b.mem.arms[i] -= dt; if b.mem.arms[i] <= 0.0: b.busy &= ~(1 << i)
	if not b.mem.awake:
		b.speed = 0.0; if who and who[0] < float(d.hears): wake(b)
		return
	if any.is_empty():                                           # goes back to sorting, dries its coats, forgets what it was given
		b.mem.alone = b.mem.get("alone", 0.0) + dt; b.life = minf(b.most, b.life + float(15.0 * dt)); b.flags &= ~C.CROSS; gifts = {}; if b.act in ["wind", "bite"]: all_.set_act(b, "")
		if b.mem.alone > 12.0 and b.life >= b.most and b.act != "sleep": all_.set_act(b, "sleep"); b.mem.awake = false
		if b.act != "sleep": all_.mind.wander(b, d, dt, 4.0)
		return
	b.mem.alone = 0.0; b.flags |= C.CROSS; b.mem.ask -= dt; var tells: Array = d.tells; var q: Dictionary = tells[b.tell]
	if b.act == "gift": b.speed = 0.0; if b.t > 1.2: all_.set_act(b, "")
	if b.act == "gift": return
	if b.act == "wind":
		b.speed = 0.0; if who and b.t < float(q.windup) - (0.3 if b.tell else 0.6): all_.mind.turn(b, who[2] - b.p, dt, 3.5 if b.tell else 2.5)
		if b.t >= float(q.windup) * (1.0 + b.slow * 0.5):
			if b.tell == 0 and b.open_arms: all_.set_act(b, "wind", 1); b.wait = 0.0
			elif b.tell == 0: all_.set_act(b, ""); b.wait = 1.0
			else: all_.set_act(b, "bite"); b.mem.landed = false
		return
	if b.act == "bite":
		b.speed = 0.0; if b.t > 0.10 and not b.mem.landed: b.mem.landed = true; all_.mind.lands_(b, d, q); if b.tell == 3: all_.mind.noise(b.p, 10.0, "")
		if b.t > 0.9: all_.set_act(b, ""); b.open_arms = 0; b.wait = float(d.every_by_players[_n()]) * randf_range(0.85, 1.15)
		return
	var full: bool = b.busy & 15 == 15
	if who.is_empty():                                           # still and quiet for 3 s: it has lost you, and feels along the shelves
		if b.act != "look": all_.set_act(b, "look")
		b.prey = ""; all_.mind.wander(b, d, dt, 5.0); return
	b.prey = who[1]; if b.act == "look": if b.t > 1.3: all_.set_act(b, "")
	if b.act == "look": b.speed = 0.0; all_.mind.turn(b, who[2] - b.p, dt, 3.0); return
	if who[0] > 2.1 and not full: all_.mind.go(b, who[2], float(d.speed) if who[0] > 4.0 else float(d.walk) * 1.25, dt, 1.9)
	else: b.speed = 0.0; all_.mind.turn(b, who[2] - b.p, dt, 3.0)
	if full or b.wait > 0.0: return
	var free := []; for i in 4: if not (b.busy >> i) & 1: free.append(i)
	if b.mem.ask <= 0.0 and who[0] < 3.6:                         # asks first; it is very well brought up
		b.mem.ask = float(game.data.ruin.boss.get("asks_every", 9)); var n: int = mini(free.size(), int(game.data.ruin.boss.arms_out_by_players[_n()])); n = mini(n, maxi(1, _here(b, 6.0).size())); free.shuffle(); b.open_arms = 0; for i in n: b.open_arms |= 1 << free[i]
		all_.set_act(b, "wind", 0); return
	if who[0] > 2.9: return
	if randf() < (4 - free.size()) * 0.25: b.wait = 0.9; return      # each busy arm: one blow in four fewer
	var k := randf(); var left: bool = not b.busy & 3; var top: bool = b.busy & 5 != 5; var round_: bool = _here(b, 3.2).size() > 1
	if left and k < float(tells[2].chance) + (0.2 if round_ else 0.0): all_.set_act(b, "wind", 2)
	elif top and k > 1.0 - float(tells[3].chance): all_.set_act(b, "wind", 3)
	else: b.open_arms = 1 << free[randi() % free.size()]; all_.set_act(b, "wind", 1)
