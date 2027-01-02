extends RefCounted
## Meshes, materials, the sun's picture (PEN). Everything is a MultiMesh with colours and custom data: one program each for drawing and casting.
const Solid := preload("res://shade/toon.gdshader"); const Cast := preload("res://shade/cast.gdshader")
var root: Node3D; var brush: ImageTexture; var wash: ImageTexture; var sunview: SubViewport; var mats := []; var mesh_ := {}; var tris := 0; var cast_tris := 0; var nodes := 0; var cast_still: ShaderMaterial; var still: ShaderMaterial;
func _init(r: Node3D) -> void:
	root = r
	var b := FileAccess.get_file_as_bytes("res://mesh/brush.bin"); var im := Image.create_from_data(128, 128, false, Image.FORMAT_RGB8, b); im.generate_mipmaps(); brush = ImageTexture.create_from_image(im)
	im = Image.create_from_data(128, 128, false, Image.FORMAT_RGBA8, FileAccess.get_file_as_bytes("res://mesh/wash.bin")); im.generate_mipmaps(); wash = ImageTexture.create_from_image(im)
	sunview = SubViewport.new(); sunview.size = Vector2i(1024, 1024); sunview.own_world_3d = false; sunview.render_target_update_mode = SubViewport.UPDATE_ALWAYS; sunview.msaa_3d = Viewport.MSAA_DISABLED; root.add_child(sunview)
	var c := Camera3D.new(); c.cull_mask = 2; c.position = Vector3(0, 30, 30); c.look_at_from_position(c.position, Vector3.ZERO); c.fov = 120; c.current = true
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(1, 1, 1); c.environment = e; sunview.add_child(c)
	still = mat(false); cast_still = cast(false)
func mat(rig: bool, line := 1.0) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = Solid; m.set_shader_parameter("brush", brush); m.set_shader_parameter("shade", sunview.get_texture()); m.set_shader_parameter("rig", rig); m.set_shader_parameter("line", line); mats.append(m); return m
## how many triangles are really asked for
func count() -> int:
	var n := 0
	for g in root.get_children():
		if g is MultiMeshInstance3D and g.layers == 1 and g.visible: n += int(g.multimesh.mesh.get_meta("t")) * (g.multimesh.instance_count if g.multimesh.visible_instance_count < 0 else g.multimesh.visible_instance_count)
	return n
func cast(rig: bool) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = Cast; m.set_shader_parameter("rig", rig); return m
func mesh(name_: String) -> ArrayMesh:
	if mesh_.has(name_): return mesh_[name_]
	var b := FileAccess.get_file_as_bytes("res://mesh/%s.bin" % name_); var n := b.decode_s32(0); var ni := b.decode_s32(4); var ns := b.decode_s32(8); var o := 12; var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = b.slice(o, o + n * 12).to_vector3_array(); o += n * 12; a[Mesh.ARRAY_NORMAL] = b.slice(o, o + n * 12).to_vector3_array(); o += n * 12
	a[Mesh.ARRAY_TEX_UV] = b.slice(o, o + n * 8).to_vector2_array(); o += n * 8; a[Mesh.ARRAY_TEX_UV2] = b.slice(o, o + n * 8).to_vector2_array(); o += n * 8
	a[Mesh.ARRAY_COLOR] = b.slice(o, o + n * 16).to_color_array(); o += n * 16; a[Mesh.ARRAY_CUSTOM0] = b.slice(o, o + n * 4); o += n * 4; a[Mesh.ARRAY_INDEX] = b.slice(o, o + ni * 4).to_int32_array()
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); m.custom_aabb = AABB(Vector3(-500, -500, -500), Vector3(1000, 1000, 1000)); mesh_[name_] = m; m.set_meta("t", ni / 3)
	a[Mesh.ARRAY_INDEX] = (a[Mesh.ARRAY_INDEX] as PackedInt32Array).slice(0, ns); m.set_meta("a", a); m.set_meta("s", ns / 3); return m
## only what throws a shadow, without the ink
func shade_of(name_: String) -> ArrayMesh:
	var q := name_ + "*"
	if mesh_.has(q): return mesh_[q]
	var a: Array = mesh(name_).get_meta("a"); var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); mesh_[q] = m; return m
static func place(mm: MultiMesh, i: int, x: Transform3D) -> void:
	mm.set_instance_transform(i, x)
	if mm.has_meta("twin"): mm.get_meta("twin").set_instance_transform(i, x)
## everything that has no body (shade/puff.gdshader): one draw, 2 triangles each
func airy() -> MultiMesh:
	var q := QuadMesh.new(); q.size = Vector2.ONE; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = q; var m := ShaderMaterial.new(); m.shader = preload("res://shade/puff.gdshader"); m.set_shader_parameter("wash", wash)
	q.set_meta("t", 2); var g := MultiMeshInstance3D.new(); g.multimesh = mm; g.material_override = m; g.layers = 1; g.custom_aabb = AABB(Vector3(-500, -500, -500), Vector3(1000, 1000, 1000)); root.add_child(g); nodes += 1; return mm
## n copies of a mesh; shadow: material for the sun's picture or null
func put(name_: String, n: int, m: ShaderMaterial, shadow: ShaderMaterial = null) -> MultiMesh:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = mesh(name_); mm.instance_count = n
	for i in n: mm.set_instance_transform(i, Transform3D()); mm.set_instance_color(i, Color.WHITE); mm.set_instance_custom_data(i, Color(fmod(i * .37, 1.0), fmod(i * .61, 1.0), 0, 0))
	var g := MultiMeshInstance3D.new(); g.multimesh = mm; g.material_override = m; g.layers = 1; g.custom_aabb = AABB(Vector3(-500, -500, -500), Vector3(1000, 1000, 1000)); root.add_child(g); mm.set_meta("node", g); tris += mm.mesh.get_meta("t") * n; nodes += 1
	if shadow:
		var m2 := MultiMesh.new(); m2.transform_format = MultiMesh.TRANSFORM_3D; m2.use_colors = true; m2.use_custom_data = true; m2.mesh = shade_of(name_); m2.instance_count = n
		for i in n: m2.set_instance_transform(i, Transform3D()); m2.set_instance_color(i, Color.WHITE)
		mm.set_meta("twin", m2); cast_tris += m2.mesh.get_surface_count() * mm.mesh.get_meta("s") * n; var s := MultiMeshInstance3D.new(); s.multimesh = m2; s.material_override = shadow; s.layers = 2; s.custom_aabb = g.custom_aabb; root.add_child(s)
	return mm
## a body with limbs
class Fig:
	var mm: MultiMesh; var m: ShaderMaterial; var s: ShaderMaterial; var b := PackedVector4Array(); var t: Array[Transform3D] = []
	func _init(k, name_: String, line := .85, lift := .25) -> void:
		m = k.mat(true, line); m.set_shader_parameter("hatch", .5); m.set_shader_parameter("lift", lift); s = k.cast(true); mm = k.put(name_, 1, m, s); b.resize(72); t.resize(24)
		for i in 24: bone(i, Transform3D())
	func bone(i: int, x: Transform3D) -> void:
		t[i] = x; var q := x.basis; var o := x.origin
		b[i * 3] = Vector4(q.x.x, q.y.x, q.z.x, o.x); b[i * 3 + 1] = Vector4(q.x.y, q.y.y, q.z.y, o.y); b[i * 3 + 2] = Vector4(q.x.z, q.y.z, q.z.z, o.z)
	func p(i: int, v: Vector3) -> void: bone(i, Transform3D(Basis(), v))
	## the point a limb of length l bends over, towards d
	func bend(i: int, a: int, e: int, l: float, d: Vector3) -> void:
		var u := t[a].origin; var v := t[e].origin; var h := sqrt(maxf(l * l - u.distance_squared_to(v), 0.0)) * .8 + .02; p(i, (u + v) * .5 + d.normalized() * h)
	func at(x: Transform3D) -> void: mm.set_instance_transform(0, x); mm.get_meta("twin").set_instance_transform(0, x)
	func send() -> void: m.set_shader_parameter("B", b); s.set_shader_parameter("B", b)
