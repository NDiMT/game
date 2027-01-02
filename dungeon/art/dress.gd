extends RefCounted
## What makes a room look lived and died in: hangings, chains, rubble, ribs, gold. Only pictures: nobody bumps into them, the rules do not know them.
## jobs(view, room) -> small pieces of work for view.gd. Everything of one sort is one draw.
const Files := preload("res://core/files.gd")
const Mats := preload("res://art/mats.gd")
const Room := preload("res://world/room.gd")
const IN := [Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(0, 0, 1)]      # from a wall into the room, by its dir

static func jobs(view: Node3D, r: Dictionary) -> Array:
	var rng := RandomNumberGenerator.new(); rng.seed = hash([r.spec.get("seed", 0), r.spec.shape, "dress"])
	var kind: String = r.spec.get("kind", "fight"); var sets := {"dress/banner": [], "dress/eye": [], "dress/rubble": [], "dress/rib": [], "dress/chain": [], "shots/pile": [], "props/candles": []}
	var flag := "dress/eye" if kind in ["boss", "elite"] else "dress/banner"; var free := func(p: Vector3) -> bool: return not r.things.any(func(t): return Vector2(t.x - p.x, t.z - p.z).length() < 1.0)
	for w in r.walls:
		if w.in != 0: continue
		var n: Vector3 = IN[w.dir]; var yaw := atan2(n.x, n.z); var p := Vector3(w.x, w.base, w.z); var side := Vector3(-n.z, 0, n.x)
		if w.kind == "plain": sets[flag].append(_at(p + Vector3.UP * 2.66 + n * 0.33, yaw))
		if r.storeys > 1 and w.kind != "door" and (int(w.x / 3.0) + int(w.z / 3.0)) % 2 == 0 and rng.randf() < 0.75: sets[flag].append(_at(Vector3(w.x, 5.5, w.z) + n * 0.33, yaw, 1.35))
		if w.kind in ["door", "far"]: continue
		if rng.randf() < 0.32:
			var q := p + n * 0.62 + side * rng.randf_range(-1.1, 1.1); q.y = Room.height(r, q.x, q.z)
			if q.y > -5.0 and not Room.is_ramp(r, q.x, q.z) and free.call(q): sets["dress/rubble"].append(_at(q, rng.randf() * TAU, rng.randf_range(0.7, 1.1)))
		if kind == "boss" and w.kind != "torch":
			for s in [-0.95, 0.95]: sets["dress/rib"].append(_at(p + n * 0.12 + side * s, yaw, 1.18 if s < 0 else 1.05))
	if r.has("inner"):
		var b: Rect2 = r.inner; var top: float = 3.0 * r.storeys + 0.3
		for i in (5 if r.storeys > 1 else 2):
			var q := Vector3(rng.randf_range(b.position.x + 1, b.end.x - 1), top, rng.randf_range(b.position.y + 1, b.end.y - 1)); if Room.height(r, q.x, q.z) > -50.0: sets["dress/chain"].append(_at(q, rng.randf() * TAU, rng.randf_range(1.0, 1.5)))
	for t in r.things:
		if t.kind == "chest" or (t.kind == "shrine" and kind == "shrine"):
			for i in (9 if t.kind == "chest" else 3):
				var a := i * 2.4; var l := 0.72 + 0.11 * i; var q := Vector3(t.x + cos(a) * l, 0, t.z + sin(a) * l); q.y = Room.height(r, q.x, q.z); sets["shots/pile"].append(_at(q, a, rng.randf_range(0.7, 1.5)))
	if kind == "boss" and r.has("boss"):
		for i in 14:
			var a := TAU * i / 14 + 0.1; var q := Vector3(r.boss[0] + cos(a) * 3.1, 0, r.boss[2] + sin(a) * 3.1); q.y = Room.height(r, q.x, q.z); sets["props/candles"].append(_at(q, a * 3.0, rng.randf_range(0.7, 1.15)))
			if view._flames: view._flames.add(q + Vector3.UP * 0.6, 0.06, 0.9)
	var o := []
	for id in sets: if not sets[id].is_empty(): o.append(_many.bind(view, id, sets[id]))
	return o
static func _at(p: Vector3, yaw: float, s := 1.0) -> Transform3D: return Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s), p)
static func _many(view: Node3D, id: String, list: Array) -> void:
	var m := MultiMeshInstance3D.new(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Files.mesh(id); mm.instance_count = list.size(); m.multimesh = mm; m.material_override = Mats.world(0)
	for i in list.size(): mm.set_instance_transform(i, list[i])
	view.add_child(m)
