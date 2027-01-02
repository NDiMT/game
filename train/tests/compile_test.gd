extends SceneTree
## godot --headless --path . -s tests/compile_test.gd   loads every script and shader of the project; the engine prints what is wrong
func _init() -> void:
	var n := 0; var bad := 0; var todo := ["res://"]
	while not todo.is_empty():
		var d: String = todo.pop_back()
		for f in DirAccess.get_directories_at(d):
			if not f in [".godot", "build", "server", "web", "looks", "old"]: todo.append(d.path_join(f))
		for f in DirAccess.get_files_at(d):
			if f.get_extension() in ["gd", "gdshader", "tscn"]:
				n += 1
				var r := load(d.path_join(f))
				if r == null or (r is GDScript and not r.can_instantiate()): bad += 1; print("BAD ", d.path_join(f))
	print("FILES ", n, " bad ", bad); quit(1 if bad else 0)
