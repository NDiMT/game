extends RefCounted
## A body with limbs: up to 24 bones, set anew every frame, then pic.figure(mesh, fig, where). No skeleton, no animation files: a pose is a handful of lines (crew/crew.gd, foes/looks.gd show how).
##   bone(i, transform)    p(i, place)    bend(i, a, e, length, towards)  the knee i of a limb (lib.py hose(a, e, i)) of that length from bone a to bone e    t[i] what was set    look(lift, hatch, line)
##   R(x, y, z) a turn in degrees    X(basis, place)    sq(y) squash and stretch: as high as y, as wide as keeps the size
var t: Array[Transform3D] = []
var row := PackedFloat32Array()
var own := randf()
static func R(x: float, y: float, z: float) -> Basis: return Basis.from_euler(Vector3(deg_to_rad(x), deg_to_rad(y), deg_to_rad(z)))
static func X(b: Basis, q: Vector3) -> Transform3D: return Transform3D(b, q)
static func sq(y: float) -> Basis: var w := 1.0 / sqrt(maxf(y, 0.05)); return Basis.from_scale(Vector3(w, y, w))
func _init(lift := 0.0, hatch := 0.5, line := 1.0) -> void:
	row.resize(320); t.resize(24); look(lift, hatch, line); for i in 24: bone(i, Transform3D())
func look(lift: float, hatch: float, line: float) -> void: row[288] = lift; row[289] = hatch; row[290] = line
func bone(i: int, x: Transform3D) -> void:
	t[i] = x; var q := x.basis; var o := x.origin; var k := i * 12
	row[k] = q.x.x; row[k + 1] = q.y.x; row[k + 2] = q.z.x; row[k + 3] = o.x; row[k + 4] = q.x.y; row[k + 5] = q.y.y; row[k + 6] = q.z.y; row[k + 7] = o.y; row[k + 8] = q.x.z; row[k + 9] = q.y.z; row[k + 10] = q.z.z; row[k + 11] = o.z
func p(i: int, v: Vector3) -> void: bone(i, Transform3D(Basis(), v))
func bend(i: int, a: int, e: int, l: float, d: Vector3) -> void:
	var u := t[a].origin; var v := t[e].origin; p(i, (u + v) * 0.5 + d.normalized() * (sqrt(maxf(l * l - u.distance_squared_to(v), 0.0)) * 0.8 + 0.02))
