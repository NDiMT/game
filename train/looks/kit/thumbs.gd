extends Control
## The thumbs, drawn by the same pen: stick left, the sensible thing right (here: load), shovel next to it
const INK := Color(.105, .05, .165); const CREAM := Color(1, .95, .82); const RED := Color(.90, .25, .17); const YEL := Color(1, .80, .18)
func _ready() -> void: set_anchors_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; get_viewport().size_changed.connect(queue_redraw)
func blob(c: Vector2, r: float, seed_: float, n := 40) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in n: var a := TAU * i / n; p.append(c + Vector2.from_angle(a) * r * (1.0 + .018 * sin(a * 3 + seed_) + .012 * sin(a * 5 + seed_ * 2)))
	return p
func disc(c: Vector2, r: float, w: float, fill: Color, s: float) -> void:
	draw_colored_polygon(blob(c + Vector2(w * .35, w * .55), r + w, s), Color(INK, .92)); draw_colored_polygon(blob(c, r, s + 1), fill)
func poly(c: Vector2, pts: Array, k: float, rot: float, col: Color, w := 0.0) -> void:
	var q := PackedVector2Array()
	for p in pts: q.append(c + (p as Vector2).rotated(rot) * k)
	if w > 0: 
		for o in Geometry2D.offset_polygon(q, w, Geometry2D.JOIN_ROUND): draw_colored_polygon(o, INK)
	draw_colored_polygon(q, col)
func _draw() -> void:
	var size := get_viewport_rect().size; var u := size.y / 390.0; var a := Vector2(86, 390 - 84) * u; var b := Vector2(size.x - 76 * u, size.y - 78 * u); var c := Vector2(size.x - 160 * u, size.y - 50 * u)
	# stick
	draw_colored_polygon(blob(a, 52 * u, 2), Color(CREAM, .20)); var ring := blob(a, 52 * u, 2); ring.append(ring[0]); draw_polyline(ring, Color(INK, .85), 3.4 * u, true); var r2 := blob(a + Vector2(.5, .8) * u, 49 * u, 2.4); r2.append(r2[0]); draw_polyline(r2, Color(CREAM, .8), 1.6 * u, true)
	for i in 4: poly(a + Vector2.from_angle(i * PI / 2) * 42 * u, [Vector2(4, 0), Vector2(-3, 5), Vector2(-3, -5)], u, i * PI / 2, Color(CREAM, .9))
	disc(a + Vector2(15, -7) * u, 23 * u, 3 * u, CREAM, 4); draw_colored_polygon(blob(a + Vector2(12, -11) * u, 13 * u, 6), Color(1, 1, 1, .75))
	# big one
	disc(b, 43 * u, 3.6 * u, RED, 1); var hi := PackedVector2Array()
	for i in 13: hi.append(b + Vector2.from_angle(PI * 1.08 + i * .07) * 36 * u)
	draw_polyline(hi, Color(1, .72, .58), 3.5 * u, true)
	var sh := [Vector2(-22, -10), Vector2(4, -10), Vector2(15, -7), Vector2(25, 0), Vector2(15, 7), Vector2(4, 10), Vector2(-22, 10)]; poly(b + Vector2(-1, 0) * u, sh, u, -.62, YEL, 3 * u); poly(b + Vector2(-1, 0) * u, [Vector2(6, -10), Vector2(15, -7), Vector2(25, 0), Vector2(15, 7), Vector2(6, 10)], u, -.62, CREAM); poly(b + Vector2(-1, 0) * u, [Vector2(-22, -11), Vector2(-17, -11), Vector2(-17, 11), Vector2(-22, 11)], u, -.62, INK)
	# shovel
	disc(c, 27 * u, 3 * u, CREAM, 3); poly(c, [Vector2(-17, -1.6), Vector2(3, -1.6), Vector2(3, 1.6), Vector2(-17, 1.6)], u, -.8, Color("c98443"), 2 * u); poly(c, [Vector2(2, -6), Vector2(8, -8), Vector2(16, -6), Vector2(19, 0), Vector2(16, 6), Vector2(8, 8), Vector2(2, 6)], u, -.8, Color("8f9ccc"), 2.2 * u); poly(c, [Vector2(-19, -5), Vector2(-16, -5), Vector2(-16, 5), Vector2(-19, 5)], u, -.8, Color("c98443"), 1.6 * u)
