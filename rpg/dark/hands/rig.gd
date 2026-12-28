extends RefCounted
## Bones for one mesh in one draw (no Skeleton3D), moved by dark/hands/gear.gdshader. Up to 24 bones.
##   var r := Rig.new("heroes/knight", mat)   every frame: r.rest(); r.turn("head", euler) ...; r.reach("armr", "forer", "handr", ...); r.pose(dt, speed)
## What is asked for is a goal; pose() follows it (speed in 1/s, 0 = at once), so one state flows into the next. Bones a model does not have are ignored.
const Mesh_ := preload("res://dark/hands/mesh.gd")
const MOST := 24
var names := {}                                                # name -> number
var parent := PackedInt32Array()
var joint := PackedVector3Array()                              # in the body, at rest
var mesh: ArrayMesh
var _n := 0
var _mat: ShaderMaterial
var _q: Array[Quaternion] = []; var _p := PackedVector3Array(); var _s := PackedVector3Array()        # goals: turn, shift, size
var _qq: Array[Quaternion] = []; var _pp := PackedVector3Array(); var _ss := PackedVector3Array()     # where they are
var _all: Array[Transform3D] = []
var _out := PackedVector4Array()
var _hang := []                                                 # [bone, Node3D, place from the joint, turn]
var _limb := {}                                                # first bone -> a limb that reaches for something

func _init(model: String, mat: ShaderMaterial, from := 0) -> void:
	_mat = mat; mesh = Mesh_.mesh(model, from)
	for b in Mesh_.bones(model): names[b[0]] = _n; parent.append(int(b[1])); joint.append(Vector3(b[2], b[3], b[4])); _n += 1
	for a in [_p, _pp, _s, _ss]: a.resize(_n)
	_q.resize(_n); _qq.resize(_n); _qq.fill(Quaternion.IDENTITY); _ss.fill(Vector3.ONE); _all.resize(_n); _out.resize(MOST * 3)
	mat.set_shader_parameter("bones", _n); rest(); pose(0.0, 0.0)

func has(b: String) -> bool: return names.has(b)
func rest() -> void: _q.fill(Quaternion.IDENTITY); _p.fill(Vector3.ZERO); _s.fill(Vector3.ONE)
func turn(b: String, r: Vector3) -> void: if names.has(b): var i: int = names[b]; _q[i] = _q[i] * Quaternion.from_euler(r)
func shift(b: String, p: Vector3) -> void: if names.has(b): _p[names[b]] += p
func size(b: String, s: Vector3) -> void: if names.has(b): _s[names[b]] *= s
func kick(b: String, r: Vector3) -> void: if names.has(b): var i: int = names[b]; _qq[i] = _qq[i] * Quaternion.from_euler(r)      # a push the body recovers from by itself
func settle(b: String) -> void: if names.has(b): var i: int = names[b]; _qq[i] = _q[i]; _pp[i] = _p[i]

## The limb up -> low -> end puts its end at `place`, turned by `way`, the joint in its middle pointing towards `out`; all in the space of the bone `space` ("" = the body).
## pole = where the middle joint points in the model as it was made.
func reach(up: String, low: String, end: String, place: Vector3, way: Quaternion, out: Vector3, space := "", pole := Vector3(0, 0, -1)) -> void:
	if not names.has(up): return
	var u: int = names[up]; var g := {"low": names[low], "end": names[end], "p": place, "q": way, "o": out, "in": names.get(space, -1), "pole": pole, "on": true}
	if _limb.has(u): var l: Dictionary = _limb[u]; g.pp = l.pp; g.qq = l.qq; g.oo = l.oo
	else: g.pp = place; g.qq = way; g.oo = out
	_limb[u] = g
func free_limb(up: String) -> void: if names.has(up): _limb.erase(names[up])
static func frame(d: Vector3, o: Vector3) -> Basis: var x := d.normalized(); var z := (o - x * o.dot(x)).normalized(); return Basis(x, z.cross(x), z)

func pose(dt: float, speed := 14.0, quick := -1.0) -> void:              # quick: the speed of what reaches, if it is another one
	var f := 1.0 if speed <= 0.0 else 1.0 - exp(-dt * speed); var fl := f if quick < 0.0 else 1.0 - exp(-dt * quick); var done := {}
	for i in _n:
		_qq[i] = _qq[i].slerp(_q[i], f); _pp[i] = _pp[i].lerp(_p[i], f); _ss[i] = _ss[i].lerp(_s[i], f)
		if not done.has(i):
			var up := parent[i]; var j := joint[i]
			var t := Transform3D(Basis(_qq[i]).scaled_local(_ss[i]), (j if up < 0 else j - joint[up]) + _pp[i])
			if up >= 0: t = _all[up] * t
			_all[i] = t
			if _limb.has(i): _bend(i, fl, done)
		_put(i)
	_mat.set_shader_parameter("bone", _out)
	for h in _hang: h[1].transform = _all[h[0]] * Transform3D(h[3], h[2])
func _bend(u: int, f: float, done: Dictionary) -> void:
	var g: Dictionary = _limb[u]; g.pp = (g.pp as Vector3).lerp(g.p, f); g.qq = (g.qq as Quaternion).slerp(g.q, f); g.oo = (g.oo as Vector3).lerp(g.o, f)
	var s: Transform3D = _all[g["in"]] if g["in"] >= 0 else Transform3D.IDENTITY; var to: Vector3 = s * (g.pp as Vector3); var out: Vector3 = s.basis * (g.oo as Vector3)
	var a: Vector3 = _all[u].origin; var jl: Vector3 = joint[g.low] - joint[u]; var je: Vector3 = joint[g.end] - joint[g.low]; var big := _all[u].basis.get_scale(); var la := jl.length() * big.y; var lb := je.length() * big.y
	var d := to - a; var l := clampf(d.length(), absf(la - lb) + 0.02, (la + lb) * 0.998); d = d.normalized() if d.length() > 0.001 else Vector3.DOWN; to = a + d * l
	var x := (la * la - lb * lb + l * l) / (2.0 * l); var h := sqrt(maxf(0.0, la * la - x * x)); var o := (out - d * out.dot(d)).normalized(); var e := a + d * x + o * h
	var pole: Vector3 = g.pole
	_all[u] = Transform3D((frame(e - a, o) * frame(jl, pole).transposed()).scaled_local(big), a)
	_all[g.low] = Transform3D((frame(to - e, o) * frame(je, pole).transposed()).scaled_local(big), e); _all[g.end] = Transform3D((s.basis.orthonormalized() * Basis(g.qq as Quaternion)).scaled_local(big), to)
	done[g.low] = true; done[g.end] = true

func hang(b: String, node: Node3D, place := Vector3.ZERO, way := Basis()) -> Node3D: _hang.append([names[b], node, place, way]); return node      # a node that goes with a bone (a sibling of the mesh)
func at(b: String) -> Transform3D: return _all[names[b]]

# ------------------------------------------------------------------ coming apart: every bone is a thing of its own and falls
var _v := PackedVector3Array(); var _w := PackedVector3Array()
func take(other: RefCounted) -> void: _all = other._all.duplicate(); _ss = other._ss.duplicate(); _qq = other._qq.duplicate(); _pp = other._pp.duplicate(); for i in _n: _put(i)
func part_with(away: Vector3, force := 2.2, stay: Array = []) -> void:     # away: a push in body space. stay: bones that remain with what they hang on
	_v.resize(_n); _w.resize(_n)
	for i in _n:
		if names.find_key(i) in stay and parent[i] >= 0: _v[i] = Vector3(INF, 0, 0); continue
		var o := (_all[i].origin * Vector3(1, 0.2, 1)).limit_length(0.6)
		_v[i] = (o * 1.6 + away * randf_range(0.5, 1.1) + Vector3(randf_range(-0.6, 0.6), randf_range(0.2, 1.0), randf_range(-0.6, 0.6)) * 0.7) * force
		_w[i] = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 4.0 * force
func fall(dt: float, floor_ := 0.07) -> void:
	for i in _n:
		if _v[i].x == INF: var up := parent[i]; _all[i] = _all[up] * Transform3D(Basis(_qq[i]).scaled_local(_ss[i]), joint[i] - joint[up] + _pp[i])
		else:
			_v[i].y -= 13.0 * dt; var t := _all[i]; t.origin += _v[i] * dt; t.basis = Basis.from_euler(_w[i] * dt) * t.basis
			if t.origin.y < floor_: t.origin.y = floor_; _v[i] = Vector3(_v[i].x * 0.5, -_v[i].y * 0.35 if _v[i].y < -1.0 else 0.0, _v[i].z * 0.5); _w[i] *= 0.45
			if t.origin.y < floor_ + 0.02:                                     # what is long lies down
				var y := t.basis.y.normalized(); var ax := y.cross(Vector3(y.x + 0.01, 0, y.z).normalized()); if ax.length() > 0.01: t.basis = Basis(ax.normalized(), minf(ax.length(), 1.0) * minf(1.0, dt * 9.0)) * t.basis
			_all[i] = t
		_put(i)
	_mat.set_shader_parameter("bone", _out)
	for h in _hang: h[1].transform = _all[h[0]] * Transform3D(h[3], h[2])
func _put(i: int) -> void:
	var b := _all[i].basis; var o := _all[i].origin - b * joint[i]
	_out[i * 3] = Vector4(b.x.x, b.y.x, b.z.x, o.x); _out[i * 3 + 1] = Vector4(b.x.y, b.y.y, b.z.y, o.y); _out[i * 3 + 2] = Vector4(b.x.z, b.y.z, b.z.z, o.z)
func turn_to(b: String, q: Quaternion) -> void: if names.has(b): _q[names[b]] = q
