extends RefCounted
## The vault over a room: one bay of it, webs and ribs, for half its width, half its length and its rise. Origin in the middle, y 0 where it begins.
const Shape := preload("res://dark/nave/shape.gd")
static func bow(x: float, half: float, top: float) -> float:       # a pointed arch, flattened when it is wider than high
	var k := maxf(top, half * 1.12); var q := (half * half + k * k) / (2.0 * half); var d := absf(x) + q - half; return sqrt(maxf(q * q - d * d, 0.0)) * top / k
const RIB := [Vector2(0.17, 0.12), Vector2(0.17, -0.10), Vector2(0.09, -0.22), Vector2(0.04, -0.30), Vector2(-0.04, -0.30), Vector2(-0.09, -0.22), Vector2(-0.17, -0.10), Vector2(-0.17, 0.12)]
const THIN := [Vector2(0.17, 0.12), Vector2(0.17, -0.10), Vector2(0.0, -0.33), Vector2(-0.17, -0.10), Vector2(-0.17, 0.12)]      # for the coarse twin (name')
static func _rib(s: Shape, pts: Array, wide: Vector3, k: float) -> void:
	var p := []
	for i in pts.size():
		var t: Vector3 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized(); var n := wide.cross(t)
		if n.y < 0.0: n = -n
		p.append([pts[i], wide if n.dot(Vector3.UP) >= 0.0 else -wide, n])
	s.kind = 1; s.sweep(Shape.faces((THIN if s.name.ends_with("'") else RIB).map(func(q): return q * k)), p)
static func curve(n: int, hx: float, top: float) -> Array: return range(n + 1).map(func(i): return Vector2(sin(-PI / 2 + PI * i / n), bow(sin(-PI / 2 + PI * i / n) * hx, hx, top) + 0.05))
static func _across(s: Shape, hx: float, rise: float, z: float) -> void: _rib(s, curve(6 if s.name.ends_with("grand'") else 10 if s.name.ends_with("'") else 18, hx, rise).map(func(q): return Vector3(q.x * hx, q.y, z)), Vector3.BACK, 1.6)
static func bay(key: String, hx: float, hz: float, rise: float) -> ArrayMesh:
	var s := Shape.new(); s.name = key; s.kind = 3; s.ao = 0.85; var far := key.ends_with("'"); var plain := key.ends_with("grand'"); var nt := 2 if plain else 4 if far else 7; var nu := 6 if plain else 8 if far else 14; var arc := [0.0]
	for i in range(1, 41): arc.append(arc[-1] + Vector2(hx / 40.0, bow(hx * i / 40.0, hx, rise) - bow(hx * (i - 1) / 40.0, hx, rise)).length())
	for web in 4:
		var sg := 1.0 if web % 2 else -1.0; var o := s.v.size(); var X := web < 2
		for i in nt + 1:
			for j in nu + 1:
				var t := float(i) / nt; var q := t * (-1.0 + 2.0 * j / nu); var a := absf(q); var e := 0.004; var dh := (bow((a + e) * hx, hx, rise) - bow((a - e) * hx, hx, rise)) / (2 * e) * signf(q); if a > 0.99: dh = (bow(hx, hx, rise) - bow(0.97 * hx, hx, rise)) / 0.03 * signf(q)
				var y := bow(a * hx, hx, rise); var l: float = lerpf(arc[floori(a * 40.0)], arc[mini(40, floori(a * 40.0) + 1)], fposmod(a * 40.0, 1.0)) * signf(q)
				if X: var nn := Vector3(clampf(dh / hx, -6, 6), -1, 0).normalized(); s.vert(Vector3(q * hx, y, t * sg * hz), nn, Vector3.BACK, signf(nn.cross(Vector3.BACK).dot(Vector3(1, 0, 0)) + 0.0001), Vector2(t * sg * hz, l))
				else: var nn := Vector3(0, -1, clampf(dh / hz, -6, 6)).normalized(); s.vert(Vector3(t * sg * hx, y, q * hz), nn, Vector3.RIGHT, signf(nn.cross(Vector3.RIGHT).dot(Vector3(0, 0, 1)) + 0.0001), Vector2(t * sg * hx, l * minf(1.0, hz / hx * 1.6)))
		for i in nt: for j in nu: var p := o + i * (nu + 1) + j; s.tri(p, p + 1, p + nu + 2); s.tri(p, p + nu + 2, p + nu + 1)
	if key.contains("grand"): s.ao = 0.0; s.flat(Vector3(-hx, rise + 0.3, -hz), Vector3.RIGHT * hx * 2.0, Vector3.BACK * hz * 2.0, Vector3.DOWN)       # a lid over the webs: where a coarse bay meets a fine one no sky comes through
	s.ao = 1.0; var k := 1.35 if hx > 8.0 else 1.1
	for dd: float in [-1.0, 1.0]: _rib(s, curve(6 if plain else 10 if far else 20, hx, rise).map(func(q): return Vector3(q.x * hx, q.y, q.x * hz * dd)), Vector3(-hz * dd, 0, hx).normalized(), k)
	_across(s, hx, rise, -hz); if not plain: s.lathe(Vector3.UP * (rise - 0.1), [[0.02, -0.55], [0.24, -0.50], [0.40, -0.34], [0.32, -0.22], [0.46, -0.08], [0.46, 0.12]], 6 if far else 10)
	return s.mesh()

static func last(key: String, hx: float, rise: float) -> ArrayMesh: var s := Shape.new(); s.name = key; _across(s, hx, rise, 0.0); return s.mesh()
