extends "res://dark/ui/page.gd"
## The page of the stars is the sky itself. open(world) lifts the eye off the ground until there is nothing but sky; eight engraved figures, nine stars in each. Drag to look, tap a star: who it was, what it does, one button.
##   open(world, true) is the first time (scene "look_up"): it does not close before a star has been lit; `chosen` says which. Closes itself; world.reading is "sky" as long as it is there.
signal chosen(id: String)
signal gone
const Night := preload("res://dark/sky/sky.gd")
const Files := preload("res://core/files.gd")
const Rules := preload("res://rules/stars.gd")
const Kit_ := preload("res://dark/ui/kit.gd")
const UP := 26.0                                                # metres the eye rises over the ground
const FAR := 58.0                                               # degrees from the upper to the lower edge: all of a quarter of the sky
const NEAR := 33.0                                              # one figure
const SKILL := {"blade": "Blade", "shield": "Shield", "bow": "Bow", "fire": "Fire", "frost": "Frost", "light": "Light", "shadow": "Shadow", "craft": "Craft"}
static var one: Control
static var _cuts := {}                                          # id -> [[mesh, middle x, middle y]]
var world: Node
var lesson := false
var asked := false                                              # the lesson: now he may choose
var sel := ""
var yaw := 0.0
var pitch := 0.6
var roll := 0.0
var _fov := FAR
var _to := {}                                                   # where the eye goes by itself {yaw, pitch, fov}
var _run := Vector2.ZERO                                        # what is left of a pull, radians a second
var _pull := {}                                                 # finger -> [where it began, how far it went]
var _was := {}
var _up := 0.0                                                  # 0 on the ground .. 1 nothing but sky
var _down_ := false                                             # on the way back
var _show := {}                                                 # figure -> 0..1 how much of it is engraved
var _warm := {}
var _by := {}
var _who := {}
var _thread := -1.0                                             # s since a star was lit
var _lit_ := ""
var _flat := false                                              # no open sky here: a dome of our own
var _dome: MeshInstance3D
var _bare: Node3D                                               # the bare sky behind the windows of this house, it would be drawn over ours
var _m: ShaderMaterial
var art_: Control
var _x: Transform3D
var _f := 1.0
var _mid := Vector2.ZERO
var _open := 0.0
var _hint := 1.0

static func open(world_: Node, lesson_ := false) -> Control:
	if is_instance_valid(one): return one
	one = load("res://rpg/ui/sky.gd").new(); one.world = world_; one.lesson = lesson_; world_.look.hud.add_child(one); world_.look.hud.move_child(one, 0); one._begin(); return one
func _begin() -> void:
	start(world.look); world.reading = "sky"; world.input.clear(); texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	art_ = Control.new(); art_.show_behind_parent = true; art_.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); art_.mouse_filter = Control.MOUSE_FILTER_IGNORE; art_.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR; add_child(art_); art_.draw.connect(_figures)
	for s: Dictionary in Rules.all(): _by[s.id] = s
	for c: Dictionary in Files.json("story/stars.json").constellations:
		for s: Dictionary in c.stars: _who["%s%d" % [c.id, int(s.n)]] = s
	for c: String in Night.AT: _show[c] = 0.0; _warm[c] = _share(c)
	_was = {"fov": look.fov, "pos": look.cam.global_position}; yaw = world.me.yaw; pitch = clampf(world.me.pitch, 0.1, 1.2); _fov = look.fov
	_m = Night.material(world.view._d) if world.view.get("_d") else null; _flat = _m == null or str(world.room.get("sky", "")) != "moon"
	if _flat:
		_bare = world.view._d.get_node_or_null("Sky") if world.view.get("_d") else null
		_dome = MeshInstance3D.new(); var b := SphereMesh.new(); b.radius = 60; b.height = 120; b.radial_segments = 24; b.rings = 12; _dome.mesh = b; _dome.custom_aabb = AABB(Vector3.ONE * -500, Vector3.ONE * 1000); _m = preload("res://dark/look.gd").shader("heaven").duplicate(); _dome.material_override = _m
		look.world.add_child(_dome); Night.paint(_m, false); _m.set_shader_parameter("hour", Night.HOURS.night); _dome.visible = false
	Night.lit(world.rules); _cut_all()
	if not lesson: _still(true)
	var first := _first(); var a: Vector2 = Night.AT[first]; _to = {"yaw": -deg_to_rad(a.x), "pitch": deg_to_rad(a.y - 4.0), "fov": FAR}
	_voice("choir", -8.0)
func _still(yes: bool) -> void: var top := look.get_parent(); if top.has_method("hold"): top.hold(yes)
func _voice(n: String, db := 0.0) -> void: var s: Variant = look.get_parent().get("sound"); if s: s.say(n, null, db)
func _share(c: String) -> float: return Rules.of(c).filter(func(s: Dictionary) -> bool: return world.rules.lit.has(s.id)).size() / 9.0
## The figure he looks at first: one with a star that can be lit now, his best skill before the others
func _first() -> String:
	var best := "blade"; var most := -1.0
	for s: Dictionary in Rules.all():
		var q: float = world.rules.skill(s.constellation) + (100.0 if world.rules.why_not(s.id) == "" else 0.0); if q > most: most = q; best = s.constellation
	return best
func lesson_over() -> void: lesson = false; asked = true; _still(true)      # no star to give: he may look and go
func close() -> void:
	if _down_: return
	_down_ = true; sel = ""; _run = Vector2.ZERO; _to = {"yaw": world.me.yaw, "pitch": world.me.pitch, "fov": _was.fov}
func _end() -> void:
	world.reading = ""; look.fov = _was.fov; world.input.clear(); world._use_again = world.now() + 400
	if not lesson: _still(false)
	if _dome: _dome.queue_free()
	else: _m.set_shader_parameter("page", 0.0)
	if is_instance_valid(_bare): _bare.visible = true
	_hands(true)
	one = null; gone.emit(); queue_free()
func _exit_tree() -> void: if one == self: one = null

# ------------------------------------------------------------------ the engraved figures, once made and then only moved
static var _raw := {}
static func jobs() -> Array:                                       # places/graveyard.gd has them done while the place is made: in one piece it would stop the picture just when he looks up
	var o: Array = [_glows]
	for id: String in Night.AT: o.append(_cut.bind(id))
	return o
static func _cut_all() -> void:
	_glows()
	for id: String in Night.AT: _cut(id)
static func _cut(id: String) -> void:
	if _cuts.has(id): return
	if _raw.is_empty(): _raw = Files.json("dark/sky/figures.json")
	var all := _raw
	var tiles := {}
	for st: Array in all[id]:
		var w: float = st[0]; var wide := 0.0085 + 0.010 * maxf(0.0, w - 0.5); var c := Color(1, 1, 1, 0.32 + 0.68 * w)
		for i in range(1, st.size() - 3, 2):
			var a := Vector2(st[i], st[i + 1]); var b := Vector2(st[i + 2], st[i + 3]); var m := (a + b) * 0.5; var k := Vector2i(floori((m.x + 1.35) / 0.54), floori((m.y + 1.35) / 0.54)); if not tiles.has(k): tiles[k] = [PackedVector2Array(), PackedVector2Array(), PackedColorArray()]
			var n := (b - a).normalized().orthogonal() * wide; var t: Array = tiles[k]; var p := [a + n, b + n, b - n, a + n, b - n, a - n]
			for j in 6: t[0].append(p[j]); t[1].append(Vector2(0.5, 0.0 if j in [0, 1, 3] else 1.0)); t[2].append(c)
	var o := []
	for k: Vector2i in tiles:
		var r := []; r.resize(Mesh.ARRAY_MAX); r[Mesh.ARRAY_VERTEX] = tiles[k][0]; r[Mesh.ARRAY_TEX_UV] = tiles[k][1]; r[Mesh.ARRAY_COLOR] = tiles[k][2]; var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, r)
		o.append([am, k.x * 0.54 - 1.08, k.y * 0.54 - 1.08])
	_cuts[id] = o
static func _glows() -> void:
	if _soft: return
	var g := Image.create_empty(4, 16, false, Image.FORMAT_RGBA8)
	for y in 16: for x in 4: g.set_pixel(x, y, Color(1, 1, 1, smoothstep(0.0, 0.62, 1.0 - absf(y - 7.5) / 7.5)))
	_soft = ImageTexture.create_from_image(g)
	var h := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64: for x in 64: var d := clampf(1.0 - Vector2(x - 31.5, y - 31.5).length() / 31.5, 0.0, 1.0); h.set_pixel(x, y, Color(1, 1, 1, d * d * (0.55 + 0.45 * d)))
	_halo = ImageTexture.create_from_image(h)
static var _soft: Texture2D
static var _halo: Texture2D
func _glow(m: Vector2, r: float, c: Color) -> void: draw_texture_rect(_halo, Rect2(m - Vector2(r, r), Vector2(r, r) * 2.0), false, c)
func _see(r: Vector3) -> Vector3: var q := _x.basis.inverse() * r; return Vector3(_mid.x + q.x / -q.z * _f, _mid.y - q.y / -q.z * _f, -q.z) if q.z < -0.05 else Vector3(-9999, -9999, 0)      # where a direction stands on the glass
func _figures() -> void:
	if _up < 0.3: return
	var inv := _x.basis.inverse(); var k := tan(deg_to_rad(Night.WIDE)); var veil := smoothstep(0.3, 1.0, _up); var px := float(Kit_.sharp)
	for id: String in _cuts:
		var sh: float = _show[id]; if sh <= 0.0: continue
		var c: Vector2 = Night.AT[id]; var f := Night.dir(c.x, c.y); var rt := f.cross(Vector3.UP).normalized(); var up := rt.cross(f); var a := inv * f; var b := inv * rt * k; var d := inv * up * k
		if a.z > -0.35: continue
		var chose: bool = sel != "" and _by[sel].constellation == id; var gold: float = _warm[id]
		var col := Color(0.52, 0.68, 1.0).lerp(Color(1.0, 0.78, 0.42), clampf(gold * 1.6, 0.0, 0.85)); var al := veil * (0.62 if chose else 0.40 if sel == "" else 0.16) * (1.0 + 0.5 * gold)
		if _lit_ != "" and _by[_lit_].constellation == id and _thread >= 0.0: var fl := maxf(0.0, 1.0 - _thread / 2.6); col = col.lerp(Color(1.2, 0.92, 0.55), fl); al = minf(1.0, al + fl * 0.5)
		for t: Array in _cuts[id]:
			var q: Vector3 = a + b * t[1] + d * t[2]; if q.z > -0.2: continue
			var in_ := clampf(sh * 2.4 - Vector2(t[1], t[2] + 1.0).length() * 0.6, 0.0, 1.0); if in_ <= 0.0: continue      # cut from below to above
			var z := -q.z; var at_ := Vector2(q.x / z, -q.y / z) * _f; var ex := Vector2(b.x * z + q.x * b.z, -(b.y * z + q.y * b.z)) * _f / (z * z); var ey := Vector2(d.x * z + q.x * d.z, -(d.y * z + q.y * d.z)) * _f / (z * z)
			art_.draw_mesh(t[0], _soft, Transform2D(ex, ey, _mid + at_ - ex * t[1] - ey * t[2]), Color(col, al * in_))
	# which star hangs on which
	for p: Array in Night.pairs():
		var id: String = p[1].constellation; var sh: float = clampf(_show[id] * 3.0 - 0.15 * int(p[1].order), 0.0, 1.0); if sh <= 0.0: continue
		var a := _see(Night.at(p[0])); var b := _see(Night.at(p[1])); if a.z <= 0.0 or b.z <= 0.0: continue
		var on: bool = world.rules.lit.has(p[0].id) and world.rules.lit.has(p[1].id); var from := Vector2(a.x, a.y); var to := from.lerp(Vector2(b.x, b.y), sh); var chose: bool = sel != "" and _by[sel].constellation == id
		var gap := (to - from).normalized() * minf(u(7), from.distance_to(to) * 0.3); if (to - from).dot(to - gap - from - gap) <= 0.0: continue
		if on: art_.draw_line(from + gap, to - gap, Color(1.0, 0.76, 0.36, 0.28 * veil), 4.0, true)
		art_.draw_line(from + gap, to - gap, Color(1.0, 0.82, 0.48, 0.95 * veil) if on else Color(0.66, 0.80, 1.0, veil * (0.55 if chose else 0.34)), 1.4 if on else 1.0 / px * 1.5, true)

# ------------------------------------------------------------------ the eye
func _process(dt: float) -> void:
	super(dt); if world == null or not is_instance_valid(world): return
	dt = minf(dt, 0.05); _open += dt; art_.queue_redraw()
	if _down_: _up = maxf(0.0, _up - dt / 1.5)
	else: _up = minf(1.0, _up + dt / (2.6 if lesson else 1.5))
	if _down_ and _up <= 0.0: _end(); return
	if _to:
		var k := 1.0 - exp(-dt * (2.0 if _open < 3.0 and lesson else 4.2)); yaw = lerp_angle(yaw, _to.yaw, k); pitch = lerpf(pitch, _to.pitch, k); _fov = lerpf(_fov, _to.fov, k); roll = lerp_angle(roll, _to.get("roll", 0.0), k)
		if not _down_ and absf(angle_difference(yaw, _to.yaw)) + absf(pitch - _to.pitch) < 0.003 and absf(_fov - _to.fov) < 0.1 and sel == "": _to = {}
	else: yaw += _run.x * dt; pitch += _run.y * dt; _run *= exp(-dt * 3.2); roll *= exp(-dt * 1.5)
	if not _down_: pitch = clampf(pitch, deg_to_rad(8.0), deg_to_rad(82.0))
	var e := smoothstep(0.0, 1.0, _up); var foot: Vector3 = world.me.eye()
	if _bare: _bare.visible = _up <= 0.5
	_hands(_up < 0.12)
	if _flat: _dome.visible = _up > 0.5; look.fade = maxf(look.fade, 1.0 - absf(_up - 0.5) * 2.6); look.cam.global_position = foot + Vector3(0, 0.0 if _up <= 0.5 else 400.0, 0); _dome.global_position = foot + Vector3(0, 400, 0)
	else: look.cam.global_position = foot + Vector3(0, UP * e, 0)
	_m.set_shader_parameter("page", e if not _flat else 1.0); look.cam.rotation = Vector3(pitch, yaw, roll); look.fov = _fov; look.cam.fov = _fov; _x = look.cam.global_transform; var a := Kit.art(look); _mid = a * 0.5; _f = a.y * 0.5 / tan(deg_to_rad(_fov) * 0.5)
	# the figures come one after the other, from the one he looks at
	var from: Vector2 = Night.AT[_first_]; if _first_ == "blade" and _open < 0.2: _first_ = _first(); from = Night.AT[_first_]
	for id: String in _show:
		var far := absf(wrapf(Night.AT[id].x - from.x, -180.0, 180.0)) / 180.0; if _open > (1.6 if lesson else 0.7) + far * (3.4 if lesson else 0.8): _show[id] = minf(1.0, _show[id] + dt / (2.4 if lesson else 1.0))
		_warm[id] = move_toward(_warm[id], _share(id), dt * 0.3)
	if _thread >= 0.0:
		_thread += dt
		if _thread > (3.4 if lesson else 2.4): _thread = -1.0; _lit_ = ""
	_hint = move_toward(_hint, 0.0 if sel != "" or _open > 14.0 else 1.0, dt * 2.0)
var _first_ := "blade"

# ------------------------------------------------------------------ fingers
func _talks() -> bool: return world.scene != null and world.scene.line != "" or world.talk != null
func _find(p: Vector2) -> Array:
	var best := []; var near := float(u(36))
	for s: Array in _spots:
		if not str(s[0]).begins_with("star:"):
			if s[1].grow(3).has_point(p): return s
			continue
		var d: float = s[1].get_center().distance_to(p); if d < near: near = d; best = s
	return best
func _heard(e: InputEvent) -> void:
	if world == null or _down_ or _up < 0.7 or _talks(): return
	if e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		var f: int = e.index if e is InputEventScreenTouch else -1
		if e.pressed: _pull[f] = [e.position, 0.0]; _run = Vector2.ZERO
		else: _pull.erase(f)
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: _zoom(0.88 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.14)
	elif e is InputEventScreenDrag or e is InputEventMouseMotion and _pull.has(-1):
		var f: int = e.index if e is InputEventScreenDrag else -1
		if _pull.has(f):
			if _pull.size() > 1: _zoom(1.0 - e.relative.dot((e.position - _other(f)).normalized()) / (look.uipx * 260.0)); _down.clear(); return
			_pull[f][1] += e.relative.length() / look.uipx
			if _pull[f][1] > u(9): _down.clear(); _to = {}; var by: Vector2 = e.relative / look.uipx / _f; var side := by.x / maxf(0.35, cos(pitch)); yaw += side; pitch += by.y; var v := Vector2(side, by.y) / maxf(0.008, get_process_delta_time()); _run = _run.lerp(v.limit_length(4.0), 0.4)
			return
	super(e)
func _other(f: int) -> Vector2:
	for k: int in _pull: if k != f: return _pull[k][0]
	return Vector2.ZERO
func _zoom(k: float) -> void: _to = {}; _fov = clampf(_fov * k, 26.0, 66.0)
func missed(_p: Vector2) -> void: pass
func go(d: Vector2) -> void: super(d); if at.begins_with("star:"): pick(at.trim_prefix("star:"))
func hit() -> void:
	if at.begins_with("star:") and sel != "" and world.rules.why_not(sel) == "": light(); return
	super()
func back() -> void:
	if sel != "": unpick()
	elif not lesson: close()
func unpick() -> void: sel = ""; at = ""; _to = {"yaw": yaw, "pitch": pitch, "fov": FAR}
func pick(id: String) -> void:
	if lesson and not asked: return
	if sel != id: _voice("spark", -10.0)
	sel = id; at = "star:" + id if at != "" else ""; var a: Vector2 = Night.AT[_by[id].constellation]; var r := Night.at(_by[id]).lerp(Night.dir(a.x, a.y), 0.55).normalized()
	var s := Kit.art(look); var f := s.y * 0.5 / tan(deg_to_rad(NEAR) * 0.5); var rt := r.cross(Vector3.UP).normalized()      # it stands left and upright, the words right
	var e := (Basis(rt, rt.cross(r), -r) * Basis(Vector3.UP, -atan(s.x * 0.20 / f))).get_euler(); _to = {"yaw": e.y, "pitch": e.x, "roll": e.z, "fov": NEAR}
func light() -> void:
	if not world.rules.light(sel): return
	_lit_ = sel; _thread = 0.0; Night.lit(world.rules); look.flash = 0.0; _voice("choir", 0.0); _voice("agnes", -10.0); chosen.emit(sel)

# ------------------------------------------------------------------ what one sees
func _draw() -> void:
	first(); var veil := smoothstep(0.55, 1.0, _up) if not _down_ else smoothstep(0.7, 1.0, _up); if veil <= 0.0: last(); return
	var s := Kit.safe(look); var a := Kit.art(look); var may := not _talks() and _up >= 1.0 and not _down_; var r: RefCounted = world.rules
	for st: Dictionary in Rules.all(): _star(st, veil, may, r)
	for id: String in Night.AT:                                       # the names stand under their figures
		if _show[id] < 0.6 or sel != "" or _by.is_empty(): continue
		var c: Vector2 = Night.AT[id]; var p := _see(Night.figure(id, 0.0, -1.30)); if p.z <= 0.0 or p.x < -60 or p.x > a.x + 60 or p.y > a.y + 40 or p.y < -20: continue
		var k: float = (_show[id] - 0.6) * 2.5 * veil; var con: Dictionary = Rules.book().constellations.filter(func(q: Dictionary) -> bool: return q.id == id)[0]
		Kit.text(self, con.name, Vector2(p.x, p.y + Kit.high("caps")), Color(1, 1, 1, k), "caps", 1); Kit.text(self, con.say, Vector2(p.x, p.y + Kit.high("caps") + Kit.line("serif")), Color(Kit.DIM, k * 0.9), "aside", 1)
	if _thread >= 0.0: _run_down(a)
	if sel != "" and _thread < 0.0 or sel != "" and not lesson: _panel(s, a, veil, r, may)
	if may:
		if not lesson: button("back", Rect2(s.position + Vector2(u(4), u(2)), Vector2(u(92), u(40))), "Back", back)
		_top(s, a, r, veil)
	last()
func _star(st: Dictionary, veil: float, may: bool, r: RefCounted) -> void:
	var sh: float = clampf(_show[st.constellation] * 2.0 - 0.1 * int(st.order), 0.0, 1.0); if sh <= 0.0: return
	var p := _see(Night.at(st)); if p.z <= 0.0 or p.x < -20 or p.y < -20 or p.x > Kit.art(look).x + 20 or p.y > Kit.art(look).y + 20: return
	var m := Vector2(p.x, p.y); var on: bool = r.lit.has(st.id); var can: bool = r.why_not(st.id) == ""; var k := veil * sh; if sel != "" and _by[sel].constellation != st.constellation: k *= 0.4
	var big := u(2.6) * (1.25 if _fov < 45.0 else 1.0); var beat := 0.5 + 0.5 * sin(_t * 3.2 + int(st.order))
	if on: _glow(m, big * 7.0, Color(1.0, 0.62, 0.22, 0.55 * k)); _glow(m, big * 2.6, Color(1.0, 0.90, 0.62, k)); _rays(m, big * 3.6, Color(1.0, 0.86, 0.55, 0.9 * k))
	elif can: _glow(m, big * (6.0 + 2.0 * beat), Color(0.55, 0.78, 1.0, (0.35 + 0.35 * beat) * k)); _glow(m, big * 2.2, Color(0.95, 0.98, 1.0, k)); _rays(m, big * (2.6 + 1.4 * beat), Color(0.85, 0.94, 1.0, 0.9 * k))
	else: _glow(m, big * 1.7, Color(0.62, 0.74, 0.98, 0.75 * k))
	if sel == st.id:
		var q := u(15) + beat * 1.5
		for i in 4: var w := i * PI * 0.5 + _t * 0.25; draw_arc(m, q, w + 0.18, w + PI * 0.5 - 0.18, 14, Color(Kit.BRASS, 0.95 * k), 1.2, true)
	if may and not (lesson and not asked): spot("star:" + st.id, Rect2(m - Vector2.ONE * u(12), Vector2.ONE * u(24)), func() -> void: pick(st.id))
func _rays(m: Vector2, l: float, c: Color) -> void:
	for d: Vector2 in [Vector2.RIGHT, Vector2.DOWN]: var n := d.orthogonal() * maxf(0.6, l * 0.09); draw_colored_polygon(PackedVector2Array([m - d * l, m + n, m + d * l, m - n]), c)
func _top(s: Rect2, a: Vector2, r: RefCounted, veil: float) -> void:
	var n := int(r.stars); if n > 0 and _thread < 0.0:
		var t := "One star is yours to light" if n == 1 else "%d stars are yours to light" % n; var w := Kit.wide(t, "caps"); var y := s.position.y + u(24); var x := s.end.x - w - u(8); Kit.stroke(self, Rect2(x - u(26), y - u(17), w + u(40), u(25)), 0.45); _rays(Vector2(x - u(13), y - Kit.high("caps") * 0.34), u(6), Color(1, 0.86, 0.55, veil)); Kit.text(self, t, Vector2(x, y), Color(1, 1, 1, veil), "caps")
	if sel == "" and _hint > 0.0 and _thread < 0.0 and (asked or not lesson):
		var t := "Choose a star" if lesson else "Drag to look \u00b7 tap a star"; Kit.text(self, t, Vector2(a.x * 0.5, s.end.y - u(12)), Color(Kit.BONE, _hint * veil * (0.75 + 0.25 * sin(_t * 3.0))), "aside", 1)
func _why(st: Dictionary, r: RefCounted) -> String:
	match r.why_not(st.id):
		"full": return "It burns for you."
		"far": return "First light %s." % " or ".join(PackedStringArray(st.needs.map(func(n: String) -> String: return _by[n].name)))
		"skill": return "%s %d of %d. It grows with use." % [SKILL[st.constellation], r.skill(st.constellation), Rules.need(st, Rules.rank(r.lit, st.id))]
		"points": return "You have no star to give yet."
	return ""
func _panel(s: Rect2, a: Vector2, veil: float, r: RefCounted, may: bool) -> void:
	var st: Dictionary = _by[sel]; var w := float(mini(u(330), int(a.x * 0.44))); var x := s.end.x - w - u(6); Kit.shade(self, Rect2(x - u(90), 0, a.x - x + u(90), a.y), 0.0, 0.72, true)
	var who: Dictionary = _who.get("%s%d" % [st.constellation, int(st.order)], {}); var sl := Kit.line("say"); var l1 := Kit.lines(str(who.get("line", "")), w, "aside"); var l2 := Kit.lines(st.words, w, "say"); var why := _why(st, r); var can := why == ""
	var h := Kit.line("head") + Kit.line("caps") + u(6) + l1.size() * Kit.line("aside") + u(20) + l2.size() * sl + u(16) + u(46); var y := maxf(s.position.y + u(40), (a.y - h) * 0.5); var c := Color(1, 1, 1, veil)
	y += Kit.high("head"); Kit.text(self, st.name, Vector2(x, y), c, "head"); y += Kit.line("caps") + u(2); Kit.text(self, str(who.get("name", "")), Vector2(x, y), Color(Kit.DIM, veil), "serif"); y += u(8)
	for t in l1: y += Kit.line("aside"); Kit.text(self, t, Vector2(x, y), Color(Kit.COLD, veil), "aside")
	y += u(12); Kit.hair(self, x, y, w * 0.8, Color(Kit.GOLD, 0.6 * veil)); y += u(4)
	for t in l2: y += sl; Kit.text(self, t, Vector2(x, y), Color(Kit.BONE, veil), "say")
	y += u(16)
	if can:
		if may: button("light", Rect2(x, y, u(170), u(44)), "Light it", light, "", true)
	else: Kit.text(self, why, Vector2(x, y + Kit.high("serif")), Color(Kit.BRASS if why.begins_with("It burns") else Kit.DIM, veil), "serif")
	if why.begins_with("It burns") and st.get("sleeps", false) and may: var z: bool = st.id in r.asleep; button("rest", Rect2(x, y + u(26), u(170), u(38)), "Wake it" if z else "Let it sleep", func() -> void: r.rest_star(st.id))
## A thread of light runs from the star down to his hand and goes out in it
func _run_down(a: Vector2) -> void:
	var p := _see(Night.at(_by[_lit_])); var from := Vector2(p.x, p.y) if p.z > 0.0 else Vector2(a.x * 0.5, 0.0); var to := Vector2(a.x * 0.5, a.y + 6.0); var c1 := from + Vector2((to.x - from.x) * 0.1 + a.x * 0.10, a.y * 0.30); var c2 := to - Vector2(a.x * 0.12, a.y * 0.35)
	var head := smoothstep(0.25, 1.7, _thread); var tail := smoothstep(1.3, 2.4, _thread); var fl := maxf(0.0, 1.0 - _thread / 0.9); _glow(from, u(30) + u(90) * fl, Color(1.0, 0.86, 0.55, 0.75 * maxf(fl, 0.35 * (1.0 - tail))))
	var was := from.bezier_interpolate(c1, c2, to, tail)
	for i in range(1, 41):
		var t := lerpf(tail, head, i / 40.0); var q := from.bezier_interpolate(c1, c2, to, t); var side := (q - was).orthogonal().normalized() * sin(t * 22.0 - _t * 7.0) * u(2.2) * sin(t * PI); var k := i / 40.0
		draw_line(was, q, Color(1.0, 0.70, 0.30, 0.22 * k), u(6)); draw_line(was + side, q + side, Color(1.0, 0.93, 0.70, 0.9 * k), 1.6, true); was = q
		if i % 5 == 0: _glow(q + Vector2(sin(i * 3.1 + _t * 2.0), cos(i * 5.3 + _t * 1.6)) * u(8), u(3), Color(1.0, 0.88, 0.6, 0.7 * k))
	if tail < 1.0 and head > 0.0: _glow(was, u(16), Color(1.0, 0.92, 0.7, 0.95))
	var hand := smoothstep(1.5, 1.8, _thread) * (1.0 - smoothstep(2.2, 3.2, _thread)); if hand > 0.0: _glow(to, a.y * 0.55, Color(1.0, 0.66, 0.28, 0.75 * hand)); _glow(to, a.y * 0.22, Color(1.0, 0.92, 0.7, 0.9 * hand))
func _hands(on: bool) -> void:                                   # what he holds is not between him and the stars
	var me: Node = world.me; if is_instance_valid(me) and is_instance_valid(me.hands): me.hands.visible = on and me.alive() and not me.fists
