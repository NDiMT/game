extends RefCounted
## What one has learnt, and the map that fills by walking.
const SIDE := 50                                                # the walked map: cells of 8 m
const FINE := 200
const INKS := {"rustwood": "3f8a68", "clatter": "8a84b4", "gold": "d8b054", "": "c8a86c"}
const MARKS := {"signal": "u_bell", "house": "u_door", "late_camp": "b_campfire", "eaves": "u_friends", "larder": "meat", "cots": "u_moon"}
const TREES := {"tuliptree": [1.7, "e08a3c"], "wrackpine": [1.7, "2f6f5c"], "berry_bush": [0.9, "d8485a"], "sapling": [0.7, "9bbf5a"], "boulder": [1.2, "b6a8d6"], "clinker_heap": [1.1, "7d6a8c"]}
var _todo: Array = []                                           # walked cells whose trees are still to be drawn in, one a frame
var _seen: Array = []                                           # trees and rocks drawn into the map: [x, z, size, colour]
var face: Node
var game: Node
var k: RefCounted
var _walked := PackedByteArray()
var _new := true
var _paint: Image
var _tex: ImageTexture
var _fog: ImageTexture
var _at := 0
var _world: Object
var _mid := Vector2.ZERO
var _zoom := 3.0
var _save := 0.0
var _sel := ""
func loaded() -> void:
	var t: Variant = face.mine.get("map"); _walked = Marshalls.base64_to_raw(t) if t is String else PackedByteArray()
	if _walked.size() != SIDE * SIDE / 8 + 1: _walked = PackedByteArray(); _walked.resize(SIDE * SIDE / 8 + 1)
	_new = true; _seen = []; _todo = []; for b in SIDE * SIDE: if walked(b % SIDE, b / SIDE): _todo.append(b)
func opened(n: String, _t: Object) -> void:
	if n == "map" and game.me: _mid = Vector2(game.me.p.x, game.me.p.z) if game.me.p.x < 200.0 else Vector2.ZERO
	if n == "book": _sel = ""
func walked(i: int, j: int) -> bool: var b := i + j * SIDE; return i >= 0 and j >= 0 and i < SIDE and j < SIDE and _walked.size() > b / 8 and _walked[b / 8] & (1 << (b % 8)) != 0
func tick(dt: float) -> void:
	if game.state != "play" or game.me == null or _walked.is_empty(): return
	if _world != game.world: _world = game.world; _at = 0; _paint = Image.create(FINE, FINE, false, Image.FORMAT_RGBA8); _tex = null
	var p: Vector3 = game.me.p; var ci := int((p.x + 200.0) / 8.0); var cj := int((p.z + 200.0) / 8.0)
	if p.x < 200.0:
		for dj in range(-2, 3):
			for di in range(-2, 3):
				var i := ci + di; var j := cj + dj; if di * di + dj * dj > 5 or i < 0 or j < 0 or i >= SIDE or j >= SIDE or walked(i, j): continue
				var b := i + j * SIDE; _walked[b / 8] = _walked[b / 8] | (1 << (b % 8)); _new = true; _save = maxf(_save, 4.0); _todo.append(b)
	if _todo and game.country.pic: _trees(_todo.pop_back())
	if _save > 0.0: _save -= dt; if _save <= 0.0: face.mine.map = Marshalls.raw_to_base64(_walked)
	if _at < FINE * FINE: _draw_some(600 if face.page != "map" else 3500)
func _trees(b: int) -> void:
	var c := Vector3((b % SIDE) * 8.0 - 196.0, 0, (b / SIDE) * 8.0 - 196.0)
	for t: Object in game.world.near(c, 5.8):
		var q: Variant = TREES.get(t.def.get("base", t.kind)); if q and not t.gone and absf(t.p.x - c.x) <= 4.0 and absf(t.p.z - c.z) <= 4.0: _seen.append([t.p.x + 200.0, t.p.z + 200.0, q[0], Color(q[1])])
func _draw_some(usec: int) -> void:                              # the land as a painted sheet, a little each frame
	var t := Time.get_ticks_usec(); var C: Node = game.country; var s := 400.0 / FINE
	while _at < FINE * FINE and Time.get_ticks_usec() - t < usec:
		for _n in 8:
			if _at >= FINE * FINE: break
			var i := _at % FINE; var j := _at / FINE; var x := (i + 0.5) * s - 200.0; var z := (j + 0.5) * s - 200.0; var h: float = C.height_at(x, z); var c := Color("5a9aa4")
			if h < 0.02: c = Color("4f8fa0").lerp(Color("e8d8a8"), clampf(1.0 + h * 1.6, 0.0, 0.75))
			else:
				var l: String = C.land_at(x, z); c = Color(INKS.get(l, INKS.gold)); var dx: float = C.height_at(x - 2.0, z - 2.0); c = c.lightened(clampf((h - dx) * 0.22, 0.0, 0.28)) if h > dx else c.darkened(clampf((dx - h) * 0.22, 0.0, 0.28)); c = c.lerp(Color("f0dcb0"), 0.14 + 0.66 * C.path_at(x, z)); var w := hash(Vector2i(i, j)) & 15; c = c.darkened(w * 0.004)
				if h < 0.35: c = c.lerp(Color("f4e4b8"), 0.6)
			_paint.set_pixel(i, j, c); _at += 1
	if _at >= FINE * FINE: _paint.generate_mipmaps(); _tex = ImageTexture.create_from_image(_paint)
func _mist() -> void:
	_new = false; var m := Image.create(SIDE, SIDE, false, Image.FORMAT_RGBA8); var c := Color("3a2c50"); var nz := FastNoiseLite.new(); nz.frequency = 0.09
	for j in SIDE: for i in SIDE: m.set_pixel(i, j, Color(c.lightened(0.10 + 0.13 * nz.get_noise_2d(i, j)), 0.0 if walked(i, j) else 1.0))
	_fog = ImageTexture.create_from_image(m)
func pull(d: Vector2) -> void: _mid = (_mid - d / k.u * 400.0 / (330.0 * _zoom)).clamp(Vector2(-170, -170), Vector2(170, 170))
func sig() -> Array: return [face.page, _mid.snapped(Vector2(0.5, 0.5)), _zoom, _tex != null, _at if _tex == null else 0, _sel, game.players.values().map(func(f: Dictionary) -> Vector3: return f.p.snapped(Vector3.ONE)) if face.page == "map" else 0, _seen.size() / 8, game.me.skills.size(), _new]
func draw(s: Control) -> void:
	if face.page == "map": _map(s)
	else: _book(s)
func _map(s: Control) -> void:
	if _new and _tex: _mist()
	s.flat(Rect2(Vector2.ZERO, k.w), Color(0.05, 0.03, 0.10, 0.45)); var h: float = k.w.y - 12.0; var w := minf(h * 1.75, k.w.x - k.safe[0] - k.safe[2] - 16.0); var r := Rect2((k.w.x - w) / 2, 6, w, h); s.panel(r); var q := r.grow(-13.0); var m := 400.0 / (330.0 * _zoom)      # metres in a point
	var from := (_mid + Vector2(200, 200)) - q.size * m / 2.0; s.flat(q, Color("3a2c50"))
	if _tex == null: s.say("Drawing it. Walk a little.", r.get_center(), 18, {"at": 1, "f": "head"}); s.knob("no", Vector2(r.end.x - 26, r.position.y + 26), 18.0, {"pic": "u_x", "f": face.close, "scale": 1.0}); return
	var src := Rect2(from, q.size * m); var cut := src.intersection(Rect2(0, 0, 400, 400)); var to := Rect2(q.position + (cut.position - from) / m, cut.size / m)
	s.draw_texture_rect_region(_tex, s.R(to), Rect2(cut.position * FINE / 400.0, cut.size * FINE / 400.0)); s.draw_texture_rect_region(_fog, s.R(to), Rect2(cut.position * SIDE / 400.0, cut.size * SIDE / 400.0))
	for t: Array in _seen: var g: Vector2 = q.position + (Vector2(t[0], t[1]) - from) / m; if q.grow(-5).has_point(g): var z: float = t[2] / m; s.dot(g + Vector2(0.6, 1.0) * z * 0.35, z, Color(0.16, 0.09, 0.2, 0.55)); s.dot(g, z, t[3])
	var on := func(p: Vector3) -> Vector2: return q.position + (Vector2(p.x + 200.0, p.z + 200.0) - from) / m
	for n: String in MARKS: if game.country.places.has(n): var p: Vector3 = game.country.places[n][0]; var g: Vector2 = on.call(p); if walked(int((p.x + 200) / 8), int((p.z + 200) / 8)) and q.grow(-14).has_point(g): s.pic("glow", Rect2(g - Vector2(26, 26), Vector2(52, 52)), Color(0.1, 0.05, 0.15, 0.5)); s.pic(MARKS[n], Rect2(g - Vector2(16, 16), Vector2(32, 32)))
	for t: Object in game.world.lights(): var g: Vector2 = on.call(t.p); if t.p.x < 200.0 and q.grow(-10).has_point(g): s.pic("glow", Rect2(g - Vector2(18, 18), Vector2(36, 36)), Color(1, 0.7, 0.3, 0.7)); s.pic("s_burning", Rect2(g - Vector2(10, 11), Vector2(20, 20)))
	for id: String in game.players: var f: Dictionary = game.players[id]; var g: Vector2 = on.call(f.p); if q.grow(-8).has_point(g) and f.p.x < 200.0: var mine: bool = id == game.link.me; s.dot(g, 7.5, k.INK); s.dot(g, 5.5, k.GOLD if mine else Color("7fe0d0")); if not mine: s.say(game.data.person(f.who).name, g + Vector2(0, -16), 13, {"at": 1, "shade": 1.0})
	s.knob("no", Vector2(r.end.x - 28, r.position.y + 28), 19.0, {"pic": "u_x", "f": face.close, "scale": 1.0}); s.knob("nearer", Vector2(r.end.x - 28, r.end.y - 74), 19.0, {"pic": "u_plus", "f": func() -> void: _zoom = minf(4.0, _zoom * 1.45), "scale": 1.0}); s.knob("further", Vector2(r.end.x - 28, r.end.y - 28), 19.0, {"pic": "u_minus", "f": func() -> void: _zoom = maxf(1.0, _zoom / 1.45), "scale": 1.0})
func _book(s: Control) -> void:
	var me: RefCounted = game.me; s.flat(Rect2(Vector2.ZERO, k.w), Color(0.05, 0.03, 0.10, 0.45)); var w := minf(620.0, k.w.x - k.safe[0] - k.safe[2] - 16.0); var h := minf(336.0, k.w.y - 12.0); var r := Rect2((k.w.x - w) / 2, (k.w.y - h) / 2, w, h); s.panel(r); s.say("What I have learnt", r.position + Vector2(22, 26), 25, {"f": "head"}); s.knob("no", Vector2(r.end.x - 26, r.position.y + 26), 18.0, {"pic": "u_x", "f": face.close, "scale": 1.0})
	var l: Array = game.data.skills.skills.keys().filter(func(id: String) -> bool: return not game.data.skills.skills[id].get("later", false)); var cols := 8; var b := (w - 32.0) / cols; var bh := minf(b, 70.0); var y := r.position.y + 50.0
	for i in l.size():
		var id: String = l[i]; var q: Dictionary = game.data.skills.skills[id]; var has: bool = me.skills.has(id); var at := Rect2(r.position.x + 16 + (i % cols) * b, y + i / cols * bh, b - 5, bh - 5); s.slot("learn_" + id, at, null, func() -> void: _sel = id, {"kind": "slot_on" if has else "slot"}); var z := bh - 11.0; var art := "s_" + id if k.has("s_" + id) else "snare"
		s.pic(art, Rect2(at.get_center() - Vector2(z, z) / 2, Vector2(z, z)), Color.WHITE if has else Color(0.2, 0.15, 0.27, 0.9)); if id == _sel: s.flat(Rect2(at.position.x + 12, at.end.y - 4, at.size.x - 24, 2.5), k.CREAM)
	y += ceili(l.size() / float(cols)) * bh + 6.0; var n := Rect2(r.position.x + 16, y, w - 32, r.end.y - y - 14); s.nine("slip", n, 14.0)
	if _sel == "": if me.skills: _sel = me.skills.keys()[-1]
	if _sel == "": s.say("Nothing yet. People in Eaves teach. So does doing a thing too often.", n.get_center(), 15, {"at": 1, "c": k.DIM, "w": n.size.x - 24}); return
	var q: Dictionary = game.data.skills.skills[_sel]; var has: bool = me.skills.has(_sel); s.say(q.name if has or q.path != "" else "???", n.position + Vector2(16, 20), 19, {"f": "head"}); var t: String = str(q.line) if has else ("Not learnt. Ask " + {"watch": "the Captain", "longgrass": "Mark", "smallhours": "Hush"}.get(q.path, "") + "." if q.path != "" else "It comes by itself."); s.para(t, n.position + Vector2(16, 36), n.size.x - 32, 15)
	if q.path != "": s.say(str(game.data.skills.paths[q.path].name), Vector2(n.end.x - 16, n.position.y + 20), 13, {"at": 2, "c": k.GOLD})
	var deed: Dictionary = q.get("habit", {}); if deed and not has: var done: int = int(me.counts.get(deed.event, 0)); if done > 0: s.bar(Rect2(n.end.x - 130, n.position.y + 18, 112, 5), clampf(float(done) / float(deed.count), 0.0, 1.0), k.GOLD)
