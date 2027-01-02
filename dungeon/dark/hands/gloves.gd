extends RefCounted
## The gloves one wears, on one's own two hands: put(hands, worn) as often as one likes, it reads a mesh a call and answers true when they are on (or off). Hands of dark/hands/sdf/glove.glsl on the bones all four classes share; the class's own come back when nothing is worn.
const Look := preload("res://dark/heroes/looks.gd")
const Rig := preload("res://dark/hands/rig.gd")
const Armour := preload("res://dark/heroes/armour.gd")
static func put(hands: Node3D, worn: Dictionary) -> bool:
	var id := str(worn.get("hands", "")); var model := Armour.glove_model(id); if model == "": id = ""
	if id != "" and not Armour.hand_ready(id): return false
	for h: Dictionary in hands._hands:
		var m: MeshInstance3D = h.n.get_child(0)
		if not h.has("bare"): h.bare = [h.rig, h.mat, m.mesh]
		if id == "": h.rig = h.bare[0]; h.mat = h.bare[1]; m.mesh = h.bare[2]; m.material_override = h.mat; continue
		var mat := Look.material(hands.cls, true); mat.set_shader_parameter("grade", 2); Armour.dress(mat, worn, Look.DYE[hands.cls][0], 3)
		h.mat = mat; h.rig = Rig.new(model, mat); m.mesh = Armour.hand(id, hands._low); m.material_override = mat
	return true
