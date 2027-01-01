extends RefCounted
## Players for the tests of fighting. drive(input, dt) is called before each frame. style: "hammer" walks up and strikes as fast as it goes    "charge" the same with held blows    "look" waits for the blow, steps out or guards after a human 0.25 s, strikes what is open    "stand" does nothing    "guard" holds the guard up and never lets go    "work" holds the big button    "spin" steps all the time and strikes between
var game: Node
var style := "look"
var on := false
var react := 0.25
var guards := false                                             # answers with the guard instead of the step
var _seen := 0.0
var _held := 0.0
var _after := 0.0
var _gate := 0.0
func _init(g: Node, s: String) -> void: game = g; style = s
func foe() -> Object:
	var l: Array = game.creatures.near(game.me.p, 30.0); l.sort_custom(func(a: Object, b: Object) -> bool: return a.p.distance_squared_to(game.me.p) < b.p.distance_squared_to(game.me.p)); return l[0] if l else null
func stick(d: Vector3) -> Vector2: var q := Vector3(d.x, 0, d.z).rotated(Vector3.UP, -game.eye.yaw); return Vector2(q.x, -q.z).limit_length(1.0)
func drive(inp: Node, dt: float) -> void:
	inp.move = Vector2.ZERO; if not on or game.me.dead: inp.clear(); return
	if style == "work":
		if not inp.held("act"): inp.press("act")
		return
	var b := foe(); if b == null: inp.clear(); return
	var me: RefCounted = game.me; var f: RefCounted = me.fight; var d: Vector3 = b.p - me.p; d.y = 0.0; var a: Dictionary = f.arm(); var gap: float = d.length() - f._size(b); var reach: float = a.reach; var far: bool = a.has("shot"); _gate -= dt; _after -= dt
	match style:
		"stand": return
		"guard":
			if not inp.held("guard"): inp.press("guard")
			return
		"hammer", "spin":
			if gap > reach * 0.85: inp.move = stick(d.normalized())
			inp.release("strike"); if gap < reach + 0.3 or far and gap < reach: inp.press("strike"); inp.release("strike")
			if style == "spin" and _gate < 0.0 and f.can_step(): _gate = 0.6; inp.move = stick(d.cross(Vector3.UP).normalized()); inp.press("step"); inp.release("step")
			return
		"charge":
			if gap > reach * 0.85: inp.move = stick(d.normalized())
			if inp.held("strike"): _held += dt; if _held > 0.9 and gap < reach: inp.release("strike"); _held = 0.0
			if not inp.held("strike") and gap < reach + 0.8 and f._b.is_empty(): inp.press("strike"); _held = 0.0
			return
	# look
	var t: Dictionary = me.tell_of(b); var up: float = float(t.get("windup", game.data.beast(b.kind).get("windup", 0.5))) + (0.3 if t.get("id", "") == "leap" else 0.06); var comes: bool = b.act == "wind" or b.act == "bite" and not b.mem.get("landed", false)
	_seen = _seen + dt if comes and d.length() < 6.5 else 0.0
	if far:                                                     # keeps away and shoots
		if comes and _seen > react and _seen > up - 0.2: if _gate < 0.0 and f.can_step(): _gate = 0.6; inp.move = stick((d.cross(Vector3.UP) - d * 0.3).normalized()); inp.press("step"); inp.release("step")
		if comes and d.length() < 6.5: return
		if gap < 4.0 and b.act != "hurt": inp.move = stick(-d.normalized())
		elif gap > reach * 0.8: inp.move = stick(d.normalized())
		elif f._wait <= 0.0 and f._b.is_empty(): inp.press("strike"); inp.release("strike")
		return
	if comes and d.length() < 6.5 and _seen > react and _seen > up - 0.2:
		if guards and f.can_guard():
			if not inp.held("guard"): inp.press("guard")
		elif _gate < 0.0 and f.can_step(): _gate = 0.6; inp.move = stick((d.cross(Vector3.UP) + d * 0.1).normalized()); inp.press("step"); inp.release("step"); _after = 0.35
		return
	if inp.held("guard") and not comes: inp.release("guard")
	if comes and _seen < react or _after > 0.0 and comes: return
	var tired: bool = f.breath < float(a.sta) + 18.0
	if tired or comes: if gap < 3.0: inp.move = stick(-d.normalized())
	if tired or comes: return
	if gap > reach * 0.8: inp.move = stick(d.normalized())
	var opens: bool = b.act in ["hurt", "bite", "sleep", "howl"] or b.open > 0.0 or b.wait > 0.4 or b.mem.get("rest", 0.0) > 0.2
	if gap < reach and opens and f._b.is_empty() and f._wait <= 0.0: inp.press("strike"); inp.release("strike")
