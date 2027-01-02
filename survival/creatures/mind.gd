extends RefCounted
## What every animal wants, on the host only. Numbers: data/creatures.json.
## Herds and packs are one head each: herds[n] = {"kind", "at" middle, "goal", "cross" whom they mind, "angry" seconds, ...}. A pack of Skulks: who may bite next goes round ("turn"), the others hold your eye or walk round you.
## Homes: what lives in a thing of the land (hopkin_hole, clinker_heap, filch_hoard, luggage_case) is made when somebody comes within 40 m, and lies in `far` when nobody is there. Killed: back after comes_again (fact "c:back": {id of the home: clock}).
const Body := preload("res://play/body.gd")
const C := preload("res://creatures/creatures.gd")
var game: Node
var all_: Node
var D: RefCounted
var W: RefCounted
var herds := {}
var far: Array = []                                             # beasts nobody is near to
var _h := 0
var _slow := 0.5
var _sense := 0
var _wave_at := 0.0
var _part := ""
var _by := {}                                                   # bystander: clock of the next, where
var _night_by := -1
var _born := false
func setup(g: Node, c: Node) -> void: game = g; all_ = c; D = g.data; W = g.world
func all() -> Dictionary: return all_.all
# ------------------------------------------------------------------ small things
func act(b: Object, a: String, tell := -1) -> void: all_.set_act(b, a, tell)
func flat(v: Vector3) -> Vector3: v.y = 0.0; return v
func dir(a: float) -> Vector3: return Vector3(sin(a), 0, cos(a))
func people(p: Vector3, r: float) -> Array:
	                    # [[far, id, pos], ...] living ones, nearest first
	var o := []; for k: String in game.players: var q: Dictionary = game.players[k]; if not q.dead and not q.get("mercy", false): var l: float = flat(q.p - p).length(); if l < r: o.append([l, k, q.p])
	o.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0]); return o
func any_near(p: Vector3, r: float) -> bool:
	for k: String in game.players: if flat(game.players[k].p - p).length_squared() < r * r: return true
	return false
func ear(who: String) -> float: return Body.loud(game, game.players[who]) if game.players.has(who) else 1.0      # 1 = heard as anybody
## the light it would stand in: [middle, reach] of the strongest at p, or []
func light(p: Vector3, more := 0.0) -> Array:
	var best := 0.0; var o := []
	for t: Object in W.lights(): var r: float = W.reach(t); if r > 0.0: var k: float = 1.0 - flat(t.p - p).length() / (r + more); if k > best: best = k; o = [t.p, r]
	for q: Array in game.shine: var k: float = 1.0 - flat(q[0] - p).length() / (q[1] + more); if k > best: best = k; o = [q[0], q[1]]
	for n: String in game.players: if game.players[n].hand == "torch" and not game.players[n].dead: var r := float(D.item("torch").get("light", 5.0)); var k: float = 1.0 - flat(game.players[n].p - p).length() / (r + more); if k > best: best = k; o = [game.players[n].p, r]
	return o
func can(p: Vector3) -> bool: return game.country.walk_at(p.x, p.z)
func turn(b: Object, to: Vector3, dt: float, fast := 7.0) -> void: if flat(to).length() > 0.05: b.yaw = lerp_angle(b.yaw, atan2(to.x, to.z), minf(1.0, dt * fast))
## walks towards a place, round what stands there; true = it is there
func go(b: Object, to: Vector3, v: float, dt: float, near_ := 0.4, face := true) -> bool:
	var d := flat(to - b.p); var l := d.length(); if l < near_: b.speed = 0.0; return true
	if b.held > 0.0: b.speed = 0.0; return false
	v *= 1.0 - b.slow; d /= l; b.side = maxf(0.0, b.side - dt); if b.side > 0.0: d = d.rotated(Vector3.UP, b.around * 1.15)
	var step := minf(v * dt, l); var q := Vector3.INF
	for a: float in [0.0, 0.6, -0.6, 1.3, -1.3, 2.2, -2.2]:
		var e: Vector3 = W.slide(b.p + d.rotated(Vector3.UP, a * b.around) * step, 0.35 if b.most < 200.0 else 0.8); if can(e) or not can(b.p): q = e; break
	if q == Vector3.INF: b.speed = 0.0; b.side = 0.8; b.around = -b.around; return false
	var got := flat(q - b.p); b.stuck = b.stuck + dt if got.dot(d) < step * 0.45 else maxf(0.0, b.stuck - dt * 2.0)      # a tree in the way: round it on one side, and the other side next time
	if b.stuck > 0.25: b.stuck = 0.0; b.side = 0.55 + 0.5 * randf(); if randf() < 0.35: b.around = -b.around
	b.p = q; b.speed = lerpf(b.speed, maxf(got.length() / maxf(dt, 0.001), v * 0.3), minf(1.0, dt * 10.0))
	if face: turn(b, got if got.length() > step * 0.3 else d, dt, 9.0 if v > 2.5 else 5.0)
	return false
func away(b: Object, from: Vector3, v: float, dt: float) -> void: var d := flat(b.p - from); d = d.normalized() if d.length() > 0.1 else dir(b.yaw); go(b, b.p + d * 4.0, v, dt)
func wander(b: Object, d: Dictionary, dt: float, r := -1.0) -> void:
	if b.goal is Vector3:
		if go(b, b.goal, float(d.get("walk", 1.0)), dt): b.goal = null; b.wait = 1.5 + 4.0 * randf()
	elif b.wait < 0.0:
		var a := randf() * TAU; var q: Vector3 = b.home + dir(a) * randf() * (r if r > 0.0 else float(d.get("roams", 10))); b.wait = 1.0
		if can(q) and W.room(q, 0.5): b.goal = q
	else: b.speed = 0.0
	if b.stuck > 0.2 and b.side > 0.0 and b.goal is Vector3 and randf() < 0.02: b.goal = null

# ------------------------------------------------------------------ a blow, for all who strike. true = it is busy with it
func fights(b: Object, d: Dictionary, to: Variant, dt: float) -> bool:
	var q: Dictionary = d.tells[mini(b.tell, d.tells.size() - 1)] if d.tells else {}
	if b.act == "wind":
		var w: float = float(q.windup) * (1.0 + b.slow); b.speed = 0.0
		if to is Vector3:                                            # a leap goes to where he will be if he walks on like this: who walks in circles is not safe, who turns is
			var was: Vector3 = b.mem.get("saw", to); var go_: Vector3 = b.mem.get("lead", Vector3.ZERO); go_ = go_.lerp((to - was).limit_length(0.5) / maxf(dt, 0.001), minf(1.0, dt * 8.0)) if b.t > dt * 1.5 else Vector3.ZERO; b.mem.saw = to; b.mem.lead = go_
			if q.id == "leap": to += go_.limit_length(5.0) * 0.55
		if to is Vector3 and b.t < w - 0.25: turn(b, to - b.p, dt, 7.0)                                  # the last quarter of a second it goes where it meant to go: a step aside is worth something
		if b.t >= w: act(b, "bite"); b.mem.landed = false
		return true
	if b.act == "bite":
		var leap: bool = q.get("id", "") == "leap"; var lands := 0.30 if leap else 0.06
		if leap and b.t < 0.36 and b.held <= 0.0: var s: Vector3 = W.slide(b.p + dir(b.yaw) * 4.6 / 0.36 * dt, 0.3); if can(s): b.p = s
		if b.t >= lands and not b.mem.get("landed", false): b.mem.landed = true; lands_(b, d, q)
		if b.t > (0.85 if leap or float(q.get("harm", 0)) > 30.0 else 0.5): act(b, ""); b.wait = float(d.get("every", 2.0)) * (1.0 + b.slow) * randf_range(0.85, 1.2); b.mem.rest = {"skulk": 0.9, "thatcher": 1.1, "clinker": 0.8}.get(b.kind, 0.0) + (0.4 if leap else 0.0); b.wait = maxf(b.wait, b.mem.rest + 0.5)      # it has to shut its mouth first: this is the time to strike
		return true
	if b.mem.get("rest", 0.0) > 0.0 and b.act == "": b.mem.rest -= dt; b.speed = 0.0; return true
	return false
func lands_(b: Object, _d: Dictionary, q: Dictionary) -> void:
	var tell: int = b.tell; for e: Array in people(b.p, float(q.reach) + 2.0): game.bite(e[1], b, float(q.harm) * (0.4 if b.flags & C.CALF else 1.0), float(q.get("shove", 10)), tell)
	if b.kind == "skulk": for x: Object in all_.near(b.p, float(q.reach) + 0.3): if x.kind == "hopkin" and x.act != "hide": x.life = 0.0; dies(x, "")

# ------------------------------------------------------------------ every frame
func think(dt: float) -> void:
	_slow -= dt; if _slow < 0.0: _slow = 1.0; _each_second()
	_sense += 1; var i := 0
	for h: Dictionary in herds.values(): h.angry = maxf(0.0, h.angry - dt)
	var step := dt
	for b: Object in all().values():
		i += 1; dt = step
		if (i + _sense) % 10 == 0: b.mem.far = not any_near(b.p, 21.0)
		if b.mem.get("far", false) and b.kind != "attendant":             # out of sight: every third frame, three times as far
			if (i + _sense) % 3: continue
			dt = step * 3.0
		b.t += dt; b.wait -= dt; b.open -= dt; b.marked -= dt; b.held = maxf(0.0, b.held - dt); b.bold -= dt; b.poise = maxf(0.0, b.poise - dt * (8.0 if b.most < 200.0 else 14.0)); if (i + _sense) % 10 == 0: b.lit = game.light_at(b.p)
		var d: Dictionary = D.beast(b.kind); b.flags = b.flags & (C.DOWN | C.LOW | C.CALF | C.SITS | C.CROSS) | (C.BURNS if b.burns > 0.0 else 0) | (C.HELD if b.held > 0.0 else 0)
		if b.act == "die": b.speed = 0.0; if b.t > 2.2: all().erase(b.id)
		if b.act == "die": b.p.y = game.country.height_at(b.p.x, b.p.z); continue
		if b.burns > 0.0: b.burns -= dt; b.life -= 3.0 * dt * float(d.get("weak", {}).get("ember_oil", 1.0)); if b.life <= 0.0 and b.kind != "attendant": dies(b, ""); continue
		if b.push.length() > 0.05: var s: Vector3 = W.slide(b.p + b.push * dt, 0.35); b.push = b.push.lerp(Vector3.ZERO, minf(1.0, dt * 7.0)); if can(s): b.p = s
		if b.sleep > 0.0:
			b.sleep -= dt; b.speed = 0.0; if b.act != "sleep": act(b, "sleep")
			if b.sleep <= 0.0: act(b, "")
		elif b.act == "hurt":
			b.speed = 0.0; if b.t > b.stun: act(b, ""); b.flags &= ~C.DOWN; b.stun = 0.0; b.wait = minf(b.wait, 0.5)
		elif b.mem.get("pause", 0.0) > 0.0:
			b.mem.pause -= dt; b.speed = 0.0; if b.mem.pause <= 0.0: act(b, "")
		elif b.kind == "attendant": all_.boss.one(b, d, dt)
		elif has_method(b.kind): call(b.kind, b, d, dt)
		if b.act in ["wind", "bite"] and all_.quiet() and b.kind != "attendant": act(b, "")
		b.p.y = game.country.height_at(b.p.x, b.p.z)
	_apart(step)
func _apart(dt: float) -> void:
	                                 # bodies do not stand in each other, nor in people; each one every third frame
	var l: Array = all().values().filter(func(b: Object) -> bool: return _wide(b) > 0.0); var n := l.size(); var wide := PackedFloat32Array(); var xs := PackedFloat32Array(); var zs := PackedFloat32Array(); var k3 := minf(1.0, dt * 18.0)
	for b: Object in l: wide.append(_wide(b)); xs.append(b.p.x); zs.append(b.p.z)
	for i in range(_sense % 3, n, 3):
		var a: Object = l[i]; var ra := wide[i]; var ax := xs[i]; var az := zs[i]
		for j in n:
			var x := ax - xs[j]; if x > 2.6 or x < -2.6 or i == j: continue
			var z := az - zs[j]; var r := ra + wide[j]; var q := x * x + z * z; if q >= r * r or q < 0.0001: continue
			var f := (r - sqrt(q)) * k3 * 0.5 / sqrt(q); a.p.x += x * f; a.p.z += z * f; l[j].p.x -= x * f; l[j].p.z -= z * f
		if a.act != "bite" and a.kind != "nib" and a.most < 200.0:
			for who: String in game.players:
				var e: Vector3 = flat(a.p - game.players[who].p); var r := ra + 0.3; if not game.players[who].dead and e.length() < r and e.length() > 0.01: a.p += e.normalized() * (r - e.length()) * minf(1.0, dt * 24.0)
func _wide(b: Object) -> float: return 0.0 if b.act in ["die", "hide"] or b.kind == "bystander" else {"thatcher": 1.25 if not b.flags & C.CALF else 0.7, "skulk": 0.5, "clinker": 0.45, "filch": 0.35, "hopkin": 0.3, "nib": 0.24, "attendant": 0.7}.get(b.kind, 0.4)

# ------------------------------------------------------------------ hopkin: eats, listens, leaves in three hops and then looks back
func hopkin(b: Object, d: Dictionary, dt: float) -> void:
	var near := people(b.p, 12.0); var part: String = game.time.part(W.clock); var who: Array = near[0] if near else []; var sees := float(d.sight) * clampf(ear(who[1]) if who else 1.0, 0.35, 1.2); var fear: Variant = who[2] if who and who[0] < sees else null
	if fear == null: for x: Object in all().values(): if x.kind == "skulk" and x.act != "sleep" and x.p.distance_to(b.p) < 9.0: fear = x.p
	if b.act == "stuck": b.speed = 0.0; return
	if b.act == "hide":                                          # buried to the neck it is a root
		b.speed = 0.0; if b.wait < 0.0: b.wait = 9.0 + 20.0 * randf(); if part != "night" and (not near or near[0][0] > 9.0) and randf() < 0.55: act(b, ""); b.goal = null; b.mem.out = 20.0 + 40.0 * randf()
		return
	b.mem.out = b.mem.get("out", 20.0) - dt
	if fear is Vector3 or b.mem.get("flee", 0.0) > 0.0:
		if fear is Vector3: b.mem.from = fear; b.mem.flee = maxf(b.mem.get("flee", 0.0), 0.4)
		if b.act == "look": b.speed = 0.0; if b.t > 0.9 or fear is Vector3 and flat(b.p - fear).length() < 2.6: act(b, ""); b.mem.hops = 0.0
		if b.act == "look": return
		if b.act != "": act(b, "")
		b.mem.flee -= dt; b.mem.hops = b.mem.get("hops", 0.0) + dt; var from: Vector3 = b.mem.get("from", b.p); var hole := flat(b.home - b.p)
		if b.mem.hops > 1.05: act(b, "look"); b.mem.flee = 0.6; b.yaw = atan2(from.x - b.p.x, from.z - b.p.z); return      # three long hops; then it looks, which is its mistake
		if hole.length() < 1.0 and (not who or who[0] > 3.0): b.p = b.home; act(b, "hide"); b.wait = 12.0; b.mem.flee = 0.0; return
		var run := flat(b.p - from).normalized(); if hole.length() > 1.5 and hole.normalized().dot(run) > -0.2: run = (run + hole.normalized() * 1.2).normalized()
		go(b, b.p + run * 4.0, float(d.speed), dt); _snare(b); return
	if b.mem.out < 0.0 or part == "night" or game.time.weather(W.clock).rain > 0.6:
		if go(b, b.home, float(d.walk) * 1.3, dt, 0.5): b.p = b.home; act(b, "hide"); b.wait = 15.0 + 20.0 * randf()
		_snare(b); return
	if b.act == "eat":
		b.speed = 0.0; var t: Object = W.get_(b.mem.get("food", 0)); if t == null: act(b, ""); return
		if b.t > (20.0 if t.def.get("base", "") == "farm_bed" else 2.5): _eaten(t); act(b, ""); b.mem.food = 0
		return
	if b.wait < 0.0 and b.goal == null:
		var l: Array = W.near(b.p, 14.0, func(t: Object) -> bool: return t.kind in ["root", "berries", "petals"] or t.def.get("base", "") == "farm_bed" and t.kind.ends_with(":ripe") or t.kind == "snare_set"); l.sort_custom(func(x: Object, y: Object) -> bool: return x.p.distance_squared_to(b.p) < y.p.distance_squared_to(b.p))
		if l and randf() < (0.8 if l[0].kind != "snare_set" else _bait(l[0])): b.mem.food = l[0].id; b.goal = l[0].p; b.wait = 3.0
	if b.goal is Vector3 and b.mem.get("food", 0):
		if go(b, b.goal, float(d.walk), dt, 0.55): b.goal = null; act(b, "eat")
	else: wander(b, d, dt)
	_snare(b)
func _bait(t: Object) -> float: var c: Array = t.def.get("chance_per_min", [0.25, 0.9]); return clampf(float(c[1] if W.near(t.p, 1.2, func(x: Object) -> bool: return x.kind in t.def.get("lured_by", [])) else c[0]) * (1.5 if int(t.d.get("tw", 0)) else 1.0), 0.0, 1.0) * 0.5
func _eaten(t: Object) -> void:
	if t.def.get("lies", false):
		var s: Array = t.d.get("s", []); var q: Dictionary = t.d.duplicate(true)
		if s.size() > 1 and int(s[1]) > 1: q.s[1] = int(s[1]) - 1; W.alter(t, {"d": q})
		else: W.remove(t)
	elif game.making and game.making.has_method("nibble"): game.making.nibble(t)
	elif t.def.get("base", "") == "farm_bed": W.alter(t, {"kind": "farm_bed"}, {"verb": "eat"})
func _snare(b: Object) -> void:
	if (_sense + b.id) % 6: return
	for t: Object in W.near(b.p, 0.75, func(x: Object) -> bool: return x.kind == "snare_set"):
		if b.mem.get("dodged", 0) != t.id: b.mem.dodged = t.id; if randf() < 0.85: W.alter(t, {"kind": "snare_set:caught"}, {"verb": "caught"}); gone(b); all().erase(b.id); game.event("trapped"); game.link.tell("m", ["trapped"]); return

# ------------------------------------------------------------------ thatcher: one head for all of them
func thatcher(b: Object, d: Dictionary, dt: float) -> void:
	if not herds.has(b.herd): b.herd = _herd("thatcher", b.p)
	var h: Dictionary = herds[b.herd]; var night: bool = game.time.part(W.clock) == "night"; var calf: bool = b.flags & C.CALF != 0; var n: int = h.get("n", 1); var i: int = b.mem.get("i", 0)
	if h.get("scared", 0.0) > W.clock:                           # fire on straw: the whole herd remembers an appointment
		b.flags &= ~C.CROSS; if b.act != "": act(b, "")
		away(b, h.scare, float(d.speed), dt); return
	if h.angry > 0.0 and game.players.has(h.cross) and not game.players[h.cross].dead:
		var to: Vector3 = game.players[h.cross].p; var l := flat(to - b.p).length(); if flat(to - h.at).length() > 26.0: h.angry = minf(h.angry, 2.0)
		if h.woke > W.clock: if b.act != "look": act(b, "look")                                            # slowly, and together
		if h.woke > W.clock: b.speed = 0.0; turn(b, to - b.p, dt, 2.2); return
		if calf: if b.act == "look": act(b, "")
		if calf: away(b, to, 3.0, dt) if l < 7.0 else go(b, h.at, 2.0, dt, 2.0); return
		b.flags |= C.CROSS; if fights(b, d, to, dt): return
		if b.act != "": act(b, "")
		var mine: bool = b.id in h.get("turn", []); var reach := 2.35
		if l < reach and b.wait < 0.0: act(b, "wind", 1 if randf() < float(d.tells[1].chance) else 0); return
		if mine or l < 4.5: go(b, to, float(d.speed) * (0.85 if l > 5.0 else 0.45), dt, 1.7)
		else: var s := to + flat(b.p - to).normalized().rotated(Vector3.UP, 0.3 * b.around) * 6.5; go(b, s, float(d.walk) * 2.0, dt, 1.0, false); turn(b, to - b.p, dt, 3.0)
		return
	b.flags &= ~C.CROSS; if b.act in ["wind", "bite", "look"]: act(b, "")
	if night:                                                    # a ring, heads inward, one low note
		var a := i * TAU / maxf(1.0, n - 1.0); var s: Vector3 = h.at + dir(a) * 2.7 if not calf else h.at
		if b.act == "sleep": b.speed = 0.0; return
		if go(b, s, float(d.walk) * 1.6, dt, 0.5) or b.stuck > 0.2 and flat(s - b.p).length() < 2.0 or b.mem.get("bed", 0.0) > 25.0: turn(b, h.at - b.p if not calf else dir(0.5), dt, 2.0); b.mem.nod = b.mem.get("nod", 0.0) + dt; if b.mem.nod > 2.0: act(b, "sleep")
		b.mem.bed = b.mem.get("bed", 0.0) + dt; return
	b.mem.nod = 0.0; b.mem.bed = 0.0; if b.act == "sleep": act(b, "")
	if b.act == "eat": b.speed = 0.0; if b.t > b.mem.get("chew", 6.0): act(b, ""); b.goal = null
	if b.act == "eat": return
	var w: Vector3 = h.at + Vector3(sin(i * 2.4) * (2.4 + i * 0.9), 0, cos(i * 2.4) * (2.4 + i * 0.9)) if not calf else h.at + Vector3(0.6, 0, 0.4)
	if b.goal == null: b.goal = w + Vector3(randf() - 0.5, 0, randf() - 0.5) * 2.0
	if go(b, b.goal, float(d.walk) * (1.0 if flat(b.goal - b.p).length() < 7.0 else 2.2), dt, 0.9) or b.side > 0.0 and randf() < 0.01: act(b, "eat"); b.mem.chew = 4.0 + 8.0 * randf()
func _herd(kind: String, p: Vector3) -> int: _h += 1; herds[_h] = {"kind": kind, "at": p, "cross": "", "angry": 0.0, "woke": 0.0, "turn": [], "n": 1}; return _h
func _herds() -> void:
	                                          # once a second
	for k: int in herds.keys():
		var h: Dictionary = herds[k]; var l: Array = all().values().filter(func(b: Object) -> bool: return b.herd == k and b.act != "die")
		if l.is_empty(): if not far.any(func(b: Object) -> bool: return b.herd == k): herds.erase(k)
		if l.is_empty(): continue
		if h.kind == "thatcher":
			var s := Vector3.ZERO; h.n = l.size(); for i in l.size(): l[i].mem.i = i; s += l[i].p
			if h.angry > 0.0 and game.players.has(h.cross):
				var to: Vector3 = game.players[h.cross].p; var g: Array = l.filter(func(b: Object) -> bool: return not b.flags & C.CALF); g.sort_custom(func(x: Object, y: Object) -> bool: return x.p.distance_squared_to(to) < y.p.distance_squared_to(to)); h.turn = g.slice(0, 2 if g.size() > 3 else 1).map(func(b: Object) -> int: return b.id)
			elif h.get("scared", 0.0) > W.clock: h.at = s / l.size()
			elif game.time.part(W.clock) != "night" and h.get("move", 0.0) < W.clock:
				h.move = W.clock + 25.0 + 30.0 * randf(); var a := randf() * TAU
				for t in 8: var q: Vector3 = h.at + dir(a + t) * (6.0 + 8.0 * randf()); if q.distance_to(h.get("home", h.at)) < 32.0 and game.country.shore(q.x, q.z) > 5.0 and game.country.land_at(q.x, q.z) == "honeygrass" and W.room(q, 1.2): h.at = game.on_land(q.x, q.z); break
				for b: Object in l: if b.act == "": b.goal = null
				if h.get("muck", 0.0) < W.clock: h.muck = W.clock + float(D.beast("thatcher").get("muck", 240)); var b: Object = l[randi() % l.size()]; var p: Vector3 = b.p - dir(b.yaw) * 1.8; if can(p): game.host.lay(game.pockets_rule.fresh("muck", 1, W.clock), game.on_land(p.x, p.z))
			for b: Object in l: for q: Object in W.lights(): if h.get("scared", 0.0) < W.clock and W.fuel(q) > 0.0 and q.def.get("base", "") != "resin_lamp" and q.p.distance_to(b.p) < 3.2: scare(h, q.p, 3.0)
func scare(h: Dictionary, p: Vector3, secs: float) -> void: h.scared = W.clock + secs; h.scare = p; h.angry = 0.0
func cross(h: Dictionary, who: String, secs := 22.0) -> void:
	if h.angry <= 0.0: h.woke = W.clock + 1.3
	h.cross = who; h.angry = secs
func gather(kind: String, p: Vector3, r: float) -> void:
	var l: Array = (all().values() + far).filter(func(b: Object) -> bool: return b.kind == kind and b.act != "die"); var i := 0
	for b: Object in l:
		var a := i * TAU / maxf(1.0, l.size()); i += 1; var q: Vector3 = game.on_land(p.x + sin(a) * r, p.z + cos(a) * r); if not can(q): continue
		b.p = q; b.yaw = a + PI; b.goal = null; act(b, ""); if herds.has(b.herd): herds[b.herd].at = game.on_land(p.x, p.z); herds[b.herd].home = herds[b.herd].at; herds[b.herd].angry = 0.0
		if far.has(b): far.erase(b); all()[b.id] = b

# ------------------------------------------------------------------ clinker: a heap, and what belongs to it
func clinker(b: Object, d: Dictionary, dt: float) -> void:
	var to: Variant = null; if b.cross != "" and game.players.has(b.cross) and not game.players[b.cross].dead: to = game.players[b.cross].p
	if b.act == "hide":                                          # a stone
		b.speed = 0.0; if b.mem.get("walks", false): if go(b, b.home, 0.8, dt, 1.4, false): b.mem.walks = false
		if b.t > float(d.folds.secs) and not b.mem.get("walks", false): act(b, "")
		return
	if to is Vector3 and (flat(b.p - b.home).length() > 14.0 or flat(to - b.home).length() > 17.0): b.cross = ""; to = null; b.mem.tired = W.clock + 6.0
	if to is Vector3:
		b.flags |= C.CROSS; if fights(b, d, to, dt): return
		if b.act != "": act(b, "")
		var l := flat(to - b.p).length(); if b.lit > 0.35 and b.bold < 0.0 and game.time.part(W.clock) != "day": away(b, to, float(d.walk), dt); return
		if l < 1.15 and b.wait < 0.0: act(b, "wind", 0); return
		if b.wait > 0.4 and l < 2.2: go(b, to + flat(b.p - to).normalized().rotated(Vector3.UP, b.around * 0.7) * 2.4, float(d.speed) * 0.7, dt, 0.3, false); turn(b, to - b.p, dt)      # sideways, as they do
		else: go(b, to, float(d.speed), dt, 0.9)
		return
	b.flags &= ~C.CROSS; if b.act in ["wind", "bite"]: act(b, "")
	var near := people(b.p, 4.0)
	if near and flat(near[0][2] - b.home).length() < 4.5 and Body.fools(game, game.players[near[0][1]], "clinker") == "" and b.mem.get("tired", 0.0) < W.clock:      # says it once, with open claws; then it means it
		b.speed = 0.0; turn(b, near[0][2] - b.p, dt); if b.act != "look": act(b, "look")
		if b.t > 2.2 or near[0][0] < 1.5: cross_kin(b, near[0][1])
		return
	if b.act == "look": act(b, "")
	if b.item != "": if go(b, b.home, float(d.walk) * 0.8, dt, 1.5): b.item = ""; b.wait = 5.0 + 5.0 * randf()
	if b.item != "": return
	if b.goal == null and b.wait < 0.0 and randf() < 0.5:
		var l: Array = W.near(b.home, float(d.roams), func(t: Object) -> bool: return t.kind in ["stone", "salt"]); if l: b.goal = l[0].p; b.mem.food = l[0].id
	if b.goal is Vector3 and b.mem.get("food", 0):
		if go(b, b.goal, float(d.walk), dt, 0.6): var t: Object = W.get_(b.mem.food); b.goal = null; b.mem.food = 0; if t and not t.gone: b.item = t.kind; _eaten(t)
		return
	wander(b, d, dt, 5.0)
func cross_kin(b: Object, who: String) -> void: for x: Object in all().values(): if x.kind == b.kind and x.nest == b.nest and x.act != "die": x.cross = who; if x.act in ["look", "sleep", "eat"]: act(x, "")

# ------------------------------------------------------------------ filch: one thing, never two
func filch(b: Object, d: Dictionary, dt: float) -> void:
	var part: String = game.time.part(W.clock); var near := people(b.p, 14.0); var who: Array = near[0] if near else []; var fooled: bool = who and Body.fools(game, game.players[who[1]], "filch") != ""
	if b.cross != "":                                            # offended: one peck, and goes
		if not game.players.has(b.cross) or b.mem.get("pecked", 0) > 0: b.cross = ""; b.flags &= ~C.CROSS; b.mem.pecked = 0; b.mem.run = 9.0; return
		var to: Vector3 = game.players[b.cross].p; b.flags |= C.CROSS; var was: String = b.act; if fights(b, d, to, dt): if was == "wind" and b.act == "bite": b.mem.peck_soon = true
		if b.act in ["wind", "bite"]: return
		if b.mem.get("peck_soon", false): b.mem.peck_soon = false; b.mem.pecked = 1; return
		if flat(to - b.p).length() < 1.3: act(b, "wind", 0)
		else: go(b, to, 3.4, dt, 1.0); b.mem.patience = b.mem.get("patience", 3.0) - dt; if b.mem.patience < 0.0: b.mem.patience = 3.0; b.mem.pecked = 1
		return
	if b.mem.get("run", 0.0) > 0.0 or b.item != "":
		b.mem.run = b.mem.get("run", 0.0) - dt; var slow: bool = b.item != "" and b.mem.get("walked", 0.0) < 5.0 and (not who or who[0] > 2.5); var v := 1.5 if slow else float(d.speed); b.mem.walked = b.mem.get("walked", 0.0) + b.speed * dt      # walks the first five metres, as if nothing were
		if go(b, b.home, v, dt, 1.6):
			b.mem.run = 0.0; if b.item != "": _hoard(b); b.item = ""; b.mem.walked = 0.0; b.wait = 4.0; act(b, "look")
		return
	if b.act == "look": b.speed = 0.0; if b.t > 1.8: act(b, "")
	if b.act == "look": return
	if b.act == "steal":
		b.speed = 0.0; if b.t > 0.5 and b.item == "": var t: Object = W.get_(b.mem.get("food", 0)); if t and not t.gone and flat(t.p - b.p).length() < 1.4: b.item = t.kind; b.mem.s = t.d.get("s", [D.no(t.kind), 1, 0.0, 0.0]); W.remove(t, {"verb": "take", "who": ""}); b.mem.walked = 0.0
		if b.t > 1.1: act(b, ""); b.mem.next = W.clock + float(d.steals_every); b.mem.food = 0
		return
	if who and who[0] < (2.2 if fooled else 3.0) and float(game.players[who[1]].get("speed", 0.0)) > 3.0 and not fooled: b.mem.run = 2.5; return
	if who and game.players[who[1]].hand == "torch" and who[0] < 4.0 and not fooled: b.mem.run = 2.5; return
	if who and who[0] < 4.5 and randf() < dt * 0.35: act(b, "look"); turn(b, who[2] - b.p, 1.0); return
	if part in ["dusk", "night"] and part == "night": if go(b, b.home, float(d.walk), dt, 2.0): b.speed = 0.0
	if part == "night": return
	if b.mem.get("food", 0):
		var t: Object = W.get_(b.mem.food); if t == null or t.gone: b.mem.food = 0; return
		if go(b, t.p, float(d.walk), dt, 1.0): turn(b, t.p - b.p, 1.0); act(b, "steal")
		return
	if b.mem.get("next", 0.0) < W.clock and b.wait < 0.0 and not fooled:
		b.wait = 4.0; var at := people(b.p, float(d.roams) + 15.0); if at:
			var l: Array = W.near(at[0][2], 16.0, func(t: Object) -> bool: return t.def.get("lies", false)); l = l.filter(func(t: Object) -> bool: return t.kind in d.likes) if l.any(func(t: Object) -> bool: return t.kind in d.likes) else l
			if l: b.mem.food = l[randi() % l.size()].id; return
			b.goal = at[0][2] + dir(randf() * TAU) * (5.0 + 5.0 * randf()); if not can(b.goal): b.goal = null
	wander(b, d, dt, 12.0)
func _hoard(b: Object) -> void: var t: Object = W.get_(b.nest); if t and not t.gone: var q: Dictionary = t.d.duplicate(true); var l: Array = q.get("bag", []); l.append(b.mem.get("s", [D.no(b.item), 1, 0.0, 0.0])); q.bag = l.slice(-12); W.alter(t, {"d": q})
func drop(b: Object) -> void:
	                                  # loses what it carries
	var s: Array = game.host.stack(b.mem.get("s", [D.no(b.item), 1, 0.0, W.clock + 300.0])) if D.has(b.item) else []; b.item = ""; if s: game.host.lay(s, b.p)

# ------------------------------------------------------------------ skulk
func a_pack(p: Vector3) -> int: return _herd("skulk", p)
func pack(kind: String, n: int, from: Vector3, to: Variant, word: String) -> void:
	var k := _herd(kind, from); herds[k].word = word; herds[k].to = to; herds[k].first = true
	for i in n:
		var a := i * 2.4; var q: Vector3 = game.on_land(from.x + cos(a) * (1.2 + i * 0.5), from.z + sin(a) * (1.2 + i * 0.5)); var b: Object = all_.spawn(kind, q); b.herd = k; b.mem.i = i; b.mem.howls = i == 0
		if kind == "skulk" and word == "": act(b, "howl" if i == 0 else "look"); b.stun = 2.6
func skulk(b: Object, d: Dictionary, dt: float) -> void:
	if not herds.has(b.herd): b.herd = a_pack(b.p)
	var h: Dictionary = herds[b.herd]; var part: String = game.time.part(W.clock); var near := people(b.p, 60.0); var who: Array = near[0] if near else []
	if b.act == "howl" or b.act == "look": b.speed = 0.0; if who: turn(b, who[2] - b.p, dt, 3.0)
	if b.act == "howl" and b.t < 2.7 or b.act == "look" and b.t < 2.9: return
	if b.act in ["howl", "look"]: act(b, "")
	if part in ["dawn", "day"] or h.get("leaves", false):        # gone with the first light
		b.flags &= ~(C.CROSS | C.LOW); if b.act != "": act(b, "")
		if who: away(b, who[2], float(d.speed), dt)
		if not who or who[0] > 30.0: all().erase(b.id)
		return
	if b.act == "eat":
		b.speed = 0.0; if b.t > 4.0 or who and who[0] < 2.0 and b.t > 0.6: var t: Object = W.get_(b.mem.get("food", 0)); if t and not t.gone: _meat(b, t)
		return
	if h.get("word", "") != "" and b.cross == "" and not (who and who[0] < 5.0 and who[0] > 0.0 and b.lit < 0.2):      # has an errand
		if go(b, h.to, float(d.speed) * 0.62, dt, 2.5) and h.first: h.first = false; game.event("pack_there", h.word)
		b.flags |= C.LOW; return
	var prey: String = b.prey if b.prey != "" and game.players.has(b.prey) and not game.players[b.prey].dead and flat(game.players[b.prey].p - b.p).length() < 34.0 else who[1] if who else ""; b.prey = prey
	if prey == "": b.flags &= ~C.CROSS; if b.act != "": act(b, "")
	if prey == "": wander(b, d, dt, 14.0); return
	var to: Vector3 = game.players[prey].p; var v := flat(to - b.p); var l := v.length(); var l_at: Array = light(to, 0.0) if b.bold <= 0.0 else []
	if fights(b, d, to, dt): h.turn_t = W.clock; return
	if b.act != "": act(b, "")
	if b.wait < 1.0 and (_sense + b.id) % 20 == 0 and b.bold <= 0.0:       # meat on the ground is meat
		var m: Array = W.near(b.p, 9.0, func(t: Object) -> bool: return t.kind in ["scrap", "meat", "roast_meat", "roast_scrap"] and game.light_at(t.p) < 0.15); if m: b.mem.food = m[0].id
	if b.mem.get("food", 0):
		var t: Object = W.get_(b.mem.food); if t == null or t.gone or game.light_at(t.p) > 0.2: b.mem.food = 0
		else: b.flags |= C.LOW; if go(b, t.p, 3.4, dt, 0.9): act(b, "eat")
		if b.mem.food: return
	if Body.fools(game, game.players[prey], "skulk") != "": wander(b, d, dt, 10.0); return
	var bite: bool = b.id in h.turn and not all_.quiet(); var pack_n: int = h.get("alive", 1); var i: int = b.mem.get("i", 0)
	if l_at.size() == 2 and not (b.lit < 0.02 and l < 1.9):      # the prey sits in the light: round it, one holds his eye, the others walk
		b.flags |= C.LOW; b.flags &= ~C.CROSS; var c: Vector3 = l_at[0]; var out := flat(b.p - c); var r: float = l_at[1] + 1.1 + 0.5 * (i % 2); var a := atan2(out.x, out.z)
		var s: float = b.mem.get("still", 0.0) - dt; b.mem.still = s; if s < -4.0 - i: b.mem.still = 2.0 + 3.0 * randf(); if randf() < 0.3: b.around = -b.around
		if s > 0.0 and absf(out.length() - r) < 0.9: b.speed = 0.0; turn(b, c - b.p, dt); return
		go(b, c + dir(a + b.around * 0.42) * r, float(d.speed) * (0.9 if out.length() > r + 6.0 else 0.42) if out.length() > r - 0.8 else float(d.speed), dt, 0.3); return
	b.flags |= C.CROSS
	if b.lit > 0.25 and b.bold <= 0.0 and l > 2.0: var q := light(b.p); if q: away(b, q[0], float(d.speed), dt); return
	if bite and b.wait <= 0.0:
		b.flags &= ~C.LOW; if b.mem.get("leaps", -1) < 0: b.mem.leaps = 1 if randf() < float(d.tells[1].chance) else 0
		if b.mem.leaps and l > 3.6 and l < 5.6 and can(b.p.lerp(to, 0.5)): b.mem.leaps = -1; b.yaw = atan2(v.x, v.z); act(b, "wind", 1); return
		if l < float(d.tells[0].reach) * 0.95: b.mem.leaps = -1; b.mem.ran = 0.0; act(b, "wind", 0); return
		if b.mem.leaps and l < 3.6: b.mem.leaps = 0
		b.mem.ran = b.mem.get("ran", 0.0) + dt if l < 7.0 else 0.0                      # who only walks away from it gets the leap: straight on does not help, aside does
		if b.mem.ran > 1.8 and l > 2.0 and l < 5.6 and can(b.p.lerp(to, 0.5)): b.mem.ran = 0.0; b.mem.leaps = -1; b.yaw = atan2(v.x, v.z); act(b, "wind", 1); return
		go(b, to, float(d.speed) * (1.0 if l > 2.4 else 0.84), dt, 1.1); return
	b.flags |= C.LOW; var ring := 4.6 + 0.5 * (i % 2); var a := atan2(-v.x, -v.z); var front: Variant = _front(h, prey); var want: float = a
	if front is float: want = front + PI * (0.7 if pack_n == 2 else 0.6 + 0.35 * i) * b.around                                                     # where the one in front is not
	var step: float = clampf(angle_difference(a, want), -0.5, 0.5) if front is float else 0.45 * b.around
	if l < 2.2: go(b, b.p - v.normalized() * 2.0, 3.6, dt, 0.2, false); turn(b, v, dt); return
	go(b, to + dir(a + step) * ring, float(d.speed) if l > ring + 4.0 else 2.9, dt, 0.35, l > ring + 1.5); if l <= ring + 1.5: turn(b, v, dt, 5.0)
func _front(h: Dictionary, prey: String) -> Variant:
	for k: int in h.turn: var b: Object = all().get(k); if b and b.prey == prey: var v: Vector3 = b.p - game.players[prey].p; return atan2(v.x, v.z)
	return null
func _packs() -> void:
	for k: int in herds:
		var h: Dictionary = herds[k]; if h.kind != "skulk": continue
		var l: Array = all().values().filter(func(b: Object) -> bool: return b.herd == k and b.act != "die" and b.sleep <= 0.0); h.alive = l.size(); var most := 1 if l.size() < 3 else 2 if l.size() < 6 else 3
		for i in l.size(): l[i].mem.i = i
		if h.get("most", 0) >= 2 and l.size() == 1 and l[0].life < l[0].most * 0.35 and randf() < 0.12: h.leaves = true      # alone and hurt it remembers the way home
		h.most = maxi(h.get("most", 0), l.size()); var busy: Array = h.turn.filter(func(q: int) -> bool: var b: Object = all().get(q); return b != null and b.act in ["wind", "bite"])
		if busy.is_empty() or W.clock - h.get("turn_t", 0.0) > 3.5:
			l.sort_custom(func(x: Object, y: Object) -> bool: return x.mem.get("last", 0.0) < y.mem.get("last", 0.0)); h.turn = busy; for b: Object in l: if h.turn.size() < most and b.wait < 0.6 and not h.turn.has(b.id): h.turn.append(b.id); b.mem.last = W.clock
			h.turn_t = W.clock
func _meat(b: Object, t: Object) -> void:
	var yawn: bool = str(t.d.get("oil", "")) == "yawn_oil" or t.d.get("s", []).size() > 4 and str(t.d.s[4]).contains("yawn"); var big: bool = t.kind.contains("meat"); W.remove(t, {"verb": "eat"}); b.mem.food = 0; act(b, ""); b.wait = 2.0
	if yawn: b.sleep = 30.0
	elif randf() < (0.5 if big else 0.2): b.herd = a_pack(b.p); herds[b.herd].leaves = true                     # and may leave with it
## Each dusk from the second on: how many, and from where. Heard first.
func _waves() -> void:
	var part: String = game.time.part(W.clock); var day: int = game.time.day(W.clock); var w: Dictionary = D.beast("skulk").get("waves", {})
	if part != "dusk" and part != "night" or day < int(w.get("first_day", 2)) or int(W.fact("c:wave", 0)) >= day or all_.quiet(): return
	if _wave_at < W.clock - 300.0: _wave_at = W.clock + (game.time.left(W.clock) * randf_range(0.45, 0.8) if part == "dusk" else 4.0); return
	if W.clock < _wave_at: return
	if W.fact("gate_on") != null and int(W.fact("gate_on", 0)) == day: W.tell("c:wave", day); return                              # that evening they have another errand
	var n := clampi(game.players.size(), 1, 4) - 1; var c := int(w.count_by_players[n]) + (int(w.get("third_day_more_by_players", [0, 0, 0, 0])[n]) if day >= 3 else 0); for k: String in w.get("more_from_day", {}): if day >= int(k): c += int(w.more_from_day[k])
	var l: Array = game.players.values().filter(func(q: Dictionary) -> bool: return not q.dead and not game.under(q.p)); if l.is_empty(): return
	var at: Vector3 = l[randi() % l.size()].p; var best: Variant = null; var a := randf() * TAU; var held: bool = W.fact("f:gate_held") != null and game.country.places.has("eaves")
	if held and at.distance_to(game.country.places.eaves[0]) < 30.0: W.tell("c:wave", day); return                              # they never come near Eaves again
	for i in 16: var q := at + dir(a + i * 0.9) * (40.0 - i * 0.9); if can(q) and absf(q.x) < 195.0 and absf(q.z) < 195.0 and game.light_at(q) < 0.05 or can(q) and part == "dusk": best = game.on_land(q.x, q.z); break
	if best == null: _wave_at = W.clock + 5.0; return
	W.tell("c:wave", day); _wave_at = 0.0; pack("skulk", mini(c, 10), best, null, ""); game.event("howl")
	
# ------------------------------------------------------------------ nib: pours round the light
func nib(b: Object, d: Dictionary, dt: float) -> void:
	var near := people(b.p, 9.0); var who: Array = near[0] if near else []; var scared: bool = b.mem.get("scared", 0.0) > W.clock or b.burns > 0.0
	var l := light(b.p, 0.6)
	if not scared and l: for t: Object in W.lights(): if W.fuel(t) > 0.0 and t.def.get("base", "") not in ["resin_lamp"] and t.p.distance_to(b.p) < W.reach(t): b.mem.scared = W.clock + 20.0
	if scared:
		b.flags &= ~C.CROSS; if b.act != "": act(b, "")
		if go(b, b.home, float(d.speed), dt, 0.7): act(b, "hide"); b.speed = 0.0
		return
	if b.act == "hide": act(b, "")
	if who and (who[0] < float(d.sight) * 1.3 or b.cross != ""):
		b.flags |= C.CROSS; if fights(b, d, who[2], dt): return
		if b.act != "": act(b, "")
		if l and b.bold <= 0.0: var c := flat(b.p - l[0]); var a := atan2(c.x, c.z); go(b, l[0] + dir(a + 0.5 * b.around) * (l[1] + 0.3), float(d.speed) * 0.8, dt, 0.2); return
		if who[0] < 0.85 and b.wait < 0.0: act(b, "wind", 0); return
		if b.wait > 0.3: go(b, who[2] + dir(atan2(b.p.x - who[2].x, b.p.z - who[2].z) + b.around * 0.8) * 1.5, float(d.speed) * 0.6, dt, 0.2)
		else: go(b, who[2], float(d.speed), dt, 0.7)
		return
	b.flags &= ~C.CROSS; if b.act != "": act(b, "")
	wander(b, d, dt)

# ------------------------------------------------------------------ bystander: never seen arriving
func bystander(b: Object, _d: Dictionary, _dt: float) -> void:
	b.speed = 0.0; var near := people(b.p, 2.0); if near and not b.flags & C.SITS: touch(b, near[0][1]); return
	if game.time.part(W.clock) != "night" or near and b.flags & C.SITS and near[0][0] < 0.9: act(b, "die")
func touch(b: Object, who: String) -> void:
	if b.act == "die": return
	act(b, "die"); var n := int(W.fact("c:touched", 0)) + 1; W.tell("c:touched", n); var l: Array = D.beast("bystander").get("leaves", []); var k := randf(); var got: Array = []
	if W.fact("c:hat") == null and n >= 3: got = ["good_hat", 1, 1]
	else:
		for q: Array in l:
			k -= float(q[3]); if k < 0.0: got = [q[0], q[1], q[2]]; break
	if got: if got[0] == "good_hat": W.tell("c:hat", 1)
	if got: game.host.lay(game.pockets_rule.fresh(got[0], randi_range(int(got[1]), int(got[2])), W.clock), b.p)
	game.link.tell("m", ["bystander", who])
func _somebody() -> void:
	if game.time.part(W.clock) != "night" or all_.quiet(): return
	var day: int = game.time.day(W.clock); if _night_by == day or all().values().any(func(b: Object) -> bool: return b.kind == "bystander"): return
	var l: Array = people(Vector3.ZERO, 999.0).filter(func(q: Array) -> bool: return not game.under(q[2])); if l.is_empty() or game.time.into(W.clock) < 18.0: return
	var at: Vector3 = l[randi() % l.size()][2]; var fire := light(at); var c: Vector3 = fire[0] if fire else at
	var s: Array = W.near(c, 7.0, func(t: Object) -> bool: return t.kind == "stool"); var b: Object = null
	if fire and s.size() >= 5: s.sort_custom(func(x: Object, y: Object) -> bool: return l[0][2].distance_to(x.p) > l[0][2].distance_to(y.p)); b = all_.spawn("bystander", s[0].p); b.flags |= C.SITS; b.yaw = atan2(b.p.x - c.x, b.p.z - c.z) + PI; _night_by = day; return
	if randf() > 0.12: return
	var dist: Array = D.beast("bystander").distance_by_night; var n := int(W.fact("c:nights", 0)); var r := float(dist[mini(n, dist.size() - 1)])
	for i in 8:                                                  # where nobody has looked: behind everybody's back
		var q := c + dir(randf() * TAU) * r; if not can(q) or not W.room(q, 0.5) or not people(q, 5.0).is_empty(): continue
		if game.players.values().any(func(x: Dictionary) -> bool: return dir(x.yaw).dot(flat(q - x.p).normalized()) > 0.15): continue
		b = all_.spawn("bystander", game.on_land(q.x, q.z)); _night_by = day; W.tell("c:nights", n + 1); return

# ------------------------------------------------------------------ being struck, being heard, dying
func hit(b: Object, who: String, from: Vector3, far_: bool) -> void:
	var d: Dictionary = D.beast(b.kind); b.bold = maxf(b.bold, 12.0 if game.light_at(from) > 0.05 or b.lit > 0.0 else 0.0)              # the fire is a shelter, not a hide to shoot from
	match b.kind:
		"thatcher":
			if not herds.has(b.herd): b.herd = _herd("thatcher", b.p)
			var h: Dictionary = herds[b.herd]; for x: Object in all().values(): if x.herd == b.herd and x.act == "sleep": act(x, "look")
			if b.burns > 0.0 or far_ and who != "" and h.get("far", 0.0) < W.clock and randf() < 0.5: scare(h, from, 7.0); h.far = W.clock + 20.0
			elif who != "": cross(h, who)
		"clinker":
			if b.item != "": drop(b)
			if who != "": cross_kin(b, who)
			var folds: Dictionary = d.folds; if far_ or b.life < b.most * float(folds.below) and not b.mem.get("folded", false): if b.act != "hurt" or not b.flags & C.DOWN: b.mem.folded = not far_; b.mem.walks = far_; act(b, "hide"); if far_: b.cross = ""
		"filch": if b.item != "": drop(b)
		"hopkin": b.mem.from = from; b.mem.flee = 3.0; b.mem.hops = 0.0
		"skulk":
			if who != "": b.prey = who; b.cross = who; if herds.has(b.herd): herds[b.herd].word = ""
			if b.burns > 0.0: b.bold = 0.0; b.wait = maxf(b.wait, 2.0)
		"nib": if b.burns > 0.0: for x: Object in all_.near(b.p, 8.0): if x.kind == "nib": x.mem.scared = W.clock + 20.0
	if b.kind == "filch" and who != "" and b.act != "die": b.cross = who; b.mem.pecked = 1 if far_ else 0; b.mem.patience = 3.0
func dies(b: Object, _who: String) -> void:
	if b.act == "die": return
	if b.item != "": drop(b)
	act(b, "die"); b.speed = 0.0; b.flags &= ~(C.DOWN | C.CROSS); gone(b)
	game.host.scatter([["scrap", 1, 1, 1]] if b.flags & C.CALF else D.beast(b.kind).get("drops", []), b.p, 0.0, 0.0)
	for h: Dictionary in [herds.get(b.herd, {})]: if h and h.kind == "skulk" and h.turn.has(b.id): h.turn.erase(b.id)
func gone(b: Object) -> void:
	                                   # when somebody lives there again
	var q: Dictionary = W.fact("c:back", {}).duplicate(); var s := float(D.beast(b.kind).get("comes_again", 480)); var k_ := "%d" % b.nest
	if b.nest: var l: Array = q.get(k_, []).duplicate(); l.append(W.clock + s); q[k_] = l
	elif b.kind == "thatcher": q.herd = W.clock + s if (all().values() + far).filter(func(x: Object) -> bool: return x.kind == "thatcher" and x != b and x.act != "die").is_empty() else 0.0
	for k: String in q.keys(): if q[k] is Array: q[k] = q[k].filter(func(x: Variant) -> bool: return float(x) > W.clock); if q[k].is_empty(): q.erase(k)
	W.tell("c:back", q)
func noise(p: Vector3, metres: float, who: String) -> void:
	for b: Object in all().values():
		var d: Dictionary = D.beast(b.kind); var l: float = b.p.distance_to(p); var hears: float = metres * float(d.get("hears", 8)) / 10.0; if l > hears or b.act == "die": continue
		match b.kind:
			"hopkin": if b.act != "hide": b.mem.from = p; b.mem.flee = 1.5
			"clinker": if who != "" and flat(p - b.home).length() < 8.0 and game.players.has(who) and Body.fools(game, game.players[who], "clinker") == "": cross_kin(b, who)
			"thatcher": if b.act == "sleep" and l < hears * 0.5 and who != "" and randf() < 0.25 and herds.has(b.herd): cross(herds[b.herd], who, 10.0)
			"skulk": if who != "" and b.prey == "": b.prey = who
			"filch": if l < 7.0 and b.item == "": b.mem.run = 1.5
func with_hands(b: Object, who: String, verb: String) -> void:
	if verb == "pluck" and b.kind == "thatcher" and b.act == "sleep":
		var q: Dictionary = D.beast("thatcher").pluck; game.host.back(who, [game.pockets_rule.fresh("thatch", 2, W.clock)]); game.link.tell("m", ["plucked", b.id, W.clock + 300.0])
		if randf() < float(q.wakes) * minf(1.3, ear(who) * 2.0) and herds.has(b.herd): cross(herds[b.herd], who); for x: Object in all().values(): if x.herd == b.herd: act(x, "look")
	elif verb == "pull" and b.kind == "hopkin" and b.act == "hide":      # that was no root
		act(b, "hurt"); b.stun = 0.45; var p: Vector3 = game.players[who].p; b.mem.from = p; b.mem.flee = 4.0; b.mem.hops = 0.0; b.push = flat(b.p - p).normalized() * 5.0; all_.noise(b.p, 16.0, who); game.event("hopkin_out")
func changed(t: RefCounted, was: String, how: Dictionary) -> void:
	if was.begins_with("clinker_heap") and t.gone: for b: Object in all().values(): if b.nest == t.id: b.nest = 0
	if was.begins_with("clinker_heap") and how.get("verb", "") == "mine" and how.get("who", "") != "": wake_heap(t, how.who)
	if t.kind == "snare_set:caught" and was == "snare_set": for b: Object in all().values(): if b.kind == "hopkin" and b.act != "die" and b.p.distance_to(t.p) < 5.0: gone(b); all().erase(b.id); break
func wake_heap(t: RefCounted, who: String) -> void: for b: Object in all().values(): if b.kind == "clinker" and b.home.distance_to(t.p) < 3.0: cross_kin(b, who); break

# ------------------------------------------------------------------ who is there
const HOMES := {"hopkin_hole": "hopkin", "clinker_heap": "clinker", "filch_hoard": "filch", "luggage_case": "nib"}
func _each_second() -> void:
	var back: Dictionary = W.fact("c:back", {})
	for b: Object in all().values():                             # asleep is who nobody is near to
		if b.act == "die" or any_near(b.p, all_.AWAKE + 4.0): continue
		if b.kind == "skulk":
			if not any_near(b.p, 64.0): all().erase(b.id)
		elif b.kind == "bystander": all().erase(b.id)
		elif b.kind != "attendant": all().erase(b.id); b.act = ""; b.cross = ""; b.goal = null; b.life = minf(b.most, b.life + b.most * 0.3); far.append(b)
	for i in range(far.size() - 1, -1, -1):
		var b: Object = far[i]; var at: Vector3 = b.p; if any_near(at, all_.AWAKE) and all().size() < all_.MOST: far.remove_at(i); if b.nest == 0 or W.get_(b.nest) != null: all()[b.id] = b
	for who: String in game.players:
		var p: Vector3 = game.players[who].p
		for h: Object in W.near(p, 34.0, func(t: Object) -> bool: return HOMES.has(t.def.get("base", t.kind)) or HOMES.has(t.kind.get_slice(":", 0))):
			var kind: String = HOMES[h.kind.get_slice(":", 0)]; var d: Dictionary = D.beast(kind); var most := int(h.def.get("holds", d.get("herd", 1))) if kind == "clinker" else 1 if kind != "nib" else 0
			if kind == "nib": if not game.under(h.p): continue
			if kind == "nib": most = _nibs(h)
			var away_ := 0; for c: Variant in back.get("%d" % h.id, []): if float(c) > W.clock: away_ += 1
			var n := 0; for b: Object in all().values(): if b.nest == h.id and b.act != "die": n += 1
			for b: Object in far: if b.nest == h.id: n += 1
			if n + away_ >= most or all().size() >= all_.MOST: continue
			if kind in ["filch", "nib"] and h.p.distance_to(p) < 6.0 and n == 0 and h.p.distance_to(p) > 0.0 and kind == "filch": continue      # nobody pops up before one's eyes
			var q := h.p as Vector3; if kind != "hopkin": q += dir(randf() * TAU) * (1.9 if kind != "nib" else 0.9); if not can(q): continue
			var b: Object = all_.spawn(kind, game.on_land(q.x, q.z)); b.nest = h.id; b.home = h.p
			if kind == "hopkin": b.p = h.p; act(b, "hide"); b.wait = 4.0 + 25.0 * randf()
			elif kind == "filch": b.mem.next = W.clock + 40.0 + 60.0 * randf()
	_thatchers(float(back.get("herd", 0.0))); _herds(); _packs(); _waves(); _somebody()
func _nibs(h: Object) -> int:
	                                   # so many in each room as ruin.json says, shared among its cases
	var o: Array = D.ruin.get("offset", [400, 0]); var x: float = h.p.x - float(o[0]); var z: float = h.p.z - float(o[1]); var n := clampi(game.players.size(), 1, 4) - 1
	for r: Dictionary in D.ruin.get("rooms", []):
		var q: Array = r.rect; if not r.has("nibs") or x < q[0] or z < q[1] or x > q[0] + q[2] or z > q[1] + q[3]: continue
		return ceili(float(r.nibs[n]) / maxf(1.0, r.has.filter(func(e: Array) -> bool: return e[0] == "luggage_case").size()))
	return 0
func _thatchers(back: float) -> void:
	                           # one herd in the Honeygrass
	if W.clock < back or _born and back <= 0.0: return
	if (all().values() + far).any(func(b: Object) -> bool: return b.kind == "thatcher"): _born = true; return
	if _born and back <= 0.0: return
	var r := RandomNumberGenerator.new(); r.seed = W.seed_ + int(back); var s: Vector3 = game.country.start(); _born = true
	for i in 60:
		var q := s + dir(r.randf() * TAU) * r.randf_range(38.0, 85.0); if game.country.land_at(q.x, q.z) != "honeygrass" or game.country.shore(q.x, q.z) < 9.0 or not W.room(q, 2.5) or any_near(q, 30.0): continue
		herd_at(game.on_land(q.x, q.z)); return
	_born = false
func herd_at(p: Vector3) -> void:
	var d: Dictionary = D.beast("thatcher"); var k := _herd("thatcher", p); herds[k].home = p
	for i in int(d.herd): var b: Object = all_.spawn("thatcher", p + dir(i * 2.4) * (0.5 if i == 0 else 2.2 + i * 0.8)); b.p.y = game.country.height_at(b.p.x, b.p.z); b.herd = k; b.mem.i = i; if i < int(d.get("calves", 1)): b.flags |= C.CALF; b.life *= 0.35; b.most = b.life

# ------------------------------------------------------------------ saved: [kind no, x, z, life, nest, flags]; what follows from the world (Skulks, Bystander, boss) is not
func save() -> Variant: return (all().values() + far).filter(func(b: Object) -> bool: return b.act != "die" and b.kind not in ["skulk", "bystander", "attendant"]).map(func(b: Object) -> Array: return [D.no(b.kind), b.p.x, b.p.z, b.life, b.nest, b.flags & C.CALF])
func load_(x: Variant) -> void:
	if not x is Array: return
	var k := 0; var s := Vector3.ZERO; var n := 0
	for q: Variant in x:
		if not q is Array or q.size() != 6 or D.kind(q[0]) == "": continue
		var b: Object = all_.spawn(D.kind(q[0]), game.on_land(q[1], q[2])); b.most = b.life; b.nest = int(q[4]); b.flags = int(q[5]); if b.flags & C.CALF: b.most *= 0.35
		b.life = minf(q[3], b.most); all().erase(b.id); far.append(b); var h: Object = W.get_(b.nest) if b.nest else null; b.home = h.p if h else b.p
		if b.kind == "thatcher": _born = true; if k == 0: k = _herd("thatcher", b.p)
		if b.kind == "thatcher": b.herd = k; s += b.p; n += 1
		if b.kind == "hopkin" and b.home.distance_to(b.p) < 1.0: b.act = "hide"
	if n: herds[k].at = s / n; herds[k].home = herds[k].at
func took_over() -> void:
	                                       # I am the host from now on: what I see goes on, what nobody was near to stands in the facts
	for b: Object in all().values():
		b.home = b.p
		for k: String in HOMES: if HOMES[k] == b.kind: for h: Object in W.near(b.p, 20.0): if h.kind.get_slice(":", 0) == k and b.nest == 0: b.nest = h.id; b.home = h.p
		if b.kind in ["thatcher", "skulk"]: for q: int in herds: if herds[q].kind == b.kind: b.herd = q
		if b.kind in ["thatcher", "skulk"] and b.herd == 0: b.herd = _herd(b.kind, b.p)
	_born = true; var here: Array = all().values(); var l: Variant = W.fact("beasts"); if l is Array: load_(l.filter(func(q: Variant) -> bool: return q is Array and q.size() == 6 and not any_near(Vector3(q[1], 0, q[2]), 46.0) and not here.any(func(b: Object) -> bool: return q[4] != 0 and b.nest == q[4])))
