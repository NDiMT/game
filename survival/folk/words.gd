extends RefCounted
## What is said over somebody's head in the land: barks of the folk, and what a friend is being told. Small, dark, gone by itself.
##   setup(hud, game)    add(key, where: Callable -> Vector3, text, far := 15.0)  one per key    tick(dt)    heads() -> [[Vector3, text, 0..1], ...]   for a face that draws them itself (folk.mute)
var game: Node
var on := {}                                                    # key -> [where, text, t, secs, far]
var _c: Control
var _busy := false
var _f: Font
func setup(hud: Control, g: Node) -> void:
	game = g; on.clear(); if _c or hud == null: return
	_f = ThemeDB.fallback_font; _c = Control.new(); _c.mouse_filter = Control.MOUSE_FILTER_IGNORE; _c.set_anchors_preset(Control.PRESET_FULL_RECT); hud.add_child(_c); hud.move_child(_c, 0); _c.draw.connect(_draw)
func add(key: String, where: Callable, text: String, far := 15.0) -> void: if text != "": on[key] = [where, text, 0.0, 1.8 + text.length() * 0.055, far]
func drop(key: String) -> void: if on.erase(key) and _c: _c.queue_redraw()
func tick(dt: float) -> void:
	var had := not on.is_empty(); for k: String in on.keys(): on[k][2] += dt; if on[k][2] > on[k][3]: on.erase(k)
	var busy: bool = game.folk.at != null; if _c and (had or not on.is_empty() or busy != _busy): _c.queue_redraw()
	_busy = busy
func heads() -> Array:
	if game.folk.at: return []                                   # one talk at a time
	var o := []; for k: String in on: var q: Array = on[k]; var p: Vector3 = q[0].call(); if p.distance_to(game.me.p) < q[4]: o.append([p, q[1], clampf(minf(q[2] * 5.0, (q[3] - q[2]) * 3.0), 0.0, 1.0)])
	return o
func lines(t: String, w: float, s: int) -> Array:
	var o := [""]; for q: String in t.split(" "):
		if o[-1] != "" and _f.get_string_size(o[-1] + " " + q, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x > w: o.append(q)
		else: o[-1] = (o[-1] + " " + q).strip_edges()
	return o
func _draw() -> void:
	if game.folk.mute or game.args.has("nohud") or game.state != "play": return
	var u: float = game.input.unit(); var s := int(13.5 * u); var big: Vector2 = _c.size
	for h: Array in heads():
		if game.picture.behind(h[0]): continue
		var a: Vector2 = game.picture.on_glass(h[0]); if a.x < -40.0 or a.x > big.x + 40.0 or a.y < -60.0 or a.y > big.y + 20.0: continue
		var l := lines(h[1], 236.0 * u, s); var w := 0.0; for q: String in l: w = maxf(w, _f.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x)
		var z := Vector2(w + 20.0 * u, l.size() * 17.0 * u + 11.0 * u); var k: float = h[2]; var r := Rect2(a - Vector2(z.x * 0.5, z.y + 8.0 * u + (1.0 - k) * -6.0 * u), z); r.position.x = clampf(r.position.x, 8.0 * u, big.x - z.x - 8.0 * u); r.position.y = maxf(r.position.y, 48.0 * u)
		var b := StyleBoxFlat.new(); b.bg_color = Color(0.10, 0.08, 0.16, 0.80 * k); b.set_corner_radius_all(int(11 * u)); b.anti_aliasing = true; b.draw(_c.get_canvas_item(), r)
		var x := clampf(a.x, r.position.x + 14.0 * u, r.end.x - 14.0 * u); _c.draw_colored_polygon(PackedVector2Array([Vector2(x - 6 * u, r.end.y - 0.5), Vector2(x + 6 * u, r.end.y - 0.5), Vector2(x, r.end.y + 7.0 * u)]), Color(0.10, 0.08, 0.16, 0.80 * k))
		for i in l.size(): var n := _f.get_string_size(l[i], HORIZONTAL_ALIGNMENT_LEFT, -1, s).x; _c.draw_string(_f, Vector2(r.position.x + (z.x - n) * 0.5, r.position.y + (i + 1) * 17.0 * u), l[i], HORIZONTAL_ALIGNMENT_LEFT, -1, s, Color(1.0, 0.94, 0.82, k))
