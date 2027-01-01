extends RefCounted
## What lies on the glass: a drawing on a stone, the words from the dark, the warm edge towards a far fire, the last line. Almost nothing is written.
const DARK := Color("1e1630")
const STONE := Color("c9bfd6")
const DRAWINGS := {      # strokes in a picture of 100 x 100
	"signal": [[30, 82, 35, 34], [56, 82, 51, 34], [28, 32, 58, 33], [34, 32, 38, 18, 48, 18, 52, 32], [39, 50, 48, 50, 48, 56, 39, 56, 39, 50]],
	"eye": [[66, 26, 72, 20, 80, 20, 86, 26, 80, 32, 72, 32, 66, 26], [75, 26, 78, 26]], "arm": [[68, 46, 76, 46, 76, 58, 86, 58]], "worm": [[66, 76, 70, 71, 74, 78, 78, 71, 82, 78, 87, 73]],
	"four": [[14, 20, 12, 38], [18, 21, 17, 39], [23, 19, 21, 38], [27, 21, 26, 39]], "board": [[8, 62, 24, 58, 25, 63, 9, 67, 8, 62]], "drop": [[16, 78, 12, 86, 16, 91, 20, 86, 16, 78]]}
var m: Node
var game: Node
var green := 0.0                                                # the dream on a cot
var _c: Control
var _show := ""
var _t := 0.0
var _words: Array = []                                          # [text, place, age, secs]
var _edge := 0.0
var _blob: GradientTexture2D
var _dirty := false
func setup(m_: Node) -> void:
	m = m_; game = m.game; _words = []; _show = ""; green = 0.0
	if _blob == null: var g := Gradient.new(); g.offsets = PackedFloat32Array([0.0, 0.35, 1.0]); g.colors = PackedColorArray([Color(1, 1, 1, 0.9), Color(1, 1, 1, 0.35), Color(1, 1, 1, 0)]); _blob = GradientTexture2D.new(); _blob.gradient = g; _blob.width = 64; _blob.height = 64; _blob.fill = GradientTexture2D.FILL_RADIAL; _blob.fill_from = Vector2(0.5, 0.5); _blob.fill_to = Vector2(0.5, 0.0)
	if m.pic.get("hud") == null: return                           # a test without a window
	if _c == null or not is_instance_valid(_c): _c = Control.new(); _c.mouse_filter = Control.MOUSE_FILTER_IGNORE; _c.draw.connect(_draw); m.pic.hud.add_child(_c); m.pic.hud.move_child(_c, 0)
func draw_(n: String) -> void:
	if _show == n and _t < 90.0: _t = minf(_t, 3.0); return        # it is held up already: not drawn from the start again
	_show = n; _t = 0.0
func word(t: String, p: Vector3, secs := 2.6) -> void: _words.append([t, p, 0.0, secs])
func tick(dt: float) -> void:
	if _c == null: return
	_t += dt; if _show != "" and (_t > 7.0 or _t > 1.5 and game.me.v.length() > 1.0): if _t < 90.0: _t = maxf(_t, 100.0)
	if _t > 101.0 and _show != "": _show = ""
	for w: Array in _words: w[2] += dt
	_words = _words.filter(func(w: Array) -> bool: return w[2] < w[3])
	var c: Dictionary = m.places.camp; var want := 0.0
	if c and m.places._flame > 0.3 and game.me.p.x < 200.0: var l: float = m.near_me(c.p); want = smoothstep(16.0, 26.0, l) * (1.0 - smoothstep(75.0, 125.0, l))
	_edge = move_toward(_edge, want, dt * 0.4)
	var on: bool = _show != "" or not _words.is_empty() or _edge > 0.01 or green > 0.01 or m.night.title >= 0.0
	if on or _dirty: _c.size = m.pic.hud.size; _c.queue_redraw()
	_dirty = on
func _soft(p: Vector2, r: Vector2, c: Color) -> void: _c.draw_texture_rect(_blob, Rect2(p - r, r * 2.0), false, c)
func _font() -> Font: var f: Variant = game.face.get("font") if game.face else null; return f if f is Font else ThemeDB.fallback_font
func _say(t: String, p: Vector2, s: int, c: Color, o := 0) -> void:
	var f := _font(); var n := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x; p += Vector2(-n * 0.5, s * 0.35); _c.draw_string_outline(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, o if o else maxi(3, s / 5), Color(0.05, 0.05, 0.14, c.a * 0.75)); _c.draw_string(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, c)
func _draw() -> void:
	var z := _c.size; var u := z.y / 390.0
	# the dream: green light from above that rocks
	if green > 0.01:
		_c.draw_rect(Rect2(Vector2.ZERO, z), Color(0.01, 0.20, 0.19, 0.46 * green)); var s: float = Time.get_ticks_msec() * 0.001
		for i in 4: _soft(Vector2(z.x * (0.5 + 0.16 * sin(s * 0.9) + (i - 1.5) * 0.17), -z.y * 0.05), Vector2(z.x * 0.13, z.y * (0.95 + 0.1 * sin(s * 1.3 + i))), Color(0.55, 1.0, 0.72, 0.42 * green))
	# a fire burns over there
	if _edge > 0.01:
		var d: Vector3 = m.places.camp.p - game.me.p; var v := Vector2(d.x, d.z).rotated(game.eye.yaw).normalized(); var k := minf((z.x * 0.5) / maxf(absf(v.x), 0.001), (z.y * 0.5) / maxf(absf(v.y), 0.001)); var q := z * 0.5 + v * k; var s: float = Time.get_ticks_msec() * 0.001; var f := 1.0 + 0.08 * sin(s * 7.1) + 0.06 * sin(s * 11.7)
		_soft(q, Vector2(190, 150) * u * f, Color(1.0, 0.50, 0.16, 0.42 * _edge)); _soft(q, Vector2(80, 62) * u * f, Color(1.0, 0.78, 0.40, 0.55 * _edge))
	for w: Array in _words:
		var p: Vector2 = m.pic.on_glass(w[1] + Vector3.UP * 0.9) if not m.pic.behind(w[1]) else z * 0.5; p = p.clamp(z * Vector2(0.12, 0.16), z * Vector2(0.88, 0.80)); var a := smoothstep(0.0, 0.5, w[2]) * (1.0 - smoothstep(w[3] - 0.9, w[3], w[2])); _say(w[0], p + Vector2(0, -8.0 * w[2] * u), int((26 if w[0] != "five?" else 34) * u), Color(0.80, 0.95, 1.0, a))
	if _show != "": _stone(z, u)
	if m.night.title >= 0.0: _title(z, u, m.night.title)
func _stone(z: Vector2, u: float) -> void:
	var a := smoothstep(0.0, 0.35, _t) * (1.0 - smoothstep(100.0, 100.7, _t)); var s := 1.9 * u; var o := Vector2(z.x * 0.28 - 50.0 * s, z.y * 0.42 - 50.0 * s + 14.0 * u * (1.0 - a)); var b := PackedVector2Array(); var b2 := PackedVector2Array()
	for i in 22: var k := i / 22.0 * TAU; var r := 56.0 + 3.0 * sin(k * 3.0 + 1.0) + 2.0 * sin(k * 5.0); var q := o + Vector2(50.0 + cos(k) * r * 1.06, 52.0 + sin(k) * r * 0.90) * s; b.append(q); b2.append(q + Vector2(0, 7.0 * u))
	_soft(z * Vector2(0.28, 0.45), Vector2(190, 170) * u, Color(0.05, 0.04, 0.12, 0.55 * a)); _c.draw_colored_polygon(b2, Color(STONE.darkened(0.42), a)); _c.draw_colored_polygon(b, Color(STONE, a)); var rim := b.duplicate(); rim.append(b[0]); _c.draw_polyline(rim, Color(1, 0.97, 0.92, 0.5 * a), 1.6 * u, true)
	var p: Array = m.places.parts(); var have: Array = [p[0], p[1], p[2], int(p[3]) >= 2, int(p[4]) >= 3]; var n := 0.0; var only := _show == "missing"
	for k: String in ["signal", "eye", "arm", "worm", "four", "board", "drop"]:
		if k == "four" and only or k in ["board", "drop"] and not only: continue
		var i: int = ["eye", "arm", "worm", "board", "drop"].find(k); var done: bool = i >= 0 and bool(have[i]); var beat := 1.0 + (0.25 * sin(_t * 5.0) if only and i >= 0 and not done else 0.0)
		for q: Array in DRAWINGS[k]: n += 1.0; _coal(q, o, s, clampf((_t * 9.0 - n * 0.55), 0.0, 1.0) if _t < 50.0 else 1.0, Color(Color("b8702a") if done else DARK, a * (0.95 if done or not only or i < 0 else 0.55 + 0.45 * beat)), (1.35 if done else 1.0) * u)
		if k in ["board", "drop"]: for j in [2, 3][i - 3]: var c := o + Vector2(31.0 + j * 6.0, 63.0 if k == "board" else 85.0) * s; _c.draw_circle(c, 2.0 * s, Color(Color("b8702a") if j < int(p[i]) else DARK, a if j < int(p[i]) else a * 0.35))
func _coal(q: Array, o: Vector2, s: float, x: float, c: Color, w: float) -> void:      # a line of charcoal: drawn twice, never quite the same
	if x <= 0.0: return
	for t in 2:
		var l := PackedVector2Array()
		for i in range(0, q.size(), 2): var e := Vector2(q[i], q[i + 1]) + Vector2(sin(i * 3.1 + t * 2.0), cos(i * 2.3 + t * 5.0)) * (0.5 + 0.5 * t); l.append(o + e * s)
		var n := PackedVector2Array([l[0]]); var all := float(l.size() - 1) * x
		for i in range(1, l.size()): if all >= i: n.append(l[i])
		if n.size() - 1 < l.size() - 1: n.append(l[n.size() - 1].lerp(l[n.size()], all - floorf(all)))
		_c.draw_polyline(n, Color(c, c.a * (0.85 - 0.35 * t)), (4.2 - 1.4 * t) * w, true)
func _title(z: Vector2, u: float, t: float) -> void:
	var a := smoothstep(0.0, 1.6, t) * (1.0 - smoothstep(10.5, 12.0, t)); _soft(z * Vector2(0.5, 0.40), Vector2(z.x * 0.75, z.y * 0.55), Color(0.02, 0.03, 0.10, 0.70 * a))
	_say("ALL HANDS BELOW", z * Vector2(0.5, 0.31), int(44 * u), Color(1.0, 0.90, 0.72, a)); _say("SOMEBODY IS STILL UP THERE.", z * Vector2(0.5, 0.49), int(19 * u), Color(0.80, 0.94, 1.0, smoothstep(2.4, 3.8, t) * a)); _say("GO ON LIVING", z * Vector2(0.5, 0.68), int(15 * u), Color(1.0, 0.72, 0.42, smoothstep(5.4, 6.4, t) * a))
