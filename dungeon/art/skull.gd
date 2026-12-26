extends Node3D
## What is left of a hero: head and jaw. Origin on the ground under it, looks along +z.
const Files := preload("res://core/files.gd")
const Mats := preload("res://art/mats.gd")
var _jaw: Node3D
var _bite := 0.0
func setup(seat: int) -> void:
	var mat := Mats.flesh(Mats.WHO.player + seat)
	var c := Node3D.new(); c.position.y = 0.17; add_child(c)
	for id in ["head", "jaw"]:
		var m := MeshInstance3D.new(); m.mesh = Files.mesh("skull/" + id); m.material_override = mat; c.add_child(m)
		if id == "jaw": m.position = (Files.mesh_at("skull/jaw") - Files.mesh_at("skull/head")) * 0.165; _jaw = m
func bite() -> void: _bite = 1.0
func _process(dt: float) -> void:
	_bite = maxf(0.0, _bite - dt * 3.5); _jaw.rotation.x = 0.06 + 0.6 * sin(PI * _bite)
