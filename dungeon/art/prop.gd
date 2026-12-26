extends Node3D
## Picture of one thing (see props.gd)
const Files := preload("res://core/files.gd")
const Mats := preload("res://art/mats.gd")
var kind := ""
var mat: ShaderMaterial
var lid: Node3D
var who: Node3D                                                 # somebody who belongs to it

func part(id: String) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = Files.mesh(id); m.material_override = mat
	add_child(m)
	return m

func act(name_: String, k: float) -> void:
	if who: who.act(name_, k)
	match [kind, name_]:
		["spikes", "up"]: lid.position.y = lerpf(-0.9, 0.0, k)
		["chest", "open"]: lid.rotation.x = -1.9 * k

func smash() -> void:
	var t := create_tween()
	t.tween_property(self, "scale", Vector3(1.25, 0.05, 1.25), 0.09); t.tween_callback(queue_free)
