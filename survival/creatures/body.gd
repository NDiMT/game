extends RefCounted
## Draws all figures of creatures/: one MultiMesh for each kind, bones in one small float texture (a row per figure). The only file that touches the picture, apart from hand.gd.
##   setup(pic)    begin()    add(kind, place, tint, hit, glow, wet, bones: Array[Transform3D]) -> false when full    done()    drop()      warm() -> nodes
##   Rig: rig(kind) -> {"n", "up" parents, "at" joints, "no" {name: number}}
const M := preload("res://core/mesh.gd")
const BONES := 32
const ROWS := 48
const KINDS := ["hopkin", "thatcher", "clinker", "filch", "skulk", "bystander", "nib", "attendant"]
static var _rigs := {}
var pic: Node
var mat: ShaderMaterial
var cast: ShaderMaterial
var nodes := {}
var shown := 0
var _bytes := PackedFloat32Array()
var _tex: ImageTexture
var _buf := {}
var _had := {}
static func rig(k: String) -> Dictionary:
	if _rigs.is_empty():
		var j := JSON.new(); if j.parse(FileAccess.get_file_as_string("res://creatures/mesh/rigs.json")) != OK: push_error("rigs.json")
		for q: String in j.data:
			var l: Array = j.data[q]; var up := PackedInt32Array(); var at := PackedVector3Array(); var no := {}
			for i in l.size(): up.append(int(l[i][1])); at.append(Vector3(l[i][2], l[i][3], l[i][4])); no[l[i][0]] = i
			_rigs[q] = {"n": l.size(), "up": up, "at": at, "no": no}
	return _rigs.get(k, {})
func setup(p: Node) -> void:
	if pic: return
	pic = p; mat = ShaderMaterial.new(); mat.shader = load("res://creatures/beast.gdshader"); cast = ShaderMaterial.new(); cast.shader = load("res://creatures/beast_cast.gdshader")
	_bytes.resize(BONES * 3 * ROWS * 4); var im := Image.create_from_data(BONES * 3, ROWS, false, Image.FORMAT_RGBAF, _bytes.to_byte_array()); _tex = ImageTexture.create_from_image(im); mat.set_shader_parameter("bones", _tex); cast.set_shader_parameter("bones", _tex)
func _node(k: String) -> MultiMeshInstance3D:
	if nodes.has(k): return nodes[k]
	var i: MultiMeshInstance3D = pic.put(M.get_("creatures/mesh/" + k), M.one(Transform3D(Basis().scaled(Vector3.ONE * 0.0001))), "thing", true, M.get_("creatures/mesh/" + k, 1)); i.material_override = mat
	if i.has_meta("twin"): i.get_meta("twin").material_override = cast
	nodes[k] = i; return i
## The meshes are read while the title stands: one a frame -> true when all are there
func ready_() -> bool:
	for k: String in KINDS: if not nodes.has(k): pic.show_(_node(k), false); return false
	return true
func begin() -> void: _had = _buf; _buf = {}; shown = 0
func add(k: String, x: Transform3D, tint: Color, hit: float, glow: float, wet: float, g: Array[Transform3D]) -> bool:
	if shown >= ROWS: return false
	var at := shown * BONES * 12; var b := _bytes
	for q: Transform3D in g:
		var m := q.basis; var o := q.origin; var i := m.x; var j := m.y; var l := m.z
		b[at] = i.x; b[at + 1] = j.x; b[at + 2] = l.x; b[at + 3] = o.x; b[at + 4] = i.y; b[at + 5] = j.y; b[at + 6] = l.y; b[at + 7] = o.y; b[at + 8] = i.z; b[at + 9] = j.z; b[at + 10] = l.z; b[at + 11] = o.z; at += 12
	_bytes = b; if not _buf.has(k): _buf[k] = PackedFloat32Array()
	_buf[k].append_array(M.one(x, tint, Color(shown, hit, glow, wet))); shown += 1; return true
func done() -> void:
	for k: String in _had: if not _buf.has(k): pic.show_(_node(k), false)
	if shown == 0: return
	for k: String in _buf: pic.set_buf(_node(k), _buf[k]); pic.show_(_node(k), true)
	_tex.update(Image.create_from_data(BONES * 3, ROWS, false, Image.FORMAT_RGBAF, _bytes.to_byte_array()))
func clear() -> void:
	for k: String in nodes: pic.show_(nodes[k], false)
