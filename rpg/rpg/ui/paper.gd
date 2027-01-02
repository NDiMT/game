extends RefCounted
## A sheet of old paper with something written on it (talk.gd: scraps; bag.gd: the journal). bake: dark/ui/bake/paper.py
const Kit := preload("res://dark/ui/kit.gd")
const INK := Color("2a1812")
const PALE := Color("6d4c36")
static var tex: Texture2D
static func begin() -> void:
	if tex: return
	var i := Image.new(); i.load_png_from_buffer(FileAccess.get_file_as_bytes("res://dark/ui/paper.png.bin")); tex = ImageTexture.create_from_image(i)
static func lay(c: CanvasItem, r: Rect2, tint := Color.WHITE) -> void:      # corners stay, the middle is pulled a little
	begin(); var z := tex.get_size(); r = Rect2(r.position.round(), r.size.round()); var q := Vector2(minf(130, floorf(r.size.x * 0.5)), minf(90, floorf(r.size.y * 0.5)))
	for i in 3: for j in 3:
		var f := Vector2([0.0, q.x, z.x - q.x][i], [0.0, q.y, z.y - q.y][j]); var fs := Vector2([q.x, z.x - 2 * q.x, q.x][i], [q.y, z.y - 2 * q.y, q.y][j]); var p := Vector2([0.0, q.x, r.size.x - q.x][i], [0.0, q.y, r.size.y - q.y][j]); var ps := Vector2([q.x, r.size.x - 2 * q.x, q.x][i], [q.y, r.size.y - 2 * q.y, q.y][j])
		if ps.x > 0.0 and ps.y > 0.0: c.draw_texture_rect_region(tex, Rect2(r.position + p, ps), Rect2(f, fs), tint)
static func _place(a: Vector2) -> Rect2: var w := minf(a.x * 0.74, 440.0 / maxf(0.6, minf(1.0, 1.2 - Kit.one_ * 0.2))); var h := minf(a.y * 0.86, w * 0.62); return Rect2(roundf((a.x - w) * 0.5), roundf((a.y - h) * 0.5), roundf(w), roundf(h))
static func _rows(a: Vector2, lines: Array) -> Array:                 # leaves of rows: "" is a little air
	var r := _place(a); var w := r.size.x * 0.80; var free := floori((r.size.y * 0.80 - Kit.line("head") * 1.7) / Kit.line("aside")); var o := [[]]
	for t: String in lines:
		var l := Kit.lines(t, w, "aside"); if o[-1].size() + l.size() > free and o[-1]: o.append([])
		if o[-1]: o[-1].append("")
		o[-1].append_array(Array(l))
	return o
static func leaves(a: Vector2, _name: String, lines: Array) -> int: return _rows(a, lines).size()
static func sheet(c: CanvasItem, a: Vector2, name: String, lines: Array, k: float, leaf: int, t: float) -> void:
	var r := _place(a); var e := 1.0 - pow(1.0 - k, 3.0); r.position.y += roundf((1.0 - e) * 40.0); var tint := Color(1, 1, 1, k); Kit.fill(c, Rect2(Vector2.ZERO, a), Color(Kit.INK, 0.62 * k)); Kit.glow(c, r.get_center(), r.size.x * 0.66, Color(0.9, 0.5, 0.22, 0.20 * k)); lay(c, r, tint)
	var all := _rows(a, lines); leaf = clampi(leaf, 0, all.size() - 1); var ln := float(Kit.line("aside")); var rows: Array = all[leaf]; var hi := Kit.line("head") * 1.7; for row: String in rows: hi += ln if row != "" else ln * 0.5
	var m := r.get_center().x; var y := r.position.y + maxf(r.size.y * 0.11, (r.size.y - hi) * 0.46) + Kit.line("head") * 0.8; Kit.text(c, name, Vector2(m, y), Color(INK, k), "head", 1); y += Kit.line("head") * 0.42; Kit.hair(c, m - r.size.x * 0.2, y, r.size.x * 0.4, Color(PALE, 0.7 * k)); y += ln * 1.05
	for row: String in rows:
		if row == "": y += ln * 0.5; continue
		Kit.text(c, row, Vector2(m, y), Color(INK, k), "aside", 1); y += ln
	if leaf < all.size() - 1: Kit.stud(c, Vector2(r.end.x - r.size.x * 0.09, r.end.y - r.size.y * 0.11 + sin(t * 4.0)), 5.0, Color(PALE, 0.9 * k))
