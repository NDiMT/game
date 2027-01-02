extends RefCounted
## The ship's fittings: one sheet of pictures (face/bake -> atlas.webp.bin, atlas.json), two letters, the size of a point and the safe edges of the phone. Everything on the glass is drawn with face/sheet.gd out of this.
##   u   pixels of one point of the face (grows a little on a big window)      w  the glass in points      safe  [left, top, right, bottom] in points: notch, round corners, the bar of the phone
##   at(name) -> Rect2 in the sheet      font("say" | "head")      wide(text, size, font) in points      lines(text, width, size, font) -> [...]
const Input_ := preload("res://core/input.gd")
const CREAM := Color("fff0d8")
const GOLD := Color("ffd07a")
const DIM := Color("c0aed0")
const BAD := Color("ff8f74")
const GOOD := Color("b4e48c")
const INK := Color(0.07, 0.045, 0.11)
const SIZES := {"say": [11, 13, 15, 18, 22], "head": [15, 19, 25, 34]}
var atlas: Texture2D
var rects := {}
var u := 1.0
var w := Vector2(844, 390)
var px := Vector2.ZERO
var safe := [0.0, 0.0, 0.0, 0.0]
var say: FontFile
var head: FontFile
var _wide := {}
var _todo: Array = []
func setup() -> void:
	var i := Image.new(); i.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://face/atlas.webp.bin")); i.generate_mipmaps(); atlas = ImageTexture.create_from_image(i)
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://face/atlas.json")); for n: String in j: rects[n] = Rect2(j[n][0], j[n][1], j[n][2], j[n][3])
	say = _font("say"); head = _font("head")
func _font(n: String) -> FontFile: var f := FontFile.new(); f.data = FileAccess.get_file_as_bytes("res://face/fonts/%s.ttf.bin" % n); f.hinting = TextServer.HINTING_NONE; f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED; f.keep_rounding_remainders = false; return f
func font(n: String) -> FontFile: return head if n == "head" else say
func at(n: String) -> Rect2: return rects.get(n, Rect2())
func has(n: String) -> bool: return rects.has(n)
## Measures the glass; true when something has changed
var _js: Object
var _seen := 0
func measure(hud: Control) -> bool:
	var p := hud.size; if p == px and _seen > 0: return false
	px = p; _seen += 1; _wide.clear(); var q := Input_.unit(); u = q * clampf(minf(p.y / q / 390.0, p.x / q / 700.0), 0.94, 1.42); w = p / u; safe = [0.0, 0.0, 0.0, 0.0]
	if OS.has_feature("web"):
		var net := JavaScriptBridge.get_interface("Net"); var t: String = str(net.edges()) if net else ""      # left,top,right,bottom; the page counts a turned picture in
		var l := t.split(","); if l.size() == 4: for i in 4: safe[i] = float(l[i]) * q / u
	for i in 4: safe[i] = minf(float(_test[i]) if _test else safe[i], 60.0)
	_ask_letters(); return true
var _test: Array = []
## Letters are drawn into the font's own picture before anybody needs them: some each frame
func _ask_letters() -> void:
	_todo.clear(); for n: String in SIZES: for s: int in SIZES[n]: for a in [[32, 64], [65, 90], [97, 126]]: _todo.append([n, pix(s), a[0], a[1]])
func letters() -> bool:                                        # true: all there
	if _todo.is_empty(): return true
	var q: Array = _todo.pop_back(); font(q[0]).render_range(get_rid_(), Vector2i(q[1], 0), q[2], q[3]); return _todo.is_empty()
func get_rid_() -> int: return 0
func pix(s: float) -> int: return maxi(8, roundi(s * u))
func size_of(s: float, f: String) -> int:                       # only the sizes that are there
	var o: int = SIZES[f][0]; for q: int in SIZES[f]: if q <= s + 0.5: o = q
	return o
func wide(t: String, s: float, f := "say") -> float:
	var k := [t, s, f]; if not _wide.has(k): _wide[k] = font(f).get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, pix(size_of(s, f))).x / u
	return _wide[k]
func lines(t: String, width: float, s: float, f := "say") -> Array:
	var k := [t, s, f, width]; if _wide.has(k): return _wide[k]
	if _wide.size() > 900: _wide.clear()
	var o := []
	for part: String in t.split("\n"):
		var l := ""
		for q: String in part.split(" "):
			var n := q if l == "" else l + " " + q
			if l != "" and font(f).get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, pix(size_of(s, f))).x > width * u: o.append(l); l = q
			else: l = n
		o.append(l)
	_wide[k] = o; return o
