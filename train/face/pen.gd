extends RefCounted
## Draws the interface with what face/make/atlas.py has painted: everything is one picture (face/art/atlas.bin) and two typefaces of our own (face/make/letters.py). Places and sizes in points, u pixels each.
##   begin(canvas, u)   pic(name, middle, size, colour, degrees, squash)   the longer side is `size`; part(name, rect, colour) stretches the middle of a button, a card, a bar, never its corners       along(name, from, to, thick, colour) a stroke from here to there
##   say(text, place, size, colour, mid 0 left .5 middle 1 right, fat, ink)   wide(text, size, fat) -> points      end() writes what was said: all text comes after all pictures of a layer, so the glass is few draws. Call it in between where pictures must lie over text
##   live(seed) -> degrees: what matters is drawn anew six times a second, like the lines of the world
##   warm(n) -> bool   makes n letters for later; true when all are there
const ART := "res://face/art/"
const INK := Color("#1b0d2a"); const CREAM := Color("#fff2d0"); const RED := Color("#e5402b"); const GOLD := Color("#ffc83c"); const TEAL := Color("#2a9d94"); const LILAC := Color("#8a63c4"); const GREEN := Color("#8fd24a"); const ICE := Color("#9fe0f4"); const PALE := Color("#cfc2d8")
const EDGE := {"pill_cream": 17.0, "pill_gold": 17.0, "pill_red": 17.0, "card": 16.0, "card_gold": 16.0, "card_dark": 16.0, "bar": 12.0, "swash": 26.0, "fill": 5.0}
const SMALL := 16; const BIG := 32                                # the sizes the letters are really made in; all others are these, scaled: nothing has to be made while one plays
var c: CanvasItem
var u := 1.0
var tex: ImageTexture
var map: ImageTexture
var at := {}
var fat: FontFile
var thin: FontFile
var t := 0.0
var _said: Array = []
var _warm := 0
func setup() -> void:
	var im := Image.new(); im.load_webp_from_buffer(FileAccess.get_file_as_bytes(ART + "atlas.bin")); im.generate_mipmaps(); tex = ImageTexture.create_from_image(im)
	im = Image.new(); im.load_webp_from_buffer(FileAccess.get_file_as_bytes(ART + "map.bin")); im.generate_mipmaps(); map = ImageTexture.create_from_image(im)
	at = JSON.parse_string(FileAccess.get_file_as_string(ART + "atlas.json")); for k: String in at: var q: Array = at[k]; at[k] = [Rect2(q[0], q[1], q[2], q[3]), float(q[4])]
	fat = _font("head"); thin = _font("say")
func _font(n: String) -> FontFile: var f := FontFile.new(); f.data = FileAccess.get_file_as_bytes("res://face/fonts/%s.ttf.bin" % n); f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY; f.hinting = TextServer.HINTING_NONE; f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED; return f
func begin(canvas: CanvasItem, unit: float) -> void:
	if unit != u: u = unit; _warm = 0
	c = canvas; t = Time.get_ticks_msec() * 0.001; _said.clear()
func live(k := 0.0, much := 1.0) -> float: var n := floorf(t * 6.0) + k * 7.3; return (fposmod(sin(n * 127.1) * 43758.5453, 1.0) - 0.5) * 2.4 * much
func has(n: String) -> bool: return at.has(n)
func pic(n: String, p: Vector2, size: float, col := Color.WHITE, deg := 0.0, squash := Vector2.ONE) -> void:
	if not at.has(n): return
	var r: Rect2 = at[n][0]; var s := r.size * (size / maxf(r.size.x, r.size.y)) * u
	if deg == 0.0 and squash == Vector2.ONE: c.draw_texture_rect_region(tex, Rect2(p * u - s * 0.5, s), r, col); return
	c.draw_set_transform(p * u, deg_to_rad(deg), squash); c.draw_texture_rect_region(tex, Rect2(-s * 0.5, s), r, col); c.draw_set_transform(Vector2.ZERO)
func rect(r: Rect2, col: Color) -> void: var q: Rect2 = at.white[0]; c.draw_texture_rect_region(tex, Rect2(r.position * u, r.size * u), q.grow(-12.0), col)
func part(n: String, r: Rect2, col := Color.WHITE) -> void:
	var s: Rect2 = at[n][0]; var k: float = at[n][1]; var m: float = EDGE.get(n, 12.0); var e := minf(m, minf(r.size.x, r.size.y) * 0.5); var mt := m * k; var my := minf(mt, s.size.y * 0.5 - 1.0)
	var xs := [r.position.x, r.position.x + e, r.end.x - e, r.end.x]; var ys := [r.position.y, r.position.y + e, r.end.y - e, r.end.y]; var us := [s.position.x, s.position.x + mt, s.end.x - mt, s.end.x]; var vs := [s.position.y, s.position.y + my, s.end.y - my, s.end.y]
	for i in 3:
		for j in 3: if xs[i + 1] - xs[i] > 0.05 and ys[j + 1] - ys[j] > 0.05: c.draw_texture_rect_region(tex, Rect2(xs[i] * u, ys[j] * u, (xs[i + 1] - xs[i]) * u, (ys[j + 1] - ys[j]) * u), Rect2(us[i], vs[j], us[i + 1] - us[i], vs[j + 1] - vs[j]), col)
func along(n: String, a: Vector2, b: Vector2, thick: float, col := Color.WHITE, whole := true) -> void:
	var r: Rect2 = at[n][0]; var l := a.distance_to(b); if l < 0.5: return
	if not whole: r.size.x = minf(r.size.x, l / thick * r.size.y)
	c.draw_set_transform(a * u, (b - a).angle()); c.draw_texture_rect_region(tex, Rect2(0, -thick * 0.5 * u, l * u, thick * u), r, col); c.draw_set_transform(Vector2.ZERO)
# ------------------------------------------------------------------ letters
func _px(size: float) -> int: return roundi((SMALL if size <= 17.0 else BIG) * u)
func wide(s: String, size: float, fat_ := true) -> float: var z := _px(size); return (fat if fat_ else thin).get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x * size / z
func say(s: String, p: Vector2, size: float, col := CREAM, mid := 0.5, fat_ := true, ink := 1.0) -> void: if s != "": _said.append([s, p, size, col, mid, fat_, ink])
func end() -> void:
	for pass_ in 2:
		for q: Array in _said:
			if pass_ == 0 and q[6] <= 0.0: continue
			var f: FontFile = fat if q[5] else thin; var z := _px(q[2]); var k: float = q[2] * u / z; var l := f.get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, z); c.draw_set_transform(q[1] * u, 0.0, Vector2(k, k)); var at_ := Vector2(-l.x * q[4], z * 0.345)
			if pass_ == 0: c.draw_string_outline(f, at_, q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, z, _rim(z), Color(INK, q[3].a * q[6]))
			else: c.draw_string(f, at_, q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, z, q[3])
	if _said: c.draw_set_transform(Vector2.ZERO); _said.clear()
func _rim(z: int) -> int: return maxi(2, roundi(z * 0.30))
const ALL := "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789.,!?'-+:%/()x&"
func warm(n: int) -> bool:
	var k := ALL.length(); var l := [[fat, SMALL], [thin, SMALL], [fat, BIG]]
	for i in n:
		if _warm >= k * l.size(): return true
		var q: Array = l[_warm / k]; var s := ALL[_warm % k]; var z := roundi(q[1] * u); c.draw_string_outline(q[0], Vector2(-900, -900), s, HORIZONTAL_ALIGNMENT_LEFT, -1, z, _rim(z), Color.WHITE); c.draw_string(q[0], Vector2(-900, -900), s, HORIZONTAL_ALIGNMENT_LEFT, -1, z); _warm += 1
	return false
