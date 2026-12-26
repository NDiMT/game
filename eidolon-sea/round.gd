extends Node3D
# THE STONES AND THE WATER LILIES round what stands in the sea (tools/rocks.py makes them; a level says which set: rocks_woman.py, ...). A level calls
# make() as it is built and give() each frame, after the sea has been told its own.
const BIG := AABB(Vector3(-45, -14, -45), Vector3(90, 28, 90)); const SAME := ["sun", "sun_r", "px_u", "far_l", "mid", "rip_t", "rip_k", "stir", "clear_k"]; const AIR := ["far_v", "u_h", "warm"]
var ms := []; var had := {}; var apart := 4.7      # what stands farther than this from the middle is a stone: beyond all that is hers, nearer than any stone
func make(w: Node3D, name_ := "", keep := 1.0) -> void:                       # keep: 1 where the lilies leave the middle free as the eye turns
	var b := FileAccess.get_file_as_bytes("res://models/rocks%s.bin" % name_); var h := b.slice(0, 16).to_int32_array(); var o := 16 + h[0] * h[1] * 16
	var pt := ImageTexture.create_from_image(Image.create_from_data(h[1], h[0], false, Image.FORMAT_RGBAF, b.slice(16, o))); var wt := ImageTexture.create_from_image(Image.create_from_data(h[2], h[3], false, Image.FORMAT_RGF, b.slice(o)))
	for q in [["rocks", "rock", 0], ["lilies", "lily", 2]]:
		var g: Node3D = w.model("res://models/%s%s.glb" % [q[0], name_]); var m: ShaderMaterial = w.mat(q[1]); ms.append(m); m.render_priority = q[2]; m.set_shader_parameter("plane_t", pt); m.set_shader_parameter("way_t", wt); m.set_shader_parameter("heights", float(h[3])); m.set_shader_parameter("wide", keep)
		for i in w.meshes(g): i.material_override = m; i.custom_aabb = BIG
	var v := PackedVector3Array(); var ix := PackedInt32Array()                 # the foam: one band, 36 places round, for every stone
	for i in 37: for d in [-0.10, 0.12, 0.45, 1.2]: v.append(Vector3(i / 36.0 * TAU, d, 0))
	for i in 36: for j in 3: var a := i * 4 + j; ix.append_array([a, a + 4, a + 1, a + 1, a + 4, a + 5])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_INDEX] = ix; var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = me; mm.instance_count = h[0]; for i in h[0]: mm.set_instance_transform(i, Transform3D())
	var fm: ShaderMaterial = w.mat("foam"); ms.append(fm); fm.render_priority = 1; fm.set_shader_parameter("plane_t", pt); fm.set_shader_parameter("planes", h[1]); var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = fm; mi.custom_aabb = BIG; add_child(mi)
func give(w: Node3D) -> void:                                                 # what the sea and the sky have been told, told to these too, when it changes
	for s in [[SAME, w.sea_m], [AIR, w.back_m]]: for k in s[0]:
		var v = s[1].get_shader_parameter(k); if v != null and v != had.get(k): had[k] = v; for m in ms: m.set_shader_parameter(k, v)
	if had.get("stones") != apart: had["stones"] = apart; w.sea_m.set_shader_parameter("stones", apart)
