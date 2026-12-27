extends Node3D
## One's own hands. Passes every call on to the picture of the look that is on: art/old/hands.gd, or with look=dark dark/hands/hands.gd (dark/figures.gd says which).
##   setup(cls) move(speed, bob, turn, fall, dt) act(name) show_hands(on) arm(weapon id) tip()
const Look := preload("res://core/look.gd")
var n: Node3D
func _init() -> void:
	var s: GDScript = load("res://dark/figures.gd").find(load("res://dark/figures.gd").HANDS) if Look.dark else null
	n = (s if s else load("res://art/old/hands.gd")).new(); add_child(n)
func setup(cls: String) -> void: n.setup(cls)
func arm(id: String) -> void: if n.has_method("arm"): n.arm(id)
func wear(w: Dictionary, now := false) -> void: if n.has_method("wear"): n.wear(w, now)
func tip() -> Vector3: return n.tip()
func show_hands(on: bool) -> void: n.show_hands(on)
func act(what: String) -> void:
	if what == "switch" and is_instance_valid(Look.play) and Look.play.me and Look.play.me.hands == self and Look.play.me.kit: arm(Look.play.me.kit.weapon.get("id", ""))
	n.act(what if n.has_method("gauge") else what.rstrip("012345"))
func gauge(k: float) -> void: if n.has_method("gauge"): n.gauge(k)      # 0..1 what the class has gathered (heroes/base.gd)
func move(speed: float, bob: float, turn: Vector2, fall: float, dt: float) -> void: n.move(speed, bob, turn, fall, dt)
func _get(p: StringName) -> Variant: return n.get(p) if n else null
