extends "res://game/events/scene.gd"
## A Hollow in chains, on his knees between two stakes. Cut both chains: one who looks at the floor walks with you until the floor ends, one who looks at you wanted just that.
## Or strike him. The first thanks you, the second had something on him.
const Shape := preload("res://dark/events/shape.gd")
const Captive := preload("res://dark/events/captive.gd")
const SIDES := [Vector3(-1.42, 0, 0.0), Vector3(1.42, 0, 0.0)]      # the stakes, his right hand first
const UP := 1.5                                                # s until he stands
const BOUND := 0; const RISES := 1; const GONE := 2; const DEAD := 3
var cut := [false, false]
var how := BOUND
var honest := true
var _t := 0.0
var man: Node3D
var _chains: Array[MultiMeshInstance3D] = []
var _loose := [0.0, 0.0]                                       # 0 hangs from his arm .. 1 lies on the floor
var _tug := 0.0

func radius() -> float: return 2.0
func plan(p: Node, s: Dictionary, r: Dictionary) -> void: super(p, s, r); honest = hash([s.seed, "eyes"]) % 3 != 0
func walls(so: RefCounted) -> void:
	super(so); wall(Vector3.ZERO, 0.42, 1.3, -2)
	for q: Vector3 in SIDES: wall(q, 0.2, 1.9)
func build() -> bool:
	if man: return true
	if play.bare: man = play.bare.figure(); add_child(man); man.setup(3); return true
	man = Captive.new(); man.setup(3, 1.0); add_child(man); man.add_to_group("dark_bodies"); man.stare = 0.0 if honest else 1.0
	for i in 2:
		var st := Shape.body("stake"); st.position = SIDES[i]; st.rotation.y = 0.35 if i == 0 else PI - 0.35; add_child(st)
		for k in 2: var c := Shape.chain(9 if k == 0 else 5); add_child(c); _chains.append(c)
	return true
var _lamp := 0
func enter() -> void: _lamp = lamp(Vector3(0.3, 2.5, 1.15), Color(0.62, 0.80, 1.0), 5.0, 5.0)
func state() -> Array: return [int(cut[0]), int(cut[1]), how]
func hear(s: Array) -> void:
	if s.size() < 3: return
	for i in 2: cut[i] = cut[i] or Pack.whole(s[i]) == 1
	_be(maxi(how, clampi(Pack.whole(s[2]), 0, DEAD)))
func _be(h: int) -> void:
	if h == how: return
	var was := how; how = h; _t = 0.0
	if was == BOUND: solid.remove(-2)
	if how == GONE and man: man.visible = false
	if how == DEAD and man: man.die(); man = null
func tick(dt: float) -> void:
	super(dt); _t += dt
	if how == BOUND: _shots(dt)
	if far(at) < 6.0 and how == BOUND and play.phase == "clear": say("\"Please,\" he says, to the floor" if honest else "\"Please,\" he says, to your throat", "please")
	if play.bare or man == null and how != DEAD: return
	if man and how <= RISES:
		var e: Vector3 = to_local(play.me.p + Vector3.UP * 1.5); man.eye = e; man.cut = cut; man.fear = move_toward(man.fear, 1.0 if far(at) < 2.6 else 0.0, dt * 2.0)
		if honest: man.stare = move_toward(man.stare, 0.0 if how == BOUND else 1.0, dt)
		man.set_state("beg" if how == BOUND else "loose", clampf(_t / UP, 0.0, 1.0)); _tug -= dt
		if _tug < 0.0: _tug = randf_range(1.6, 3.4) * (0.6 if far(at) < 3.0 else 1.0); sound("chain", at + Vector3.UP, -5.0, 1.1)
	for i in 2:
		_loose[i] = move_toward(_loose[i], 1.0 if cut[i] or man == null or how >= GONE else 0.0, dt * 3.2); var u: float = _loose[i] * _loose[i]
		if _loose[i] >= 1.0 and _chains[i * 2].has_meta("lies"): continue
		var g := -1.0 if i == 0 else 1.0; var ring: Vector3 = SIDES[i] + Vector3(-g * 0.22, 1.12, 0.03); var hand := Vector3(g * 0.62, 1.05, 0.12)
		if man: var a: Node3D = man.anchors["cuffr" if i == 0 else "cuffl"]; hand = to_local(a.global_position) if a.is_inside_tree() else hand
		Shape.hang(_chains[i * 2], ring, hand.lerp(SIDES[i] + Vector3(-g * 0.42, 0.03, 0.42), u), 0.10 * (1.0 - u))
		Shape.hang(_chains[i * 2 + 1], ring, SIDES[i] + Vector3(-g * 0.30, 0.02, -0.25), 0.0)
		if _loose[i] >= 1.0: _chains[i * 2].set_meta("lies", true)
func host_tick(_dt: float) -> void:
	if how != RISES or _t < UP: return
	_be(GONE)
	if honest: play.events.befriend(at, rotation.y + PI); play.events.ally.enter("idle"); tell(["free"])
	else: tell(["liar"]); fight([["hollow", at, rotation.y + PI, "armoured", 3.6]]); for m in play.monsters.values(): m.enter("idle"); m.rest = 0.6

func near() -> Dictionary:
	if how != BOUND: return {}
	var i := _side()
	return {"ask": ["cut", i], "words": "Break the last chain" if cut[1 - i] else "Break a chain", "icon": "open"} if i >= 0 else {}
func _side() -> int:                                             # the chain I stand at
	var best := -1; var bd := 1.95
	for i in 2: var d := minf(far(to(SIDES[i] * 0.85 + Vector3(0, 0, 0.6))), far(to(SIDES[i] * 0.85 - Vector3(0, 0, 0.6)))); if not cut[i] and d < bd: bd = d; best = i
	return best
func asked(_from: String, a: Array) -> void:
	if how != BOUND: return
	match Pack.text(Pack.at(a, 0), 8):
		"cut":
			var i := clampi(Pack.whole(Pack.at(a, 1)), 0, 1)
			if cut[i]: return
			cut[i] = true; tell(["cut", i]); if cut[1 - i]: _be(RISES)
		"end": _be(DEAD); tell(["end"])
func deed(_from: String, a: Array) -> void:
	match Pack.text(Pack.at(a, 0), 8):
		"cut":
			var i := clampi(Pack.whole(Pack.at(a, 1)), 0, 1); sound("clang", to(SIDES[i]) + Vector3.UP, 0.0, 1.2); sound("chain", to(SIDES[i])); play.feel.emit("smash", 0.5); play.fx.burst(to(SIDES[i] * 0.8) + Vector3.UP * 1.1, 8)
			if cut[0] and cut[1] or cut[1 - i]: sound("hollow_groan", at)
			else: say("He holds his own wrist" if honest else "The free hand reaches for your throat", "one")
		"free": say("\"Until the stairs,\" he says"); sound("rattle", at); play.feel.emit("card", 1.0)
		"liar": say("Somebody had chained him for a reason"); sound("hollow_groan", at, 4.0, 0.8)
		"end":
			sound("hollow_die", at); sound("hit", at); play.fx.burst(at + Vector3.UP * 0.8, 14); play.feel.emit("kill", 1.0)
			if honest: say("He thanks you. That makes it worse"); gold(8, at + Vector3.UP * 0.6)
			else: say("He had stopped smiling just in time"); gold(10, at + Vector3.UP * 0.6); owe("item", 1.0)
func blow(eye: Vector3, flat: Vector3, w: Dictionary) -> void:
	if how != BOUND: return
	var d := Vector3(at.x - eye.x, 0, at.z - eye.z)
	if d.length() < w.reach + 0.3 and (w.arc >= 180.0 or d.length() < 0.7 or rad_to_deg(d.angle_to(flat)) < w.arc * 0.7): ask(["end"])
func _shots(dt: float) -> void:                                 # my arrows count as blows
	for s: Dictionary in play.shots.list:
		if s.get("foe", false) or s.get("show", false): continue
		var q: Vector3 = Geometry3D.get_closest_point_to_segment(at + Vector3.UP * 0.8, s.p, s.p + s.v * dt * 1.5)
		if Vector2(q.x - at.x, q.z - at.z).length() < 0.62 and q.y - at.y < 1.7 and q.y > at.y: ask(["end"]); return

func bot(b: RefCounted, input: Node, dt: float) -> bool:
	if how != BOUND or b._door_t > 18.0: return how == RISES
	if not honest and hash([spec.seed, "bot"]) % 3 != 0:                   # he has seen the eyes
		if far(at) > 1.7: b._walk(input, at, 1.6, dt)
		elif b._aim(input, at + Vector3.UP * 0.8, dt) < 0.2: input.press("attack"); input.release("attack")
		return true
	var i := 0 if not cut[0] else 1
	if go(b, input, to(SIDES[i] * 0.85 + Vector3(0, 0, 0.6)), dt) and b.rng.randf() < 0.12: b._tap(input, "use")
	return true
