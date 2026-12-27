extends RefCounted
## Things that stand in rooms, in the dark look. make(thing) gives the picture of one entry of room.things (origin at its place, facing +z); same calls as art/props.gd:
##   act(name, k)   spikes: "up" 0..1 | chest: "open" 0..1 | shrine: "used" | keg: "lit" 0..1 | everything: "lift" 0..1 (can be used now)
##   smash()        it breaks: play it, then free itself
## Each thing brings its own fires and lamps along: nobody has to add flames for it.
static func make(t: Dictionary) -> Node3D:
	if t.kind == "pillar": return null                                # the house has it: dark/rooms/build.gd
	var n: Node3D = preload("res://dark/things/prop.gd").new(); n.setup(t); return n
static func fires(_kind: String) -> Array: return []
