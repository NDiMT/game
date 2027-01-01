extends Control
## One sheet of glass: painted by paint(sheet) only when what it shows has changed (look(signature)); pictures below, words above. Measures in points.
##   pic(name, rect, colour, turn)   part(name, rect, from, to, colour) a slice of its height      nine(name, rect, corner, colour)      say(text, place, size, {at 0 left 1 middle 2 right, c, f "say"|"head", w most width, shade})      para(text, place, width, size, {...}) -> height
##   spot(name, rect, what it does)      pill(name, rect, text, f, {go, no, off, icon, size})      knob(name, middle, radius, {pic, text, f, kind, off})      slot(name, rect, stack or null, f, {kind, ghost, dim, ring})      pips, arc, dot, line
var k: RefCounted
var face: Node
var paint: Callable
var spots := {}                                                 # name -> Rect2 in pixels
var does := {}                                                  # name -> Callable
var _t: Array = []
var _sig: Variant = null
var _words := Control.new()
func setup(f: Node, kit: RefCounted, where: Control, p: Callable) -> Control:
	face = f; k = kit; paint = p; mouse_filter = MOUSE_FILTER_IGNORE; _words.mouse_filter = MOUSE_FILTER_IGNORE; texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; add_child(_words); _words.draw.connect(_write); where.add_child(self); visible = false; return self
func look(sig: Variant) -> void:
	if typeof(sig) != typeof(_sig) or sig != _sig: _sig = sig.duplicate() if sig is Array else sig; queue_redraw()
func again() -> void: _sig = null
func empty() -> void:
	if spots or does or visible: spots = {}; does = {}; visible = false; _sig = null
func full() -> void: visible = true
static var drawn := [0, 0]                                       # how often, and microseconds: for face/try/cost.sh
func _draw() -> void: var t := Time.get_ticks_usec(); spots = {}; does = {}; _t.clear(); paint.call(self); _words.queue_redraw(); drawn[0] += 1; drawn[1] += Time.get_ticks_usec() - t
func _write() -> void:
	var u: float = k.u
	for q: Array in _t:
		var f: FontFile = k.font(q[4]); var s: int = k.pix(q[2]); var p: Vector2 = (q[1] * u).round()
		if q[5] > 0.0: _words.draw_string(f, p + Vector2(0, maxf(1.0, s * 0.075)), q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, s, Color(k.INK, q[5] * q[3].a)); if q[5] > 0.6: _words.draw_string(f, p + Vector2(0, -maxf(1.0, s * 0.03)), q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, s, Color(k.INK, q[5] * 0.5 * q[3].a))
		_words.draw_string(f, p, q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, s, q[3])
# ------------------------------------------------------------------ pictures
func R(r: Rect2) -> Rect2: return Rect2(r.position * k.u, r.size * k.u)
func pic(n: String, r: Rect2, c := Color.WHITE, turn := 0.0) -> void:
	var q: Rect2 = k.at(n); if q.size.x == 0.0: return
	if turn != 0.0: draw_set_transform(r.get_center() * k.u, turn); draw_texture_rect_region(k.atlas, Rect2(-r.size * 0.5 * k.u, r.size * k.u), q, c); draw_set_transform(Vector2.ZERO)
	else: draw_texture_rect_region(k.atlas, R(r), q, c)
func part(n: String, r: Rect2, from: float, to: float, c := Color.WHITE) -> void:
	var q: Rect2 = k.at(n); if to > from: draw_texture_rect_region(k.atlas, R(Rect2(r.position.x, r.position.y + r.size.y * from, r.size.x, r.size.y * (to - from))), Rect2(q.position.x, q.position.y + q.size.y * from, q.size.x, q.size.y * (to - from)), c)
const CORNER := {"panel": 0.30, "slip": 0.28, "slot": 0.28, "slot_on": 0.28, "slot_hand": 0.28, "pill": 0.36, "pill_go": 0.36, "pill_no": 0.36, "soft": 0.42}
func nine(n: String, r: Rect2, corner := 16.0, c := Color.WHITE) -> void:
	var q: Rect2 = k.at(n); var m: float = q.size.x * CORNER.get(n, 0.3); corner = minf(corner, minf(r.size.x, r.size.y) * 0.5); var s: float = corner * k.u / m
	draw_set_transform(r.position * k.u, 0.0, Vector2(s, s)); RenderingServer.canvas_item_add_nine_patch(get_canvas_item(), Rect2(Vector2.ZERO, r.size * k.u / s), q, k.atlas.get_rid(), Vector2(m, m), Vector2(m, m), RenderingServer.NINE_PATCH_STRETCH, RenderingServer.NINE_PATCH_STRETCH, true, c); draw_set_transform(Vector2.ZERO)
func flat(r: Rect2, c: Color) -> void: draw_texture_rect_region(k.atlas, R(r), k.at("white").grow(-3), c)
func soft(r: Rect2, c: Color) -> void: nine("soft", r.grow(r.size.y * 0.34), r.size.y * 0.8, c)      # a breath of dark behind words on the land
func arc(at: Vector2, r: float, from: float, to: float, c: Color, t := 4.0) -> void: if to > from: draw_arc(at * k.u, r * k.u, -PI / 2 + TAU * from, -PI / 2 + TAU * to, maxi(6, int(44 * (to - from))), c, t * k.u, true)
func dot(at: Vector2, r: float, c: Color) -> void: draw_circle(at * k.u, r * k.u, c, true, -1.0, true)
# ------------------------------------------------------------------ words
func say(t: String, p: Vector2, s := 15.0, o := {}) -> float:
	var f: String = o.get("f", "say"); var w: float = o.get("w", 0.0); var z: int = k.size_of(s, f); var n: float = k.wide(t, z, f)
	while w > 0.0 and n > w and z > k.SIZES[f][0]: z = k.size_of(z - 1, f); n = k.wide(t, z, f)
	if w > 0.0 and n > w: while t.length() > 2 and k.wide(t + "…", z, f) > w: t = t.left(-1)
	if w > 0.0 and n > w: t += "…"; n = k.wide(t, z, f)
	p.x -= [0.0, n / 2, n][int(o.get("at", 0))]; p.y += z * 0.34; _t.append([t, p, z, o.get("c", k.CREAM), f, o.get("shade", 0.55)]); return n
func para(t: String, p: Vector2, width: float, s := 15.0, o := {}) -> float:
	var f: String = o.get("f", "say"); var l: Array = k.lines(t, width, s, f); var h: float = k.size_of(s, f) * 1.18; for i in l.size(): say(l[i], p + Vector2(width * [0.0, 0.5, 1.0][int(o.get("at", 0))], h * (i + 0.5)), s, o)
	return h * l.size()
# ------------------------------------------------------------------ what a finger can touch
func spot(n: String, r: Rect2, f: Variant = null) -> void:
	spots[n] = R(r); if f is Callable: does[n] = f
func hot(n: String) -> bool: return face.hot == n
func down(n: String) -> bool: return face.pressed == n
func pill(n: String, r: Rect2, t: String, f: Callable, o := {}) -> void:
	spot(n, r, f); var off: bool = o.get("off", false); var q := r.grow(-1.5) if down(n) else r; var c := Color(0.62, 0.6, 0.7, 0.85) if off else Color(0.86, 0.84, 0.9) if down(n) else Color(1.13, 1.12, 1.1) if hot(n) else Color.WHITE
	nine("pill_go" if o.get("go", false) and not off else "pill_no" if o.get("no", false) and not off else "pill", q, o.get("corner", 17.0), c); var i: String = o.get("icon", ""); var s: float = o.get("size", 15.0); var x := q.get_center().x; var ink: Color = Color("3a1c20") if o.get("go", false) and not off else k.CREAM; if off: ink = Color(k.CREAM, 0.5)
	soft(Rect2(q.position + Vector2(5, 2), Vector2(q.size.x - 10, q.size.y * 0.46)), Color(1, 0.95, 0.85, 0.30 if o.get("go", false) and not off else 0.05 if off else 0.14))
	if i != "":
		var h := minf(q.size.y - 8.0, o.get("isize", 30.0)); var n2: float = k.wide(t, s, o.get("f", "say")) if t != "" else -6.0; n2 = minf(n2, q.size.x - h - 22.0); var a := x - (h + 6.0 + n2) / 2; pic(i, Rect2(a, q.get_center().y - h / 2, h, h), Color(1, 1, 1, 0.5 if off else 1.0)); if t != "": say(t, Vector2(a + h + 6.0, q.get_center().y), s, {"c": ink, "w": q.size.x - h - 20.0, "f": o.get("f", "say"), "shade": 0.0 if o.get("go", false) and not off else 0.5})
	else: say(t, q.get_center(), s, {"at": 1, "c": ink, "w": q.size.x - 14.0, "f": o.get("f", "say"), "shade": 0.0 if o.get("go", false) and not off else 0.5})
func knob(n: String, at: Vector2, r: float, o := {}) -> void:
	spot(n, Rect2(at - Vector2(r, r), Vector2(r, r) * 2), o.get("f")); var off: bool = o.get("off", false); var held: bool = down(n) or o.get("held", false); var q := r * (0.93 if held else 1.0)
	pic(o.get("kind", "knob_off" if off else "knob"), Rect2(at - Vector2(q, q) * 1.04, Vector2(q, q) * 2.08), Color(0.8, 0.78, 0.84) if held else Color(1.12, 1.1, 1.08) if hot(n) else Color(1, 1, 1, o.get("a", 1.0)))
	var i: String = o.get("pic", ""); var s: float = o.get("scale", 1.16) * q; if i != "": pic(i, Rect2(at - Vector2(s, s) * 0.5 + Vector2(0, o.get("lift", 0.0)), Vector2(s, s)), Color(1, 1, 1, o.get("dim", 0.45 if off else 1.0)))
	if o.has("text"): say(o.text, at + Vector2(0, r * 0.98 - 3.0), o.get("size", 13.0), {"at": 1, "shade": 1.0, "c": k.CREAM if not off else k.DIM})
func slot(n: String, r: Rect2, s: Variant, f: Variant = null, o := {}) -> void:
	spot(n, r, f); nine(o.get("kind", "slot"), r, 11.0, Color(1.16, 1.14, 1.12) if hot(n) or down(n) else Color(1, 1, 1, o.get("a", 1.0)))
	if s == null or face.dragged(n):
		if o.has("ghost"): var q := r.grow(-r.size.x * 0.2); pic(o.ghost, q, Color(0.30, 0.13, 0.18, 0.7) if o.get("kind", "") == "slot_hand" else Color(0.42, 0.34, 0.5, 0.42))
		return
	var pop: float = face.pop(s[0]) if o.get("pops", false) else 0.0; stack(s, r.grow(-1.5 + 5.0 * pop), o)
func stack(s: Array, r: Rect2, o := {}) -> void:
	var dim: float = o.get("dim", 1.0); pic(s[0], r, Color(1, 1, 1, dim)); var g: RefCounted = face.game.data
	if s.size() < 4: return
	var full: float = face.fresh(s[0]); var y := r.end.y - 6.0
	if s[2] > 0.0 and full > 0.0: var t := clampf(s[2] / full, 0.0, 1.0); if t < 0.985: bar(Rect2(r.position.x + 6, y, r.size.x - 12, 3.5), t, k.GOOD if t > 0.45 else k.GOLD if t > 0.2 else k.BAD)
	if s[3] > 0.0: var t := clampf((s[3] - face.game.world.clock) / float(g.item(s[0]).get("rot", 900)), 0.0, 1.0); if t < 0.5: dot(r.position + Vector2(8, 8), 4.2, k.INK); dot(r.position + Vector2(8, 8), 3.2, k.GOLD if t > 0.2 else k.BAD)
	if s[1] > 1 or o.get("count", false): say(str(int(s[1])), Vector2(r.end.x - 4, r.end.y - 8), 13 if r.size.x < 50 else 15, {"at": 2, "shade": 1.0})
func bar(r: Rect2, t: float, c: Color) -> void: flat(r.grow(1.0), Color(k.INK, 0.8)); flat(Rect2(r.position, Vector2(r.size.x * t, r.size.y)), c)
func panel(r: Rect2, name_ := "panel") -> void:                  # a board: light falls on it from above, it darkens towards its foot
	spots[name_] = R(r); nine("panel", r, 24.0); var q := r.grow(-6.0); var h := minf(q.size.y * 0.5, 90.0); _shade(Rect2(q.position, Vector2(q.size.x, h)), Color(1.0, 0.72, 0.86, 0.17), Color(1.0, 0.72, 0.86, 0.0)); _shade(Rect2(q.position.x, q.end.y - h, q.size.x, h), Color(0.08, 0.03, 0.14, 0.0), Color(0.08, 0.03, 0.14, 0.36))
func _shade(r: Rect2, a: Color, b: Color) -> void: var q := R(r); draw_polygon(PackedVector2Array([q.position, Vector2(q.end.x, q.position.y), q.end, Vector2(q.position.x, q.end.y)]), PackedColorArray([a, a, b, b]))
