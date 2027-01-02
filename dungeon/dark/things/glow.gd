extends RefCounted
## Finds the lamps of the place a node stands in, and hides whether they are those of dark/light.gd (lamp) or the older ones (add).
static func of(n: Node) -> Node:
	var up: Node = n.get_parent()
	while up:
		for s: String in ["light", "view", "play"]:
			if s in up and up.get(s) is Node:
				var q: Node = up.get(s)
				if q.has_method("lamp") or q.has_method("add"): return q
				if "light" in q and q.get("light") is Node: return q.light
				if "view" in q and q.get("view") is Node and "light" in q.view: return q.view.light
		up = up.get_parent()
	return null
static func lamp(l: Node, p: Vector3, c: Color, strength: float, reach: float, flicker := 1.0, haze := true, shadow := false) -> int:
	if l == null: return 0
	if l.has_method("lamp"): return l.lamp(p, c, strength, reach, shadow, flicker, haze)
	return l.add(p, strength * 0.25, 0.0)
static func power(l: Node, id: int, s: float) -> void:
	if id and is_instance_valid(l):
		if l.has_method("power"): l.power(id, s)
		elif "flashes" in l and l.flashes.has(id): l.flashes[id][1] = s * 0.25
static func move(l: Node, id: int, p: Vector3) -> void: if id and is_instance_valid(l): l.move(id, p)
static func remove(l: Variant, id: int) -> void: if id and is_instance_valid(l): l.remove(id)
