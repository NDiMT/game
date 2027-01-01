extends Node3D
## Draws every spatial shader (or only=thing,water) once as a MultiMesh, the way the game draws, for tools/glsl.mjs lone: Mesa writes down the GLSL of each program (MESA_SHADER_CAPTURE_PATH).
func _all(d: String) -> PackedStringArray:
	var o := PackedStringArray()
	for f: String in DirAccess.get_directories_at(d): if not f in [".godot", "build", "looks", "old", "tools", "web"]: o.append_array(_all(d.path_join(f)))
	for f: String in DirAccess.get_files_at(d): if f.ends_with(".gdshader") and FileAccess.get_file_as_string(d.path_join(f)).contains("shader_type spatial"): o.append(d.path_join(f))
	return o
func _ready() -> void:
	load("res://picture/picture.gd").globals(); var c := Camera3D.new(); add_child(c); c.current = true; var only := ""; var M: GDScript = load("res://core/mesh.gd")
	for a: String in OS.get_cmdline_user_args(): if a.begins_with("only="): only = a.trim_prefix("only=")
	for f: String in _all("res://"):
		if only != "" and not f.get_file().get_basename() in only.split(","): continue
		var m := ShaderMaterial.new(); m.shader = load(f); var i := MultiMeshInstance3D.new(); i.multimesh = M.many(M.of("lone", [["ball", Vector3.ZERO, Vector3.ZERO, 1.0, "ffffff"]]), M.one(Transform3D(Basis(), Vector3(0, 0, -3)))); i.material_override = m; i.custom_aabb = AABB(Vector3.ONE * -50, Vector3.ONE * 100); add_child(i)
	for k in 4: await get_tree().process_frame
	get_tree().quit()
