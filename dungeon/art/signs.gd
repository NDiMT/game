extends RefCounted
## The board over a door: who waits (its face, painted from the real thing by tools/art/portraits.sh) and what it pays (a small picture and a word). make(offer, door id) gives a Node3D facing +z, 1.9 x 1.45 m.
## offer {kind, lead, pay, risk}. Elite: a crowned frame. Boss: the frame is teeth.
const Files := preload("res://core/files.gd")
const Mats := preload("res://art/mats.gd")
const FACES := ["slime", "bats", "imp", "hound", "watcher", "boulder", "clerk", "it", "shrine", "merchant", "treasure"]
const SIZE := Vector2i(88, 68)
const FACE := Vector2i(72, 46)
const DARK := Color(0.10, 0, 0); const INK := Color(0.0, 0, 0); const PAPER := Color(0.95, 0, 0); const GREY := Color(0.42, 0, 0)
const PAYS := ["skill", "item", "weapon", "gold", "life"]
static var _faces: ImageTexture

static func _icon(c: Control, id: String, at: Vector2i) -> void:
	match id:                                                       # drawn, so that they stay whole at any size
		"skill": for q in [[5, 0, 1, 11], [0, 5, 11, 1], [4, 2, 3, 7], [2, 4, 7, 3], [1, 1, 1, 1], [9, 1, 1, 1], [1, 9, 1, 1], [9, 9, 1, 1]]: _r(c, at, q)
		"item": for q in [[3, 0, 5, 1], [4, 1, 3, 2], [2, 3, 7, 1], [1, 4, 2, 5], [8, 4, 2, 5], [2, 9, 7, 1], [2, 8, 1, 1], [8, 8, 1, 1]]: _r(c, at, q)
		"weapon": for i in 9: _r(c, at, [10 - i, i, 1, 2] if i < 8 else [2, 8, 1, 1]); _r(c, at, [i, i, 2, 1] if i < 8 else [8, 8, 1, 1])
		"gold": for q in [[3, 0, 5, 1], [1, 1, 9, 9], [0, 3, 11, 5], [3, 10, 5, 1]]: _r(c, at, q)
		"life": for q in [[1, 1, 4, 1], [6, 1, 4, 1], [0, 2, 11, 3], [1, 5, 9, 2], [2, 7, 7, 1], [3, 8, 5, 1], [4, 9, 3, 1], [5, 10, 1, 1]]: _r(c, at, q)
	if id == "gold": c.draw_rect(Rect2(at + Vector2i(3, 3), Vector2(2, 2)), PAPER); c.draw_rect(Rect2(at + Vector2i(6, 3), Vector2(2, 2)), PAPER); c.draw_rect(Rect2(at + Vector2i(4, 7), Vector2(3, 1)), PAPER)
	if id == "weapon": c.draw_rect(Rect2(at + Vector2i(0, 7), Vector2(4, 1)), INK); c.draw_rect(Rect2(at + Vector2i(7, 7), Vector2(4, 1)), INK); c.draw_rect(Rect2(at + Vector2i(0, 9), Vector2(2, 2)), INK); c.draw_rect(Rect2(at + Vector2i(9, 9), Vector2(2, 2)), INK)
static func _r(c: Control, at: Vector2i, q: Array) -> void: c.draw_rect(Rect2(at.x + q[0], at.y + q[1], q[2], q[3]), INK)

static func make(offer: Dictionary, id: int) -> Node3D:
	var F: GDScript = load("res://dark/figures.gd") if preload("res://core/look.gd").dark else null
	if F and F.find(F.SIGNS): return F.find(F.SIGNS).make(offer, id)
	var n := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(1.9, 1.9 * SIZE.y / SIZE.x); q.center_offset.y = 0.1; n.mesh = q
	var v := SubViewport.new(); v.size = SIZE; v.disable_3d = true; v.transparent_bg = true; v.render_target_update_mode = SubViewport.UPDATE_ONCE; n.add_child(v); v.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	if _faces == null: var i := Image.new(); if i.load_png_from_buffer(FileAccess.get_file_as_bytes("res://art/signs.png.bin")) == OK: _faces = ImageTexture.create_from_image(i)
	var c := Control.new(); c.size = SIZE; v.add_child(c); c.draw.connect(_draw.bind(c, offer))
	var m := Mats.shader("board"); m.set_shader_parameter("pic", v.get_texture()); m.set_shader_parameter("who", float(Mats.WHO.sign + id)); n.material_override = m
	return n
static func _draw(c: Control, offer: Dictionary) -> void:
	var kind: String = offer.get("kind", "fight"); var face: String = "it" if kind == "boss" else kind if kind in ["shrine", "merchant", "treasure"] else String(offer.get("lead", "")); var at := FACES.find("slime" if face == "slimelet" else face); var pay := String(offer.get("pay", ""))
	var top := 8; var w := SIZE.x
	c.draw_rect(Rect2(4, top, w - 8, 50), PAPER); c.draw_rect(Rect2(6, top + 2, w - 12, 46), DARK)
	for i in 5: c.draw_rect(Rect2(4 + (i * 17) % 79, top + (i * 23) % 47, 2, 3), DARK)                          # worn
	for x in [3, w - 9]: for y in [top - 2, top + 46]: c.draw_rect(Rect2(x, y, 6, 6), PAPER); c.draw_rect(Rect2(x + 1, y + 2, 1, 2), INK); c.draw_rect(Rect2(x + 4, y + 2, 1, 2), INK)
	if at >= 0 and _faces: c.draw_texture_rect_region(_faces, Rect2(8, top + 2, FACE.x, FACE.y), Rect2(at * FACE.x, 0, FACE.x, FACE.y))
	else:
		var f := Files.font("Jacquard24"); var s := f.get_string_size("?", HORIZONTAL_ALIGNMENT_LEFT, -1, 43).x; c.draw_string(f, Vector2(roundf((w - s) * 0.5), top + 39), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 43, PAPER)
	if kind == "elite":                                              # a crown on the frame, and spikes
		for i in 5: var x := w / 2 - 14 + i * 7; for j in 4: c.draw_rect(Rect2(x - j / 2.0, j * 2, 1 + j, 2), PAPER)
		c.draw_rect(Rect2(w / 2 - 16, 7, 33, 4), PAPER); for i in 4: c.draw_rect(Rect2(w / 2 - 11 + i * 7, 8, 2, 2), INK)
	if kind == "boss":
		for i in 12: var h: int = [5, 8, 6, 9][i * 7 % 4]; for j in h: c.draw_rect(Rect2(8 + i * 6 + j / 3.0, top + 2 + j, maxf(1.0, 5 - j * 0.6), 1), PAPER); c.draw_rect(Rect2(8 + i * 6 + j / 3.0, top + 47 - j, maxf(1.0, 5 - j * 0.6), 1), PAPER)
	if pay != "" and kind != "boss":
		var g := Files.font("Jersey10"); var t := pay.capitalize(); var s := g.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x; var has := PAYS.has(pay); var all := s + (15.0 if has else 0.0); var x0 := roundf((w - all) * 0.5)
		c.draw_rect(Rect2(x0 - 5, 51, all + 9, 17), PAPER); c.draw_rect(Rect2(x0 - 3, 50, all + 5, 1), PAPER)
		if has: _icon(c, pay, Vector2i(int(x0), 54))
		c.draw_string(g, Vector2(x0 + (15.0 if has else 0.0), 65), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, INK)
