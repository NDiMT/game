extends Node3D
## Draws every spatial shader under dark/ (or only=a,b) once on a triangle, for tools/glsl.mjs lone: Mesa writes down the GLSL of each program (MESA_SHADER_CAPTURE_PATH).
func _all(d: String) -> PackedStringArray:
	var o := PackedStringArray()
	for f in DirAccess.get_directories_at(d): if f != "tools": o.append_array(_all(d + "/" + f))
	for f in DirAccess.get_files_at(d): if f.ends_with(".gdshader") and FileAccess.get_file_as_string(d + "/" + f).contains("shader_type spatial"): o.append(d + "/" + f)
	return o
func _ready() -> void:
	load("res://dark/light.gd").begin(); var c := Camera3D.new(); add_child(c); c.current = true
	var only := ""; var many := false; for a in OS.get_cmdline_user_args(): if a.begins_with("only="): only = a.trim_prefix("only=")
	for f in _all("res://dark"):
		var n := f.trim_prefix("res://dark/").trim_suffix(".gdshader"); if only != "" and n not in only.split(","): continue
		var m := ShaderMaterial.new(); m.shader = load(f); var q := QuadMesh.new(); var i := MeshInstance3D.new(); i.mesh = q; i.material_override = m; i.position.z = -3; i.custom_aabb = AABB(Vector3.ONE * -50, Vector3.ONE * 100); add_child(i)
	for k in 4: await get_tree().process_frame
	get_tree().quit()
