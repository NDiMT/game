extends Node3D
## What is left of a hero: head and jaw. Origin on the ground under it, looks along +z.   setup(seat) bite()   The picture: art/old/skull.gd, or with look=dark dark/heroes/skull.gd (dark/figures.gd)
const Look := preload("res://core/look.gd")
var n: Node3D
func _init() -> void:
	var F: GDScript = load("res://dark/figures.gd") if Look.dark else null; var s: GDScript = F.find(F.SKULL) if F else null
	n = (s if s else load("res://art/old/skull.gd")).new(); add_child(n)
	if s: F.cast(n)
func setup(seat: int) -> void: n.setup(seat)
func bite() -> void: n.bite()
