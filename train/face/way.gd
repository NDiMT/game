extends RefCounted
## The map: Pim's crayon drawing (face/make/crayon.py), on it the tracks, the stops as pictures, what a fight pays on a small plate beside it, the train where it is, and the Gulp, scribbled over what it has eaten. A tap on a stop is a vote; the heads of the crew stand on what they want.
const Run := preload("res://play/run.gd")
const Pen := preload("res://face/pen.gd")
const STOP := {"fight": "fight", "hard": "hard", "shop": "shop", "shed": "v_mend", "stranger": "unknown", "boss": "aunt", "start": "start"}
const LOOT := {"trinket": "lunch", "trinket2": "lunch", "ammo": "hotcoal", "coins": "coin", "wagon": "canteen", "gun": "longnose"}
var f: Control
var game: Node
var S: RefCounted
var pen: RefCounted
var _m: Array = []
var _ways: Array = []
var _cols := 10.0
var _gulp := 0.0                                                  # its front as shown
func _init(face: Control) -> void: f = face; game = f.game; S = f.S; pen = f.pen
func paper() -> Rect2: var h := minf(f.w.y - 128.0, 262.0); return Rect2(8, 2 - 300.0 * pow(1.0 - clampf(f.phase_t * 2.6, 0.0, 1.0), 3.0), f.w.x - 16, h)
func at(n: Dictionary) -> Vector2: var r := paper(); return Vector2(r.position.x + 58.0 + n.c * (r.size.x - 128.0) / _cols, r.position.y + r.size.y * 0.55 + (n.row - (n.rows - 1) * 0.5) * 62.0 + 7.0 * sin(n.c * 2.3 + n.row))
func build() -> void:
	_m = Run.map_(game.data, S.run[0]); _ways = Run.ways(game.data, S.run); _cols = 1.0; for q: Dictionary in _m: _cols = maxf(_cols, q.c)
	for k: int in _ways: f._b("go%d" % k, Rect2(at(_m[k]) - Vector2(29, 29), Vector2(58, 58)), func() -> void: game.ask("vote", [maxi(0, game.link.seats.find(game.link.me)), k]))
func _rail(a: Vector2, b: Vector2, col: Color, thick: float, ties: bool) -> void:
	var d := (b - a).normalized(); a += d * 20.0; b -= d * 20.0; var n := Vector2(-d.y, d.x)
	if ties: var l := a.distance_to(b); var k := maxi(2, roundi(l / 11.0)); for i in k + 1: var p := a.lerp(b, float(i) / k); pen.along("crayon", p - n * 7.0, p + n * 7.0, 4.0, col, false)
	pen.along("crayon", a - n * 2.5, b - n * 2.5, thick, col, false); if ties: pen.along("crayon", a + n * 2.5, b + n * 2.5, thick, col, false)
func draw() -> void:
	if S.run.is_empty(): return
	if _m.is_empty(): build()
	var r := paper(); var u: float = f.u; var here: int = S.run[1]; var g: int = S.run[3]; f.draw_texture_rect(pen.map, Rect2(r.position * u, r.size * u), false)
	for i in _m.size():
		for k: int in _m[i].to + ([_m[i].loop] if _m[i].loop > i else []):
			var go: bool = (i == here and _ways.has(k)) or (k == here and _ways.has(i)); var been: bool = S.run[2].has(i) and S.run[2].has(k); _rail(at(_m[i]), at(_m[k]), Color("#4a2c5c") if go else Color("#c9452f") if been else Color("#8a6a5c", 0.5), 4.5 if go else 3.5, go or been)
	var c0 := float(_m[here].c)
	for i in _m.size():
		var n: Dictionary = _m[i]; var p := at(n); var can: bool = _ways.has(i); var mine := "go%d" % i; if i == here: continue
		var past: bool = n.c < c0 or (n.c == c0 and not can); var z := 50.0 if can else 40.0 if not past else 30.0; if n.kind == "boss": z = 64.0
		if can: var on: bool = f.sel == mine or f._down.values().has(mine); pen.pic("halo", p, 66.0 + 4.0 * sin(pen.t * 6.0), Pen.RED if on else Color("#f2832b"), floorf(pen.t * 6.0) * 77.0)
		pen.pic(STOP[n.kind], p, z, Color.WHITE if can else Color(1, 1, 1, 0.95 if n.c == c0 + 1 or n.kind == "boss" else 0.62) if not past else Color(0.75, 0.66, 0.7, 0.55), pen.live(i) if can else 0.0)
		if n.loot and not past: var q := p + Vector2(z * 0.44, z * 0.36); var a := Color(1, 1, 1, 1.0 if can else 0.7); pen.pic("stick_knob", q, 35.0 if can else 25.0, a); pen.pic(LOOT.get(n.loot[0], "coin"), q - Vector2(0, 1), 27.0 if can else 18.0, a); if n.loot[0] == "trinket2" and can: pen.say("x2", q + Vector2(12, 11), 15.0)
	pen.pic("engine", at(_m[here]) + Vector2(8, -4.0 - 1.5 * absf(sin(pen.t * 7.0))), 48, Color.WHITE, pen.live(3.0))
	_eat(r, g); var seats: Array = game.link.seats
	for v: Array in S.votes: if v[1] < _m.size(): var id: String = seats[v[0]] if v[0] < seats.size() else game.link.me; var k: String = game.players[id].who if game.players.has(id) else f.who; pen.pic(k, at(_m[v[1]]) + Vector2(-26.0 + 24.0 * v[0], -30), 32, Color.WHITE, pen.live(v[0], 2.0))
	pen.end(); if f.btn.has("pause"): f.pill("pause")
	if f.shown[3] > 0.0: f.glass._card(f.w, f.shown[0], f.shown[1], f.shown[2], 0, "coin", r.end.y - 50.0); pen.end(); return      # what one has just won
	var t := ""; var near := clampi(int(c0) - g, 0, 3); if S.votes.is_empty() and not f.known.has("vote"): t = f.W.first.map
	elif g >= 0 or S.run[4] > 0: t = str(f.W.gulp.get(str(near), ""))
	if t and f.note[1] <= 0.0: var l: float = pen.wide(t, 21.0); var y := r.end.y - 6.0; pen.part("swash", Rect2(f.w.x * 0.5 - l * 0.5 - 26, y - 17, l + 52, 36)); pen.say(t, Vector2(f.w.x * 0.5, y), 21, Pen.CREAM if near > 1 else Color("#d3b6fa"), 0.5, true, 0.0)
func _eat(r: Rect2, g: int) -> void:                              # lilac crayon over the columns that are gone, its face in front
	var to := (r.size.x - 128.0) / _cols * (g + 0.52) + 58.0; to = maxf(to, 15.0); _gulp = lerpf(_gulp, to, 0.04) if f.phase_t > 0.6 and _gulp > 1.0 else maxf(15.0, minf(to, _gulp) if _gulp > 1.0 else to - 60.0); if f.phase_t < 0.1 and absf(_gulp - to) > 200.0: _gulp = to
	var x := 5.0; var s: Rect2 = pen.at.scribble[0]; var y := r.position.y + 7.0; var h := r.size.y - 15.0; var i := 0
	while x < _gulp:
		var l := minf(74.0, _gulp - x); for j in 2: f.draw_texture_rect_region(pen.tex, Rect2((r.position.x + x) * f.u, (y + 3.0 * j) * f.u, l * f.u, (h - 6.0 * j) * f.u), Rect2(s.position + Vector2(1, 1), Vector2((s.size.x - 2.0) * l / 74.0, s.size.y - 2)), Color("#7a4fc0") if j == 0 else Color("#4f3080", 0.9))
		x += l; i += 1
	pen.pic("gulp", Vector2(r.position.x + _gulp + 2.0, y + h * 0.5 + 5.0 * sin(pen.t * 2.2)), 74.0 + 4.0 * sin(pen.t * 5.0), Color.WHITE, pen.live(8.0, 2.0))
