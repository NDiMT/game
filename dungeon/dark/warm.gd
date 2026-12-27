extends Node3D
## Reads and draws once, behind the title, whatever a run will need later, so that the first fireball or the first monster never stops the picture: a machine that sees a material for the first time stops to translate it.
## dark/look.gd makes it; it begins when the first room stands and takes a little of each frame. If a run begins before it is done it goes on there.
##   1  every mesh of dark/*/mesh, the kit of the rooms, pictures and materials that are kept (doors, signs, sculptures)     2  every spatial shader under dark/ on a triangle too small to be seen, alone and as one of many: these are two programs
const Look := preload("res://dark/look.gd")
const Backdrop := preload("res://dark/ui/backdrop.gd")
const Play := preload("res://core/look.gd")
const BUDGET := 3000                                            # microseconds a frame; one job at least
static var done := false
var _jobs: Array = []                                           # [name, Callable]
var _shown: Array[Node] = []
var _wait := 0
var _on := false
var _frames := 0; var _work := 0; var _long := ["", 0]              # told with info=1
static func shaders(dir := "res://dark") -> PackedStringArray:
	var o := PackedStringArray()
	for f in ResourceLoader.list_directory(dir):
		if f == "tools/": continue
		if f.ends_with("/"): o.append_array(shaders(dir + "/" + f.trim_suffix("/")))
		elif f.ends_with(".gdshader") and FileAccess.get_file_as_string(dir + "/" + f).contains("shader_type spatial"): o.append(dir + "/" + f)
	return o
func _ready() -> void:
	name = "Warm"; if done: queue_free()
	else: list()
func list() -> void:
	for f in shaders(): if not f.ends_with("/shadow.gdshader"): _jobs.append([f.trim_prefix("res://dark/"), _draw.bind(f)])
	for dir in ResourceLoader.list_directory("res://dark"):
		var d := dir.trim_suffix("/"); if d in ["nave", "rooms"] or not dir.ends_with("/"): continue
		for f in (DirAccess.get_files_at("res://dark/%s/mesh" % d) if DirAccess.dir_exists_absolute("res://dark/%s/mesh" % d) else PackedStringArray()): if f.ends_with(".json"): _jobs.append(["mesh " + d + "/" + f, _mesh.bind(d, f.get_basename())])
	var Kit: GDScript = load("res://dark/rooms/kit.gd")
	for k: String in Kit.PIECES: _jobs.append(["kit " + k, Kit.mesh.bind(k)]); if k in Kit.FAR: _jobs.append(["kit " + k + "'", Kit.mesh.bind(k + "'")])
	var Dress: GDScript = load("res://dark/rooms/dress.gd")
	for n: String in ["pray", "guard", "mother", "lying", "rock_a'", "rock_b'", "wax'", "pray'", "guard'", "mother'", "lying'"]: _jobs.append(["stone " + n, Dress.part.bind(n)])
	for n in DirAccess.get_files_at("res://dark/tex"): if n.begins_with("glass_"): _jobs.append(["pane", load("res://dark/light.gd").pane.bind(n.trim_prefix("glass_").trim_suffix(".png.bin"))])
	_jobs.append(["door", func() -> void: load("res://dark/things/door.gd").leaf().free()]); _jobs.append(["bars", func() -> void: load("res://dark/things/door.gd").bars().free()])
	for c: String in ["knight", "ranger", "mage", "cleric"]: _jobs.append(["armour " + c, func() -> void: load("res://dark/heroes/armour.gd")._class("heroes/" + c)])      # the hero page dresses him in one frame
	_jobs.append(["hand low", func() -> void: load("res://dark/arms/mesh.gd").coarse("arms/hand")])
	_jobs.append(["sign", func() -> void: load("res://dark/things/signs.gd").make({"kind": "fight"}, 1).free()])
	for dir: String in ["beasts", "king", "hollow", "things", "magic", "heroes", "hands", "events"]:
		for f in ResourceLoader.list_directory("res://dark/" + dir): if f.ends_with(".gd") and not f.contains("stage") and f != "scene.gd": _jobs.push_front(["script " + dir + "/" + f, func() -> void: Look.held.append(load("res://dark/%s/%s" % [dir, f]))])
func _mesh(dir: String, n: String) -> void:                      # by its own reader, which keeps it
	var path := "res://dark/%s/mesh/%s.json" % [dir, n]; var arms: GDScript = load("res://dark/arms/mesh.gd")
	if arms._mesh.has(dir + "/" + n): return
	if dir == "king": load("res://dark/king/base.gd").read(n); return
	if dir == "beasts": load("res://dark/beasts/mesh.gd").model(n); return
	if dir in ["hands", "heroes"]: for k in (1 if n.left(2) in ["a_", "g_", "c_"] else 2): load("res://dark/hands/mesh.gd").mesh(dir + "/" + n, k)
	elif FileAccess.file_exists(path): arms.mesh(dir + "/" + n)
var _tri: ArrayMesh
func _draw(f: String) -> void:
	if _tri == null:
		var v := PackedVector3Array([Vector3.ZERO, Vector3(0.0001, 0, 0), Vector3(0, 0.0001, 0)]); var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK])
		a[Mesh.ARRAY_TANGENT] = PackedFloat32Array([1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1]); a[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]); var c := PackedByteArray(); c.resize(12); a[Mesh.ARRAY_CUSTOM0] = c; a[Mesh.ARRAY_CUSTOM1] = c
		_tri = ArrayMesh.new(); _tri.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT | Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
	var m := Look.shader(f.trim_prefix("res://dark/").trim_suffix(".gdshader")); var one := MeshInstance3D.new(); one.mesh = _tri; one.material_override = m; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = _tri; mm.instance_count = 1; mm.set_instance_transform(0, Transform3D())
	var many := MultiMeshInstance3D.new(); many.multimesh = mm; many.material_override = m
	for n: GeometryInstance3D in [one, many]: n.custom_aabb = AABB(Vector3.ONE * -500, Vector3.ONE * 1000); n.position = Vector3(0, 0, -0.4); Look.now.cam.add_child(n); _shown.append(n)
	_wait = 2                                                      # it stays for two pictures
func _begun() -> bool:                                             # behind the title, or in a run that began without one
	var b: Node = Backdrop.one; if b != null and is_instance_valid(b): return b.up
	var p: Variant = Play.play; return p != null and p.view != null
func _process(_dt: float) -> void:
	if not _on:
		_on = _begun(); return
	if _wait > 0:
		_wait -= 1
		if _wait == 0: for n in _shown: n.queue_free(); _shown.clear()
		else: return
	var t := Time.get_ticks_usec(); _frames += 1
	while _jobs:
		var j: Array = _jobs.pop_front(); var u := Time.get_ticks_usec(); j[1].call(); u = Time.get_ticks_usec() - u; _work += u; if u > float(_long[1]): _long = [j[0], u]
		if _wait > 0 or Time.get_ticks_usec() - t > BUDGET: return
	if _jobs.is_empty() and _shown.is_empty(): done = true; queue_free(); if Look.now.info: print("WARM %d frames, %d ms of work, longest %s" % [_frames, _work / 1000, _long])
