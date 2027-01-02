extends Node3D
## Reads and draws once whatever a run will need later, so that the first fireball or the first monster never stops the picture: a machine that sees a shader for the first time stops to translate it, a phone for half a second to a second and a half each.
## dark/look.gd makes it. main.gd holds the loading screen (the page's, or dark/ui/cover.gd in the app) until `open`: then the title and the start room meet nothing new. All else follows behind the title, a little of each frame.
##   With the page's helper (window.__glsl, web/shaders.js) programs are translated beside the game: a shader is drawn here only when it is ready, and nothing ever waits.
##   Without it one shader after the other stops the picture. On a page, and where that takes long (DEAR), all of them are done under the loading screen; begun without one (cover=0), the late ones while a door sticks.
## The door out of the start room sticks (stuck(), asked by game/play.gd) until the first fight has all it needs.
const Look := preload("res://dark/look.gd")
const Backdrop := preload("res://dark/ui/backdrop.gd")
const Play := preload("res://core/look.gd")
## Every spatial shader that the running game draws: [how: 1 alone, 2 as one of many (MultiMesh), 3 both: two programs; when: 0 title and start room, 1 any room of the first floor, 2 later]. A draw that the game never makes costs a program for nothing, one that is missing here is a freeze.
## Written from  tools/gd.sh 170 dark/tools/ways.tscn -- warm=0 ...  A shader that is not in it is drawn both ways after the others and told with info=1.
const DRAWN := {"air": [1, 0], "sky": [1, 0], "world": [3, 0], "plain": [1, 0], "prop": [2, 0], "cloth": [1, 0], "glass": [1, 0], "mote": [2, 0], "rooms/blob": [2, 0], "things/thing": [3, 0], "things/fire": [2, 0], "things/relief": [1, 0], "things/sign": [1, 0],
	"hands/gear": [1, 0], "hands/glow": [1, 0], "hands/notch": [1, 0], "arms/body": [1, 0], "arms/arc": [1, 0], "king/king": [1, 0], "magic/bit": [2, 0], "magic/line": [2, 0], "magic/puff": [2, 0], "magic/flash": [2, 0], "magic/stain": [2, 0],
	"beasts/horde": [1, 1], "beasts/giant": [1, 1], "beasts/beast": [1, 1], "beasts/notice": [1, 1], "beasts/breath": [1, 1], "magic/core": [1, 1], "magic/arc": [1, 1], "magic/bolt": [1, 1], "magic/floor": [1, 1], "magic/rise": [1, 1], "magic/blast": [2, 1], "magic/shine": [1, 1], "magic/ice": [1, 1], "things/beam": [1, 1], "things/glass": [1, 1],
	"people/person": [1, 1], "heaven": [1, 1], "lit": [1, 1], "mist": [1, 1], "rain": [2, 1], "events/water": [1, 1], "beasts/saint_eye": [1, 2], "beasts/saint_fire": [1, 2], "beasts/saint_beam": [1, 2]}
const NEVER := ["shadow", "spark", "puff", "beasts/ground"]      # light.gd draws the first by itself; the others belong to stages and old rooms
const BUDGET := 3000                                            # microseconds a frame; one job at least
const COVERED := 24000                                          # the same under the loading screen, where only the bar has to move
const DEAR := 90                                                # ms: a shader that stops the picture longer must not do it where one sees it
static var WORDS: Array = JSON.parse_string(FileAccess.get_file_as_string("res://story/loading.json")).lines
static var done := false                                        # nothing is left
static var busy := false                                        # something is being translated: slow frames say nothing about this machine (look.gd _weigh)
static var now: Node                                            # the one that works
var open := false                                               # the title may be shown
var _jobs: Array = []                                           # [name, Callable, when, shader or ""]
var _all := 1.0; var _made := 0.0                               # weights of the work under the loading screen
var _shown: Array[Node] = []
var _wait := 0
var _on := false
var covered := false                                            # set by main.gd: there is a loading screen
var _t0 := 0; var _ms := 0.0; var _cost: Array[int] = []             # what the shaders took, ms: reading one, and the pictures it is first drawn in
var _doors := 0                                                 # so many may still be done while this door sticks
var _frames := 0; var _work := 0; var _long := ["", 0]              # told with info=1
static var _js: Variant = null; static var _asked := false; static var _left := -1; static var _moved := 0
## the page's helper, or null: then every new program stops the picture
static func helper() -> Variant:
	if not _asked: _asked = true; _js = JavaScriptBridge.get_interface("window").__glsl if OS.has_feature("web") else null
	return _js if _js != null and _js.parallel and not _js.off else null
static func ready_(k: String) -> bool:                             # may this shader be drawn without waiting? One that does not come for 20 s is no longer waited for
	var g: Variant = helper(); if g == null or bool(g.ready(k)): return true
	var n := int(g.left()); if n != _left: _left = n; _moved = Time.get_ticks_msec()
	return Time.get_ticks_msec() - _moved > 20000
static func shaders(dir := "res://dark") -> PackedStringArray:
	var o := PackedStringArray()
	for f in ResourceLoader.list_directory(dir):
		if f == "tools/": continue
		if f.ends_with("/"): o.append_array(shaders(dir + "/" + f.trim_suffix("/")))
		elif f.ends_with(".gdshader") and FileAccess.get_file_as_string(dir + "/" + f).contains("shader_type spatial"): o.append(dir + "/" + f)
	return o
func _ready() -> void:
	name = "Warm"; if done: queue_free(); return
	now = self; busy = true; list(); RenderingServer.frame_pre_draw.connect(_pre); RenderingServer.frame_post_draw.connect(_post)
func _pre() -> void: _t0 = Time.get_ticks_usec()
func _post() -> void: if _wait > 0: _ms += (Time.get_ticks_usec() - _t0) * 0.001
func _exit_tree() -> void: if now == self: now = null; busy = false
func _add(j: Array) -> void: j.append_array([0 if str(j[0]).begins_with("script") else 1, ""]); _jobs.append(j)      # scripts take long and come in one piece: under the loading screen; meshes are quick in the packages (dark/pack.gd)
func list() -> void:
	for f in shaders():
		var k := f.trim_prefix("res://dark/").trim_suffix(".gdshader"); if k in NEVER: continue
		var d: Array = DRAWN.get(k, [3, 2]); _jobs.append([k + ".gdshader", _draw.bind(f, d[0]), d[1], k])
		if not DRAWN.has(k) and Look.now and Look.now.info: print("WARM does not know ", k, ": dark/warm.gd DRAWN")
	for dir in ResourceLoader.list_directory("res://dark"):
		var d := dir.trim_suffix("/"); if d in ["nave", "rooms"] or not dir.ends_with("/"): continue
		for f in (DirAccess.get_files_at("res://dark/%s/mesh" % d) if DirAccess.dir_exists_absolute("res://dark/%s/mesh" % d) else PackedStringArray()): if f.ends_with(".json"): _add(["mesh " + d + "/" + f, _mesh.bind(d, f.get_basename())])
	var Kit: GDScript = load("res://dark/rooms/kit.gd")
	for k: String in Kit.PIECES: _add(["kit " + k, Kit.mesh.bind(k)]); if k in Kit.FAR: _add(["kit " + k + "'", Kit.mesh.bind(k + "'")])
	var Dress: GDScript = load("res://dark/rooms/dress.gd")
	for n: String in ["pray", "guard", "mother", "lying", "rock_a'", "rock_b'", "wax'", "pray'", "guard'", "mother'", "lying'"]: _add(["stone " + n, Dress.part.bind(n)])
	for n in DirAccess.get_files_at("res://dark/tex"): if n.begins_with("glass_"): _add(["pane", load("res://dark/light.gd").pane.bind(n.trim_prefix("glass_").trim_suffix(".png.bin"))])
	_add(["door", func() -> void: load("res://dark/things/door.gd").leaf().free()]); _add(["bars", func() -> void: load("res://dark/things/door.gd").bars().free()])
	for c: String in ["knight", "ranger", "mage", "cleric"]: _add(["armour " + c, func() -> void: load("res://dark/heroes/armour.gd")._class("heroes/" + c)])      # the hero page dresses him in one frame
	_add(["hand low", func() -> void: load("res://dark/arms/mesh.gd").coarse("arms/hand")])
	_add(["sign", func() -> void: load("res://dark/things/signs.gd").make({"kind": "fight"}, 1).free()])
	for dir: String in ["dark/beasts", "dark/king", "dark/hollow", "dark/things", "dark/magic", "dark/heroes", "dark/hands", "dark/events", "dark/ui", "game", "game/heroes", "game/events", "game/monsters", "rpg", "rpg/ui", "rules", "people", "places", "dark/people", "dark/arms", "dark/sky", "dark/places/graveyard", "dark/places/town", "dark/places/nave"]:
		for f in ResourceLoader.list_directory("res://" + dir): if f.ends_with(".gd") and not f.contains("stage") and (f not in ["scene.gd", "live.gd", "sheet.gd", "try.gd", "see.gd"] or dir == "rpg"): _add(["script " + dir + "/" + f, func() -> void: Look.held.append(load("res://%s/%s" % [dir, f]))])
	for n: String in ["graveyard", "town", "nave", "hall", "basilica", "cistern", "cloister", "forge", "stacks"]: _jobs.append(["plan " + n, func() -> void: if ResourceLoader.exists("res://places/%s.gd" % n): load("res://rpg/place.gd").of(n).laid_out(), 0 if n in ["graveyard", "town", "nave"] else 1, ""])
	_jobs.append(["town", func() -> void: load("res://dark/places/town/town.gd").data(), 0, ""])
	for who: String in load("res://rpg/story.gd").all("person"): _jobs.append(["person " + who, func() -> void: load("res://rpg/person.gd").make_ahead(who, self), 0, ""])
	for i in _jobs.size(): _jobs[i].append(_rank(_jobs[i]) * 1000 + i)
	_jobs.sort_custom(func(a: Array, b: Array) -> bool: return a[4] < b[4])
	for j: Array in _jobs: if j[2] == 0: _all += _heavy(j)
func _rank(j: Array) -> int: return j[2] * 10 + (0 if j[3] else 1 if str(j[0]).begins_with("script") else 2)
func _heavy(j: Array) -> float: return 1.0 if j[3] == "" else 6.0 if helper() else 25.0
func _mesh(dir: String, n: String) -> void:                      # by its own reader, which keeps it
	var path := "res://dark/%s/mesh/%s.json" % [dir, n]; var arms: GDScript = load("res://dark/arms/mesh.gd")
	if arms._mesh.has(dir + "/" + n): return
	if dir == "king": load("res://dark/king/base.gd").read(n); return
	if dir == "beasts": load("res://dark/beasts/mesh.gd").model(n); return
	if dir in ["hands", "heroes", "people"]: for k in (1 if n.left(2) in ["a_", "g_", "c_"] else 2): load("res://dark/hands/mesh.gd").mesh(dir + "/" + n, k)
	elif FileAccess.file_exists(path): arms.mesh(dir + "/" + n)
var _tri: ArrayMesh
func _draw(f: String, how: int) -> void:
	if _tri == null:
		var v := PackedVector3Array([Vector3.ZERO, Vector3(0.0001, 0, 0), Vector3(0, 0.0001, 0)]); var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK])
		a[Mesh.ARRAY_TANGENT] = PackedFloat32Array([1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1]); a[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]); var c := PackedByteArray(); c.resize(12); a[Mesh.ARRAY_CUSTOM0] = c; a[Mesh.ARRAY_CUSTOM1] = c
		_tri = ArrayMesh.new(); _tri.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT | Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
	var m := Look.shader(f.trim_prefix("res://dark/").trim_suffix(".gdshader")); var one := MeshInstance3D.new(); one.mesh = _tri; one.material_override = m; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = _tri; mm.instance_count = 1; mm.set_instance_transform(0, Transform3D())
	var many := MultiMeshInstance3D.new(); many.multimesh = mm; many.material_override = m
	for n: GeometryInstance3D in [one, many]:
		if not how & (1 if n == one else 2): n.free(); continue
		n.custom_aabb = AABB(Vector3.ONE * -500, Vector3.ONE * 1000); n.position = Vector3(0, 0, -0.4); Look.now.cam.add_child(n); _shown.append(n)
	_wait = 2                                                      # it stays for two pictures
func _begun() -> bool:                                             # behind the title, or in a run that began without one
	if covered: return true
	var b: Node = Backdrop.one; if b != null and is_instance_valid(b): return b.up
	var p: Variant = Play.play; return p != null and p.view != null
## Does the door out of this room still stick? (game/play.gd unstuck.) The first one until the first floor is ready; without the page's helper each later one does its share of the late shaders.
func stuck(step: int) -> bool:
	if _jobs.any(func(j: Array) -> bool: return j[2] < 2 and j[3] != ""): _doors = maxi(_doors, 1); return true
	if not _shown.is_empty(): return true
	if _jobs.is_empty() or helper() or not dear(): return false
	if step > 0 and _door != step: _door = step; _doors = 2
	return _doors > 0
var _door := 0
func dear() -> bool: var l := _cost.duplicate(); l.sort(); return not l.is_empty() and l[l.size() / 2] > DEAR
func share() -> float: return clampf(_made / _all, 0.0, 1.0)       # of the work under the loading screen
func words() -> String: return WORDS[(Time.get_ticks_msec() / 4200) % WORDS.size()]
func _next() -> int:                                               # which job now; -1 none that would not stop the picture
	var held := false
	for i in _jobs.size():
		var j: Array = _jobs[i]
		if covered and not open and j[2] > 0 and (j[3] != "" or helper() == null): continue
		if j[3] == "": return i
		if helper() != null:                                          # each on its own line: an elif after "if a: if b: ..." belongs to b
			if held or not ready_(j[3]): held = true; continue
		elif dear() and open and _doors <= 0: continue
		return i
	return -1
func _process(_dt: float) -> void:
	if not _on:
		_on = _begun(); return
	if _wait > 0:
		_wait -= 1
		if _wait == 0:
			for n in _shown: n.queue_free()
			_shown.clear(); _cost.append(roundi(_ms))
		else: return
	if covered and not open: _opens()
	var t := Time.get_ticks_usec(); _frames += 1; var most := COVERED if covered and not open else BUDGET
	while _jobs:
		var i := _next(); if i < 0: break
		var j: Array = _jobs[i]; _jobs.remove_at(i); if j[3] != "": _doors -= 1
		var u := Time.get_ticks_usec(); j[1].call(); u = Time.get_ticks_usec() - u; _ms = u * 0.001; _work += u; _made += _heavy(j); if u > float(_long[1]): _long = [j[0], u]
		if _wait > 0 and (open or not covered or helper() == null) or Time.get_ticks_usec() - t > most: break      # finished programs may come several in one picture where nobody sees it
	if _jobs.is_empty() and _shown.is_empty(): done = true; busy = false; open = true; queue_free(); if Look.now.info: print("WARM %d frames, %d ms of work, longest %s, a shader %s ms" % [_frames, _work / 1000, _long, _cost])
func _opens() -> void:                                             # is all done that has to be done before the title?
	if helper() == null and (OS.has_feature("web") or dear()):      # then all of it belongs under the loading screen. On a page always: the first programs may be there already (web/shaders.js made them during the download) and say nothing about the others
		for j: Array in _jobs: if j[2] > 0: j[2] = 0; _all += _heavy(j)
	open = not _jobs.any(func(j: Array) -> bool: return j[2] == 0) and ready_("@0")      # "@0": what the page has seen at the title, the interface's programs too
