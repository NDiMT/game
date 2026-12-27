extends SceneTree
## Is what one sees what one bumps into? For every shape: from a grid of places on the floor, how far it is to the nearest drawn stone (planes 0.6 and 1.4 m up) and to the nearest wall of world/solid.gd.
##   godot --headless --path . -s dark/rooms/walk_test.gd      prints per shape the mean difference and the places off by more than 0.25 m
const Room := preload("res://world/room.gd")
const Solid := preload("res://world/solid.gd")
const View := preload("res://dark/rooms/view.gd")
const Kit := preload("res://dark/rooms/kit.gd")
const Build := preload("res://dark/rooms/build.gd")
var seg := {}                                                   # half metres -> [[a, b], ...]
func _cut(m: Mesh, list: Array) -> void:
	var a := m.surface_get_arrays(0); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for t: Transform3D in list:
		for y: float in [0.6, 1.4]:
			for i in range(0, ix.size(), 3):
				var p := [t * v[ix[i]], t * v[ix[i + 1]], t * v[ix[i + 2]]]; var o := []
				for k in 3: var q: Vector3 = p[k]; var w: Vector3 = p[(k + 1) % 3]; if (q.y > y) != (w.y > y): var e := q.lerp(w, (y - q.y) / (w.y - q.y)); o.append(Vector2(e.x, e.z))
				if o.size() < 2: continue
				var lo: Vector2 = (o[0] as Vector2).min(o[1]) * 2.0; var hi: Vector2 = (o[0] as Vector2).max(o[1]) * 2.0
				for x in range(floori(lo.x), floori(hi.x) + 1): for z in range(floori(lo.y), floori(hi.y) + 1): var c := Vector2i(x, z); if not seg.has(c): seg[c] = []
				for x in range(floori(lo.x), floori(hi.x) + 1): for z in range(floori(lo.y), floori(hi.y) + 1): seg[Vector2i(x, z)].append(o)
func _seen(p: Vector2) -> float:
	var best := 1.2; var c := Vector2i((p * 2.0).floor())
	for x in range(-3, 4): for z in range(-3, 4): for s: Array in seg.get(c + Vector2i(x, z), []): best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, s[0], s[1])))
	return best
func _init() -> void: _all.call_deferred()
func _all() -> void:
	var names: Array = Room.shapes().keys(); var from := 0; var to := 99
	for a in OS.get_cmdline_user_args(): var q := a.split("="); if q[0] == "from": from = int(q[1])
	for a in OS.get_cmdline_user_args(): var q := a.split("="); if q[0] == "to": to = int(q[1])
	for n: String in names.slice(from, to):
		seg = {}; var r := Room.make({"shape": n, "seed": 3, "kind": Room.shapes()[n].for[0], "step": 1, "floor": 0, "at": 1}); r.things = r.things.filter(func(t): return t.kind == "pillar")
		var w := View.new(); root.add_child(w); w.setup(r); var b: RefCounted = w.build
		while not w.step(1 << 30): pass
		for k: String in b.set_: if not k in ["torch", "links", "hook", "bowl", "skulls", "roots"]: _cut(Build._bays[k] if Build._bays.has(k) else Kit.mesh(k), b.set_[k].map(func(e): return e[0]))
		for c in w.get_children(): if c is MeshInstance3D and str(c.name) in ["Floor", "Walls"]: _cut(c.mesh, [c.transform])
		var s := Solid.new(r); var sum := 0.0; var many := 0; var off := []; var out := [0, 0]
		for iz in int(r.h * 6): for ix in int(r.w * 6):
			var p := Vector3(ix * 0.25 + 0.11, 0, iz * 0.25 + 0.13); if not r.inner.has_point(Vector2(p.x, p.z)) or absf(Room.height(r, p.x, p.z)) > 0.01 or not s.fits(p, 0.05): continue
			if r.doors.any(func(d): return Vector2(d.x, d.z).distance_to(Vector2(p.x, p.z)) < 1.7): continue
			var lo := 0.05; var hi := 1.2
			if s.fits(p, 1.2): lo = 1.2
			else:
				for k in 6:
					var m := (lo + hi) * 0.5
					if s.fits(p, m): lo = m
					else: hi = m
			var d := _seen(Vector2(p.x, p.z)) - lo; if minf(lo, lo + d) > 0.95: continue
			many += 1; sum += absf(d); if absf(d) > 0.25: off.append("%.1f,%.1f:%+.2f" % [p.x, p.z, d]); (func(): out[0 if d < 0.0 else 1] += 1).call()
		print("%-10s places %4d  mean %.3f m  stone before the wall %d, wall before the stone %d  %s" % [n, many, sum / maxi(many, 1), out[0], out[1], " ".join(off.slice(0, 5))]); w.free()
	quit()
