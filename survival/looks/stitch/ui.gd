extends Control
# the controls of the vision, laid lightly over the picture: a floating stick, one big button that is a coat button, the shears above it, four pockets
const CREAM := Color(.96, .88, .70)
const DARK := Color(.13, .09, .12)
func stitched(c: Vector2, r: float, n: int, w: float, col: Color) -> void:
	for k in n: draw_arc(c, r, TAU * (k + .15) / n, TAU * (k + .70) / n, 6, col, w, true)
func wire(pts: Array, c: Vector2, s: float, w: float, col: Color) -> void:
	var p := PackedVector2Array()
	for q: Vector2 in pts: p.append(c + q * s)
	draw_polyline(p, col, w * s, true)
	draw_circle(p[0], w * s * .5, col, true, -1, true); draw_circle(p[-1], w * s * .5, col, true, -1, true)
func shape(pts: Array, c: Vector2, s: float, col: Color) -> void:
	var p := PackedVector2Array()
	for q: Vector2 in pts: p.append(c + q * s)
	draw_colored_polygon(p, col); p.append(p[0]); draw_polyline(p, col, 1.2, true)
func disc(c: Vector2, r: float, col: Color) -> void: draw_circle(c, r, col, true, -1, true)
func _draw() -> void:
	var u := size.y / 390.0
	# the stick, where the thumb came down
	var s := Vector2(104, 292) * u
	disc(s, 50 * u, Color(DARK, .22)); stitched(s, 47 * u, 22, 2.0 * u, Color(CREAM, .55)); var k := s + Vector2(17, -11) * u
	disc(k, 23 * u, Color(CREAM, .42)); stitched(k, 18 * u, 12, 1.6 * u, Color(DARK, .45))
	# the one big button: a coat button. Now it would pull the rope
	var b := Vector2(size.x - 84 * u, 306 * u)
	disc(b, 41 * u, Color(DARK, .40)); disc(b, 38 * u, Color(.64, .28, .18, .74)); draw_arc(b, 32 * u, 0, TAU, 64, Color(1, .80, .55, .40), 2.2 * u, true)
	wire([Vector2(-.50, .42), Vector2(-.18, .14), Vector2(.16, -.14), Vector2(.50, -.46)], b, 30 * u, .13, Color(CREAM, .95)); wire([Vector2(-.34, -.04), Vector2(-.02, .32)], b, 30 * u, .24, Color(CREAM, .95)); wire([Vector2(.00, -.34), Vector2(.34, .00)], b, 30 * u, .24, Color(CREAM, .95)); wire([Vector2(.28, -.52), Vector2(.52, -.48), Vector2(.50, -.24)], b, 30 * u, .10, Color(CREAM, .95))
	# the shears
	var h := Vector2(size.x - 62 * u, 212 * u)
	disc(h, 29 * u, Color(DARK, .38)); disc(h, 26 * u, Color(.24, .37, .33, .74)); stitched(h, 22.5 * u, 14, 1.5 * u, Color(CREAM, .5))
	for m: float in [-1.0, 1.0]:
		shape([Vector2(-.04 * m, .10), Vector2(.10 * m, .02), Vector2(.36 * m, -.74), Vector2(.22 * m, -.62)], h, 21 * u, Color(CREAM, .96)); wire([Vector2(.02 * m, .06), Vector2(-.20 * m, .36)], h, 21 * u, .13, Color(CREAM, .96)); draw_arc(h + Vector2(-.30 * m, .56) * 21 * u, .20 * 21 * u, 0, TAU, 20, Color(CREAM, .96), 2.2 * u, true)
	# four pockets along the hem
	for i in 4:
		var p := Vector2(size.x * .5 + (i - 1.5) * 50 * u, 364 * u); var w := 20 * u
		var o := PackedVector2Array([p + Vector2(-w, -w), p + Vector2(w, -w), p + Vector2(w, w * .55), p + Vector2(w * .6, w), p + Vector2(-w * .6, w), p + Vector2(-w, w * .55)])
		draw_colored_polygon(o, Color(DARK, .42)); o.append(o[0]); draw_polyline(o, Color(CREAM, .22), 1.0 * u, true)
		for e in o.size() - 1:
			var n := maxi(2, int(o[e].distance_to(o[e + 1]) / (6.5 * u)))
			for j in n: draw_line(o[e].lerp(o[e + 1], (j + .2) / n) * .92 + p * .08, o[e].lerp(o[e + 1], (j + .75) / n) * .92 + p * .08, Color(CREAM, .55), 1.3 * u, true)
		match i:
			0:
				for q in 5: wire([Vector2(-.32 + q * .16, -.62 + absf(q - 2) * .06), Vector2(-.05 + q * .025, .05), Vector2(-.30 + q * .15, .62)], p, w * .9, .085, Color(.90, .74, .38))
				wire([Vector2(-.16, .04), Vector2(.16, .04)], p, w * .9, .20, Color(.72, .28, .18))
			1: shape([Vector2(-.30, -.62), Vector2(.30, -.62), Vector2(.30, -.44), Vector2(.10, -.40), Vector2(.04, .66), Vector2(-.04, .66), Vector2(-.10, -.40), Vector2(-.30, -.44)], p, w * .9, Color(.72, .70, .74))
			2:
				shape([Vector2(-.42, -.58), Vector2(.42, -.58), Vector2(.42, -.40), Vector2(-.42, -.40)], p, w * .9, Color(.76, .56, .32)); shape([Vector2(-.42, .40), Vector2(.42, .40), Vector2(.42, .58), Vector2(-.42, .58)], p, w * .9, Color(.76, .56, .32)); shape([Vector2(-.30, -.38), Vector2(.30, -.38), Vector2(.30, .38), Vector2(-.30, .38)], p, w * .9, Color(.72, .28, .18))
				for q in 3: wire([Vector2(-.28, -.20 + q * .20), Vector2(.28, -.26 + q * .20)], p, w * .9, .05, Color(.92, .55, .42))
			3: pass
