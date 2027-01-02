extends RefCounted
## The one night over all places outside. dress(view, land) gives a place its stars, hour(view, name) says how late it is; lit(rules) puts the stars that somebody has lit into the picture and joins them.
##   Directions: `az` degrees east of north (north = -z), `alt` degrees up. at(id) is where a star of the eight figures stands, for whoever draws it (rpg/ui/sky.gd).
const Look := preload("res://dark/look.gd")
const Files := preload("res://core/files.gd")
const HOLE := Vector3(0, 31, 8)                                 # az, alt, half as wide as it is: over the cathedral. As in bake/stars.py
const WIDE := 11.5                                             # degrees from the middle of a figure to its edge
const AT := {"blade": Vector2(12, 63), "shield": Vector2(52, 39), "bow": Vector2(92, 52), "fire": Vector2(133, 37), "frost": Vector2(180, 45), "light": Vector2(227, 39), "shadow": Vector2(270, 53), "craft": Vector2(312, 40)}      # they go round the sky once, none in the river's mouth
const HOURS := {"dusk": Vector4(1.0, 0.0, 0.0, 0.92), "night": Vector4(0.10, 0.0, 0.10, 1.0), "late": Vector4(0.0, 0.0, 0.55, 1.05), "dawn": Vector4(0.0, 1.0, 0.8, 0.55)}
const CELLS := 128
const R := 1.05
static var _tex := {}
static var _plain: Image                                        # the night with the eight figures, none of them lit
static var _lit := {}

static func dir(az: float, alt: float) -> Vector3: var a := deg_to_rad(az); var h := deg_to_rad(alt); return Vector3(sin(a) * cos(h), sin(h), -cos(a) * cos(h))
static func data() -> Dictionary: return Files.json("rules/stars.json")
static func figure(id: String, x: float, y: float) -> Vector3:       # a point of a figure's own field (-1..1, y up)
	var c: Vector2 = AT[id]; var f := dir(c.x, c.y); var rt := f.cross(Vector3.UP).normalized(); var up := rt.cross(f); var k := tan(deg_to_rad(WIDE)); return (f + rt * x * k + up * y * k).normalized()
static func at(s: Dictionary) -> Vector3: return figure(str(s.constellation), float(s.x), float(s.y))
static func _picture(n: String) -> Texture2D:
	if not _tex.has(n): _tex[n] = ImageTexture.create_from_image(preload("res://dark/light.gd").picture("res://dark/sky/%s.png.bin" % n))
	return _tex[n]
static func _cell(r: Vector3) -> Vector2: return (Vector2(r.x, r.z) / (1.0 + r.y) / R * 0.5 + Vector2(0.5, 0.5)) * CELLS
static func _figures() -> void:                                 # the seventy two take the places of nameless ones
	if _plain: return
	_plain = _picture("stars").get_image(); _plain.convert(Image.FORMAT_RGBA8); var taken := {}
	for s: Dictionary in data().stars:
		var c := _cell(at(s)); var q := Vector2i(c.floor())
		for x in [-1, 0, 1]: for y in [-1, 0, 1]: var n := q + Vector2i(x, y); if not taken.has(n) and (Vector2(n) + Vector2(0.5, 0.5)).distance_to(c) < 1.3: _plain.set_pixelv(n, Color(0, 0, 0, 0))
		taken[q] = true; _put(_plain, s, 0)
static func _put(i: Image, s: Dictionary, rank: int) -> void: var c := _cell(at(s)); var q := Vector2i(c.floor()); i.set_pixelv(q, Color(c.x - q.x, c.y - q.y, 0.70 if rank == 0 else 1.0, 0.30 if rank == 0 else 0.92))

static func material(view: Node) -> ShaderMaterial: var n: Node = view.get_node_or_null("Sky"); return n.material_override if n else null
static func paint(m: ShaderMaterial, land := true) -> void:
	_figures(); if not _tex.has("now"): _tex.now = ImageTexture.create_from_image(_plain)
	m.set_shader_parameter("stars", _tex.now); m.set_shader_parameter("dust", _picture("dust")); m.set_shader_parameter("vista", _picture("vista")); m.set_shader_parameter("dressed", 1.0); m.set_shader_parameter("land", 1.0 if land else 0.0)
static func dress(view: Node, land := false) -> void: var m := material(view); if m: paint(m, land)      # view: dark/rooms/view.gd (world.view._d)
static func hour(view: Node, name_: String) -> void:
	var m := material(view); if m == null: return
	if not m.get_shader_parameter("dressed"): paint(m, false)
	m.set_shader_parameter("hour", HOURS.get(name_, HOURS.night))
static func lit(rules: Object) -> void:                          # what has been lit shines gold wherever one looks up
	_figures(); var l: Dictionary = rules.get("lit") if rules.get("lit") is Dictionary else {}
	if l == _lit and _tex.has("now"): return
	_lit = l.duplicate(); var i: Image = _plain.duplicate()
	for s: Dictionary in data().stars: if l.has(s.id): _put(i, s, int(l[s.id]))
	if _tex.has("now"): _tex.now.update(i)
	else: _tex.now = ImageTexture.create_from_image(i)
static func pairs(rules: Object = null) -> Array:                  # [star, star it hangs on]: all of them, or only where both are lit
	var by := {}; for s: Dictionary in data().stars: by[s.id] = s
	var o := []; var l: Dictionary = rules.lit if rules else {}
	for s: Dictionary in data().stars: for n: String in s.needs: if by.has(n) and (rules == null or l.has(n) and l.has(s.id)): o.append([by[n], s])
	return o
