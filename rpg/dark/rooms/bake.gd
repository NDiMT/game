extends SceneTree
## Makes dark/rooms/kit.bin: every piece of the kit, the vault webs of every shape in world/shapes.txt, the sculptures. After a change in kit.gd, shape.gd, build.gd's vault or shapes.txt:
##   godot --headless --path . -s dark/rooms/bake.gd      (without it everything still stands, but is made on the spot, which one feels)
const Kit := preload("res://dark/rooms/kit.gd")
const Build := preload("res://dark/rooms/build.gd")
const Dress := preload("res://dark/rooms/dress.gd")
const Room := preload("res://world/room.gd")
const Shape := preload("res://dark/nave/shape.gd")
const Pack := preload("res://dark/pack.gd")
func _init() -> void:
	Kit.fresh = true; Shape.taken = {}; var out := {}; var t := Time.get_ticks_msec()
	for m: Dictionary in Kit.new().get_method_list(): if Kit.PIECES.has(m.name.trim_prefix("_")): Kit.mesh(m.name.trim_prefix("_"))
	for k: String in Kit.FAR: Kit.mesh(k + "'")
	for n: String in Room.shapes():
		for kind: String in Room.shapes()[n].for:
			var r := Room.make({"shape": n, "seed": 1, "kind": kind, "step": 1}); var b := Build.new(null, r, {"seed": 1, "mood": "moon", "name": "nave", "end": "win0", "moon": Color.WHITE}); b._cuts(); b._vault()
	for k in Shape.taken: out[k] = [Pack.surface(Shape.taken[k])]
	for n: String in ["pray", "guard", "mother", "lying", "rock_a", "rock_b", "heap", "wax"]:
		var a := Dress.arrays(n); out[n] = [Pack.surface(a[0], a[1])]; out[n + "'"] = [Pack.surface(a[2])]
	var size := Pack.keep("res://dark/rooms/kit.bin", Kit.key(), out, Kit.bars); print("KIT ", out.size(), " meshes, ", size / 1024, " KB, ", Time.get_ticks_msec() - t, " ms"); quit()
