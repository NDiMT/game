extends RefCounted
## Pictures of monsters. make(kind, id) gives a Node3D that stands on its origin and looks along +z, with:
##   set_state(name, k)   every frame. name: "sleep" "idle" "walk" (k = seconds in it) | "wind" "strike" "after" "rise" "stun" (k = 0..1 through it)
##   hurt(dir)            a blow from direction dir (world, may be zero)
##   die()                falls apart and frees itself
##   anchors              {"head": Node3D, "mouth": Node3D, "hand": Node3D}: places to hang things on; "head" always exists
##   tall                 metres, for bars and names over it
##   how                  which attack a wind-up announces, if the kind has several (see art/monsters/<kind>.gd)   fly  height over the floor, for the shadow
## A kind without a file in art/monsters is shown by the slime.

static func make(kind: String, id := 0) -> Node3D:
	if preload("res://core/look.gd").dark: var d: Node3D = load("res://dark/figures.gd").monster(kind, id); if d: return d
	var own := "res://art/monsters/%s.gd" % kind
	var n: Node3D = load(own if ResourceLoader.exists(own) else "res://art/monsters/slime.gd").new()
	n.setup(id, 1.0)
	return n
