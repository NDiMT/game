extends RefCounted
## Bones for one mesh in one draw (no Skeleton3D): dark/arms/body.gdshader moves each corner with the two bones baked into it.
##   var r := Rig.new("arms/hand", mat)      then every frame: r.rest(); r.turn("head", Vector3(x, y, z)) ...; r.pose(dt, speed)
## What is asked for is a goal; pose() follows it (speed in 1/s, 0 = at once), so one state flows into the next.
const Mesh_ := preload("res://dark/arms/mesh.gd")
const MOST := 16
var names := {}                                                # name -> number
var parent := PackedInt32Array()
var joint := PackedVector3Array()                              # in the body, at rest
var mesh: ArrayMesh
var _n := 0
var _mat: ShaderMaterial
var _r := PackedVector3Array(); var _p := PackedVector3Array(); var _s := PackedVector3Array()        # goals: euler angles, shift, size
var _rr := PackedVector3Array(); var _pp := PackedVector3Array(); var _ss := PackedVector3Array()     # where they are
var _all: Array[Transform3D] = []
var _out := PackedVector4Array()
var _hang := []                                                 # [bone, Node3D, place from the joint]

func _init(model: String, mat: ShaderMaterial) -> void:
	_mat = mat; mesh = Mesh_.mesh(model)
	for b in Mesh_.bones(model): names[b[0]] = _n; parent.append(int(b[1])); joint.append(Vector3(b[2], b[3], b[4])); _n += 1
	for a in [_r, _p, _rr, _pp, _s, _ss]: a.resize(_n)
	_ss.fill(Vector3.ONE); _all.resize(_n); _out.resize(MOST * 3)
	mat.set_shader_parameter("bones", _n); rest(); pose(0.0, 0.0)

func rest() -> void: _r.fill(Vector3.ZERO); _p.fill(Vector3.ZERO); _s.fill(Vector3.ONE)
func turn(b: String, r: Vector3) -> void: _r[names[b]] += r
func shift(b: String, p: Vector3) -> void: _p[names[b]] += p
func size(b: String, s: Vector3) -> void: _s[names[b]] *= s
func kick(b: String, r: Vector3) -> void: _rr[names[b]] += r       # a push the body recovers from by itself

func settle(b: String) -> void: var i: int = names[b]; _rr[i] = _r[i]; _pp[i] = _p[i]     # for whole turns, which must not be followed softly

func pose(dt: float, speed := 14.0) -> void:
	var f := 1.0 if speed <= 0.0 else 1.0 - exp(-dt * speed)
	for i in _n:
		_rr[i] = _rr[i].lerp(_r[i], f); _pp[i] = _pp[i].lerp(_p[i], f); _ss[i] = _ss[i].lerp(_s[i], f)
		var up := parent[i]; var j := joint[i]
		var t := Transform3D(Basis.from_euler(_rr[i]).scaled_local(_ss[i]), (j if up < 0 else j - joint[up]) + _pp[i])
		if up >= 0: t = _all[up] * t
		_all[i] = t
		_put(i)
	_mat.set_shader_parameter("bone", _out)
	for h in _hang: h[1].transform = _all[h[0]] * Transform3D(Basis(), h[2])

func hang(b: String, node: Node3D, place := Vector3.ZERO) -> Node3D:   # a node that goes with a bone (a sibling of the mesh)
	_hang.append([names[b], node, place]); return node
func at(b: String) -> Transform3D: return _all[names[b]]

# ------------------------------------------------------------------ coming apart: every bone is a thing of its own and falls
var _v := PackedVector3Array(); var _w := PackedVector3Array()
func part_with(away: Vector3, force := 2.2, loose: Array = []) -> void:     # away: a push in body space. loose: bones that go, [] = all; the others stay with what they hang on
	_v.resize(_n); _w.resize(_n)
	for i in _n:
		var free: bool = loose.is_empty() or names.find_key(i) in loose
		if not free and parent[i] >= 0: _v[i] = Vector3(INF, 0, 0); continue
		var o := (_all[i].origin * Vector3(1, 0.2, 1)).limit_length(0.6)
		_v[i] = (o * 1.6 + away * randf_range(0.5, 1.1) + Vector3(randf_range(-0.6, 0.6), randf_range(0.5, 1.6), randf_range(-0.6, 0.6)) * 0.7) * force
		_w[i] = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 5.0 * force
func fall(dt: float, floor_ := 0.07) -> void:
	for i in _n:
		if _v[i].x == INF: var up := parent[i]; _all[i] = _all[up] * Transform3D(Basis.from_euler(_rr[i]).scaled_local(_ss[i]), joint[i] - joint[up] + _pp[i])
		else:
			_v[i].y -= 13.0 * dt; var t := _all[i]; t.origin += _v[i] * dt; t.basis = Basis.from_euler(_w[i] * dt) * t.basis
			if t.origin.y < floor_: t.origin.y = floor_; _v[i] = Vector3(_v[i].x * 0.5, -_v[i].y * 0.35 if _v[i].y < -1.0 else 0.0, _v[i].z * 0.5); _w[i] *= 0.45
			_all[i] = t
		_put(i)
	_mat.set_shader_parameter("bone", _out)
func _put(i: int) -> void:
	var b := _all[i].basis; var o := _all[i].origin - b * joint[i]
	_out[i * 3] = Vector4(b.x.x, b.y.x, b.z.x, o.x); _out[i * 3 + 1] = Vector4(b.x.y, b.y.y, b.z.y, o.y); _out[i * 3 + 2] = Vector4(b.x.z, b.y.z, b.z.z, o.z)
