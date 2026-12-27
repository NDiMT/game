extends RefCounted
## What everything over the world is drawn with in the dark look: one picture (atlas.png.bin, made by bake/bake.py) with icons, metal, cloth and letters, so that a whole screen is one draw.
## All sizes are art pixels; u(css) says how many of them so many points of the phone are. Every call gets the control it draws on.
##   pic mid(name, place, tint)   icon(name, size) -> the name of the nearest size there is   nine(name, rect, corner) a frame   hang(rect, kind) cloth with its hem
##   text(words, foot, colour, font, align)   fonts: serif (small, any colour)  caps (gold capitals)  big (large ones)  black (the old script)   wide(words, font)   lines(words, width)
const BONE := Color("dccfb0")
const DIM := Color("a08f74")
const ASH := Color("6e6454")
const GOLD := Color("e9b655")
const EMBER := Color("ff8f3c")
const BLOOD := Color("ee4a36")
const COLD := Color("9db7d8")
const SPACE := {"serif": 4, "small": 3, "caps": 6, "caps2": 5, "big": 12, "black": 10}
## The five of everything one finds (game/gear.gd): common uncommon rare epic legendary. Its colour, the cloth it hangs on, and the tint of cloth and iron. rim() and rod(.., rare) draw its metal
const LIGHT := ["b9b2a0", "5fc455", "4f97f0", "b466f0", "ff8a24"]
const CLOTH := ["plain", "fine", "fine", "fine", "cursed"]
const DYE := [Color(1.0, 0.98, 0.92), Color(0.72, 1.25, 0.70), Color(0.70, 1.0, 1.65), Color(1.30, 0.75, 1.75), Color(1.75, 2.6, 0.9)]
const IRON := [Color(1.0, 0.97, 0.88), Color(0.62, 1.35, 0.55), Color(0.52, 1.02, 1.85), Color(1.25, 0.70, 1.85), Color(2.1, 1.12, 0.36)]
static var dpr := 0.0                                           # screen pixels in a point; 0 = ask the machine (dpr= on the command line)
static var tex: Texture2D
static var _at := {}
static var _f := {}
static var _sizes := {}

static func begin() -> void:
	if tex: return
	var i := Image.new(); i.load_png_from_buffer(FileAccess.get_file_as_bytes("res://dark/ui/atlas.png.bin")); tex = ImageTexture.create_from_image(i)
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://dark/ui/atlas.json"))
	for k: String in d.at:
		_at[k] = Rect2(d.at[k][0], d.at[k][1], d.at[k][2], d.at[k][3]); var c := k.rfind("@")
		if c > 0: var n := k.left(c); _sizes[n] = _sizes.get(n, []) + [int(k.substr(c + 1))]
	for n in _sizes: _sizes[n].sort()
	for f: String in d.fonts:
		var g := {}
		for ch: String in d.fonts[f].g: var a: Array = d.fonts[f].g[ch]; g[ch] = [Rect2(a[0], a[1], a[2], a[3]), int(a[4]), int(a[5]) if a.size() > 5 else 0]
		_f[f] = {"base": int(d.fonts[f].base), "g": g}
static func has(n: String) -> bool: return _at.has(n)
static func size(n: String) -> Vector2: return _at[n].size if _at.has(n) else Vector2.ZERO

# ------------------------------------------------------------------ how big
## The picture may be fine or coarse, the words stay as large as they are: the interface has pixels of its own (look.uipx on the glass), each is k pixels of the picture. All places here, in input.gd and in the pages are in pixels of the interface.
static var k := 1.0
static func art(look: Node) -> Vector2: return Vector2(look.ui)
static func to_art(look: Node, p: Vector2) -> Vector2: return p / look.uipx
static func one(look: Node) -> float: return (dpr if dpr > 0.0 else maxf(1.0, DisplayServer.screen_get_scale())) / float(look.uipx)      # pixels of the interface in a point
static func u(look: Node, css: float) -> int: return roundi(css * one(look))
static var _probe: JavaScriptObject
static var inset := Vector4.ZERO                                # what notch and corners take, in points: left top right bottom
static var as_if := Vector4.ZERO                                 # a notch for pictures: notch=left,top,right,bottom (stage.gd)
static func measure(look: Node) -> void:                           # after every change of the window
	k = float(look.uipx) / look.px; inset = as_if; fine = 1.0 / one(look) >= 1.25
	if OS.has_feature("web"):
		var d := JavaScriptBridge.get_interface("document"); var w := JavaScriptBridge.get_interface("window")
		if d == null or w == null or d.body == null: return
		if _probe == null:
			_probe = d.createElement("div"); _probe.style.cssText = "position:fixed;left:0;top:0;visibility:hidden;pointer-events:none;padding:env(safe-area-inset-top) env(safe-area-inset-right) env(safe-area-inset-bottom) env(safe-area-inset-left)"; d.body.appendChild(_probe)
		var s: JavaScriptObject = w.getComputedStyle(_probe); inset = Vector4(float(str(s.paddingLeft)), float(str(s.paddingTop)), float(str(s.paddingRight)), float(str(s.paddingBottom)))
	elif OS.has_feature("mobile"):
		var r := DisplayServer.get_display_safe_area(); var z := DisplayServer.window_get_size(); var k := maxf(1.0, DisplayServer.screen_get_scale())
		inset = Vector4(r.position.x, r.position.y, maxi(0, z.x - r.end.x), maxi(0, z.y - r.end.y)) / k
static func safe(look: Node) -> Rect2:                             # where things may stand
	var l := u(look, maxf(12.0, inset.x)); var t := u(look, maxf(8.0, inset.y)); var r := u(look, maxf(12.0, inset.z)); var b := u(look, maxf(9.0, inset.w * 0.6))
	var a := art(look); return Rect2(l, t, a.x - l - r, a.y - t - b)

# ------------------------------------------------------------------ pictures
static func icon(n: String, s: int) -> String:                    # the largest there is that is not larger than s
	if not _sizes.has(n):
		var i := n.rfind(":"); return icon(n.left(i), s) if i > 1 else ""
	var o: int = _sizes[n][0]
	for k: int in _sizes[n]: if k <= s: o = k
	return "%s@%d" % [n, o]
static func arm(w: Dictionary, s: int) -> String:                  # the icon of a weapon
	var n: String = "w:" + w.fam; var e: String = "" if w.elem == "-" else ":" + w.elem
	if not _sizes.has(n) and not _sizes.has(n + e): return icon("w:sword", s)                          # a family nobody has painted yet
	return icon(n + e, s) if e == "" or _sizes.has(n + e) and _sizes[n + e][0] <= s else icon(n, s)
static func of(c: Dictionary, s: int) -> String:                    # the icon of a card
	if c.id.begins_with("w:"): var p: PackedStringArray = c.id.split(":"); return arm({"fam": p[1], "elem": p[2] if p.size() > 2 else "-"}, s)
	if c.id.begins_with("a:"): var q: PackedStringArray = c.id.split(":"); var o := icon("a:%s:%s" % [q[1], q[2]], s); return o if o != "" else icon({"helm": "hood", "chest": "manners", "hands": "temper", "feet": "shoes"}.get(q[1], "anvil"), s)
	return icon(c.id, s)
static func rim(c: CanvasItem, r: Rect2, rare: int, tint := Color.WHITE) -> void: nine(c, "frame:iron", r, 16, IRON[clampi(rare, 0, 4)] * tint)
static func hue(rare: int) -> Color: return Color(LIGHT[clampi(rare, 0, 4)])                       # of a light; words are a little paler: ink()
static func ink(rare: int) -> Color: return hue(rare).lerp(Color.WHITE, 0.22)
static func arrow(c: CanvasItem, m: Vector2, up: int, beat := 0.0) -> void:                         # better, worse or the same, seen at a glance: 2 and -2 are two arrows, 0 two quiet bars; m the middle, about 18 x 24
	m = m.round()
	if up == 0: for y: float in [-4.0, 2.0]: fill(c, Rect2(m.x - 7, m.y + y - 1, 14, 5), Color(0, 0, 0, 0.75)); fill(c, Rect2(m.x - 6, m.y + y, 12, 3), ASH); return
	var good := up > 0; var tint := Color("6fe35e") if good else Color("ff4d3a"); var d := -1.0 if good else 1.0; var two := absi(up) > 1; glow(c, m, 24, Color(tint, 0.34 + 0.16 * beat)); m.y += roundf(d * beat * 1.5)
	for pass_: int in 2:                                             # its dark edge first
		var g := 1.0 if pass_ == 0 else 0.0; var col := Color(0.01, 0.01, 0.01, 0.9) if pass_ == 0 else tint
		for h: float in [6.0, -4.0] if two else [1.0]:
			for i in 9: var w := 2.0 * (9 - i); var y := m.y + d * (h - 6.0 + i + 1) * 1.0 + d * 3.0; var part_ := Rect2(m.x - w * 0.5 - g, y - g, w + g * 2, 1 + g * 2); fill(c, part_, col if pass_ == 0 else tint.lerp(Color.WHITE, 0.30 * i / 8.0))
		if not two: fill(c, Rect2(m.x - 3 - g, (m.y + 4 if good else m.y - 11) - g, 6 + g * 2, 7 + g * 2), col)
static func pic(c: CanvasItem, n: String, p: Vector2, tint := Color.WHITE) -> void:
	if _at.has(n): var r: Rect2 = _at[n]; c.draw_texture_rect_region(tex, Rect2(p.floor(), r.size), r, tint)
static func mid(c: CanvasItem, n: String, p: Vector2, tint := Color.WHITE) -> void:
	if _at.has(n): var r: Rect2 = _at[n]; c.draw_texture_rect_region(tex, Rect2((p - r.size * 0.5).round(), r.size), r, tint)
static func part(c: CanvasItem, n: String, from: Rect2, to: Rect2, tint := Color.WHITE) -> void: if _at.has(n): c.draw_texture_rect_region(tex, to, Rect2(_at[n].position + from.position, from.size), tint)
static func fill(c: CanvasItem, r: Rect2, col: Color) -> void: c.draw_texture_rect_region(tex, r, Rect2(_at.white.position + Vector2.ONE, Vector2(2, 2)), col)
static func glow(c: CanvasItem, p: Vector2, r: float, col: Color) -> void: c.draw_texture_rect_region(tex, Rect2((p - Vector2(r, r)).round(), Vector2(r, r).round() * 2.0), _at.glow, col)
static func nine(c: CanvasItem, n: String, r: Rect2, k := 16, tint := Color.WHITE) -> void:      # corners as they are, the rest repeated piece by piece
	r = Rect2(r.position.round(), r.size.round()); var s: Vector2 = _at[n].size; var q := Vector2(minf(k, floorf(r.size.x / 2)), minf(k, floorf(r.size.y / 2)))
	var xs := [[0.0, 0.0, q.x]]; var x := q.x; var m := s.x - 2 * k
	while x < r.size.x - q.x: var w := minf(m, r.size.x - q.x - x); xs.append([float(k), x, w]); x += w
	xs.append([s.x - q.x, r.size.x - q.x, q.x]); var ys := [[0.0, 0.0, q.y]]; var y := q.y; m = s.y - 2 * k
	while y < r.size.y - q.y: var h := minf(m, r.size.y - q.y - y); ys.append([float(k), y, h]); y += h
	ys.append([s.y - q.y, r.size.y - q.y, q.y])
	for a: Array in ys: for b: Array in xs: part(c, n, Rect2(b[0], a[0], b[2], a[2]), Rect2(r.position + Vector2(b[1], a[1]), Vector2(b[2], a[2])), tint)
static func hang(c: CanvasItem, r: Rect2, kind := "wide", tint := Color.WHITE) -> void:          # cloth: its lower end, from both sides to the middle
	var n := "cloth:" + kind; var s: Vector2 = _at[n].size; r = Rect2(r.position.round(), r.size.round()); var h := minf(r.size.y, s.y); var y := r.position.y
	if r.size.y > s.y: part(c, n, Rect2(0, 40, 1, 1), Rect2(), tint)
	var w := r.size.x; var a := minf(ceilf(w * 0.62), s.x); var rows := [[s.y - h, y + r.size.y - h, h]]
	var top := r.size.y - h; while top > 0.0: var q := minf(top, 40.0); rows.append([30.0, y + top - q, q]); top -= q
	for o: Array in rows:
		if w <= s.x * 1.5: part(c, n, Rect2(0, o[0], a, o[2]), Rect2(r.position.x, o[1], a, o[2]), tint); part(c, n, Rect2(s.x - (w - a), o[0], w - a, o[2]), Rect2(r.position.x + a, o[1], w - a, o[2]), tint)
		else:
			var x := 0.0
			while x < w: var b := minf(s.x - 24.0, w - x); part(c, n, Rect2(s.x - b if x + b >= w else 12.0, o[0], b, o[2]), Rect2(r.position.x + x, o[1], b, o[2]), tint); x += b
static func rod(c: CanvasItem, x: float, y: float, w: float, metal: Variant) -> void:               # what it hangs from
	var tint: Color = IRON[metal] if metal is int else Color.WHITE; var n: String = "rod:" + (metal if metal is String else "iron"); var s: Vector2 = _at[n].size; var h := floorf(w * 0.5); var p := Vector2(x, y).round(); var e := minf(h, s.x * 0.5)
	part(c, n, Rect2(0, 0, e, s.y), Rect2(p, Vector2(e, s.y)), tint)
	var at := e; while at < w - e: var q := minf(w - e - at, s.x * 0.5 - 14.0); part(c, n, Rect2(14, 0, q, s.y), Rect2(p + Vector2(at, 0), Vector2(q, s.y)), tint); at += q
	part(c, n, Rect2(s.x - e, 0, e, s.y), Rect2(p + Vector2(w - e, 0), Vector2(e, s.y)), tint)
static func ring(c: CanvasItem, p: Vector2, d: float, tint := Color.WHITE) -> float: var k := clampi(roundi(d / 2.0) * 2, 34, 76); k = roundi(k / 4.0) * 4 if k > 60 else k; mid(c, "ring%d" % k, p, tint); return k
static func pie(c: CanvasItem, p: Vector2, r: float, k: float, col: Color) -> void:                 # the part that is still missing, clockwise from the top
	if k <= 0.004: return
	var n := maxi(3, ceili(28.0 * k)); var a := PackedVector2Array([p])
	for i in n + 1: var t := -PI * 0.5 + TAU * (1.0 - k) + TAU * k * i / n; a.append(p + Vector2(cos(t), sin(t)) * r)
	if k > 0.995: a.remove_at(0); a.remove_at(a.size() - 1)
	c.draw_colored_polygon(a, col)

# ------------------------------------------------------------------ words
static var fine := false                                         # a pixel is large on this phone: the smaller of the two hands will do
static func _hand(f: String) -> String: return f if not fine else {"serif": "small", "caps": "caps2"}.get(f, f)
static func line() -> int: return 12 if fine else 14
static func wide(t: String, font := "serif") -> int:
	font = _hand(font)
	var g: Dictionary = _f[font].g; var x := 0
	for ch in t: x += g[ch][1] if g.has(ch) else SPACE[font]
	return maxi(0, x - 1)
static func text(c: CanvasItem, t: String, p: Vector2, col := BONE, font := "serif", align := 0) -> int:      # p: where the foot of the letters stands; align 0 begins there, 1 middle, 2 ends there
	font = _hand(font)
	var f: Dictionary = _f[font]; var w := wide(t, font); var x := roundf(p.x) - (w / 2 if align == 1 else w if align == 2 else 0) - 1; var y := roundf(p.y); var b: int = f.base
	for ch in t:
		if f.g.has(ch): var g: Array = f.g[ch]; var r: Rect2 = g[0]; c.draw_texture_rect_region(tex, Rect2(Vector2(x, y - b + g[2]), r.size), r, col); x += g[1]
		else: x += SPACE[font]
	return w
static func lines(t: String, w: float, font := "serif") -> PackedStringArray:
	var o := PackedStringArray(); var l := ""
	for s in t.split(" ", false):
		var n := s if l == "" else l + " " + s
		if wide(n, font) > w and l != "": o.append(l); l = s
		else: l = n
	if l != "": o.append(l)
	return o
static func block(c: CanvasItem, t: String, p: Vector2, w: float, col := BONE, align := 0, most := 9) -> int:      # several lines; returns how many
	var l := lines(t, w)
	for i in mini(l.size(), most): text(c, l[i], p + Vector2(0, i * line()), col, "serif", align)
	return mini(l.size(), most)
static func tag(c: CanvasItem, t: String, p: Vector2, col := BONE, align := 1) -> Rect2:            # words on a dark strip, for what stands in the world; p the middle (or an end) of its foot
	var w := wide(t) + 16.0; var r := Rect2(roundf(p.x - (w * 0.5 if align == 1 else w if align == 2 else 0.0)), roundf(p.y) - 14, w, 19); nine(c, "tag", r, 9); text(c, t, r.position + Vector2(8, 13 if fine else 14), col); return r
static func key(c: CanvasItem, t: String, p: Vector2) -> float:                                     # a key of the keyboard, p its middle
	var w := maxf(18.0, wide(t) + 10.0); nine(c, "key", Rect2(p.x - w * 0.5, p.y - 9, w, 18), 5); text(c, t, p + Vector2(0, 5), BONE, "serif", 1); return w
