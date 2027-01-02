extends SceneTree
## The glass of the great windows (dark/rooms/kit.gd win0 win1 win2) in the colours of each place: 124 x 189 squares of 5 cm -> dark/tex/glass_<window>_<place>.png.bin
##   godot --headless --path . -s dark/tools/glass.gd      rgb = half of what a pane does to the light, .5 grey = fallen out; alpha 0 nothing there, .5 lead, 1 glass
const W := 3.1; const H := 9.45
const TONES := {                                                 # strong, strong 2, deep, deep 2, gold, pale; how much is left
	"nave": [[Color(1.0, 0.07, 0.05), Color(0.78, 0.03, 0.05), Color(1.0, 0.16, 0.06)], [Color(0.10, 0.28, 0.92), Color(0.06, 0.38, 0.78), Color(0.11, 0.17, 0.66)], Color(1.0, 0.62, 0.14), Color(0.30, 0.44, 0.44), 0.62],
	"cistern": [[Color(0.30, 0.95, 0.16), Color(0.14, 0.70, 0.18), Color(0.55, 0.90, 0.10)], [Color(0.05, 0.38, 0.30), Color(0.04, 0.26, 0.24), Color(0.10, 0.45, 0.24)], Color(0.85, 0.80, 0.24), Color(0.34, 0.46, 0.36), 0.50],
	"archive": [[Color(1.0, 0.30, 0.04), Color(0.85, 0.14, 0.03), Color(1.0, 0.45, 0.08)], [Color(0.42, 0.10, 0.03), Color(0.30, 0.07, 0.03), Color(0.55, 0.20, 0.05)], Color(1.0, 0.74, 0.30), Color(0.58, 0.48, 0.34), 0.56]}
var rng := RandomNumberGenerator.new()
func pick(a: int, b: int, c: int) -> float: rng.seed = a * 7349 + b * 911 + c * 31 + 17; rng.randf(); return rng.randf()
func _init() -> void:
	for place: String in TONES:
		for w in 3: draw(w, place).save_png("res://dark/tex/x.png"); DirAccess.rename_absolute("res://dark/tex/x.png", "res://dark/tex/glass_win%d_%s.png.bin" % [w, place])
	quit()
## what is at (x, y): [colour, is it lead, cell, how strongly it holds]
func lozenge(x: float, y: float, T: Array, q: float) -> Array:
	var u := (x + y * 0.62) / 0.40; var v := (x - y * 0.62) / 0.40; var cell := Vector2i(floori(u), floori(v)); var z := pick(cell.x, cell.y, 5)
	return [T[2] if z > 0.95 else T[0][0] if z > 0.90 else T[1][1] if z > 0.80 else (T[3] as Color).darkened(0.3 * z), fposmod(u, 1.0) < 0.14 or fposmod(v, 1.0) < 0.14, cell, q]
func pane(w: int, x: float, y: float, T: Array) -> Array:
	var A: Array = T[0]; var B: Array = T[1]; var c := Color.WHITE; var lead := false; var cell := Vector2i.ZERO; var hold := 0.0
	if w == 0:
		var o := Vector2(x, y - 7.6); var r := o.length(); var s2 := Vector2(absf(x) - W / 2.0, y - 5.8); var r2 := s2.length()
		if r < 0.98: var an := fposmod(o.angle(), TAU) / TAU * 6.0; cell = Vector2i(int(an * 2.0), int(r * 5.0) + 90); c = T[2] if r < 0.17 else A[int(an) % 3] if r < 0.70 else B[int(an * 3.0) % 3]; lead = absf(r - 0.70) < 0.035 or absf(r - 0.17) < 0.03; hold = 0.30
		elif r2 < 0.52: var an := fposmod(s2.angle(), TAU) / TAU * 8.0; cell = Vector2i(int(an) + (20 if x > 0 else 0), int(r2 * 6.0) + 60); c = T[2] if r2 < 0.12 else B[int(an) % 3] if r2 < 0.36 else A[int(an) % 3]; lead = absf(r2 - 0.36) < 0.03; hold = 0.2
		elif y > 5.1: cell = Vector2i(floori(x / 0.34), floori(y / 0.30)); var q := pick(cell.x, cell.y, 3); c = B[int(q * 3.0)] if q < 0.62 else A[int(q * 9.0) % 3]; lead = fposmod(x, 0.34) < 0.05 or fposmod(y, 0.30) < 0.05; hold = 0.12
		else:
			var lx := fposmod(x + W, W / 2.0); var e := minf(lx, W / 2.0 - lx)
			if e < 0.24: cell = Vector2i(floori((x + W) / (W / 4.0)) + 40, floori(y / 0.36)); c = A[absi(cell.y) % 3] if (cell.x + cell.y) % 2 == 0 else B[absi(cell.y) % 3]; lead = absf(e - 0.24) < 0.035 or fposmod(y, 0.36) < 0.05; hold = 0.18
			else: return lozenge(x, y, T, -0.32)
	elif w == 1:                                                     # five who stand one beside the other, each under his lancet
		var f := (x + W) / (W * 2.0 / 5.0); var i := clampi(int(f), 0, 4); var u := (f - i - 0.5) * 1.24; var top: float = [4.4, 5.6, 6.7, 5.6, 4.4][i]; var g := y - (top - 3.6); var id := i * 50
		var halo := Vector2(u, g - 2.75).length(); var head := Vector2(u * 1.25, g - 2.72).length(); var half := lerpf(0.47, 0.20, clampf(g / 2.45, 0.0, 1.0)); hold = 0.12 if y > 3.0 else 0.0
		if absf(u) > 0.53: cell = Vector2i(id + (1 if u > 0 else 0), floori(y / 0.32)); c = A[absi(cell.y) % 3] if (cell.x + cell.y) % 2 == 0 else T[2] if cell.y % 3 == 0 else B[0]; lead = absf(u) < 0.555 or fposmod(y, 0.32) < 0.05
		elif g > 0.0 and head < 0.17: cell = Vector2i(id + 2, 99); c = (T[3] as Color).lightened(0.35); lead = absf(head - 0.17) < 0.025 or (absf(absf(u) - 0.055) < 0.03 and absf(g - 2.76) < 0.03) ; hold = 0.22
		elif g > 0.0 and halo < 0.36: cell = Vector2i(id + 3, 98); c = T[2]; lead = absf(halo - 0.35) < 0.03; hold = 0.22
		elif g > 0.0 and g < 2.52 and absf(u) < half:                      # robe, a stripe down the middle, folded hands
			var hand := Vector2(u, (g - 1.75) * 0.7).length(); cell = Vector2i(id + 4 + (2 if absf(u) < half * 0.32 else 0 if u < 0 else 1), floori(g / 0.42))
			c = A[i % 3] if absf(u) > half * 0.32 else B[(i + 1) % 3]; if i % 2: c = B[i % 3] if absf(u) > half * 0.32 else T[2]
			if hand < 0.13: c = (T[3] as Color).lightened(0.3); cell = Vector2i(id + 9, 7)
			lead = absf(absf(u) - half * 0.32) < 0.025 or absf(absf(u) - half) < 0.03 or fposmod(g + absf(u) * 0.5, 0.42) < 0.045 or absf(hand - 0.13) < 0.02; hold = 0.10
		elif g <= 0.0 or g > 3.3: return lozenge(x, y, T, -0.2 if g < 0.0 else 0.1)
		else: cell = Vector2i(floori(x / 0.22), floori(y / 0.26)); var q := pick(cell.x, cell.y, 4); c = B[int(q * 3.0)].darkened(0.25 * q); lead = fposmod(x, 0.22) < 0.045 or fposmod(y, 0.26) < 0.045
	else:                                                            # the wheel: petals round an eye
		var o := Vector2(x, y - 5.55); var r := o.length(); var an := fposmod(o.angle(), TAU) / TAU * 12.0; var i := int(an); var q := fposmod(an, 1.0)
		if r < 0.62: var iris := r < 0.24; cell = Vector2i(200, int(r * 9.0)); c = B[2] if r < 0.10 else T[2] if iris else A[1]; lead = absf(r - 0.24) < 0.03 or (r > 0.24 and fposmod(an * 2.0, 1.0) < 0.10); hold = 0.4
		elif r < 2.55:
			var ring := int((r - 0.62) / 0.48); cell = Vector2i(i, ring + 40); c = (A[ring % 3] if i % 2 else B[ring % 3]) if ring < 3 else (T[2] if i % 3 == 0 else B[i % 3]); lead = fposmod(r - 0.62, 0.48) < 0.045 or (ring >= 1 and absf(q - 0.5) < 0.03); hold = 0.16 if i in [2, 3, 4, 8, 9, 10] else -0.16
		elif y > 2.75: cell = Vector2i(floori(x / 0.34), floori(y / 0.30)); c = B[int(pick(cell.x, cell.y, 3) * 3.0)]; lead = fposmod(x, 0.34) < 0.05 or fposmod(y, 0.30) < 0.05; hold = 0.1
		else: return lozenge(x, y, T, -0.12)
	return [c, lead, cell, hold]
func draw(w: int, place: String) -> Image:
	var T: Array = TONES[place]; var img := Image.create_empty(124, 189, false, Image.FORMAT_RGBA8); var n := FastNoiseLite.new(); n.seed = 4 + w * 7 + place.length(); n.frequency = 0.040; n.fractal_octaves = 2
	for j in 189:
		for i in 124:
			var x := -W + (i + 0.5) / 124.0 * W * 2.0; var y := H * (1.0 - (j + 0.5) / 189.0); var p := pane(w, x, y, T); var cell: Vector2i = p[2]
			var gone := n.get_noise_2d(i, j) * 0.75 + 0.5 + (pick(cell.x, cell.y, 9) - 0.5) * 0.55 > float(T[4]) + float(p[3]) + 0.08 * smoothstep(0.0, 1.0, absf(x) / W)
			if gone: img.set_pixel(i, j, Color(0.5, 0.5, 0.5, 0.0))
			elif p[1]: img.set_pixel(i, j, Color(0.02, 0.02, 0.02, 0.5))
			else: var c: Color = p[0]; var t := 0.75 + 0.45 * pick(cell.x, cell.y, 21) - 0.12 * float((i + j) % 2); img.set_pixel(i, j, Color(c.r * t * 0.62, c.g * t * 0.62, c.b * t * 0.62, 1.0))
	return img
