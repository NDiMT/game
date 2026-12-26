extends Node3D
# THE STONES AND THE WATER LILIES round what stands in the sea (tools/rocks.py makes them; a level says which set: rocks_woman.py, ...). They go round with it and are right
# from every side by their places alone: nothing comes or goes as the eye turns. A level calls make() as it is built and give() each frame, after the sea has been told its own.
# Their foam and rings are the sea's own: tex/shore.png knows the stones too (tools/shore.py).
const BIG := AABB(Vector3(-45, -14, -45), Vector3(90, 60, 90)); const SAME := ["px_u", "mid", "rip_t", "rip_k", "clear_k", "body"]
var ms := []; var had := {}; var told := false
func make(w: Node3D, name_ := "") -> void:
	var b := FileAccess.get_file_as_bytes("res://models/rocks%s.bin" % name_); var h := b.slice(0, 8).to_int32_array(); var lh := b.slice(8, 16).to_float32_array()      # how many lilies, at how many heights; the lowest, the highest; then where each floats
	var wt := ImageTexture.create_from_image(Image.create_from_data(h[0], h[1], false, Image.FORMAT_RGF, b.slice(16, 16 + h[0] * h[1] * 8)))
	for q in [["rocks", ["rock"]], ["lilies", ["lily_touch", "lily"]]]:
		var g: Node3D = w.model("res://models/%s%s.glb" % [q[0], name_]); var i := 0
		for o: MeshInstance3D in w.meshes(g):
			var n: String = "rock" if q[0] == "rocks" else "lily_touch" if String(o.name).begins_with("touch") else "lily"; var m: ShaderMaterial = w.mat(n); ms.append(m); o.material_override = m; o.custom_aabb = BIG; i += 1
			if n != "rock": m.render_priority = 2 if n == "lily" else 1; m.set_shader_parameter("way_t", wt); m.set_shader_parameter("way", Vector4(lh[0], lh[1] - lh[0], h[1], 0.0))
func give(w: Node3D) -> void:                                                 # what the sea has been told, told to these too, when it changes
	for k in SAME: var v = w.sea_m.get_shader_parameter(k); if v != null and v != had.get(k): had[k] = v; for m in ms: m.set_shader_parameter(k, v)
	if not told: told = true; if w.sea_m.get_shader_parameter("body") == null: w.sea_m.set_shader_parameter("body", Vector4(5.7, -9.8, -11.0, 1.0))      # (soft under the water out to where the stones stand)
