extends RefCounted
## Things that stand in rooms. make(thing) gives the picture of one entry of room.things (origin at its place, facing +z).
## The node may have methods the game calls when it has them:
##   act(name, k)   spikes: "up" 0..1 | chest: "open" 0..1 | shrine: "used" | keg: "lit" 0..1 | everything: "lift" 0..1 (can be used now)
##   smash()        it breaks: play it, then free yourself
const Files := preload("res://core/files.gd")
const Mats := preload("res://art/mats.gd")

const CANDLE_TIPS := [[-0.17, 0.33, 0.05, 0.05], [0.0, 0.55, -0.05, 0.06], [0.17, 0.23, 0.08, 0.045], [0.09, 0.14, 0.2, 0.04]]

static func _dark() -> GDScript: return load("res://dark/figures.gd").find(load("res://dark/figures.gd").PROPS) if preload("res://core/look.gd").dark else null
static func make(t: Dictionary) -> Node3D:
	if _dark(): var d: Node3D = _dark().make(t); if d: return d
	var n: Node3D = preload("res://art/prop.gd").new()
	n.kind = t.kind
	var who: int = 0 if t.kind in ["pillar", "candles", "bones", "wheel", "spikes", "shrine"] else Mats.WHO.thing + int(t.id) % 40
	n.mat = Mats.world(who)
	n.part("props/" + t.kind)
	match t.kind:
		"chest": n.lid = n.part("props/chest_lid"); n.lid.position = Vector3(0, 0.48, -0.3)
		"stall": n.who = preload("res://art/merchant.gd").new(); n.add_child(n.who); n.who.position = Vector3(0.02, 0.0, -0.80); n.who.scale = Vector3.ONE * 1.16
		"spikes": n.lid = n.part("props/spike"); n.lid.position.y = -0.9
	return n

## Fires that belong to a thing: [x, y, z, size] in its own frame
static func fires(kind: String) -> Array:
	match kind:
		"candles": return CANDLE_TIPS
		"wheel":
			var o := []
			for i in 8: var a := (i + 0.5) * PI / 4; o.append([cos(a) * 0.92, 0.27, sin(a) * 0.92, 0.055])
			return o
		"shrine": return [[-0.52, 1.43, 0.2, 0.055], [0.52, 1.43, 0.2, 0.055], [-0.64, 1.33, 0.03, 0.045], [0.64, 1.33, 0.03, 0.045], [-0.85, 0.56, 0.62, 0.05], [0.85, 0.56, 0.62, 0.05], [0.0, 2.1, -0.12, 0.08]]
		"keg": return [[0.15, 1.03, 0.055, 0.03]]
		"stall": return [[-0.72, 1.36, 0.06, 0.06]]
	return []
