extends Node3D
# THE STONES AND THE WATER LILIES round what stands in the sea (tools/rocks.py makes them; a level says which set: rocks_woman.py, ...). A level calls
# make() as it is built and give() each frame, after the sea has been told its own.
const BIG := AABB(Vector3(-45, -14, -45), Vector3(90, 60, 90)); const SAME := ["sun", "sun_r", "px_u", "far_l", "mid", "rip_t", "rip_k", "stir", "clear_k"]; const AIR := ["far_v", "u_h", "warm"]
var ms := []; var had := {}; var apart := 4.7      # what stands farther than this from the middle is a stone: beyond all that is hers, nearer than any stone
# a set with heights of its own (a building's): each stone [place, top, reach at its top, more each metre down, group]; the first lily of each group; where they float at each height; the parts of the building whose front the lilies leave free [x, z, half as broad, from which sea, up to which, how far toward the eye]; how much of each stone, of each group, is there now
var own := []; var lead := []; var way := PackedFloat32Array(); var post := []; var lohi := Vector2(-6.0, 8.6); var clear := 0.0; var nl := 0; var nh := 0; var there := PackedFloat32Array(); var here := PackedFloat32Array(); var last := Vector4(99, 0, 0, 0); var rest := false; const DEEP := 5.7
func make(w: Node3D, name_ := "", keep := 1.0) -> void:                       # keep: 1 where the lilies leave the middle free as the eye turns
	var b := FileAccess.get_file_as_bytes("res://models/rocks%s.bin" % name_); var h := b.slice(0, 16).to_int32_array(); var o := 16 + h[0] * h[1] * 16
	var e := o + h[2] * h[3] * 8; if b.size() > e: _own(b.slice(e).to_float32_array(), b.slice(16, o).to_float32_array(), h, b.slice(o, e).to_float32_array())
	var pt := ImageTexture.create_from_image(Image.create_from_data(h[1], h[0], false, Image.FORMAT_RGBAF, b.slice(16, o))); var wt := ImageTexture.create_from_image(Image.create_from_data(h[2], h[3], false, Image.FORMAT_RGF, b.slice(o, e)))
	for q in [["rocks", "rock", 0], ["lilies", "lily", 2]]:
		var g: Node3D = w.model("res://models/%s%s.glb" % [q[0], name_]); var m: ShaderMaterial = w.mat(q[1]); ms.append(m); m.render_priority = q[2]; m.set_shader_parameter("plane_t", pt); m.set_shader_parameter("way_t", wt); m.set_shader_parameter("heights", float(h[3])); m.set_shader_parameter("wide", keep); m.set_shader_parameter("some", own.size() > 0); m.set_shader_parameter("span", Vector2(lohi.x, lohi.y - lohi.x)); if q[2] == 2 and own.size() > 0: m.set_shader_parameter("grp", grp)
		for i in w.meshes(g): i.material_override = m; i.custom_aabb = BIG
	var v := PackedVector3Array(); var ix := PackedInt32Array()                 # the foam: one band all round, for every stone
	var seg := 36 if own.is_empty() else 26
	for i in seg + 1: for d in [-0.10, 0.12, 0.45, 1.2]: v.append(Vector3(i / float(seg) * TAU, d, 0))
	for i in seg: for j in 3: var a := i * 4 + j; ix.append_array([a, a + 4, a + 1, a + 1, a + 4, a + 5])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_INDEX] = ix; var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = me; mm.instance_count = h[0]; for i in h[0]: mm.set_instance_transform(i, Transform3D())
	var fm: ShaderMaterial = w.mat("foam"); ms.append(fm); fm.render_priority = 1; fm.set_shader_parameter("plane_t", pt); fm.set_shader_parameter("planes", h[1]); fm.set_shader_parameter("some", own.size() > 0); var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = fm; mi.custom_aabb = BIG; add_child(mi)
var grp := PackedFloat32Array()
func _own(x: PackedFloat32Array, pl: PackedFloat32Array, h: PackedInt32Array, wy: PackedFloat32Array) -> void:      # what tools/rocks.py wrote after the rest (TAIL)
	lohi = Vector2(x[0], x[1]); apart = x[2]; clear = x[3]; way = wy; nl = h[2]; nh = h[3]; var o := 5; there.resize(24); there.fill(1.0); here.resize(20); here.fill(1.0)
	for i in int(x[4]): post.append([Vector2(x[o], x[o + 1]), x[o + 2], x[o + 3], x[o + 4], x[o + 5]]); o += 6
	for i in h[0]: var q := i * h[1] * 4; own.append([Vector2(pl[q], pl[q + 1]), pl[q + 2], x[o], x[o + 1], int(x[o + 2])]); o += 3
	for i in nl: var k := int(x[o + i]); grp.append(k); if k >= lead.size(): lead.append(i)
func give(w: Node3D) -> void:                                                 # what the sea and the sky have been told, told to these too, when it changes
	for s in [[SAME, w.sea_m], [AIR, w.back_m]]: for k in s[0]:
		var v = s[1].get_shader_parameter(k); if v != null and v != had.get(k): had[k] = v; for m in ms: m.set_shader_parameter(k, v)
	if own.size() > 0: _near(w)
	elif had.get("stones") != apart: had["stones"] = apart; w.sea_m.set_shader_parameter("stones", apart)
func _near(w: Node3D) -> void:                                                # as the eye turns, a tall stone that would stand before the building is away (one far behind too: only its foot would show in the pale air), and so is a group of lilies before it as it is seen under the water, or where the words stand; the sea is told where in the picture stones are: elsewhere it looks for none
	var still: bool = not w.is_processing(); var dt := 1.0 if still or last.x > 90.0 else clampf(w.now - last.w, 0.0, 0.1) * 2.6
	if not still and rest and absf(w.sea - last.x) < 0.02 and absf(w.ex.x - last.y) + absf(w.ex.y - last.z) < 0.004 and w.far <= 0.0: last.w = w.now; return
	last = Vector4(w.sea, w.ex.x, w.ex.y, w.now); rest = true; var box := {}; var half: float = w.cam.size * 0.5 * maxf(w.view().x / maxf(w.view().y, 1.0), 0.1) + 0.3
	for i in own.size():
		var s: Array = own[i]; var x: float = s[0].dot(w.ex); var v: float = s[0].dot(w.ev); var over: float = s[1] - w.sea; var r: float = s[2] + s[3] * maxf(over, 0.0)
		var m := 0.0 if there[i] > 0.5 else 0.12; var side := absf(x) - r - m; var to := 0.0 if (v > 0.0 and side < clear and 0.866 * over - 0.5 * v > (-2.2 if side > 1.9 else -5.0)) or (v < -4.0 + m and over > 4.5 - m) else 1.0; there[i] = move_toward(there[i], to, dt); rest = rest and there[i] == to
		if there[i] <= 0.0 or over < -DEEP or absf(x) - r > half or v < -9.0: continue
		var a := Vector4(x - r - 0.5, v - maxf(over, 0.0) * 1.732 - r - 0.6, x + r + 0.5, v + (DEEP + minf(over, 0.0)) * 1.732 + r + 0.6); var b: Vector4 = box.get(s[4], a); box[s[4]] = Vector4(minf(a.x, b.x), minf(a.y, b.y), maxf(a.z, b.z), maxf(a.w, b.w))
	var q := PackedVector4Array(); for b in box.values(): if q.size() < 6: q.append(Vector4((b.x + b.z) * 0.5, (b.y + b.w) * 0.5, (b.z - b.x) * 0.5, (b.w - b.y) * 0.5))
	w.sea_m.set_shader_parameter("stones", apart if q.size() > 0 else 0.0); while q.size() < 6: q.append(Vector4.ZERO)
	var l := clampf((w.sea - lohi.x) / (lohi.y - lohi.x), 0.0, 1.0) * (nh - 1); var f := mini(int(l), nh - 2); l -= f; var foot: float = w.cam.global_position.dot(w.cam.global_basis.y) - 0.75 * 0.5 * w.cam.size
	for g in lead.size():
		var k: int = (f * nl + lead[g]) * 2; var c := Vector2(way[k], way[k + 1]).lerp(Vector2(way[k + nl * 2], way[k + nl * 2 + 1]), l); var x := c.dot(w.ex); var v := c.dot(w.ev); var m := 0.7 if here[g] > 0.5 else 0.9
		var to := 0.0 if 0.866 * w.sea - 0.5 * (v + 1.3) < foot + (m - 0.7) else 1.0
		for p in post: var d: float = v - p[0].dot(w.ev); if w.sea > p[2] and w.sea < p[3] and d > 0.0 and d < p[4] and absf(x - p[0].dot(w.ex)) < p[1] + m: to = 0.0
		here[g] = move_toward(here[g], to, dt); rest = rest and here[g] == to
	w.sea_m.set_shader_parameter("crag", q); for m in [ms[0], ms[2]]: m.set_shader_parameter("there", there)
	ms[1].set_shader_parameter("here", here)
