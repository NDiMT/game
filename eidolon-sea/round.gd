extends Node3D
# THE STONES AND RUINS round what stands in the sea (tools/rocks.py makes them; a level says which set: rocks_woman.py, ...). They stand on the sea's floor and go round with it: right from
# every side by their places alone, always there, always whole; nothing comes or goes as the eye turns, only the water covers them. A level calls make() as it is built and give() each frame, after the
# sea has been told its own. Their foam and rings are the sea's own: tex/shore.png knows the stones too (tools/shore.py).
const BIG := AABB(Vector3(-45, -14, -45), Vector3(90, 60, 90)); const SAME := ["clear_k", "body"]
var ms := []; var had := {}; var told := false
func make(w: Node3D, name_ := "") -> void:
	for o: MeshInstance3D in w.meshes(w.model("res://models/rocks%s.glb" % name_)): var m: ShaderMaterial = w.mat("rock"); ms.append(m); o.material_override = m; o.custom_aabb = BIG
func give(w: Node3D) -> void:                                                 # what the sea has been told, told to these too, when it changes
	for k in SAME: var v = w.sea_m.get_shader_parameter(k); if v != null and v != had.get(k): had[k] = v; for m in ms: m.set_shader_parameter(k, v)
	if not told: told = true; if w.sea_m.get_shader_parameter("body") == null: w.sea_m.set_shader_parameter("body", Vector4(6.1, -9.8, -11.0, 1.0))      # (soft under the water out to where the stones stand)
