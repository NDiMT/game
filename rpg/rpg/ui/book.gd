extends "res://dark/ui/page.gd"
## The book of the dead: one page on the left, eight lines on it, and on the right whoever is written there, alive in candle light. Any line may be touched, in any order; what was not touched Odo has filled in by eye (pale ink).
## BLOT THE PAGE is always there. Words: story/create.json.   signal done(made)   made = {name, body, class, origin, build, age, look {words of dark/people/flesh.gd}, wears}
signal done(made: Dictionary)
signal closed
const Files := preload("res://core/files.gd")
const Look_ := preload("res://dark/look.gd")
const Light := preload("res://dark/light.gd")
const Person := preload("res://dark/people/person.gd")
const Flesh := preload("res://dark/people/flesh.gd")
const Shape := preload("res://dark/nave/shape.gd")
const Coffin := preload("res://dark/places/graveyard/coffin.gd")
const Night := preload("res://dark/sky/sky.gd")
const Paper := preload("res://rpg/ui/paper.gd")
const Rules := preload("res://rules/rules.gd")
const U := Vector3.UP
const LINES := [["name", "The name"], ["build", "As {he} was"], ["age", "Aged"], ["face", "Face"], ["hair", "Hair"], ["marks", "Marks"], ["origin", "Born"], ["class", "Laid down with"]]
const HERS := ["Maren", "Ilse", "Bette", "Tilda"]
const FACES := [["plain", "hawk-nosed", "broad", "hollow", "round", "fine", "often broken", "long"], ["plain", "sharp", "strong", "hollow", "round", "fine", "hawk-nosed", "long"]]
const SKINS := ["fair", "sallow", "olive", "brown", "dark", "darker", "black", "ruddy"]
const EYES := ["dark", "brown", "hazel", "green", "blue", "grey", "amber"]
const HAIR := ["", "crop", "swept", "mop", "parted", "curls", "tight", "thin", "sleek", "long", "bob", "tail", "braid", "bun"]
const STYLES := {"": "none", "crop": "cropped", "swept": "swept back", "mop": "a mop", "parted": "parted", "curls": "curls", "tight": "tight curls", "thin": "thinning", "sleek": "sleek", "long": "long", "bob": "to the chin", "tail": "tied back", "braid": "a braid", "bun": "a bun"}
const HUES := ["black", "dark", "brown", "light brown", "fair", "copper", "grey", "white", "russet"]
const BEARDS := ["clean", "a day old", "stubble", "short", "long", "at the chin", "moustache", "whiskers"]
const SCARS := {"none": 0, "brow": 1, "cheek": 2, "mouth": 3, "burn": 4}
const FAR := 29.0
var input: Node
var made := {}                                                  # the words of the page
var skin := {}                                                  # the same as numbers for flesh.gd
var row := ""                                                   # the line that is open
var touched_ := {}
var n: Node3D
var _set := Node3D.new()
var _light: Node
var _flame: Node3D
var _candle := -1
var _air := {}
var _was := {}
var _dome: MeshInstance3D
var _turn := 0.35
var _spin := 0.0
var _pull := {}
var _near := 0.0                                                # 0 the whole figure .. 1 the face
var _say := ""                                                  # what Odo says
var _said := 0.0
var _wet := {}                                                  # line -> s since it was written
var _keys := false
var _blot := -1.0
var _in := 0.0
var _busy := 0
var _todo := ""
var _d := {}
var _rng := RandomNumberGenerator.new()
var _weapon := {}
var _eyed := false                                               # he has written what he saw: the goods lie there too

func setup(look_: Node) -> void:
	start(look_); input = look.get_parent().get("input"); texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR; Paper.begin(); _rng.randomize(); _d = Files.json("story/create.json"); _by_eye(); _room(); _build()
	row = "name"; _speak(_screen("name").odo)
func at_door() -> bool: return false
func _screen(id: String) -> Dictionary:
	for s: Dictionary in _d.screens: if s.id == id: return s
	return {}
func _option(id: String, what: String) -> Dictionary:
	for o: Dictionary in _screen(id).get("options", []): if o.id == what: return o
	return {}
func _words(t: String) -> String:
	var w: bool = made.body == "woman"; return t.replace("{He}", "She" if w else "He").replace("{he}", "she" if w else "he").replace("{him}", "her" if w else "him").replace("{his}", "her" if w else "his").replace("{name}", made.name)
## What an undertaker sees at a glance: somebody who hangs together
func _by_eye() -> void:
	if not touched_.has("body"): made.body = "woman" if _rng.randf() < 0.5 else "man"
	var w: bool = made.body == "woman"
	if not touched_.has("name") and not made.has("name"): made.name = ""
	if not touched_.has("build"): made.build = ["slight", "middling", "middling", "broad"][_rng.randi() % 4]
	if not touched_.has("age"): made.age = ["young", "grown", "grown", "worn"][_rng.randi() % 4]
	if not touched_.has("face"): skin.face = _rng.randi() % 8; skin.mix = [_rng.randi() % 8, 0.25]; skin.skin = [0, 1, 2, 3, 4, 7][_rng.randi() % 6]; skin.eyes = _rng.randi() % 7 if skin.skin in [0, 1, 7] else _rng.randi() % 3
	if not touched_.has("hair"):
		skin.hair = (["swept", "parted", "curls", "long", "bob", "tail", "braid", "bun"] if w else ["crop", "swept", "mop", "parted", "curls", "sleek", "tail"])[_rng.randi() % (8 if w else 7)]
		skin.haircol = ([6, 7][_rng.randi() % 2] if made.age == "worn" else [1, 2, 3, 4, 5, 8][_rng.randi() % 6]) if skin.skin in [0, 1, 7] else 6 if made.age == "worn" else [0, 1][_rng.randi() % 2]; skin.beard = 0 if w else [0, 1, 2, 3, 3, 5, 6][_rng.randi() % 7]
	if not touched_.has("marks"): made.marks = "none" if _rng.randf() < 0.6 else ["brow", "cheek", "mouth"][_rng.randi() % 3]
	if not touched_.has("origin"): made.origin = ["parish", "river", "hills", "coast", "road"][_rng.randi() % 5]
	if not touched_.has("class"): made["class"] = made.get("class", "knight")
func _flesh() -> Dictionary:
	var o := skin.duplicate(); var sc: int = SCARS[made.marks]; o.body = 1 if made.body == "woman" else 0; o.age = {"young": 0.0, "grown": 0.34, "worn": 0.82}[made.age]; o.scar = [0, 1, 8, 2, 4][sc]
	o.broad = {"slight": 0.91, "middling": 1.0, "broad": 1.12}[made.build]; o.tall = {"slight": 0.985, "middling": 1.0, "broad": 1.025}[made.build]; if o.body == 1: o.beard = 0
	o.rest = {"smile": 0.12, "browl": 0.12, "browr": 0.06}; return o

# ------------------------------------------------------------------ the room: a wall of boards, a coffin that stands and waits, a window with the town in it
class Glow extends Shape:
	func gone(_p: Vector3) -> float: return 1.0
func _room() -> void:
	Light.begin(); look.world.add_child(_set); _set.position = Vector3(0, 900, 0); _set.rotation.y = deg_to_rad(15.0); var stone: ShaderMaterial = Look_.shader("world"); stone.set_shader_parameter("stone_tone", Vector3(0.16, 0.15, 0.14)); stone.set_shader_parameter("mossy", -1.0)
	var s := Shape.new(); s.kind = 4; s.id = 9; var back := -1.45; var x := -3.4; var i := 0
	while x < 3.4:                                                   # boards; a window is left open between them
		var w := 0.19 + 0.05 * sin(i * 2.3); var m := x + w * 0.5; s.ao = 0.34 + 0.16 * absf(sin(i * 1.7)); var z := back + 0.012 * sin(i * 3.1)
		if m > 0.84 and m < 1.62: s.flat(Vector3(x, 0, z), U * 1.02, Vector3(w - 0.006, 0, 0), Vector3.BACK, 8, 1, Vector2(i * 1.3, i * 0.37)); s.flat(Vector3(x, 2.32, z), U * 1.2, Vector3(w - 0.006, 0, 0), Vector3.BACK, 6, 1, Vector2(i * 1.3 + 2.32, i * 0.37))
		else: s.flat(Vector3(x, 0, z), U * 3.5, Vector3(w - 0.006, 0, 0), Vector3.BACK, 18, 1, Vector2(i * 1.3, i * 0.37))
		x += w; i += 1
	s.ao = 0.9
	for q: Array in [[Vector3(1.23, 1.00, back + 0.05), Vector3(0.49, 0.035, 0.10)], [Vector3(1.23, 2.34, back + 0.03), Vector3(0.47, 0.045, 0.06)], [Vector3(0.81, 1.67, back + 0.03), Vector3(0.045, 0.70, 0.06)], [Vector3(1.65, 1.67, back + 0.03), Vector3(0.045, 0.70, 0.06)], [Vector3(1.23, 1.67, back + 0.01), Vector3(0.016, 0.66, 0.02)], [Vector3(1.23, 1.80, back + 0.01), Vector3(0.40, 0.014, 0.02)], [Vector3(-1.3, 2.75, back + 0.08), Vector3(2.2, 0.07, 0.08)]]: s.box(q[0], Basis.from_scale(q[1]), 0.006)
	for k in 18: s.ao = 0.55 + 0.2 * absf(sin(k * 2.1)); s.flat(Vector3(-3.4, 0.002 * (k % 3), back + k * 0.24), Vector3(6.8, 0, 0), Vector3(0, 0, 0.235), U, 14, 1, Vector2(k * 0.7, k * 0.24))
	s.ao = 1.0; s.box(Vector3(-0.62, 0.40, -0.42), Basis.from_scale(Vector3(0.17, 0.40, 0.15)), 0.012); s.box(Vector3(-0.62, 0.82, -0.42), Basis.from_scale(Vector3(0.20, 0.020, 0.18)), 0.008)      # a box on end, his candle on it
	s.id = 11; s.lathe(Vector3(-0.60, 0.84, -0.40), [[0.055, 0.0], [0.058, 0.012], [0.030, 0.022], [0.028, 0.17], [0.022, 0.182], [0.0, 0.180]], 14)
	var mi := MeshInstance3D.new(); mi.mesh = s.mesh(); mi.material_override = stone; _set.add_child(mi)
	var co: Node3D = Coffin.new(); _set.add_child(co); co.setup(stone); co.lid(0.0); co.position = Vector3(-0.42, 1.04, back + 0.52); co.basis = Basis(U, PI) * Basis(Vector3.RIGHT, deg_to_rad(-83)); co.top.visible = false; co.glow(0.0)
	var hot: ShaderMaterial = stone.duplicate(); hot.set_shader_parameter("town", Vector3(9.0, 1.0, 0.0)); var g := Glow.new(); g.kind = 15; g.id = 11; g.lathe(Vector3.ZERO, [[0.0, 0.0], [0.0075, 0.010], [0.0095, 0.022], [0.0065, 0.042], [0.0, 0.066]], 9); _flame = MeshInstance3D.new(); _flame.mesh = g.mesh(); _flame.material_override = hot; _flame.position = Vector3(-0.60, 1.026, -0.40); _set.add_child(_flame)
	_dome = MeshInstance3D.new(); var b := SphereMesh.new(); b.radius = 60; b.height = 120; b.radial_segments = 24; b.rings = 12; _dome.mesh = b; _dome.custom_aabb = AABB(Vector3.ONE * -500, Vector3.ONE * 1000); var sky: ShaderMaterial = Look_.shader("heaven"); _dome.material_override = sky; _set.add_child(_dome); Night.paint(sky, true); sky.set_shader_parameter("hour", Night.HOURS.dusk)
	_light = Light.new(); _set.add_child(_light); _light.moon = Color.BLACK; _light.ambient = Color(0.020, 0.026, 0.042); _light.wet = Vector4(-9, 0, 0, 0); _light.every = 2
	var P := func(p: Vector3) -> Vector3: return _set.transform * p
	_candle = _light.lamp(P.call(Vector3(-1.15, 1.55, 0.80)), Color(1.0, 0.64, 0.33), 9.0, 7.0, true, 0.5, false); _light.lamp(P.call(Vector3(1.25, 1.95, -0.75)), Color(0.40, 0.60, 1.0), 7.0, 4.5, false, 0.0, false)
	_light.lamp(P.call(Vector3(1.6, 1.8, 1.7)), Color(0.50, 0.66, 1.0), 3.4, 5.0, false, 0.0, false); _light.lamp(P.call(Vector3(-0.60, 1.12, -0.36)), Color(1.0, 0.58, 0.26), 1.5, 2.2, false, 0.4, false)
	for k: String in ["fog", "mist", "dense", "lift", "abyss"]: _air[k] = look.air.get_shader_parameter(k)
	for k: String in ["fog", "mist", "dense"]: look.air.set_shader_parameter(k, 0.0)
	look.air.set_shader_parameter("lift", 880.0); look.air.set_shader_parameter("abyss", Vector4.ZERO); _was = {"fov": look.fov, "cam": look.cam.transform}
	n = Person.new(); _set.add_child(n)
func _build() -> void:                                            # one face more or less costs a moment, so only once a picture
	n.make(_flesh(), "linen"); _hold()
func _hold() -> void:
	var c: String = made["class"]
	if not _weapon.has(c): var r: RefCounted = Rules.new(); r.new_hero({"class": c, "name": "x"}); _weapon[c] = str(r.held().id)
	n.arm(_weapon[c] if touched_.has("class") or row == "class" or _eyed else "")
func _leave() -> void:
	for k: String in _air: look.air.set_shader_parameter(k, _air[k])
	_air = {}; look.fov = _was.fov
	if is_instance_valid(_set): n._fresh = 0; _set.queue_free()
func _exit_tree() -> void: if _air: _leave()

# ------------------------------------------------------------------ each frame
func _process(dt: float) -> void:
	super(dt); if n == null or not _air: return
	dt = minf(dt, 0.05); _in += dt; _said += dt; for k: String in _wet: _wet[k] += dt
	if _in < 0.8: look.fade = 1.0 - smoothstep(0.1, 0.8, _in)
	if _todo != "": var t := _todo; _todo = ""; if t == "body": _build()
	_turn += _spin * dt; _spin *= exp(-dt * 3.0); if _pull.is_empty() and absf(_spin) < 0.05: _turn = lerp_angle(_turn, 0.35 if _near < 0.5 else {"none": 0.2, "brow": 0.3, "cheek": 0.3, "mouth": 0.2, "burn": 0.3}[made.marks] if row == "marks" else 0.12, 1.0 - exp(-dt * 0.9))
	_near = lerpf(_near, 1.0 if row in ["face", "hair", "marks"] else 0.0, 1.0 - exp(-dt * 3.6)); n.rotation.y = _turn + 0.03 * sin(_t * 0.5)
	var a := Kit.art(look); var ph: float = 1.8 * n.scale.y * n._size; var at_y := lerpf(ph * 0.52, ph * 0.905, _near); var high := lerpf(2.28, 0.62, _near); var far := high * 0.5 / tan(deg_to_rad(FAR) * 0.5); var wide := high * a.x / a.y
	var mid := (_page_rect().end.x + a.x - _side()) * 0.5 / a.x; var off := (mid - 0.5) * wide; var eye := Vector3(-off, at_y + 0.10 * (1.0 - _near) + sin(_t * 0.4) * 0.004, far)
	look.cam.global_transform = _set.global_transform * Transform3D(Basis(Vector3.RIGHT, -0.10 * (1.0 - _near) / far), eye); look.fov = FAR; look.cam.fov = FAR
	n.look_at_point(look.cam.global_position if _near > 0.4 or fmod(_t, 9.0) > 5.5 else _set.transform * Vector3(-1.2, 1.35, 3.0)); n.pose(0.0, dt)
	var fl := 0.86 + 0.10 * sin(_t * 9.0) * sin(_t * 5.3) + 0.05 * sin(_t * 17.0); _flame.scale = Vector3(1.0, 0.85 + fl * 0.3, 1.0); _light.power(_candle, lerpf(6.6, 2.7, _near) * fl); _light.bodies = n.capsules(); _light.tick(dt, look.cam.global_position)
	if _blot >= 0.0:
		var was := _blot; _blot += dt
		if was < 0.75 and _blot >= 0.75: _noise("lid", 0.0)
		if was < 1.35 and _blot >= 1.35: _noise("door_shut", -4.0)
		if _blot > 1.75: _blot = -9.0; look.fade = 1.0; var m := _made_(); _leave(); done.emit(m)
	if _blot <= -9.0: look.fade = 1.0
func _made_() -> Dictionary: return {"name": made.name, "body": made.body, "class": made["class"], "origin": made.origin, "build": made.build, "age": made.age, "look": _flesh(), "wears": "linen"}
func _noise(w: String, db := 0.0, o := {}) -> void: var s: Variant = look.get_parent().get("sound"); if s: s.say(w, null, db, o)
func _speak(t: String) -> void: _say = _words(t); _said = 0.0; _noise("mur_old", -3.0, {"gap": 0.4})
func _echo(id: String, o: Dictionary = {}) -> void:
	var e: Variant = o.get("echo", _screen(id).get("echo", "")); if e is Array: e = e[_rng.randi() % e.size()] if e else ""
	if str(e) != "": _speak(str(e))
func _write(id: String) -> void: touched_[id] = true; _wet[id] = 0.0; _noise("paper", -6.0, {"gap": 0.2})

# ------------------------------------------------------------------ fingers
func _heard(e: InputEvent) -> void:
	if _blot != -1.0 or _in < 0.3: return
	if e is InputEventKey and e.pressed and row == "name":
		if e.keycode == KEY_BACKSPACE: _letter("<"); return
		var c := char(e.unicode).to_lower() if e.unicode > 0 else ""; if c.length() == 1 and (c.to_upper() != c or c in ["-", "'"]): _letter(c); return
	super(e)
	if e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		var f: int = e.index if e is InputEventScreenTouch else -1
		if not e.pressed: _pull.erase(f)
		elif not _down.has(f): _pull[f] = true; _spin = 0.0
	elif e is InputEventScreenDrag or e is InputEventMouseMotion:
		var f: int = e.index if e is InputEventScreenDrag else -1
		if _pull.has(f): var by: float = e.relative.x / look.uipx / u(100); _turn += by; _spin = clampf(lerpf(_spin, by / maxf(0.008, get_process_delta_time()), 0.4), -7.0, 7.0)
func back() -> void:
	if _keys: _keys = false
	elif row != "": row = ""; _hold()
	else: closed.emit()
func open_row(id: String) -> void:
	if row == id: row = ""; _keys = false; _hold(); return
	row = id; _keys = false; _speak(_screen(id).odo); _hold()
func _letter(c: String) -> void:
	var t: String = made.name
	if c == "<": t = t.left(-1)
	elif t.length() < 12: t += c.to_upper() if t == "" else c
	made.name = t; touched_.name = true; _noise("scuff", -8.0, {"gap": 0.03})
func _name(t: String) -> void:
	made.name = t; _write("name")
	if not touched_.has("body") and (t in HERS) != (made.body == "woman"): made.body = "woman" if t in HERS else "man"; _by_eye(); _todo = "body"
	_speak(["%s. With one stroke through the s, if there is one." % t, "%s. Yes. I know a stone with room for that." % t, "%s. It fits the line. Not all of them do." % t][_rng.randi() % 3])
func _sex(b: String) -> void:
	if made.body == b and touched_.has("body"): return
	made.body = b; touched_.body = true; _by_eye(); _todo = "body"; _echo("name", _option("name", b)); _noise("paper", -6.0)
func _take(id: String, o: Dictionary) -> void:
	made[id] = o.id; _write(id); _echo(id, o)
	if id == "class": _hold(); n.act("nod")
	else: _todo = "body"
func _step(id: String, what: String, by: int) -> void:
	match what:
		"hair": skin.hair = HAIR[posmod(HAIR.find(skin.hair) + by, HAIR.size())]
		"beard": skin.beard = posmod(int(skin.beard) + by, 8)
		"face": skin.face = posmod(int(skin.face) + by, 8); skin.mix = [0, 0.0]
	_look_new(id)
func _set_to(id: String, what: String, v: int) -> void: skin[what] = v; _look_new(id)
func _look_new(id: String) -> void:
	_write(id); _todo = "body"; _busy += 1; if _busy % 4 == 1: _echo(id)
func quick() -> void:
	_eyed = true
	if not touched_.has("body"): made.body = ("woman" if made.name in HERS else "man") if made.name != "" else ["woman", "man"][_rng.randi() % 2]
	var own := touched_.has("body"); touched_.body = true; _by_eye()
	if not own: touched_.erase("body")
	if made.name == "": var l: Array = _screen("name").names.filter(func(q: String) -> bool: return (q in HERS) == (made.body == "woman")); made.name = l[_rng.randi() % l.size()]
	if not touched_.has("class"): made["class"] = ["knight", "ranger", "mage", "cleric"][_rng.randi() % 4]
	for l: Array in LINES: if not touched_.has(l[0]): _wet[l[0]] = -0.12 * LINES.find(l)
	row = ""; _todo = "body"; _speak(_d.quick.echo); _noise("paper", -4.0)
func blot() -> void:
	if made.name.strip_edges().length() < 2: open_row("name") if row != "name" else _speak(_screen("name").odo); return
	row = ""; _keys = false; _blot = 0.0; _speak(_option("read", "sign").echo); _noise("land", -6.0)

# ------------------------------------------------------------------ what one sees
func _page_rect() -> Rect2: var a := Kit.art(look); var s := Kit.safe(look); var w := roundf(minf(a.x * 0.455, u(410))); return Rect2(maxf(s.position.x - u(6), u(4)), u(5), w, a.y - u(10))
func _side() -> float: var a := Kit.art(look); return a.x - Kit.safe(look).end.x + (u(206) if row != "" else 0)
func _value(id: String) -> String:
	var w := 1 if made.body == "woman" else 0
	match id:
		"name": return "%s, a %s" % [made.name, made.body] if made.name != "" else "a %s" % made.body
		"build", "age": return made[id]
		"face": return "%s, %s, %s eyes" % [FACES[w][int(skin.face)], SKINS[int(skin.skin)], EYES[int(skin.eyes)]]
		"hair": return ("none" if skin.hair == "" else "%s, %s" % [STYLES[skin.hair], HUES[int(skin.haircol)]]) + ("" if w or int(skin.beard) == 0 else ", " + ("beard " + BEARDS[int(skin.beard)] if int(skin.beard) in [1, 3, 4, 5] else BEARDS[int(skin.beard)]))
		"marks", "origin", "class": return _option(id, made[id]).say
	return ""
func _draw() -> void:
	first(); if n == null or not _air: last(); return
	var a := Kit.art(look); var s := Kit.safe(look); var r := _page_rect(); var may := _blot < 0.0
	Kit.shade(self, Rect2(r.end.x - u(30), 0, u(110), a.y), 0.55, 0.0, true); Kit.fill(self, Rect2(0, 0, r.end.x - u(28), a.y), Color(Kit.INK, 0.55))
	Paper.lay(self, r, Color(0.80, 0.73, 0.64)); Kit.glow(self, Vector2(r.end.x - u(20), r.position.y + r.size.y * 0.52), r.size.x * 0.8, Color(1.0, 0.62, 0.26, 0.16 + 0.03 * sin(_t * 9.0) * sin(_t * 5.3)))
	var px := r.position.x + r.size.x * 0.085; var pw := r.size.x * 0.83; var y := r.position.y + u(14); var foot := u(56)
	Kit.text(self, "Low Vesper. The book of the dead.", Vector2(r.get_center().x, y + Kit.high("aside")), Color(Paper.INK, 0.62), "aside", 1); y += Kit.line("aside") + u(8)
	var pen := false; var h := floorf((r.end.y - foot - y) / LINES.size()); var lw := pw * 0.335
	for l: Array in LINES:
		var id: String = l[0]; var q := Rect2(px - u(8), y, pw + u(16), h); var on := row == id or hot("row:" + id); var base := y + h * 0.66
		if row == id: Kit.fill(self, q.grow_individual(-u(2), -1, -u(2), -1), Color(0.42, 0.20, 0.08, 0.17)); Kit.stud(self, Vector2(q.position.x + u(3), base - Kit.high("serif") * 0.32), 3.5, Color("7d2b16"))
		elif on: Kit.fill(self, q.grow_individual(-u(2), -1, -u(2), -1), Color(0.42, 0.20, 0.08, 0.09))
		Kit.text(self, _words(l[1]), Vector2(px + u(4), base), Color(Paper.INK, 0.80), "serif")
		var v := _value(id); var wet: float = _wet.get(id, 9.0); var full := v; if wet < 1.2: v = v.left(maxi(0, int(wet * 30.0)))
		var dark_ := touched_.has(id); var f := "say" if Kit.wide(full, "say") <= pw - lw - u(4) else "serif" if Kit.wide(full, "serif") <= pw - lw - u(4) else "small"
		if v != "": Kit.text(self, v, Vector2(px + lw, base), Color(Paper.INK, 1.0 if dark_ else 0.66), f)
		if not pen and wet < 1.2 and v.length() < full.length() and wet > 0.0: pen = true; var nib := Vector2(px + lw + Kit.wide(v, f) + 2, base); draw_line(nib, nib + Vector2(u(16), -u(24)), Color(0.10, 0.07, 0.05), 1.8, true); draw_line(nib + Vector2(u(5), -u(7)), nib + Vector2(u(26), -u(38)), Color(0.80, 0.76, 0.66), 3.6, true)
		draw_line(Vector2(px, y + h - 1), Vector2(px + pw, y + h - 1), Color(Paper.PALE, 0.28), 1.0)
		if may: spot("row:" + id, q, open_row.bind(id))
		y += h
	if may:
		var b := Rect2(px, r.end.y - foot + u(4), pw * 0.47, u(42)); var on := hot("quick"); Kit.text(self, _d.quick.say, Vector2(b.get_center().x, b.position.y + u(25)), Color("4a1408") if on else Color(Paper.INK, 0.8), "aside", 1); spot("quick", b, quick)
		var ready_: bool = made.name.length() >= 2; button("blot", Rect2(px + pw * 0.50, r.end.y - foot + u(4), pw * 0.50, u(42)), "Blot the page", blot, "", ready_)
	if row != "" and may: _choices(s, a)
	_odo(s, a, r)
	if may and row == "" and _said > 6.0: Kit.text(self, "Touch a line \u00b7 turn {him} with a finger".replace("{him}", _words("{him}")), Vector2((r.end.x + a.x) * 0.5, s.end.y - u(10)), Color(Kit.DIM, 0.8 * clampf(_said - 6.0, 0.0, 1.0)), "aside", 1)
	if _blot != -1.0: _lid(a, r)
	last()
func _odo(s: Rect2, a: Vector2, r: Rect2) -> void:
	var k := clampf(_said * 5.0, 0.0, 1.0) * clampf(6.0 - _said, 0.0, 1.0); if k <= 0.0 or _say == "" or _keys: return
	var x0 := r.end.x + u(6); var x1 := s.end.x - (u(200) if row != "" else 0); var w := minf(x1 - x0, u(330)); var l := Kit.lines(_say, w, "say"); var y := s.end.y - u(14) - (l.size() - 1) * Kit.line("say"); var m := (x0 + x1) * 0.5
	Kit.shade(self, Rect2(x0 - u(10), y - u(66), a.x - x0 + u(10), a.y - y + u(66)), 0.0, 0.86 * k); Kit.text(self, "Odo Pell", Vector2(m, y - Kit.line("say") * 0.98), Color(1, 1, 1, k), "caps", 1)
	var left := int(_said * 42.0)
	for t in l:
		if left > 0: Kit.text(self, t.left(left), Vector2(m - Kit.wide(t, "say") * 0.5, y), Color(Kit.BONE, k), "say")
		left -= t.length(); y += Kit.line("say")

# in the margin: the few choices of the line that is open
func _choices(s: Rect2, a: Vector2) -> void:
	var w := float(u(190)); var x := s.end.x - w - u(4); Kit.shade(self, Rect2(x - u(70), 0, u(90), a.y), 0.0, 0.80, true); Kit.fill(self, Rect2(x + u(20), 0, a.x - x, a.y), Color(Kit.INK, 0.80)); var y := s.position.y + u(6)
	match row:
		"name":
			for i in 2: var o: Dictionary = _screen("name").options[i]; _word("sex%d" % i, Rect2(x + i * w * 0.5, y, w * 0.5 - u(3), u(40)), o.say, made.body == o.id, _sex.bind(o.id))
			y += u(50); var l: Array = _screen("name").names
			if _keys: _board(s, a); return
			for i in l.size(): _word("n%d" % i, Rect2(x + (i % 2) * w * 0.5, y + (i / 2) * u(44), w * 0.5 - u(3), u(40)), l[i], made.name == l[i], _name.bind(l[i]))
			y += u(44) * ceili(l.size() / 2.0) + u(4); _word("own", Rect2(x, y, w - u(3), u(42)), "another name", not made.name in l and made.name != "", func() -> void: _keys = true; made.name = "" if made.name in l else made.name)
		"face":
			_stepper("face", "face", FACES[1 if made.body == "woman" else 0][int(skin.face)], Vector2(x, y), w); y += u(82)
			y = _dots("face", "skin", "Skin", Flesh.TONES, Vector2(x, y), w, 1.5); _dots("face", "eyes", "Eyes", Flesh.IRIS, Vector2(x, y + u(8)), w, 3.2)
		"hair":
			_stepper("hair", "hair", STYLES[skin.hair], Vector2(x, y), w); y += u(78); y = _dots("hair", "haircol", "Colour", Flesh.LOCKS, Vector2(x, y), w, 2.2)
			if made.body == "man": _stepper("hair", "beard", BEARDS[int(skin.beard)], Vector2(x, y + u(8)), w)
		"class":
			for o: Dictionary in _screen("class").options:
				var r := Rect2(x, y, w, u(50)); var on: bool = made["class"] == o.id and touched_.has("class"); var hot_ := hot("c:" + o.id) or on
				if hot_: Kit.stroke(self, r, 0.5); Kit.glow(self, r.get_center(), w * 0.45, Color(Kit.EMBER, 0.16))
				if on: Kit.stud(self, Vector2(x + u(2), y + u(19)), 3.5)
				Kit.text(self, o.name, Vector2(x + u(14), y + u(23)), Color(1.1, 1.1, 1.1) if hot_ else Color(0.86, 0.86, 0.86), "caps"); Kit.text(self, o.say, Vector2(x + u(14), y + u(41)), Kit.BONE if on else Kit.DIM, "small"); spot("c:" + o.id, r, _take.bind("class", o)); y += u(54)
			if touched_.has("class"):
				var o := _option("class", made["class"]); Kit.hair(self, x + u(14), y + u(4), w * 0.7, Color(Kit.GOLD, 0.6)); y += u(8)
				for t in Kit.lines(o.gift, w - u(14), "small"): y += Kit.line("small"); Kit.text(self, t, Vector2(x + u(14), y), Kit.COLD, "small")
		_:
			for o: Dictionary in _screen(row).options: _word("o:" + o.id, Rect2(x, y, w - u(3), u(44)), o.say, made[row] == o.id and touched_.has(row), _take.bind(row, o)); y += u(48)
func _word(id: String, r: Rect2, t: String, on: bool, what: Callable) -> void:      # a word one can take: no box, a stud of brass when it is taken
	var h := hot(id) or pressed(id) or on; if h: Kit.stroke(self, r, 0.5); Kit.glow(self, r.get_center(), r.size.x * 0.45, Color(Kit.EMBER, 0.16))
	if on: Kit.stud(self, Vector2(r.position.x + u(2), r.get_center().y), 3.5)
	Kit.text(self, t, Vector2(r.position.x + u(12), r.get_center().y + Kit.high("say") * 0.34), Kit.BONE if h else Kit.DIM, "say"); spot(id, r, what)
func _stepper(id: String, what: String, t: String, p: Vector2, w: float) -> void:
	Kit.text(self, {"face": "Face", "hair": "Hair", "beard": "Beard"}[what], Vector2(p.x + w * 0.5, p.y + u(16)), Color(1, 1, 1), "caps", 1); var y := p.y + u(24)
	for k: int in [-1, 1]:
		var b := Rect2(p.x if k < 0 else p.x + w - u(48), y, u(48), u(46)); var m := b.get_center(); var on := hot(what + str(k)) or pressed(what + str(k)); if on: Kit.glow(self, m, u(26), Color(Kit.EMBER, 0.4))
		draw_polyline(PackedVector2Array([m + Vector2(-k * 5, -9), m + Vector2(k * 4, 0), m + Vector2(-k * 5, 9)]), Kit.BRASS if on else Kit.GOLD, 2.0, true); spot(what + str(k), b, _step.bind(id, what, k))
	Kit.text(self, t, Vector2(p.x + w * 0.5, y + u(28)), Kit.BONE, "say", 1)
func _dots(id: String, what: String, title: String, l: Array, p: Vector2, w: float, lift: float) -> float:
	Kit.text(self, title, Vector2(p.x + w * 0.5, p.y + u(14)), Color(1, 1, 1), "caps", 1); var y := p.y + u(22); var per := 5 if l.size() > 8 else 4; var d := w / per
	for i in l.size():
		var c: Vector3 = l[i] * lift; var m := Vector2(p.x + (i % per + 0.5) * d, y + (i / per + 0.5) * u(40)); var on: bool = int(skin[what]) == i; var k := "%s%d" % [what, i]; var col := Color(clampf(c.x, 0, 1), clampf(c.y, 0, 1), clampf(c.z, 0, 1)).linear_to_srgb()
		draw_circle(m, u(13), Color(Kit.INK, 0.9), true, -1.0, true); draw_circle(m, u(11), col, true, -1.0, true); draw_circle(m - Vector2(u(3), u(4)), u(4), Color(col.lightened(0.25), 0.6), true, -1.0, true)
		if on or hot(k): draw_arc(m, u(15), 0, TAU, 28, Color(Kit.GOLD, 1.0 if on else 0.5), 1.6, true)
		spot(k, Rect2(m - Vector2(d * 0.5, u(20)), Vector2(d, u(40))), _set_to.bind(id, what, i))
	return y + ceili(float(l.size()) / per) * u(40)
func _board(s: Rect2, a: Vector2) -> void:                          # letters of our own: no keyboard of a phone covers the picture
	var x0 := _page_rect().end.x + u(10); var w := s.end.x - x0; var d := minf(w / 10.0, u(48)); var h := float(u(44)); var y := a.y - h * 3 - u(10); x0 = s.end.x - d * 10; Kit.shade(self, Rect2(x0 - u(20), y - u(40), a.x - x0 + u(20), a.y - y + u(40)), 0.0, 0.92)
	for i in 3:
		var t: String = ["qwertyuiop", "asdfghjkl", "zxcvbnm"][i]; var x: float = x0 + d * [0.0, 0.5, 1.0][i]
		for c in t:
			var r := Rect2(x, y, d, h); var on := hot("k" + c) or pressed("k" + c)
			if on: Kit.glow(self, r.get_center(), d * 0.7, Color(Kit.EMBER, 0.5))
			Kit.text(self, c.to_upper(), Vector2(r.get_center().x, r.get_center().y + Kit.high("head") * 0.35), Color(1.15, 1.15, 1.15) if on else Color(0.9, 0.9, 0.9), "head", 1); spot("k" + c, r, _letter.bind(c)); x += d
		if i == 2: _word("k<", Rect2(x + u(4), y, d * 1.4, h), "\u2013", false, _letter.bind("<"))
		y += h
	_word("kdone", Rect2(s.end.x - u(80), a.y - h * 3 - u(54), u(80), u(40)), "so be it", made.name.length() > 1, func() -> void: _keys = false; if made.name.length() > 1: _name(made.name))
	Kit.text(self, made.name + ("|" if fmod(_t, 1.0) < 0.5 else ""), Vector2(x0 + d * 5, a.y - h * 3 - u(26)), Color.WHITE, "head", 1)
func _lid(a: Vector2, r: Rect2) -> void:                          # the blot, then the lid slides over
	var t := absf(_blot); var k := 1.0 - pow(1.0 - clampf(t / 0.35, 0.0, 1.0), 3.0); if _blot <= -9.0: Kit.fill(self, Rect2(Vector2.ZERO, a), Color(0, 0, 0)); return
	var m := Vector2(r.position.x + r.size.x * 0.72, r.end.y - u(34)); for i in 9: var w := i * 2.4; draw_circle(m + Vector2(cos(w), sin(w) * 0.6) * u(5 + i * 3) * k, u(14 - i) * k, Color(0.10, 0.05, 0.04, 0.9), true, -1.0, true)
	var g := clampf((t - 0.7) / 0.72, 0.0, 1.0); g = g * g * (3.0 - 2.0 * g); if g <= 0.0: return
	for i in 3:
		var h := a.y / 3.0; var x := -a.x * 1.06 * (1.0 - g) - i * u(8) * (1.0 - g); var q := Rect2(x, i * h, a.x * 1.06, h - 1.0); Kit.fill(self, q, Color(0.075, 0.042, 0.022)); for j in 7: var y := q.position.y + h * (0.10 + 0.13 * j) + sin(i * 3.0 + j) * 3.0; draw_line(Vector2(q.position.x, y), Vector2(q.end.x, y + sin(j * 2.0 + i) * 6.0), Color(0.03, 0.016, 0.01, 0.55), 1.0 + (j % 3), true)
		Kit.fill(self, Rect2(q.position, Vector2(q.size.x, 1.5)), Color(0.20, 0.115, 0.055)); Kit.fill(self, Rect2(q.end.x - 3, q.position.y, 3, h - 1), Color(0.26, 0.15, 0.07))
	Kit.fill(self, Rect2(Vector2.ZERO, a), Color(0, 0, 0, clampf((t - 1.40) / 0.3, 0.0, 1.0)))
