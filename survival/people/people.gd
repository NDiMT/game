extends Node
## The people: one draw each, bones in one small float texture, everything they do by people/figure.gd.
##   setup(data, picture, country)    make(who) -> Figure    drop(figure)    tick(dt)    who: id of people.json (or another body: bodies())
## Figure:  p (feet), yaw (0 looks to +z), speed m/s    act(name, secs, at := null)  one of ACTS; the blow or the grab happens at HIT of secs, at: what it is done to (Vector3)    stop() ends an act
##   hold(item or "")    wear({"off" "head" "body" "hands" "feet" "pack": item or ""})    look(at: Vector3 or null)    mood(name: "" "cold" "hungry" "afraid" "hurt" "tired")    lie(bool)    ghost(bool)    hurt(dx, dz)
##   mind(0..1)  what is left of it (below 0.35 he is more and more under water)    burden("light" "laden" "groaning")    say(secs)  mouth and hands speak so long
##   hand() -> Vector3 where things fly to and from    head() mouth() -> Vector3    flame() -> Vector3 or null of a torch in the hand    tool, tool2  Transform3D of what is in the right, left hand
## A strike: act("hit", secs): the blow of the family of what he holds, every second one from the other side; after "raise" (held) "hit" is the heavy blow and lands at once.
## Pictures:  portrait(who, wear := {}, hold := "") -> Texture2D  head and shoulders, drawn once      page() -> Page  a live figure for the pages of the interface (people/page.gd)      draw both with picture.icon() as material
const M := preload("res://core/mesh.gd")
const Figure := preload("res://people/figure.gd")
const Parts := preload("res://people/parts.gd")
const Gear := preload("res://people/gear.gd")
const Page := preload("res://people/page.gd")
const ACTS := ["", "pick", "chop", "mine", "dig", "hit", "build", "craft", "eat", "give", "feed", "knock", "open", "plant", "wake", "sit", "cheer", "throw", "raise", "guard", "step", "stagger", "lift", "catch", "wave", "kneel", "heavy", "push", "brace"]     # append only: the number goes over the line
const HIT := 0.45
const ROWS := 32
var data: RefCounted
var pic: Node
var land: Object
var all: Array = []
var joints := {}
var mats := {}                                                  # body ghost cast
var _node := {}                                                 # figure -> its nodes
var _im := PackedFloat32Array()
var _tex: ImageTexture
var _slow := 0.0
var _free: Array = range(ROWS)
var _faces := {}
var _done := 0
func setup(data_: RefCounted, picture_: Node, country_: Node) -> void:
	data = data_; pic = picture_; land = country_; if joints.is_empty(): joints = JSON.parse_string(FileAccess.get_file_as_string("res://people/body/joints.json")).who
	if pic == null or _tex: return
	_im.resize(ROWS * Figure.BONES * 12); _tex = ImageTexture.create_from_image(_image())
	for k: String in ["body", "ghost", "cast"]: mats[k] = ShaderMaterial.new(); mats[k].shader = load({"body": "res://people/figure.gdshader", "ghost": "res://people/shade.gdshader", "cast": "res://creatures/beast_cast.gdshader"}[k]); mats[k].set_shader_parameter("bones", _tex)
	mats.ghost.render_priority = 5
func _image() -> Image: return Image.create_from_data(Figure.BONES * 3, ROWS, false, Image.FORMAT_RGBAF, _im.to_byte_array())
func bodies() -> Array: return joints.keys()
func make(who: String) -> Figure:
	var f := Figure.new(); var w := who if joints.has(who) else "odile"; f.setup(w, joints[w], _free.pop_front() if _free else 0); f.land = land if land and land.has_method("height_at") else null; f.family_of = _family; all.append(f); return f
func _family(k: String) -> String: return str(data.item(k).get("family", "axe")) if k != "" and data else "fists"
func drop(f: Figure) -> void:
	if not all.has(f): return
	all.erase(f); _free.push_front(f.row); for q: int in f.rows: _free.push_back(q)
	f.rows = []; _clear(f); if f.faint: drop(f.faint); f.faint = null
func _clear(f: Figure) -> void:
	if not _node.has(f): return
	for k: String in _node[f]:
		var n: Variant = _node[f][k]; if not n is Node: continue
		if k.begins_with("tool") and f.page == null: pic.drop(n)
		else: n.queue_free()
	_node.erase(f)
func _inst(mesh: Mesh, mat: Material, layer := 1, row := 0, to: Node = null) -> MultiMeshInstance3D:
	var i := MultiMeshInstance3D.new(); i.multimesh = M.many(mesh, M.one(Transform3D(), Color.WHITE, Color(row, 0, 0, 0))); i.material_override = mat; i.layers = layer; i.custom_aabb = AABB(Vector3.ONE * -400, Vector3.ONE * 800); i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; (to if to else pic.world).add_child(i); return i
## what he has on, as one mesh: [fine, coarse]
func outfit(f: Figure, absent := false, only := -1) -> Array:
	var b := "body/" + f.who; var w: Dictionary = f.worn if not absent else {}; var l := [[b, 0, null]]; var key := f.who + ("!" if absent else ""); var k: Dictionary = joints[f.who]
	for s: String in ["head", "body", "hands", "feet", "pack"]:
		var i: String = w.get(s, ""); var q := "gear/worn/" + i; if s == "body" and i != "": q += "_" + f.who
		if i != "" and not Parts.has(q): i = ""
		if i != "":
			key += "|" + i; if s == "body": l.append([q, 0, null])
			else: for n in (k.fit[s] as Array).size(): var e: Array = k.fit[s][n]; l.append([q, n, Transform3D(Basis.from_scale(Vector3.ONE * e[3]), Vector3(e[0], e[1], e[2]))])
			if s == "pack": l.append([b, 6, null])
		elif s == "head" and not absent: l.append([b, 1, null])
		elif s == "hands": l.append([b, 2, null])
		elif s == "feet": l.append([b, 4 if absent else 3, null])
		elif s == "body": l.append([b, 5, null])
	return Parts.together(key, l, false, only)
func tick(dt: float) -> void:
	if pic == null: return
	_slow -= dt; var look_ := _slow < 0.0; if look_: _slow = 0.4
	Figure.eye = pic.cam.position; var any := false; var w := Figure.BONES * 12
	for f: Figure in all.duplicate():
		if not all.has(f): continue                                 # a body dropped further up in this very round: must not get nodes again
		f.tick(dt); if look_: _around(f)
		if f.page and not f.page.on:
			f.page.left -= 1; if f.page.left < 0: continue
			if f.page.left == 1: f.page.once()
		if f.dead and f.faint == null and f._time > 1.5 and not f.page: _fall(f)
		elif not f.dead and f.faint: _rise(f)
		var n: Dictionary = _nodes(f); var on: bool = f.see and (f.page != null or f._was == Vector3.INF or pic.cam.is_position_in_frustum(f.p + Vector3.UP) or _near_edge(f.p))
		if not on:
			if n.shown: _show(n, false, f)
			continue
		f.pose(dt); any = true; var at := f.row * w; for i in w: _im[at + i] = f.out[i]
		_dress(f, n); if not n.shown: _show(n, true, f)
	if any: _tex.update(_image())
func _near_edge(p: Vector3) -> bool:
	if pic.cam.position.distance_squared_to(p) < 60.0: return true
	if pic.cam.is_position_behind(p): return false
	var q: Vector2 = pic.cam.unproject_position(p + Vector3.UP * 0.9); return Rect2(Vector2.ZERO, pic.size).grow(90.0).has_point(q)
func _nodes(f: Figure) -> Dictionary:
	var to: Node = f.page.view if f.page else null
	if not _node.has(f): _node[f] = {"body": _inst(ArrayMesh.new(), mats.body, 1, f.row, to), "cast": null if to else _inst(ArrayMesh.new(), mats.cast, 2, f.row), "ghost": _inst(ArrayMesh.new(), mats.ghost, 1, f.row, to), "tool": null, "tool2": null, "toolf": null, "of": "", "of2": "", "shown": false, "late": false, "state": ""}; f.changed = true
	return _node[f]
func _show(n: Dictionary, on: bool, f: Figure) -> void:
	n.shown = on; n.body.visible = on and not f.dead; if n.cast: n.cast.visible = on and not f.dead
	n.ghost.visible = on and f.dead
	for k: String in ["tool", "tool2", "toolf"]: if n[k]: n[k].visible = on and not f.dead; if n[k].has_meta("twin"): n[k].get_meta("twin").visible = on and not f.dead
func _dress(f: Figure, n: Dictionary) -> void:
	var far: float = 0.0 if f.page else f.p.distance_to(pic.cam.position); var st := "%s%d" % [f.dead, 1 if far > 25.0 else 0]
	if n.late:                                                      # the coarse one, for the sun and for afar, a frame after the fine one
		n.late = false; var c: Mesh = outfit(f, f.dead, 1)[1]
		if n.cast and not f.dead: n.cast.multimesh.mesh = c
		if far > 25.0: (n.ghost if f.dead else n.body).multimesh.mesh = c
	if f.changed or n.state != st:
		f.changed = false; n.state = st; n.late = true; if far <= 25.0 or not n.body.multimesh.mesh.get_surface_count(): (n.ghost if f.dead else n.body).multimesh.mesh = outfit(f, f.dead, 0)[0]
		_tool(f, n, "tool", "of", f.item + ("_lit" if f.item == "torch" else "")); _tool(f, n, "tool2", "of2", f.worn.get("off", "")); _burn(f, n); _show(n, n.shown, f)
	n.body.multimesh.set_instance_custom_data(0, Color(f.row, f.glow, f.deep, 1.0 if f.page else 0.0)); n.ghost.multimesh.set_instance_custom_data(0, Color(f.row, f._gone * f.fading, 0, 0))
	if f.page: _page_tools(f, n); return
	if n.tool: n.tool.multimesh.set_instance_transform(0, f.tool); _twin(n.tool, f.tool)
	if n.toolf: var s := 0.30 + 0.02 * sin(f._time * 9.0); var bx := Basis(Vector3.RIGHT, 0.0); var wind := f._vel * -0.07; bx.y = (Vector3.UP + wind.limit_length(0.6)).normalized(); bx.x = bx.y.cross(Vector3.BACK).normalized(); bx.z = bx.x.cross(bx.y); n.toolf.multimesh.set_instance_transform(0, Transform3D(bx.scaled(Vector3.ONE * s), f.flame_at - bx.y * 0.10))
	if n.tool2: n.tool2.multimesh.set_instance_transform(0, f.tool2); _twin(n.tool2, f.tool2)
func _burn(f: Figure, n: Dictionary) -> void:                   # the flame of a torch: COUNTRY's
	var on := f.item == "torch" and f.page == null and M.has("country/mesh/flame")
	if on == (n.toolf != null): return
	if on: n.toolf = pic.put(M.get_("country/mesh/flame"), M.one(Transform3D()), "thing")
	else: pic.drop(n.toolf); n.toolf = null
func _twin(i: MultiMeshInstance3D, x: Transform3D) -> void:
	if i.has_meta("twin"): var c: MultiMeshInstance3D = i.get_meta("twin"); if c.multimesh != i.multimesh: c.multimesh.set_instance_transform(0, x)
func _tool(f: Figure, n: Dictionary, k: String, of: String, item: String) -> void:
	if n[of] == item: return
	if n[k]: (n[k].queue_free() if f.page else pic.drop(n[k])); n[k] = null
	n[of] = item; if item == "": return
	var q := Gear.item(item); if q.is_empty(): q = load("res://country/looks.gd").item(item.trim_suffix("_lit"))
	if f.page:
		if f.rows.size() < 2 and _free.size() > 1: f.rows = [_free.pop_back(), _free.pop_back()]
		if f.rows: n[k] = _inst(q.mesh, mats.body, 1, 0, f.page.view); n[k].multimesh.set_instance_custom_data(0, Color(f.rows[0 if k == "tool" else 1], 0, 0, 1))
		return
	n[k] = pic.put(q.mesh, M.one(Transform3D(), q.tint), "thing", true, q.coarse if q.coarse != q.mesh else null)
func _page_tools(f: Figure, n: Dictionary) -> void:             # there a thing in the hand is a body with one bone
	for i in 2:
		if n[["tool", "tool2"][i]] == null: continue
		var x: Transform3D = [f.tool, f.tool2][i]; var at: int = f.rows[i] * Figure.BONES * 12; for j in 3: _im[at + j * 4] = x.basis.x[j]; _im[at + j * 4 + 1] = x.basis.y[j]; _im[at + j * 4 + 2] = x.basis.z[j]; _im[at + j * 4 + 3] = x.origin[j]
func page(size := Vector2i(300, 420)) -> RefCounted: var g := Page.new(); g.setup(self, size); return g
## head and shoulders, drawn once: kept for good
func portrait(who: String, size := 160) -> Texture2D:
	if pic == null: return null
	if not _faces.has(who): var g := Page.new(); g.setup(self, Vector2i(size, size)); g.near = true; g.set_who(who); g.fig.yaw = 0.45; _faces[who] = g; g.fig._blink = 99.0
	return _faces[who].tex
## under the title: read all bodies, one a frame; then one of each shader before the camera
func prepare() -> bool:
	if pic == null or _done >= joints.size() * 2: return true
	var w: String = joints.keys()[_done / 2]; if _done % 2 == 0: Parts.read("body/" + w)
	else: var f := Figure.new(); f.setup(w, joints[w], 0); outfit(f)
	_done += 1; return _done >= joints.size() * 2
func warm(_pic: Node) -> Array:
	if pic == null: return []
	var f := Figure.new(); f.setup("odile", joints.odile, 0); var m: Mesh = outfit(f)[1]; for w: String in joints: portrait(w)
	return [_inst(m, mats.body), _inst(m, mats.ghost), _inst(m, mats.cast, 2)]
## what is near by: a fire to hold one's hands to, something to look at
func _around(f: Figure) -> void:
	var w: Object = land.world if land and "world" in land else null; f.world = w; f.warm_at = null; if w == null or f.page: return
	var best := 2.6; for o: Object in w.lights(): var d: float = o.p.distance_to(f.p); if d < best and o.kind in ["campfire", "firepit", "late_camp:lit"]: best = d; f.warm_at = o.p
func _fall(f: Figure) -> void:                                  # he goes about as an Absent: his body stays where he fell
	var b := make(f.who); b.p = f.p; b.yaw = f.yaw + 0.9 * (1.0 if sin(f.yaw + 0.01) >= 0.0 else -1.0) * absf(cos(f.yaw)); b.hold(f.item); b.wear(f.worn); b.act("down", 1.0); f.faint = b
func _rise(f: Figure) -> void:
	var b: Figure = f.faint; f.faint = null; if b.p.distance_to(f.p) < 3.0: f._o = b._o.duplicate(); f.act("getup", 0.9)
	drop(b)
