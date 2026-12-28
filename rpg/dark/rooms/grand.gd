extends RefCounted
## The large places (Room.large): a vault of many bays on pillars instead of one over all, or the open sky. build.gd (b) hands over to this what depends on it.
## R.grid says where the bays lie and what is over each: l a low vault, h a high one, o the sky. Where two of a different kind meet a wall stands over the arch between them.
const Room := preload("res://world/room.gd")
const Vault := preload("res://dark/rooms/vault.gd")
const Kit := preload("res://dark/rooms/kit.gd")
const Shape := preload("res://dark/nave/shape.gd")
const Look := preload("res://dark/look.gd")
const Light := preload("res://dark/light.gd")
const FACE := 0.3
const BAY := 3.6
const HIGH := {"nave": {"l": [4.5, 2.7], "h": [9.9, 5.4]}, "drains": {"l": [4.2, 2.8], "h": [4.2, 2.8]}, "books": {"l": [6.6, 4.3], "h": [6.6, 4.3]}}      # where a vault begins and how far it rises
const OWN := ["grave", "cross", "fence", "tree", "angel", "ruin", "fount"]      # they lay their shadows themselves
const RIM := 1.5                                                # stone over the arches round a court
var b: RefCounted
var r: Dictionary
var xs: Array
var zs: Array
var hi: Dictionary
var out := ""                                                   # moon, rain or nothing
var end_wall := {}
func _init(build: RefCounted) -> void:
	b = build; r = b.r; xs = r.grid.xs.duplicate(); zs = r.grid.zs.duplicate(); out = r.sky; hi = HIGH[r.look]; xs[0] -= FACE; zs[0] -= FACE; xs[-1] += FACE; zs[-1] += FACE
	b.spring = 3.6; b.rise = 0.5
	for i in xs.size() - 1: for j in zs.size() - 1: var h := of(i, j); if h: b.spring = maxf(b.spring, h[0]); b.rise = maxf(b.rise, h[1])
func bay(x: float, z: float) -> Vector2i:
	var i := 0; while i < xs.size() - 2 and x > xs[i + 1]: i += 1
	var j := 0; while j < zs.size() - 2 and z > zs[j + 1]: j += 1
	return Vector2i(i, j)
func of(i: int, j: int) -> Array:                                # [spring, rise], nothing under the sky
	if i < 0 or j < 0 or i >= xs.size() - 1 or j >= zs.size() - 1: return []
	return hi.get(r.grid.roof[j][i], [])
func at(x: float, z: float) -> Array: var q := bay(x, z); return of(q.x, q.y)
func over(x: float, z: float) -> float:
	var q := bay(x, z); var h := of(q.x, q.y); if h.is_empty(): return 9.0
	var hx: float = (xs[q.x + 1] - xs[q.x]) * 0.5; var hz: float = (zs[q.y + 1] - zs[q.y]) * 0.5; return h[0] + Vault.bow(minf(absf(x - xs[q.x] - hx) / hx, absf(z - zs[q.y] - hz) / hz) * hx, hx, h[1])
func jobs() -> Array:
	var o := []
	for j in zs.size() - 1: o.append(_bays.bind(j))
	for i in range(1, xs.size() - 1): o.append(_between.bind(i, true))
	for j in range(1, zs.size() - 1): o.append(_between.bind(j, false))
	if out == "moon": o.append(_front); o.append(_tower.bind(0)); o.append(_tower.bind(1))
	if out == "rain": o.append(_flank)
	if out != "": o.append(_roofs)
	else: o.append(_bowls)
	o.append(_grass); return o
# ------------------------------------------------------------------ over one's head
func _bays(j: int) -> void:
	for i in xs.size() - 1:
		var h := of(i, j); if h.is_empty(): continue
		var hx: float = (xs[i + 1] - xs[i]) * 0.5; var hz: float = (zs[j + 1] - zs[j]) * 0.5; var x := snappedf(hx, 0.5); var z := snappedf(hz, 0.5); var key := "%.2f %.2f %.2f grand" % [x, z, h[1]]
		for k: String in [key, key + "'"]: if not b._bays.has(k): var m := Kit.baked(k); b._bays[k] = m if m else Vault.bay(k, x, z, h[1])
		b.put(key, Transform3D(Basis.from_scale(Vector3(hx / x, 1, hz / z)), Vector3((xs[i] + xs[i + 1]) * 0.5, h[0], (zs[j] + zs[j + 1]) * 0.5)))
func _between(n: int, across: bool) -> void:                      # walls over the arches where a high bay or the sky lies beside a lower one
	var s := Shape.new(); var l: Array = zs if across else xs
	for k in l.size() - 1:
		var p := of(n - 1, k) if across else of(k, n - 1); var q := of(n, k) if across else of(k, n); if p == q: continue
		var up: bool = p.is_empty() or (not q.is_empty() and p[0] > q[0]); var lo: Array = q if up else p; var h: Array = p if up else q                 # p is on the side of the smaller numbers
		var half: float = (l[k + 1] - l[k]) * 0.5; var m: float = (l[k] + l[k + 1]) * 0.5; var hx: float = half if not across else ((xs[n + 1] - xs[n]) if up else (xs[n] - xs[n - 1])) * 0.5
		var line: float = (xs if across else zs)[n]; var e := Vector3.BACK if across else Vector3.RIGHT; var nn := (Vector3.RIGHT if across else Vector3.BACK) * (-1.0 if up else 1.0); var o := (Vector3(line, 0, m) if across else Vector3(m, 0, line)) + nn * 0.24
		var low := func(a: float) -> float: return lo[0] + Vault.bow(absf(a) / half * hx, hx, lo[1]) - 0.12
		var top := func(a: float) -> float: return (h[0] + Vault.bow(absf(a) / half * hx, hx, h[1])) if h else lo[0] + lo[1] + RIM
		s.kind = 0; s.strip(o, e, Kit.span(-half, half, 10), low, top, nn, 2)
		s.kind = 1; var pr := []; for i in 11: var a := lerpf(-half, half, i / 10.0); pr.append([o + e * a + Vector3.UP * low.call(a), nn, Vector3.UP])
		s.sweep(Shape.faces([Vector2(0.0, 0.32), Vector2(0.14, 0.24), Vector2(0.14, 0.10), Vector2(0.05, 0.0), Vector2(-0.5, 0.0)]), pr)
		var f := Transform3D(Basis(Vector3.UP.cross(nn), Vector3.UP, nn), o)
		if h.is_empty():                                              # round a court: a parapet, broken here and there
			var y: float = lo[0] + lo[1] + RIM; for i in roundi(half * 2.0 / 3.0): b.put("cope", Transform3D(f.basis, o + e * (-half + 1.5 + i * 3.0) + Vector3.UP * y))
			s.kind = 0; s.strip(o - nn * 0.34, e, [-half, half], func(_a): return lo[0] + lo[1] + 0.1, func(_a): return y, -nn, 1)
		else:
			var y: float = lo[0] + lo[1] + 0.1; for i in roundi(half * 2.0 / 3.0): b.put("tri", Transform3D(f.basis, o + e * (-half + 1.5 + i * 3.0) + Vector3.UP * y + nn * 0.02))
			if absf(half - 3.0) < 0.4 and h[1] > 5.0: b.put("clere", Transform3D(f.basis, o + Vector3.UP * h[0] + nn * 0.02))
	b.shape(s, "Over%d%s" % [n, across])
# ------------------------------------------------------------------ pillars and piers
func pillar(t: Dictionary) -> void:
	var p := Vector3(t.x, t.y, t.z); var deep: bool = t.get("deep", false); var hs := [of_at(p.x - 1, p.z - 1), of_at(p.x + 1, p.z - 1), of_at(p.x - 1, p.z + 1), of_at(p.x + 1, p.z + 1)].filter(func(q): return not q.is_empty()); var top := 0.0; var low := 99.0
	for h: Array in hs: top = maxf(top, h[0]); low = minf(low, h[0])
	var k := Transform3D(Basis(), p); b.put("base", k); b.put("column6", k); var y := p.y + 6.0
	while y < top - 0.3: b.put("column6", Transform3D(Basis(), Vector3(p.x, y, p.z))); y += 6.0
	b.put("capital", Transform3D(Basis(), Vector3(p.x, low - 0.1, p.z))); if top > low + 0.5: b.put("ring", Transform3D(Basis(), Vector3(p.x, (top + low) * 0.5 + 0.8, p.z) - Vector3.BACK * 0.06)); b.put("capital", Transform3D(Basis(), Vector3(p.x, top - 0.1, p.z)))
	if deep: return
	var hh := top - p.y; b.block(Vector3(p.x, p.y + hh * 0.5, p.z), Vector3(0.84, hh, 0.84), PI / 8)
func of_at(x: float, z: float) -> Array: return at(x, z)
func piers() -> void:
	for p: Array in r.piers:
		if not p[2]: continue
		var x: float = p[0]; var z: float = p[1]; var g := -99.0; var top := 0.0
		for d: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			var q := Room.height(r, x + d.x * 0.75, z + d.y * 0.75); if q > 50.0: continue
			g = maxf(g, q); var h := at(x + d.x * 0.75, z + d.y * 0.75); top = maxf(top, h[0] if h else 0.0)
		var y := maxf(g, 0.0) if g > -50.0 else 0.0; b.put("pier", Transform3D(Basis(), Vector3(x, y, z))); if g < -0.1: b.put("pier", Transform3D(Basis(), Vector3(x, y - BAY, z)))
		if top == 0.0:                                                  # under the sky
			var tall := front_top(x, z); y += BAY; while y < tall - 0.5: b.put("pier", Transform3D(Basis(), Vector3(x, y, z))); y += BAY
			b.put("finial", Transform3D(Basis(), Vector3(x, y, z))); continue
		var n := Vector3.ZERO; var bx: Rect2 = b.box
		if absf(x - bx.position.x) < 0.4: n = Vector3.RIGHT
		elif absf(x - bx.end.x) < 0.4: n = Vector3.LEFT
		if absf(z - bx.position.y) < 0.4: n = Vector3.BACK if n == Vector3.ZERO else Vector3.ONE
		elif absf(z - bx.end.y) < 0.4: n = Vector3.FORWARD if n == Vector3.ZERO else Vector3.ONE
		if n == Vector3.ZERO or n == Vector3.ONE: y += BAY; while y < top + 1.4: b.put("pier", Transform3D(Basis(), Vector3(x, y, z))); y += BAY; continue
		if n == Vector3.ZERO or n == Vector3.ONE: continue
		var line: bool = zs.any(func(q): return absf(q - z) < 0.4) if n.x != 0.0 else xs.any(func(q): return absf(q - x) < 0.4)
		if n.z != 0.0 and b.end and z < bx.position.y + 0.5 and x > b.end.x - 3.6 * b.end.k and x < b.end.x + 3.6 * b.end.k: continue
		var f := Basis(Vector3.UP.cross(n), Vector3.UP, n); var o := Vector3(x, 0, z) + n * FACE; y += BAY + 0.5; b.put("corbel", Transform3D(f, o + Vector3.UP * y)); if not line or y > top - 0.6: continue
		while y < top - 0.15: b.put("shaft", Transform3D(f, o + Vector3.UP * minf(y, top - 1.0))); y += 0.9
		b.put("corbel", Transform3D(f, o + Vector3.UP * (top + 0.0)))
# ------------------------------------------------------------------ the open
func wall(w: Dictionary, f: Transform3D) -> bool:                 # what is over a piece of wall; false: as in a small room
	var p := f * Vector3(0, 0, 0.6); var h := at(p.x, p.z)
	if h: b.spring = h[0]; b.rise = h[1]; return false                # build.gd goes on with these
	if b.end and w.dir == 3 and b.outer(w) and w.x > b.end.from and w.x < b.end.to: return true
	var y: float = maxf(w.base, 0.0) + BAY; var n := 0
	if not b.outer(w): var d := Room.DIRS[w.dir]; n = torn.get(Vector2i(floori((w.x + d.x) / 3.0), floori((w.z + d.y) / 3.0)), 0)
	for i in n: b.put("up", Transform3D(f.basis, Vector3(f.origin.x, y, f.origin.z))); y += 0.9
	b.put("cope", Transform3D(f.basis, Vector3(f.origin.x, y, f.origin.z))); return true
func front_top(x: float, z: float) -> float:
	if end_wall.is_empty() or absf(z - b.box.position.y) > 0.5: return 0.0
	return 9.0 if x > end_wall.from - 0.2 and x < end_wall.to + 0.2 else 0.0
var lit: MeshInstance3D
func plan_end() -> void:                                         # the front of the cathedral stands in the middle of the far wall
	if out != "": _blocks()
	if out != "moon" or not r.get("front", true): return                 # "front": false in a place file: no cathedral over the far wall
	var l := []; for w in r.walls: if w.in == 0 and w.dir == 3 and b.outer(w) and w.kind != "door": l.append(w.x)
	l.sort(); var best := []; var run := []
	for x: float in l:
		if run and x - run[-1] > 3.1: run = []
		run.append(x); if run.size() > best.size(): best = run.duplicate()
	if best.size() < 6: return
	var mid: float = (best[0] + best[-1]) * 0.5; end_wall = {"from": best[0] - 1.5, "to": best[-1] + 1.5, "x": mid, "half": 6.0 if best.size() % 2 == 0 else 4.5}; b.end = {"name": "win0", "x": mid, "y": BAY + 0.6, "k": 1.12, "from": end_wall.from, "to": end_wall.to}
func _front() -> void:
	if end_wall.is_empty(): return
	var z: float = b.box.position.y; var x: float = end_wall.x; var half: float = end_wall.half; var y0: float = b.end.y; var k: float = b.end.k; var s := Shape.new(); var u := Vector3.UP; var c := Vector3(x, 0, z); var top := y0 + 9.9 * k; var w := 3.52 * k; var pick := 13.2
	b.put("win0", Transform3D(Basis.from_scale(Vector3(k, k, 1.0)), Vector3(x, y0, z))); s.kind = 0
	s.flat(c + Vector3(-half, BAY, 0), Vector3.RIGHT * half * 2.0, u * (y0 - BAY), Vector3.BACK, 1, 1, Vector2(x - half, BAY))
	for q: Array in [[-half, -w], [w, half]]: s.flat(c + Vector3(q[0], y0, 0), Vector3.RIGHT * (q[1] - q[0]), u * (top - y0), Vector3.BACK, 1, 1, Vector2(x + q[0], y0))
	s.strip(c, Vector3.RIGHT, Kit.span(-half, half, 12), func(_a): return top, func(a): return top + 0.8 + (half - absf(a)) * 1.15 - (1.3 * absf(sin(a * 5.1)) if a > half * 0.35 else 0.0), Vector3.BACK, 2)           # the gable, its right side has come down
	s.kind = 1; s.sweep(Shape.faces([Vector2(-0.5, 0.30), Vector2(0.10, 0.30), Vector2(0.22, 0.22), Vector2(0.22, 0.0), Vector2(-0.5, 0.0)]), [[c + Vector3(-half, top + 0.75, 0), Vector3.BACK, u], [c + Vector3(0, top + 0.75 + half * 1.15, 0), Vector3.BACK, u], [c + Vector3(half * 0.33, top + 0.75 + half * 0.67 * 1.15, 0), Vector3.BACK, u]])
	s.sweep(Shape.faces([Vector2(0.0, 0.26), Vector2(0.22, 0.14), Vector2(0.22, 0.0), Vector2(0.0, -0.12)]), [[c + Vector3(-half, top + 0.2, 0), Vector3.BACK, u], [c + Vector3(half, top + 0.2, 0), Vector3.BACK, u]])
	for sx: float in [-1.0, 1.0]:                                    # what leans on it at both sides, a step lower, then the towers
		var a := half; var e: float = (end_wall.to - end_wall.from) * 0.5 - 6.0
		while a < e - 0.1:
			for y: Array in [[BAY, "up"], [BAY + 0.9, "tri"], [BAY + 3.6, "up"]]: b.put(y[1], Transform3D(Basis(), c + Vector3(sx * (a + 1.5), y[0], 0)))
			s.kind = 0; s.strip(c + Vector3(sx * (a + 1.5), 0, 0), Vector3.RIGHT, [-1.5, 1.5], func(_q): return BAY + 4.5, func(q): return BAY + 7.0 - (q * sx + 1.5) * 0.7, Vector3.BACK, 1); a += 3.0
	for i in [-1.0, 1.0]:                                             # buttresses
		s.kind = 4; s.id = 0; var p := c + Vector3(i * (half - 0.35), 0, 0.12); for q: Array in [[BAY + 0.4, 8.5, 0.55], [8.5, 13.5, 0.38], [13.5, 15.5, 0.26]]: s.box(p + u * (q[0] + q[1]) * 0.5, Basis(Vector3.RIGHT * 0.45, u * (q[1] - q[0]) * 0.5, Vector3.BACK * q[2]), 0.05)
		s.kind = 1; s.lathe(p + u * 15.5, [[0.55, 0.0], [0.6, 0.12], [0.05, 2.2]], 4, PI / 4)
	b.shape(s, "Front")
	lit = MeshInstance3D.new(); var m := QuadMesh.new(); m.size = Vector2(Kit.W * 2.0, 9.45) * k; lit.mesh = m; lit.position = Vector3(x, y0 + m.size.y * 0.5, z - 0.52); lit.material_override = Look.shader("lit"); lit.material_override.set_shader_parameter("pane", Light.pane("win0_nave")); lit.name = "Glass"; b.v.add_child(lit)
	b.v.light.lamp(Vector3(x, y0 + 4.0, z + 3.2), Color(1.0, 0.50, 0.20), 26.0, 17.0, false, 0.25); b.moon.append(Transform3D(Basis.from_scale(Vector3(half * 2.0, 6.5, 0.4)), Vector3(x, 3.2, z - 0.3)))
func _tower(k: int) -> void:
	if end_wall.is_empty(): return
	var sx := -1.0 if k == 0 else 1.0; var z: float = b.box.position.y + 0.35; var x: float = end_wall.from + 3.0 if k == 0 else end_wall.to - 3.0; var hh := 21.6 if k == 0 else 15.3; var s := Shape.new(); var u := Vector3.UP; var y := BAY
	var rows := ["up", "tri", "blind", "up", "tri", "up", "window", "up", "tri"] if k == 0 else ["up", "tri", "blind", "up", "tri"]
	for n: String in rows:
		for q: float in [-1.5, 1.5]: b.put(n, Transform3D(Basis(), Vector3(x + q, y, z)))
		y += {"up": 0.9, "tri": 2.7}.get(n, 3.6)
	hh = y; s.kind = 0
	var w0 := BAY + 11.7 if k == 0 else hh; var w1 := w0 + 3.6 if k == 0 else hh                       # the storey with the windows is dark behind; the others get bare stone, because arches and rich walls are left out from far away
	for q: Array in [[BAY, w0], [w1, hh]]: if q[1] > q[0]: s.flat(Vector3(x - 2.9, q[0], z - 0.34), Vector3.RIGHT * 5.8, u * (q[1] - q[0]), Vector3.BACK, 1, 1, Vector2(x - 2.9, q[0]))
	if k == 0: s.ao = 0.15; s.flat(Vector3(x - 2.9, w0, z - 1.0), Vector3.RIGHT * 5.8, u * 3.6, Vector3.BACK); s.ao = 1.0
	if k == 0: var g := MeshInstance3D.new(); var m := QuadMesh.new(); m.size = Vector2(5.4, 3.0); g.mesh = m; g.position = Vector3(x, w0 + 1.9, z - 0.85); g.material_override = Look.shader("lit"); g.material_override.set_shader_parameter("pane", Light.pane("win2_nave")); g.material_override.set_shader_parameter("power", 1.1); b.v.add_child(g)
	for q: float in [-1.0, 1.0]: s.flat(Vector3(x + q * 3.0, BAY, z), Vector3.FORWARD * 6.0, u * (hh - BAY), Vector3.RIGHT * q, 1, 1)
	if k == 0:                                                       # one still has its roof, the other has been struck off
		s.kind = 1; s.lathe(Vector3(x, hh, z - 3.0), [[4.5, 0.0], [4.6, 0.3], [4.1, 0.5], [0.1, 9.5]], 4, PI / 4)
		for q: float in [-2.8, 2.8]: s.lathe(Vector3(x + q, hh, z - 0.2), [[0.6, 0.0], [0.62, 0.3], [0.45, 0.4], [0.45, 1.4], [0.6, 1.5], [0.04, 3.6]], 4, PI / 4)
	else: s.strip(Vector3(x, 0, z), Vector3.RIGHT, Kit.span(-3.0, 3.0, 9), func(_a): return hh, func(a): return hh + 1.6 + 1.5 * sin(a * 2.3 + 1.0) - a * 0.35, Vector3.BACK, 1)
	s.kind = 4; s.id = 0; for q: float in [-2.85, 2.85]: s.box(Vector3(x + q, (BAY + hh) * 0.5, z + 0.1), Basis(Vector3.RIGHT * 0.32, u * (hh - BAY) * 0.5, Vector3.BACK * 0.36), 0.05)
	b.shape(s, "Tower%d" % k); b.moon.append(Transform3D(Basis.from_scale(Vector3(5.0, 15.0 if k == 0 else 7.0, 1.0)), Vector3(x, 7.5 if k == 0 else 3.5, z - 0.6)))
func _flank() -> void:                                           # behind the north walk the church itself goes up, light in a few of its windows
	var z: float = b.box.position.y; var s := Shape.new(); var y: float = hi.l[0] + hi.l[1] + 0.9; var x: float = b.box.position.x + 3.0 + FACE; var n := 0; b.v.light.lamp(Vector3(b.box.get_center().x, y + 4.0, z + 4.0), Color(1.0, 0.52, 0.22), 14.0, 13.0, false, 0.3); s.kind = 0
	while x < b.box.end.x - 1.0:
		b.put("clere", Transform3D(Basis(), Vector3(x, y, z))); s.kind = 4; s.id = 0; s.box(Vector3(x + 3.0, y + 4.0, z + 0.2), Basis(Vector3.RIGHT * 0.45, Vector3.UP * 4.2, Vector3.BACK * 0.5), 0.05); s.kind = 1; s.lathe(Vector3(x + 3.0, y + 8.2, z + 0.2), [[0.7, 0.0], [0.7, 0.2], [0.05, 2.4]], 4, PI / 4)
		s.kind = 0; s.ao = 0.1; s.flat(Vector3(x - 0.9, y + 0.6, z - 0.75), Vector3.RIGHT * 1.8, Vector3.UP * 4.0, Vector3.BACK); s.ao = 1.0
		if n % 3 != 1: var g := MeshInstance3D.new(); var m := QuadMesh.new(); m.size = Vector2(1.6, 3.6); g.mesh = m; g.position = Vector3(x, y + 2.7, z - 0.5); g.material_override = Look.shader("lit"); g.material_override.set_shader_parameter("pane", Light.pane("win1_nave")); g.material_override.set_shader_parameter("power", 0.8 if n % 2 else 1.2); b.v.add_child(g)
		x += 6.0; n += 1
	s.kind = 1; s.sweep(Shape.faces([Vector2(-0.6, 0.9), Vector2(0.4, 0.25), Vector2(0.4, 0.0), Vector2(0.0, -0.2)]), [[Vector3(b.box.position.x, y + 8.1, z), Vector3.BACK, Vector3.UP], [Vector3(b.box.end.x, y + 8.1, z), Vector3.BACK, Vector3.UP]]); b.shape(s, "Flank")
func _bowls() -> void:                                           # bowls of fire on chains down the middle: one always sees the next
	var l := []; var mid: float = b.box.get_center().x
	match r.look:
		"nave": l = [[mid, 3], [mid, 13], [mid, 21], [mid, 33], [xs[1] + 3.0, 8], [xs[4] - 3.0, 26]]
		"drains": l = [[xs[1], 9], [xs[4] + 3.0, 15], [xs[2] - 3.0, 27], [xs[5], 33], [mid, 3]]
		"books": l = [[xs[1] - 4.5, 14], [xs[2] + 4.5, 14], [mid - 2.5, 19.5], [mid - 9.0, 30], [mid + 7.5, 26], [mid + 5.0, 5]]
	for q: Array in l:
		var x: float = q[0]; var z: float = zs[0] + q[1]; var g := Room.height(r, x, z); g = 0.0 if absf(g) > 50.0 else g; var y := g + (4.4 if r.look == "nave" else 3.5); var top := over(x, z)
		if top < y + 1.4: y = top - 1.4
		var p := Vector3(x, y, z); b.put("bowl", Transform3D(Basis(Vector3.UP, x), p)); b.dress._chain(p + Vector3.UP * 1.25); b.dress.fire(p + Vector3.UP * 0.26, 27.0 if r.look == "nave" else 20.0, 16.0 if r.look == "nave" else 14.5, 0.78); b.block(p + Vector3.UP * 0.1, Vector3(0.6, 0.16, 0.6), 0.4)
var torn := {}                                                  # block of rock under the sky -> how many courses it still stands over the wall
var _houses: Array = []                                         # [middle, size in blocks]
func _blocks() -> void:                                          # small blocks that stand alone are houses of the dead and have a roof; the others are ruins, torn at the top
	var seen := {}; var w: int = r.w; var h: int = r.h; var edge := func(q: Vector2i) -> bool: return q.x < Room.MARGIN or q.y < Room.MARGIN or q.x >= w - Room.MARGIN or q.y >= h - Room.MARGIN
	for y in range(Room.MARGIN, h - Room.MARGIN, 2):
		for x in range(Room.MARGIN, w - Room.MARGIN, 2):
			var c := Vector2i(x, y); if seen.has(c) or r.hgt[y * w + x] != Room.ROCK: continue
			var l: Array[Vector2i] = [c]; var all: Array[Vector2i] = [c]; var lo := c; var up := c; var free := true; seen[c] = true
			while l:
				var q: Vector2i = l.pop_back(); lo = lo.min(q); up = up.max(q)
				for d in Room.DIRS:
					var e: Vector2i = q + d * 2
					if edge.call(e): free = false
					elif not seen.has(e) and r.hgt[e.y * w + e.x] == Room.ROCK: seen[e] = true; l.append(e); all.append(e)
			var size := (up - lo) / 2 + Vector2i.ONE; var mid := (Vector2(lo) + Vector2(up) + Vector2(2, 2)) * 0.5 * Room.TILE
			if free and size.x * size.y == all.size() and all.size() <= 2 and at(mid.x + size.x * 1.5 + 1, mid.y).is_empty() and at(mid.x - size.x * 1.5 - 1, mid.y).is_empty(): _houses.append([mid, size]); continue
			if out == "moon": for q in all: torn[q / 2] = [0, 1, 0, 2, 1][(q.x * 7 + q.y * 3) / 2 % 5]
func _roofs() -> void:
	var s := Shape.new()
	for q: Array in _houses:
		var mid: Vector2 = q[0]; var size: Vector2i = q[1]; var along := Vector3.BACK if size.y >= size.x else Vector3.RIGHT; var side := Vector3.RIGHT if size.y >= size.x else Vector3.BACK; var a := maxi(size.x, size.y) * 1.5 + 0.35; var o := Vector3(mid.x, BAY + 0.1, mid.y)
		for k: float in [-1.0, 1.0]:
			s.kind = 3; s.flat(o - along * a + side * k * 1.95, along * a * 2.0, -side * k * 1.95 + Vector3.UP * 2.0, (side * k * 2.0 + Vector3.UP * 1.95).normalized()); s.kind = 0; s.strip(o + along * k * (a - 0.1), side, [-1.8, 0.0, 1.8], func(_t): return 0.0, func(t): return 1.95 * (1.0 - absf(t) / 1.8), along * k, 1)
		b.put("cross", Transform3D(Basis(Vector3.UP, 0.0 if side == Vector3.RIGHT else PI / 2).scaled(Vector3.ONE * 0.6), o + along * (a - 0.3) + Vector3.UP * 1.8))
	s.kind = 0
	for c: Vector2i in torn:                                          # what one sees of a ruin over its lower neighbours
		var y := BAY + 0.9 * int(torn[c]); var m := Vector3(c.x * 3.0 + 1.5, BAY, c.y * 3.0 + 1.5); var e := 1.5 + FACE - 0.03
		for d in Room.DIRS: var nn := Vector3(d.x, 0, d.y); var t := Vector3.UP.cross(nn); if y > BAY + 0.1: s.flat(m + nn * e - t * e, t * e * 2.0, Vector3.UP * (y - BAY), nn, 1, 1, Vector2(m.x + m.z, 0))
		s.flat(Vector3(m.x - e, y + 0.02, m.z - e), Vector3.RIGHT * e * 2.0, Vector3.BACK * e * 2.0, Vector3.UP)
	if s.v: b.shape(s, "Roofs")
func _grass() -> void:
	var c := RandomNumberGenerator.new(); c.seed = 9
	for i: int in r.grass:
		var x := i % int(r.w); var z := i / int(r.w)
		if c.randf() < 0.55: b.put("tuft", Transform3D(Basis(Vector3.UP, c.randf() * TAU).scaled(Vector3.ONE * c.randf_range(0.7, 1.5)), Vector3((x + c.randf()) * Room.TILE, 0, (z + c.randf()) * Room.TILE)))
# ------------------------------------------------------------------ what stands
func thing(t: Dictionary) -> bool:
	var p := Vector3(t.x, t.y, t.z); var n := int(t.id); var k := fposmod(sin(n * 12.9) * 43.7, 1.0); var f := Transform3D(Basis(Vector3.UP, t.yaw), p)
	match t.kind:
		"pillar": pillar(t)
		"grave":
			if n % 7 == 2: _light(f)
			b.put(["grave", "grave_b", "grave_c", "grave", "grave_b"][n % 5], Transform3D(Basis(Vector3.UP, t.yaw + (k - 0.5) * 0.3) * Basis(Vector3.RIGHT, (k - 0.6) * 0.22) * Basis(Vector3.BACK, sin(n * 3.3) * 0.08), p).scaled_local(Vector3.ONE * (0.92 + k * 0.25))); b.block(p + Vector3.UP * 0.5, Vector3(0.72, 1.0, 0.2), t.yaw)
		"cross": b.put("cross", f); b.block(p + Vector3.UP * 0.8, Vector3(0.18, 1.6, 0.16), t.yaw); b.block(p + Vector3.UP * 1.42, Vector3(0.74, 0.17, 0.14), t.yaw)
		"fence": b.put("fence", f)
		"tree":
			var s := 0.95 + k * 0.45; var g := Transform3D(Basis(Vector3.UP, k * TAU).scaled(Vector3.ONE * s), p); b.put("tree", g); var a: Array = Kit.mesh("tree'").surface_get_arrays(0)
			b.solid.append(Transform3D(Basis.from_scale(Vector3(0.45, 3.4, 0.45) * s), p + Vector3.UP * 1.6 * s)); trees.append([g, a[Mesh.ARRAY_VERTEX], a[Mesh.ARRAY_INDEX]])
		"angel": b.put("plinth", f); b.dress.one("mother" if n % 2 else "guard", Transform3D(Basis(Vector3.UP, t.yaw).scaled(Vector3.ONE * 1.25), p + Vector3.UP * 1.17)); b.block(p + Vector3.UP * 1.6, Vector3(1.0, 3.2, 0.9), t.yaw)
		"ruin": b.put("base", f); b.put("stump", f); b.block(p + Vector3.UP * 1.6, Vector3(0.8, 3.2, 0.8), PI / 8)
		"fount": b.put("fount", f); b.block(p + Vector3.UP * 0.45, Vector3(2.4, 0.9, 2.4), PI / 8)
		_: return false
	return true
var _n := 0
func _light(f: Transform3D) -> void:                             # somebody still puts candles on some of the graves: the warm side of a place under the moon
	_n += 1; if _n > 7: return
	b.dress.wax(f * Transform3D(Basis(Vector3.UP, 0.7), Vector3(0.18, 0.0, 0.34)), 1.3); b.dress.wax(f * Transform3D(Basis(Vector3.UP, 2.1), Vector3(-0.22, 0.0, 0.40)), 0.9); b.dress.candle(f * Vector3(0.0, 0.85, 0.62), 5.0, 6.0)
var trees: Array = []                                          # their shadow is their own coarse shape
# ------------------------------------------------------------------ light
func hole(a: ShaderMaterial) -> void:                             # where the sky falls in, for the shafts in the air
	if out != "": return
	var lo := Vector2(1e9, 1e9); var up := -lo
	for j in zs.size() - 1: for i in xs.size() - 1: if of(i, j).is_empty(): lo = lo.min(Vector2(xs[i], zs[j])); up = up.max(Vector2(xs[i + 1], zs[j + 1]))
	if up.x < lo.x: return
	var c := (lo + up) * 0.5; a.set_shader_parameter("hole", Vector4(c.x, c.y, (up - lo).length() * 0.36, 0.05)); a.set_shader_parameter("hole_y", Vector2.ONE * (hi.l[0] + hi.l[1] + RIM)); a.set_shader_parameter("shafts", 0.42); b.v.light.lamp(Vector3(c.x, 5.0, c.y), Color(b.place.moon.r, b.place.moon.g, b.place.moon.b), 9.0, 15.0, false, 0.0, false)
func _torn() -> void:                                            # what breaks the light from above into pieces, for the moon's shadow picture only: clouds over an open place, what is left of the roof over a court
	var c := RandomNumberGenerator.new(); c.seed = b.place.seed + 3; var x0: float = xs[0]; var x1: float = xs[-1]; var z0: float = zs[0]; var z1: float = zs[-1]
	if out != "":
		var up := 9.5; var push: Vector3 = b.place.dir * (up / b.place.dir.y)                 # so high; its shadow falls this much further on
		var n := roundi((x1 - x0) * (z1 - z0) / 150.0)
		for i in n:
			var m := Vector3(lerpf(x0, x1, (i + 0.5 + c.randf_range(-0.3, 0.3)) / n), up, lerpf(z0, z1, fposmod(i * 0.618 + 0.2 + c.randf() * 0.1, 1.0))) + Vector3(push.x, 0, push.z)
			for k in 4: b.moon.append(Transform3D(Basis(Vector3.UP, c.randf() * PI).scaled_local(Vector3(c.randf_range(4.0, 7.5), 0.2, c.randf_range(1.6, 3.6))), m + Vector3(c.randf_range(-2.4, 2.4), 0, c.randf_range(-1.8, 1.8))))
		return
	for j in zs.size() - 1: for i in xs.size() - 1:
		if not of(i, j).is_empty(): continue
		var y: float = hi.l[0] + hi.l[1] + 0.6; var w: float = xs[i + 1] - xs[i]; var d: float = zs[j + 1] - zs[j]
		for k in 3: b.moon.append(Transform3D(Basis(Vector3.UP, c.randf_range(-0.35, 0.35)).scaled_local(Vector3(w * 0.13 + c.randf() * w * 0.16, 0.3, d * 1.1)), Vector3(xs[i] + w * (k + 0.5 + c.randf_range(-0.2, 0.2)) / 3.0, y, zs[j] + d * 0.5)))
func roof() -> void:                                             # slabs that keep the moon out, one a bay
	_torn()
	for j in zs.size() - 1:
		for i in xs.size() - 1:
			var h := of(i, j); if h.is_empty(): continue
			var y: float = h[0] + h[1] + 0.2; b.moon.append(Transform3D(Basis.from_scale(Vector3(xs[i + 1] - xs[i] + 0.02, 0.3, zs[j + 1] - zs[j] + 0.02)), Vector3((xs[i] + xs[i + 1]) * 0.5, y, (zs[j] + zs[j + 1]) * 0.5)))
			for q: Array in [[i + 1, j, true, i + 1], [i, j + 1, false, j + 1]]:
				var g := of(q[0], q[1]); if g == h or q[3] >= (xs if q[2] else zs).size() - 1: continue
				var lo: Array = h if g.is_empty() or h[0] < g[0] else g; var top: Array = g if lo == h else h; var a: float = lo[0] + lo[1] * 0.7; var e: float = (top[0] + top[1]) if top else lo[0] + lo[1] + RIM
				var line: float = (xs if q[2] else zs)[q[3]]; var c := Vector3(line, (a + e) * 0.5, (zs[j] + zs[j + 1]) * 0.5) if q[2] else Vector3((xs[i] + xs[i + 1]) * 0.5, (a + e) * 0.5, line); b.moon.append(Transform3D(Basis.from_scale(Vector3(0.4, e - a, zs[j + 1] - zs[j]) if q[2] else Vector3(xs[i + 1] - xs[i], e - a, 0.4)), c))
	for t: Array in trees:                                            # branches: a thin beam for every fourth triangle of the coarse tree
		var v: PackedVector3Array = t[1]; var ix: PackedInt32Array = t[2]
		for i in range(0, ix.size() - 2, 12):
			var p: Vector3 = t[0] * v[ix[i]]; var q: Vector3 = t[0] * v[ix[i + 1]]; var m: Vector3 = t[0] * v[ix[i + 2]]; if p.distance_to(m) > p.distance_to(q): q = m
			if p.distance_to(q) > 0.25: b.beam(p, q, 0.09)
# ------------------------------------------------------------------ weather
func weather(v: Node3D) -> void:
	if out == "": return
	var bx: Rect2 = b.box; var m := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = bx.size; m.mesh = pm; m.position = Vector3(bx.get_center().x, 0.85, bx.get_center().y); m.material_override = Look.shader("mist"); m.material_override.render_priority = -40; m.name = "Mist"
	m.material_override.set_shader_parameter("top", 0.85); m.material_override.set_shader_parameter("low", b._low()); m.material_override.set_shader_parameter("colour", Vector3(0.045, 0.078, 0.135) if out == "moon" else Vector3(0.040, 0.056, 0.074)); m.material_override.set_shader_parameter("thick", 0.34 if out == "moon" else 0.16); v.add_child(m)
	if out != "rain": return
	var w: int = r.w; var h: int = r.h; var i := Image.create_empty(w, h, false, Image.FORMAT_RGF)                # where it rains, and on what
	for y in h: for x in w: var g: float = r.hgt[y * w + x]; var o := g < 50.0 and g > -50.0 and at((x + 0.5) * Room.TILE, (y + 0.5) * Room.TILE).is_empty(); i.set_pixel(x, y, Color(1.0 if o else 0.0, (clampf(g, -2.0, 5.0) + 2.0) / 8.0, 0))
	var q := QuadMesh.new(); q.size = Vector2(1, 1); var l := []; var c := RandomNumberGenerator.new(); c.seed = 3; for k in 900: l.append([Transform3D.IDENTITY, Color(c.randf(), c.randf(), c.randf(), 1.0 if k % 4 == 3 else 0.0)])
	rain = v.many(q, Look.shader("rain"), l, true); rain.material_override.render_priority = 11; rain.custom_aabb = AABB(Vector3.ONE * -500, Vector3.ONE * 1000); rain.name = "Rain"; rain.material_override.set_shader_parameter("roof", ImageTexture.create_from_image(i)); rain.material_override.set_shader_parameter("area", Vector4(0, 0, 1.0 / (w * Room.TILE), 1.0 / (h * Room.TILE)))
var rain: MultiMeshInstance3D
func tier(t: int) -> void: if rain: rain.multimesh.visible_instance_count = [900, 620, 380][t]
