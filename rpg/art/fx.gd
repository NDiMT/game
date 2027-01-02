extends Node3D
## Everything small that flies apart.   burst(place, number, speed)   throw(kind, place, number, way, wild, size, seconds)   ink(place, way, number)   stain(place, radius, seconds)
## The picture: art/old/fx.gd (which says what the kinds are), or with look=dark dark/magic/fx.gd (dark/figures.gd). Whoever wants it without knowing play: the group "fx".
const Look := preload("res://core/look.gd")
var n: Node3D
var solid: RefCounted: set = _solid                              # play.solid, art/spells.gd sets it
func _init() -> void:
	var F: GDScript = load("res://dark/figures.gd") if Look.dark else null; var s: GDScript = F.find(F.FX) if F else null
	n = (s if s else load("res://art/old/fx.gd")).new(); add_child(n)
	if n.is_in_group("fx"): n.remove_from_group("fx")
	add_to_group("fx")
func _solid(s: RefCounted) -> void: solid = s; if "solid" in n: n.solid = s
func burst(p: Vector3, count: int, speed := 4.0) -> void: n.burst(p, count, speed)
func throw(kind: String, p: Vector3, count: int, way := Vector3.ZERO, wild := 1.0, size := 0.05, life := 0.6) -> void: n.throw(kind, p, count, way, wild, size, life)
func ink(p: Vector3, way: Vector3, count: int) -> void: n.ink(p, way, count)
func stain(p: Vector3, r: float, life := 7.0) -> void: n.stain(p, r, life)
## the light a blade leaves in the air: each frame of a blow, by whoever strikes, with both ends of the blade in the world and the light of the weapon:   get_tree().call_group("fx", "arc", self, hilt, point, colour)
func arc(who: Object, hilt: Vector3, point: Vector3, col := Color(1.6, 1.7, 1.8)) -> void: if n.has_method("arc"): n.arc(who, hilt, point, col)
func _get(p: StringName) -> Variant: return n.get(p) if n else null
