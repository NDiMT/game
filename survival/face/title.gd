extends RefCounted
## The beginning: the four of them round a small fire in the real land, at dusk. Touch one and he comes forward: that is who goes below. Beside them: go on, new world, join friends with a code of four letters.
const M := preload("res://core/mesh.gd")
const AT := {"odile": [-1.95, 0.35], "barnaby": [-0.72, 0.95], "tuva": [0.72, 0.95], "lucian": [1.95, 0.35]}      # right, away from us
const YAW := 0.5
var face: Node
var game: Node
var k: RefCounted
var board: Control
var worlds: Array = []
var _figs := {}
var _near := {}
var _fire: Array = []
var _mid := Vector3.ZERO
var _of: Object
var _idle := 3.0
var _more := false
var _sure := ""
var _set_ := false
func sheets(_hud: Control) -> void: board = face.glass(_board)
func all() -> Array: return [board] if _on() else []
func _on() -> bool: return game.state == "title" and face.page in ["title", "join", "wait", "set"]
func enter() -> void:
	worlds = game.keep.list().filter(func(q: Dictionary) -> bool: return not q.over); _more = false; _sure = ""
	if not _set_: _set_ = true; face.p.rest.settle(); if game.args.has("first"): face.open.call_deferred(game.args.first); face.set_deferred("typed", "ABC")      # first=join: for the tools
func view() -> Dictionary:
	var c: Node = game.country; if not c.ready_: return {}
	var p := _mid if _mid != Vector3.ZERO and _of == game.world else _find(); var aside: float = clampf((k.w.x - 560.0) / 300.0, 0.0, 1.0); var r := Vector3(cos(YAW), 0, -sin(YAW)); return {"at": p + Vector3(0, 1.55, 0) + r * lerpf(0.1, -0.12, aside), "yaw": YAW, "pitch": 7.5, "far": lerpf(8.0, 7.0, aside), "clock": game.time.at(1, "dusk") + 46.0}
func _find() -> Vector3:                                        # flat free ground near the beginning
	var s: Vector3 = game.country.start(); var best := INF; var o := s
	for i in 90:
		var a := i * 2.4; var q := s + Vector3(cos(a), 0, sin(a)) * sqrt(i) * 3.2; var h: float = game.country.height_at(q.x, q.z); var bad := 0.0
		for j in 8: var b := j * TAU / 8.0; var w := q + Vector3(cos(b), 0, sin(b)) * 2.6; bad += absf(game.country.height_at(w.x, w.z) - h) * 2.0 + (0.0 if game.country.walk_at(w.x, w.z) else 1.5) + 0.9 * (1.0 - game.country.path_at(w.x, w.z))
		for t: Object in game.world.near(q, 5.0): bad += 0.5 * t.def.tall / maxf(0.5, t.p.distance_to(q)) * (2.0 if (t.p - q).dot(Vector3(sin(YAW), 0, cos(YAW))) > 0.0 else 1.0)
		if h > 0.25 and bad + i * 0.006 < best: best = bad + i * 0.006; o = Vector3(q.x, h, q.z)
	_mid = o; return o
func _stage(on: bool) -> void:
	if on == not _figs.is_empty() and (not on or _of == game.world): return
	for q: RefCounted in _figs.values(): game.people.drop(q)
	for n: Node in _fire: face.pic.drop(n)
	_figs = {}; _fire = []; if not on: _mid = Vector3.ZERO; _of = null; return
	_of = game.world; var c := _find(); _near = {}
	for w: String in AT: if game.data.people.has(w): var f: RefCounted = game.people.make(w); _figs[w] = f; _near[w] = 1.0 if w == face.who else 0.0; f.p = _place(w); f.yaw = _turn(w)
	var land := Transform3D(Basis(Vector3.UP, 0.4), c - Vector3(0, 0.03, 0)); _fire = [face.pic.put(M.get_("face/mesh/b_campfire"), M.one(land), "thing", true)]
	var fl: Dictionary = game.country.Looks.fire_of("campfire") if game.country.Looks.has_method("fire_of") else {}; if fl and fl.get("mesh"): _fire.append(face.pic.put(fl.mesh, M.one(Transform3D(Basis().scaled(Vector3.ONE * float(fl.size)), c + Vector3(0, float(fl.lift), 0))), "thing"))
func _place(w: String) -> Vector3:
	var a: Array = AT[w]; var r := Vector3(cos(YAW), 0, -sin(YAW)); var b := Vector3(-sin(YAW), 0, -cos(YAW)); var n: float = smoothstep(0.0, 1.0, _near.get(w, 0.0)); var p: Vector3 = _mid + r * (a[0] * (1.0 - 0.06 * n)) + b * (a[1] - 0.85 * n); p.y = game.country.height_at(p.x, p.z); return p
func _turn(w: String) -> float: var d := _mid - _place(w); return lerp_angle(atan2(d.x, d.z), YAW, 0.45 + 0.45 * _near.get(w, 0.0))
func tick(dt: float) -> void:
	var on := _on(); _stage(on and game.country.ready_ and game.country.pic != null)
	if not on: if board.visible: board.empty()
	if not on: return
	if _figs:
		game.shine = [[_mid + Vector3(0, 0.55, 0), 7.5 + 0.3 * sin(face.beat * 7.0) + 0.2 * sin(face.beat * 11.3)]]; _idle -= dt
		for w: String in _figs:
			var f: RefCounted = _figs[w]; var was: float = _near[w]; _near[w] = move_toward(was, 1.0 if w == face.who else 0.0, dt * 1.9); var p := _place(w); f.speed = f.p.distance_to(p) / maxf(dt, 0.001) * 0.7 if was != _near[w] else 0.0; f.p = p; f.yaw = lerp_angle(f.yaw, _turn(w), 1.0 - exp(-dt * 6.0)); f.look(face.pic.cam.position if w == face.who else _mid + Vector3(0, 0.5, 0))
		if _idle <= 0.0: _idle = randf_range(3.0, 6.5); var l: Array = _figs.keys().filter(func(w: String) -> bool: return w != face.who); var w: String = l[randi() % l.size()]; _figs[w].act(["feed", "knock", "give"][randi() % 3] if randf() < 0.5 else "cheer", 1.2, _mid + Vector3(0, 0.4, 0))
	board.full(); board.look([face.page, face.who, face.hot, face.pressed, worlds.size(), _more, _sure, k.w, _figs.size(), face.typed, game.state, int(face.beat * 2.0) if face.beat < 3.0 else 0])
func pick(w: String) -> void:
	if w == face.who: return
	face.who = w; game.keep.set_("who", w); game.sound.play("page", null, 0.6); if _figs.has(w): var a: Array = game.people.ACTS; _figs[w].act("show" if a.has("show") else "raise", 1.4, null)
func pressed(_q: Vector2) -> void: pass
func sig() -> Array: return [game.link.status if face.page == "wait" else "", int(game.link.parcel.share("all") * 100) if face.page == "wait" else 0]
func go_on(q: Dictionary) -> void: game.sound.unlock(); if game.go(q.id, q.who): face.who = q.who
func _board(s: Control) -> void:
	if face.page != "title": return
	var l: float = k.safe[0] + 12.0; var r: float = k.w.x - k.safe[2] - 12.0; var t: float = maxf(k.safe[1], 6.0); var low: float = k.w.y - maxf(k.safe[3], 8.0); var lw := clampf(minf(k.w.x * 0.36, k.w.y * 0.78), 230.0, 420.0); var bw := clampf(k.w.x * 0.235, 170.0, 214.0)
	s.pic("logo", Rect2(k.w.x * 0.5 - lw * 0.5 + 8.0, t - 6.0, lw, lw * 448.0 / 1024.0))
	for w: String in _figs:                                     # the living ones can be touched
		var a: Vector2 = face.pic.on_glass(_figs[w].p) / k.u; var b: Vector2 = face.pic.on_glass(_figs[w].p + Vector3(0, 1.85, 0)) / k.u; var h := a.y - b.y; s.spot("who_" + w, Rect2(a.x - h * 0.2, b.y, h * 0.4, h), pick.bind(w))
		if w != face.who: var nm: String = game.data.person(w).name; s.soft(Rect2(a.x - k.wide(nm, 15) / 2, minf(a.y + 9.0, low - 8) - 8, k.wide(nm, 15), 16), Color(0.14, 0.05, 0.12, 0.55))
		if w != face.who: s.say(game.data.person(w).name, Vector2(a.x, minf(a.y + 9.0, low - 8)), 15, {"at": 1, "shade": 1.0, "c": k.CREAM if s.hot("who_" + w) else Color(k.CREAM, 0.9)})
	var p: Dictionary = game.data.person(face.who); var cw := minf(228.0, k.w.x * 0.29); var gl: Array = k.lines(p.good, cw - 46.0, 13); var bl: Array = k.lines(p.bad, cw - 46.0, 13); var ch := 58.0 + (gl.size() + bl.size()) * 15.5 + 14.0; var c := Rect2(l - 4, low - ch, cw, ch); s.panel(c)
	s.say(p.full, c.position + Vector2(16, 21), 19, {"f": "head", "w": cw - 28}); s.say(str(p.trade), c.position + Vector2(16, 40), 13, {"c": k.GOLD, "w": cw - 28}); var y := c.position.y + 54.0
	s.pic("u_plus", Rect2(c.position.x + 13, y + 1, 15, 15), k.GOOD); y += s.para(p.good, Vector2(c.position.x + 34, y), cw - 46, 13) + 5.0; s.pic("u_minus", Rect2(c.position.x + 13, y + 1, 15, 15), k.BAD); s.para(p.bad, Vector2(c.position.x + 34, y), cw - 46, 13, {"c": k.DIM})
	# beside them
	var x := r - bw
	if _more: _list(s, x, bw, t); return
	var n := (1 if worlds else 0) + 2; y = low - n * 56.0 - 52.0
	if worlds: var q: Dictionary = worlds[0]; s.pill("continue", Rect2(x, y, bw, 52), "", go_on.bind(q), {"go": true}); s.say("Go on", Vector2(x + bw / 2, y + 18), 19, {"f": "head", "at": 1, "c": Color("3a1c20"), "shade": 0.0}); s.say("Day %d, %s" % [q.day, game.data.person(q.who).name], Vector2(x + bw / 2, y + 37), 13, {"at": 1, "c": Color("5a2c28"), "shade": 0.0}); y += 56.0
	s.pill("new", Rect2(x, y, bw, 52), "New world", func() -> void: game.sound.unlock(); game.new_world(face.who), {"go": worlds.is_empty(), "f": "head", "size": 19}); y += 56.0; s.pill("joinp", Rect2(x, y, bw, 52), "Join friends", func() -> void: face.open("join"), {"f": "head", "size": 19, "icon": "u_friends" if bw > 190.0 else ""}); y += 56.0
	s.pill("set", Rect2(x + bw - 52, y, 52, 46), "", func() -> void: face.open("set"), {"icon": "u_gear"}); if worlds.size() > 1: s.pill("worlds", Rect2(x, y, bw - 56, 46), "More worlds", func() -> void: _more = true, {"size": 15})
func _list(s: Control, x: float, bw: float, _t: float) -> void:
	x -= 66.0; bw += 66.0; var n := mini(4, worlds.size()); var y: float = k.w.y - maxf(k.safe[3], 8.0) - n * 54.0 - 62.0; s.panel(Rect2(x - 10, y - 12, bw + 14, n * 54.0 + 68.0))
	for i in n:
		var q: Dictionary = worlds[i]; s.pill("world%d" % i, Rect2(x, y, bw - 56, 49), "Day %d, %s" % [q.day, game.data.person(q.who).name], go_on.bind(q), {"go": i == 0}); var id: String = q.id
		s.pill("forget%d" % i, Rect2(x + bw - 53, y, 47, 49), "", (func() -> void: game.keep.forget(id); _sure = ""; enter(); _more = worlds.size() > 1) if _sure == id else (func() -> void: _sure = id), {"icon": "u_x" if _sure != id else "u_warn", "no": _sure == id, "isize": 24.0}); y += 54.0
	s.pill("fewer", Rect2(x, y, bw - 6, 44), "Back", func() -> void: _more = false)
func key(c: Key) -> bool:
	if c == KEY_BACKSPACE: face.typed = face.typed.left(-1)
	elif c == KEY_ENTER: join()
	elif c == KEY_ESCAPE: face.title()
	elif c >= KEY_A and c <= KEY_Z and face.typed.length() < 4: face.typed += char(c)
	return true
func join() -> void:
	if face.typed.length() < 4: return
	game.sound.unlock(); if game.join(face.typed, face.who): face.page = "wait"
	else: face.note = ["There is no line here. Open the game on its page.", 4.0, "failed"]
func draw(s: Control) -> void:                                   # the page of the code
	if face.page == "title": return
	s.flat(Rect2(Vector2.ZERO, k.w), Color(0.05, 0.03, 0.10, 0.35)); var w := minf(476.0, k.w.x - 16.0); var h := minf(344.0, k.w.y - 10.0); var r := Rect2((k.w.x - w) / 2, (k.w.y - h) / 2, w, h); s.panel(r); var c: Vector2 = r.get_center()
	if face.page == "wait":
		var t: float = game.link.parcel.share("all") if game.link.status == "in" else 0.0; s.pic("u_door", Rect2(c.x - 52, c.y - 96 + 3 * sin(face.beat * 5), 104, 104)); s.say("Knocking on %s" % face.typed if game.link.status != "in" else "Carrying the world over", Vector2(c.x, c.y + 32), 19, {"f": "head", "at": 1}); s.bar(Rect2(c.x - 90, c.y + 54, 180, 6), t, k.GOLD)
		s.pill("no", Rect2(c.x - 70, r.end.y - 62, 140, 46), "Back", func() -> void: game.link.close(); game.title({"seed": randi() & 0xffffff}); face.title()); return
	var y := r.position.y + 16.0; for i in 4: var q := Rect2(c.x - 118 + i * 60, y, 54, 54); s.nine("slot_on" if i == face.typed.length() else "slot", q, 12.0); if i < face.typed.length(): s.say(face.typed[i], q.get_center(), 34, {"f": "head", "at": 1})
	s.say("The code of your friend", Vector2(c.x, y + 66), 13, {"at": 1, "c": k.DIM}); y += 78.0; var l: String = game.LETTERS; var b := (w - 32.0) / 8.0; var step := minf(48.0, (r.end.y - y - 62.0) / 3.0)
	for i in l.length(): s.pill("k_" + l[i], Rect2(r.position.x + 16 + (i % 8) * b, y + i / 8 * step, b - 4, step - 4), l[i], func() -> void: if face.typed.length() < 4: face.typed += l[i]; if face.typed.length() == 4: face.sheet.again()
	, {"f": "head", "size": 19, "corner": 13.0})
	s.pill("del", Rect2(r.position.x + 16 + 7 * b, y + 2 * step, b - 4, step - 4), "", func() -> void: face.typed = face.typed.left(-1), {"icon": "u_back", "isize": 24.0, "corner": 13.0})
	s.pill("no", Rect2(r.position.x + 16, r.end.y - 60, 130, 46), "Back", face.title); s.pill("go", Rect2(r.position.x + 152, r.end.y - 60, w - 168, 46), "Go down", join, {"go": true, "off": face.typed.length() < 4, "f": "head", "size": 19})
