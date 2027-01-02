extends Node
## CREATURES: all animals, the thing in the dark and the one who sorts. The host thinks (mind.gd, attendant.gd), everybody shows (moves.gd, body.gd, dark.gd).
##   setup(game)    all: id -> Beast, those that are awake (within 40 m of somebody)    near(p, r) -> [Beast]    foes(p, r) -> those of them that mean somebody here: they open the fight buttons
##   host:  think(dt)   spawn(kind, p) -> Beast   stagger(id, secs)   struck(id, harm, who, dx, dz, shove, edge, how)   heard(who, ask): beast stagger open mark gift ring with
##          noise(p, metres, who)   pause(p, r, secs)   hold(p, r, secs)   wash(p, r, push, shove, harm)   hush(secs, at) nobody attacks and the hand comes to the light at `at`   send(kind, n, from, to, word): a pack that walks to a place; there  game.event("pack_there", word)
##          sleepers(kind, p, n, r)   gather(kind, p, r)   state(from, bytes)   save()   load_(x)   took_over()
##   guests: take(older, newer, f)
##   everybody:  pose(dt)   flinch(id, dx, dz)   asks(p) -> the Attendant whose open arm waits before p, or null   offers(who, p) -> {} or {"b", "verb", "word", "time", "icon"} what hands can do with a beast that lets them: then ask ["with", id, verb]
## A blow: when it lands, think() says  game.bite(who, beast, harm, shove, tell)  to all who are near; HIS machine decides whether it reached him (play/me.gd: reach and arc of data/creatures.json tells[tell])
const Body := preload("res://creatures/body.gd")
const Moves := preload("res://creatures/moves.gd")
const Mind := preload("res://creatures/mind.gd")
const Attendant := preload("res://creatures/attendant.gd")
const Dark := preload("res://creatures/dark.gd")
const M := preload("res://core/mesh.gd")
const Pack := preload("res://net/pack.gd")
const AWAKE := 40.0
const MOST := 60
## b.flags, known to everybody
const DOWN := 1                                                 # has lost its feet (with act "hurt")
const LOW := 2                                                  # stalks
const CALF := 4
const SITS := 8
const BURNS := 16
const CROSS := 32                                               # means somebody
const HELD := 64
class Beast extends RefCounted:
	var id := 0
	var kind := ""
	var p := Vector3.ZERO
	var yaw := 0.0
	var speed := 0.0
	var life := 1.0
	var most := 1.0
	var act := ""                                               # one of ACTS
	var t := 0.0                                                # seconds of it
	var tell := 0                                               # which blow (number in data tells) while it winds up and strikes
	var flags := 0
	var item := ""                                              # what it carries
	var busy := 0                                               # attendant: arms that hold a gift (bits), and arms held out
	var open_arms := 0
	var arm := -1
	var jolt := Vector3.ZERO
	var flash := 0.0
	var soul := {}                                              # what the eyes keep: moves.gd
	# ---- only the host
	var goal: Variant = null
	var home := Vector3.ZERO
	var nest := 0                                               # id of the thing it lives in
	var herd := 0
	var prey := ""
	var wait := 0.0
	var poise := 0.0                                            # shove taken in the last seconds
	var learnt := 1.0
	var stun := 0.0
	var open := 0.0                                             # seconds in which he takes more: somebody stepped out of his blow
	var cross := ""                                             # whom he minds for having been struck
	var marked := 0.0
	var sleep := 0.0
	var held := 0.0
	var slow := 0.0
	var burns := 0.0
	var yawns := 0
	var bold := 0.0                                             # seconds in which it has forgotten what fire is
	var push := Vector3.ZERO
	var stuck := 0.0
	var side := 0.0
	var around := 0.0
	var lit := 0.0
	var mem := {}
## Append only: the number goes over the line
const ACTS := ["", "wind", "bite", "hurt", "die", "eat", "hide", "sleep", "look", "steal", "howl", "gift", "bow", "stuck"]
var game: Node
var all := {}
var _n := 0
var mind: RefCounted
var boss: RefCounted
var dark: RefCounted
var body: RefCounted = Body.new()
var moves: RefCounted = Moves.new()
var _carried := {}                                              # item -> MultiMeshInstance3D
var _carry := {}
var _wet := {}
var _old: PackedByteArray
var _new: PackedByteArray
var _rows := [{}, {}]
func setup(g: Node) -> void:
	game = g; all.clear(); _n = 0; mind = Mind.new(); mind.setup(g, self); boss = Attendant.new(); boss.setup(g, self); _old = PackedByteArray(); _new = PackedByteArray(); _rows = [{}, {}]
	if dark == null: dark = Dark.new()
	dark.setup(g, self); if g.people.pic: body.setup(g.picture)
	if not g.world.changed.is_connected(_changed): g.world.changed.connect(_changed)
func _changed(t: RefCounted, _was: String, how: Dictionary) -> void: if game.state == "play" and game.is_host(): mind.changed(t, _was, how)
## Title: one of each shader stands before the camera while it is covered, then the meshes are read one a frame
func warm(pic: Node) -> Array:
	body.setup(pic); if dark == null: dark = Dark.new()
	return dark.warm(pic, body)
func prepare() -> bool: return true if body.pic == null else body.ready_()

# ------------------------------------------------------------------ asking
func near(p: Vector3, r: float) -> Array: return all.values().filter(func(b: Beast) -> bool: return b.act != "die" and b.p.distance_squared_to(p) < r * r)
func foes(p: Vector3, r: float) -> Array: return near(p, r).filter(func(b: Beast) -> bool: return means(b) and b.act != "sleep")
func means(b: Beast) -> bool: return b.act in ["wind", "bite"] and not (b.kind == "attendant" and b.tell == 0 and b.act == "wind") or b.flags & CROSS != 0
func asks(p: Vector3) -> Object:
	for b: Beast in all.values(): if b.kind == "attendant" and b.act == "wind" and b.tell == 0 and b.open_arms > 0 and b.p.distance_to(p) < 4.4: return b
	return null
func offers(_who: String, p: Vector3) -> Dictionary:
	for b: Beast in all.values():
		var far: float = b.p.distance_to(p)
		if b.kind == "thatcher" and b.act == "sleep" and not b.flags & CALF and far < 2.3 and not _wet.get(b.id, 0.0) > game.world.clock: return {"b": b, "verb": "pluck", "word": "Pull", "time": float(game.data.beast("thatcher").get("pluck", {}).get("time", 1.5)), "icon": "thatch"}
		if b.kind == "hopkin" and b.act == "hide" and far < 1.5: return {"b": b, "verb": "pull", "word": "Pull", "time": 0.7, "icon": "root"}      # it looks like one
	return {}
func name_of(b: Beast) -> String: return game.data.name(b.kind)

# ------------------------------------------------------------------ the host
func spawn(kind: String, p: Vector3) -> Beast: _n += 1; var b := Beast.new(); b.id = _n & 0xffff; b.kind = kind; b.p = p; b.home = p; b.life = float(game.data.beast(kind).get("life", 1)); b.most = maxf(1.0, b.life); b.yaw = randf() * TAU; b.around = 1.0 if randf() < 0.5 else -1.0; all[b.id] = b; return b
func set_act(b: Beast, a: String, tell := -1) -> void: b.act = a; b.t = 0.0; if tell >= 0: b.tell = tell
func stagger(id: int, secs := 0.0) -> void:
	var b: Beast = all.get(id); if b == null or b.act in ["die", "bow"] or b.kind == "bystander": return
	var d: Dictionary = game.data.beast(b.kind); set_act(b, "hurt"); b.poise = 0.0; b.stun = secs if secs > 0.0 else float(d.get("stagger", 1.0)); b.flags |= DOWN; b.open_arms = 0; if b.item != "": mind.drop(b)
	if secs <= 0.0 and d.has("learns"): b.learnt *= float(d.learns)
func shake(b: Beast, shove: float) -> bool:
	b.poise += shove; if b.poise < float(game.data.beast(b.kind).get("poise", 10)) * b.learnt: return false
	stagger(b.id); return true
func struck(id: int, harm: float, who: String, dx: float, dz: float, shove := 0.0, edge := 1.0, how := {}) -> void:
	var b: Beast = all.get(id); if b == null or b.act in ["die", "bow"]: return
	if b.kind == "bystander": mind.touch(b, who); return
	var d: Dictionary = game.data.beast(b.kind); var fam: String = how.get("fam", ""); var oil: String = how.get("oil", ""); var marks: String = how.get("marks", ""); var weak: Dictionary = d.get("weak", {})
	var hide := float(d.get("hide", 0.0)); if b.act == "hide" and b.kind == "clinker": hide = float(d.folds.hide)
	if oil == "brine" and b.kind == "clinker": hide *= 0.4
	var takes := (1.0 - hide * edge) * (1.4 if b.flags & DOWN or b.open > 0.0 else 1.0) * (2.0 if b.act == "sleep" else 1.0) * (1.2 if b.marked > 0.0 else 1.0) * float(weak.get(fam, 1.0)); if oil == "ember_oil": takes *= float(weak.get(oil, 1.0))
	if marks.contains("trap"): takes *= float(weak.get("trap", 1.0))
	if marks.contains("brace"): takes *= float(weak.get("spear_brace", 1.0))
	var from: Vector3 = how.get("from", b.p - Vector3(dx, 0, dz)); var far: bool = fam == "sling" or from.distance_to(b.p) > 4.5
	if far and b.kind == "clinker" and b.act == "hide": takes *= 0.35      # a closed stone is not stoned to death from far away: one has to go there
	if b.kind == "attendant" and not boss.struck(b, who, fam, far, from): return
	b.life -= harm * takes; if game.args.has("info"): print("STRUCK %s %d by %s: %.0f x %.2f, shove %.0f, life left %.0f" % [b.kind, id, who, harm, takes, shove, b.life])
	var flat := Vector3(dx, 0, dz); b.push += flat * (float(how.get("push", 0.3 if shove > 0.0 else 0.0)) * 6.0 / maxf(1.0, b.most / 90.0))
	if oil == "ember_oil": b.burns = maxf(b.burns, 2.0)
	elif oil == "yawn_oil" and b.kind != "attendant": b.yawns += 1; b.slow = minf(0.5, b.yawns * 0.07); if b.yawns >= (10 if b.most > 150.0 else 6): b.yawns = 0; b.sleep = 12.0
	if b.life <= 0.0:
		if b.kind == "attendant": boss.beaten(b)
		else: mind.dies(b, who)
	if b.act in ["die", "bow"]: return
	if b.sleep > 0.0 and b.act == "sleep": b.sleep = 0.0; set_act(b, "")
	if not shake(b, shove) and b.act in ["", "eat", "look", "steal", "howl", "sleep"]: set_act(b, "hurt"); b.stun = 0.28
	mind.hit(b, who, from, far)
func flinch(id: int, dx: float, dz: float) -> void: var b: Beast = all.get(id); if b: b.jolt = Vector3(dx, 0.10, dz) * (0.30 if b.most < 200.0 else 0.10); b.flash = 1.0
func heard(who: String, a: Array) -> bool:
	if a.is_empty() or not a[0] is String or game.state != "play": return false
	var b: Beast = all.get(Pack.whole(a[1], -1)) if a.size() > 1 and (a[1] is int) else null; var pl: Dictionary = game.players.get(who, {})
	match a[0]:
		"beast":
			if a.size() < 7 or b == null or pl.is_empty(): return true
			var from: Vector3 = Vector3(Pack.num(a[9]), 0, Pack.num(a[10])) if a.size() > 10 else Vector3(pl.p); from.y = b.p.y; var n := Vector2(Pack.num(a[3]), Pack.num(a[4])).limit_length(1.0)
			struck(b.id, clampf(Pack.num(a[2]), 0.0, 400.0), who, n.x, n.y, clampf(Pack.num(a[5]), 0.0, 200.0), clampf(Pack.num(a[6], 1.0), 0.0, 1.0), {"fam": Pack.text(a[7]) if a.size() > 7 else "", "oil": Pack.text(a[8]) if a.size() > 8 else "", "from": from, "push": clampf(Pack.num(a[11]), -4.0, 4.0) if a.size() > 11 else 0.3, "marks": Pack.text(a[12], 80) if a.size() > 12 else ""}); return true
		"stagger":
			if b == null: return true
			var secs := clampf(Pack.num(a[5]), 0.0, 5.0) if a.size() > 5 else 0.0
			if secs > 0.0: stagger(b.id, secs)
			else: shake(b, clampf(Pack.num(a[2], 30.0), 0.0, 99.0) if a.size() > 2 else 30.0); b.open = maxf(b.open, 0.8)
			return true
		"open": if b: b.open = float(game.data.arms.get("fight", {}).get("miss_open", 1.0))
		"mark": if b: b.marked = 20.0
		"gift":
			var k: String = Pack.text(a[2]) if a.size() > 2 else ""; if not game.data.has(k) or pl.is_empty(): return true
			if b == null or b.kind != "attendant" or not boss.given(b, who, k): game.host.back(who, [game.pockets_rule.fresh(k, 1, game.world.clock)])
		"ring": boss.rung()
		"with": if b and not pl.is_empty() and b.p.distance_to(pl.p) < 4.0: mind.with_hands(b, who, Pack.text(a[2]))
		_: return false
	return true
func noise(p: Vector3, metres: float, who := "") -> void: mind.noise(p, metres, who); boss.noise(p, metres, who)
func pause(p: Vector3, r: float, secs: float) -> void: for b: Beast in near(p, r): if b.kind != "bystander" and b.act not in ["hide", "sleep", "bow"]: set_act(b, "look"); b.stun = secs; b.mem.pause = secs
func hold(p: Vector3, r: float, secs: float) -> void: for b: Beast in near(p, r): b.held = maxf(b.held, secs)
func wash(p: Vector3, r: float, push: float, shove: float, harm: float) -> void:
	for b: Beast in near(p, r): var d := b.p - p; d.y = 0.0; d = d.normalized() if d.length() > 0.1 else Vector3.RIGHT; struck(b.id, harm, "", d.x, d.z, shove, 0.0, {"push": push, "from": p})
var _hush := 0.0
var _hush_at: Variant = null
func hush(secs: float, at: Variant = null) -> void: _hush = secs; _hush_at = at; for b: Beast in all.values(): if b.act in ["wind", "bite"]: set_act(b, "")
func quiet() -> bool: return _hush > 0.0
func send(kind: String, n: int, from: Vector3, to: Vector3, word := "") -> void: mind.pack(kind, n, from, to, word)
func sleepers(kind: String, p: Vector3, n: int, r: float) -> void:
	for i in n: var a := i * TAU / n + 0.6; var b := spawn(kind, game.on_land(p.x + cos(a) * r, p.z + sin(a) * r)); b.sleep = 90.0; set_act(b, "sleep"); b.herd = mind.a_pack(p); b.yaw = a
func gather(kind: String, p: Vector3, r: float) -> void: mind.gather(kind, p, r)
func think(dt: float) -> void: _hush -= dt; mind.think(dt); boss.think(dt)
func took_over() -> void: mind.took_over()

# ------------------------------------------------------------------ the line: 14 bytes each: id 2, kind, flags, x 2, z 2, yaw, speed, act + tell, seconds, life, what it carries (or its arms)
const ROW := 14
func state(from: Vector3, bytes: int) -> Variant:
	var l: Array = all.values(); var most := clampi((bytes - 8) / ROW, 0, MOST)
	if l.size() > most: l.sort_custom(func(a: Beast, b: Beast) -> bool: return a.p.distance_squared_to(from) < b.p.distance_squared_to(from)); l = l.slice(0, most)
	var o := PackedByteArray(); o.resize(l.size() * ROW); var i := 0
	for b: Beast in l:
		o.encode_u16(i, b.id); o[i + 2] = Body.KINDS.find(b.kind); o[i + 3] = b.flags; o.encode_s16(i + 4, roundi(b.p.x * 50.0)); o.encode_s16(i + 6, roundi(b.p.z * 50.0)); o[i + 8] = roundi(fposmod(b.yaw, TAU) / TAU * 256.0) & 255; o[i + 9] = clampi(roundi(b.speed * 20.0), 0, 255); o[i + 10] = ACTS.find(b.act) | b.tell << 5; o[i + 11] = clampi(roundi(b.t * 20.0), 0, 255); o[i + 12] = clampi(ceili(b.life / b.most * 255.0), 0, 255); o[i + 13] = b.busy | b.open_arms << 4 if b.kind == "attendant" else game.data.no(b.item) if b.item != "" else 0; i += ROW
	return [o]
func _read(x: Variant) -> Dictionary:
	var o := {}; if not x is PackedByteArray or x.size() % ROW != 0: return o
	for i in range(0, x.size(), ROW): if x[i + 2] < Body.KINDS.size(): o[x.decode_u16(i)] = [Body.KINDS[x[i + 2]], x[i + 3], x.decode_s16(i + 4) / 50.0, x.decode_s16(i + 6) / 50.0, x[i + 8] * TAU / 256.0, x[i + 9] / 20.0, x[i + 10], x[i + 11] / 20.0, x[i + 12] / 255.0, x[i + 13]]
	return o
func take(a: Array, b: Array, f: float) -> void:
	var qa: PackedByteArray = a[0] if a and a[0] is PackedByteArray else PackedByteArray(); var qb: PackedByteArray = b[0] if b and b[0] is PackedByteArray else PackedByteArray()
	if qb != _new: _rows[0] = _rows[1] if qa == _new else _read(qa); _rows[1] = _read(qb); _old = qa; _new = qb
	elif qa != _old: _rows[0] = _read(qa); _old = qa
	for i: int in _rows[1]:
		var q: Array = _rows[1][i]; var e: Array = _rows[0].get(i, q); var x: Beast = all.get(i); if x == null or x.kind != q[0]: x = Beast.new(); x.id = i; x.kind = q[0]; x.most = float(game.data.beast(x.kind).get("life", 1)); all[i] = x
		x.p = Vector3(lerpf(e[2], q[2], f), 0, lerpf(e[3], q[3], f)); x.p.y = game.country.height_at(x.p.x, x.p.z); x.yaw = lerp_angle(e[4], q[4], clampf(f, 0.0, 1.0)); x.speed = q[5]; x.flags = q[1]; var was := x.act; x.act = ACTS[mini(q[6] & 31, ACTS.size() - 1)]; x.tell = q[6] >> 5; x.t = lerpf(e[7], q[7], f) if e[6] == q[6] and q[7] >= e[7] and q[7] < 12.7 else q[7]; if q[7] >= 12.7 and was == x.act: x.t = maxf(x.t, 12.7)
		x.life = q[8] * x.most
		if x.kind == "attendant":
			var fresh: int = (q[9] & 15) & ~x.busy; x.busy = q[9] & 15; x.open_arms = q[9] >> 4
			for k in 4: if (fresh >> k) & 1: x.arm = k
		else: x.item = game.data.kind(q[9]) if q[9] else ""
	for i: int in all.keys(): if not _rows[1].has(i): all.erase(i)
func save() -> Variant: return mind.save()
func load_(x: Variant) -> void: mind.load_(x)
func seen(word: String, a: Array) -> Variant:
	if word == "gift" and a.size() == 3: _held_up(Pack.whole(a[0]), Pack.whole(a[1]), Pack.text(a[2]))
	elif word == "plucked" and a.size() == 2: _wet[Pack.whole(a[0])] = Pack.num(a[1])
	return null
var _gifts := {}                                                # beast id -> {arm: item}
func _held_up(id: int, arm: int, k: String) -> void:
	if not _gifts.has(id): _gifts[id] = {}
	_gifts[id][arm] = k

# ------------------------------------------------------------------ the eyes
func _snd(k: String, p: Vector3, v := 1.0) -> void: game.sound.play(k, p, v)
func _voice(b: Beast, was: String) -> void:
	var k := b.kind
	match b.act:
		"wind": _snd(["attendant_ring", "attendant_cut", "attendant_hooks", "attendant_wind"][clampi(b.tell, 0, 3)] if k == "attendant" else ["thatcher_turn", "thatcher_lean"][clampi(b.tell, 0, 1)] if k == "thatcher" else "nib_zip" if k == "nib" else "skulk_wind" if k == "skulk" and b.tell == 0 else "" if k == "skulk" else k + "_wind", b.p)
		"bite": _snd(k + "_bite", b.p)
		"hurt": _snd("hopkin_scream" if k == "hopkin" else k + "_hurt", b.p)
		"die": _snd("bystander_gone" if k == "bystander" else k + "_die", b.p)
		"hide": if k == "clinker" and was != "": _snd("clinker_fold", b.p)
		"steal": _snd("filch_steal", b.p, 0.7)
		"gift": _snd("attendant_ring", b.p, 0.5)
		"howl": var d: Vector3 = b.p - game.me.p; if d.length() < 70.0 and b.mem.get("howls", true): _snd("skulk_howl", game.me.p + d.normalized() * minf(d.length(), 14.0))      # one hears it further than anything
## The bell in its chest: warm and slow while it asks, bright when it stops asking, dark before it stamps. The open arms shine a little too, so that one sees where to put something.
func _bell(b: Beast, halo: PackedFloat32Array) -> void:
	var at := Transform3D(Basis(Vector3.UP, b.yaw), b.p); var k := minf(1.0, b.t / 0.35); var asks_: bool = b.tell == 0; var s := k * (0.55 + 0.45 * sin(b.t * 5.0)) if asks_ else k
	halo.append_array(M.one(Transform3D(Basis.from_scale(Vector3.ONE * (1.9 if asks_ else 2.6)), at * Vector3(0, 2.05, 0.55)), Color(1.0, 0.74, 0.34) if asks_ else Color(1.0, 0.46, 0.30), Color(1, 0.3, 0.9 * s, 0)))
	if asks_: for i in 4: if (b.open_arms >> i) & 1: var d := 1.0 if i < 2 else -1.0; halo.append_array(M.one(Transform3D(Basis.from_scale(Vector3.ONE * 1.3), at * Vector3(d * (0.58 if i % 2 == 0 else 0.25), 1.15, 1.95)), Color(1.0, 0.80, 0.45), Color(1, i * 0.2, 0.75 * k, 0)))
const STEPS := {"thatcher": [0.62, 20.0, 0.8], "attendant": [0.75, 20.0, 1.0], "nib": [0.30, 5.0, 0.3], "skulk": [0.62, 9.0, 0.35], "clinker": [0.17, 7.0, 0.35], "hopkin": [0.8, 9.0, 0.5]}      # metres a step, how far one hears it, how loud
func _steps(b: Beast, _far: float) -> void:
	if not STEPS.has(b.kind): return
	var q: Array = STEPS[b.kind]; var n := int(float(b.soul.get("walk", 0.0)) / float(q[0])); if n == b.soul.get("trod", n) or b.act == "die": b.soul.trod = n; return
	b.soul.trod = n; var l: float = b.p.distance_to(game.me.p); if l < float(q[1]): _snd(b.kind + "_step", b.p, float(q[2]) * (1.0 - 0.6 * l / float(q[1])))
func pose(dt: float) -> void:
	dark.tick(dt); if body.pic == null: return
	body.begin(); _carry.clear(); var eye: Vector3 = game.eye.at; var halo := PackedFloat32Array(); var i := 0
	for b: Beast in all.values():
		i += 1; var was: String = b.soul.get("act", ""); if was != b.act: b.soul.act = b.act; _voice(b, was)
		b.flash = maxf(0.0, b.flash - dt * 7.0); b.jolt = b.jolt.lerp(Vector3.ZERO, minf(1.0, dt * 9.0)); var far := b.p.distance_to(eye); if far > 34.0: continue
		if b.soul.get("say", 0.0) < 0.0: b.soul.say = randf_range(5.0, 14.0); if b.act in ["", "eat", "sleep"]: _snd("thatcher_hum" if b.kind == "thatcher" and b.act == "sleep" else b.kind + "_idle", b.p, 0.6)
		b.soul.say = b.soul.get("say", randf() * 8.0) - dt
		if far > 19.0 and b.soul.has("g") and (Engine.get_process_frames() + i) % 2: b.soul.late = b.soul.get("late", 0.0) + dt
		else: moves.pose(b, dt + b.soul.get("late", 0.0)); b.soul.late = 0.0; b.soul.g = moves.g.duplicate(); b.soul.off = moves.off; b.soul.glow = moves.glow; b.soul.tip = moves.tip
		var yaw := b.yaw; if b.kind == "bystander" and b.act != "die" and not b.flags & SITS: var d: Vector3 = b.p - game.me.p; yaw = lerp_angle(b.soul.get("away", atan2(d.x, d.z)), atan2(d.x, d.z), minf(1.0, dt * 1.8)); b.soul.away = yaw      # always turned away from whoever looks; each sees his own
		var x := Transform3D(Basis(Vector3.UP, yaw), b.p); if b.kind in ["thatcher", "skulk", "clinker"] and b.act != "die": x.basis = _slope(b, x) * x.basis
		if b.flags & CALF: x.basis = x.basis.scaled_local(Vector3.ONE * 0.52)
		x *= b.soul.off; var burn := 1.0 if b.flags & BURNS else 0.0; var tint: Color = Color.WHITE if b.kind != "thatcher" else Color(1.0, 0.93 + 0.07 * sin(b.id * 2.1), 0.94 + 0.06 * sin(b.id * 3.7))
		if body.add(b.kind, x, tint, b.flash + burn * (0.5 + 0.3 * sin(b.t * 40.0)), b.soul.glow, 0.0, b.soul.g):
			if b.kind == "attendant" and b.act == "wind" and b.tell < 3: _bell(b, halo)
			_steps(b, far)
			if b.kind == "nib" and b.act == "wind": halo.append_array(M.one(Transform3D(Basis.from_scale(Vector3.ONE * 1.0), b.p + Vector3.UP * 0.30), Color(1.0, 0.45, 0.35), Color(1, 0.4, 0.8 * minf(1.0, b.t / 0.2), 0)))
			if b.kind == "skulk" and b.act != "die": halo.append_array(M.one(Transform3D(Basis.from_scale(Vector3.ONE * 1.15), b.p + Vector3.UP * 0.62), Color(0.35, 0.95, 0.80), Color(1, b.id, 0.16 + 0.55 * b.soul.glow, 0)))
			if b.item != "": _bring(b.item, x * b.soul.tip)
			if b.kind == "attendant" and b.busy: for a in 4: if (b.busy >> a) & 1: var k: String = _gifts.get(b.id, {}).get(a, ""); if k != "": _bring(k, x * b.soul.g[body.rig("attendant").no["h" + Moves.ARMS[a]]] * Transform3D(Basis(Vector3.RIGHT, PI), body.rig("attendant").at[body.rig("attendant").no["h" + Moves.ARMS[a]]] + Vector3(0, -0.06, 0.2)))
	body.done(); dark.glow(halo); _show_carried()
func _slope(b: Beast, x: Transform3D) -> Basis:
	var l := 0.9 if b.kind == "thatcher" else 0.5; var f := x.basis.z * l; var c: Node = game.country; var a := atan2(c.height_at(b.p.x + f.x, b.p.z + f.z) - c.height_at(b.p.x - f.x, b.p.z - f.z), l * 2.0); a = lerpf(b.soul.get("slope", a), a, 0.15); b.soul.slope = a; return Basis(x.basis.x.normalized(), -a)
func _bring(k: String, x: Transform3D) -> void:
	if not _carry.has(k): _carry[k] = PackedFloat32Array()
	_carry[k].append_array(M.one(x))
func _show_carried() -> void:
	for k: String in _carry:
		if not _carried.has(k): var q: Dictionary = game.country.holds(k)[0]; var n: Node = game.picture.put(q.mesh, PackedFloat32Array(), "thing", true, q.get("coarse")); n.set_meta("size", float(q.get("size", 1.0))); _carried[k] = n
		game.picture.set_buf(_carried[k], _carry[k]); game.picture.show_(_carried[k], true)
	for k: String in _carried: if not _carry.has(k): game.picture.show_(_carried[k], false)
