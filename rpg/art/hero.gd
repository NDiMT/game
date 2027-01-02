extends Node3D
## A friend. Passes every call on to the picture of the look that is on: art/old/hero.gd, or with look=dark dark/heroes/hero.gd (dark/figures.gd says which).
##   setup(seat, cls) pose(speed, side, pitch, dt) act(name) carry(on) arm(weapon id)   anchors: head hand_r hand_l arm
const Look := preload("res://core/look.gd")
var n: Node3D
var anchors: Dictionary: get = _anchors
func _init() -> void:
	var F: GDScript = load("res://dark/figures.gd") if Look.dark else null; var s: GDScript = F.find(F.HERO) if F else null
	n = (s if s else load("res://art/old/hero.gd")).new(); add_child(n)
	if s: F.cast(n)
func _anchors() -> Dictionary: return n.anchors
func setup(seat: int, cls: String) -> void: n.setup(seat, cls)
func arm(id: String) -> void: n.arm(id)
func wear(w: Dictionary, now := false) -> void: if n.has_method("wear"): n.wear(w, now)      # {helm chest hands feet: id of a piece of armour or ""}
func act(what: String) -> void: n.act(what if n.has_method("gauge") else what.rstrip("012345"))
func gauge(k: float) -> void: if n.has_method("gauge"): n.gauge(k)
func carry(on: bool) -> void: n.carry(on)
func pose(speed: float, side: float, pitch: float, dt: float) -> void: n.pose(speed, side, pitch, dt)
func _get(p: StringName) -> Variant: return n.get(p) if n else null
