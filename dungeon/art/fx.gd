extends MultiMeshInstance3D
## Everything small that flies apart, two draws for all of it.
##   burst(place, number, speed)        bones and ink, as from a monster
##   throw(kind, place, number, way, wild, size, seconds)    kind: a name of KIND; way = m/s all share, wild = m/s each on its own
##   ink(place, way, number)            blood of ink, it stains the floor
## Whoever wants it without knowing play: get_tree().get_first_node_in_group("fx").
const Mats := preload("res://art/mats.gd")
const MOST := 260
const KIND := {"chip": 0, "ink": 1, "ember": 2, "dust": 3, "ice": 4, "star": 5, "spark": 6, "life": 7, "ring": 8, "gold": 9, "stain": 10}
#            falls   drag  bounces  stretches with speed
const WAYS := [[14.0, 0.4, 0.4, 0.0], [12.0, 0.3, 0.0, 0.10], [-1.2, 1.6, 0.0, 0.0], [-0.5, 2.6, 0.0, 0.0], [13.0, 0.3, 0.3, 0.0], [0.0, 0.0, 0.0, 0.0], [5.0, 1.0, 0.3, 0.28], [-1.0, 1.2, 0.0, 0.0], [0.0, 0.0, 0.0, 0.0], [12.0, 0.3, 0.45, 0.0], [0.0, 0.0, 0.0, 0.0]]
var _p := PackedVector3Array(); var _v := PackedVector3Array(); var _t := PackedFloat32Array(); var _life := PackedFloat32Array(); var _s := PackedFloat32Array(); var _k := PackedInt32Array(); var _low := PackedFloat32Array()
var _i := 0
var solid: RefCounted = null                                     # play.solid, art/spells.gd sets it
var _none := Transform3D(Basis().scaled(Vector3.ZERO), Vector3(0, -50, 0))
func _init() -> void:
	var q := QuadMesh.new(); q.size = Vector2(2, 2)
	multimesh = MultiMesh.new(); multimesh.transform_format = MultiMesh.TRANSFORM_3D; multimesh.use_custom_data = true; multimesh.mesh = q; multimesh.instance_count = MOST
	material_override = Mats.plain("bits"); custom_aabb = AABB(Vector3(-100, -20, -100), Vector3(200, 60, 200)); add_to_group("fx")
	var soft := MultiMeshInstance3D.new(); soft.multimesh = multimesh; soft.material_override = Mats.plain("bitsoft"); soft.custom_aabb = custom_aabb; add_child(soft)
	for a in [_p, _v, _t, _life, _s, _k, _low]: a.resize(MOST)
	for i in MOST: multimesh.set_instance_transform(i, _none)
func one(kind: int, p: Vector3, v: Vector3, size: float, life: float, low := -INF) -> void:
	var i := _i; _i = (_i + 1) % MOST; _p[i] = p; _v[i] = v; _t[i] = 0.0; _life[i] = life; _s[i] = size; _k[i] = kind; _low[i] = low; _put(i)
func throw(kind: String, p: Vector3, n: int, way := Vector3.ZERO, wild := 1.0, size := 0.05, life := 0.6) -> void:
	var k: int = KIND.get(kind, 0)
	for j in n: one(k, p, way * randf_range(0.6, 1.2) + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * wild, size * randf_range(0.6, 1.3), life * randf_range(0.6, 1.2), p.y - 1.7)
func ink(p: Vector3, way: Vector3, n: int) -> void:
	for j in n: one(1, p, way * randf_range(0.4, 1.3) + Vector3(randf_range(-1, 1), randf_range(0.0, 1.6), randf_range(-1, 1)) * 1.6, randf_range(0.025, 0.07), randf_range(0.5, 0.9), p.y - 1.4)
func stain(p: Vector3, r: float, life := 7.0) -> void: one(10, p + Vector3(0, 0.015 + 0.01 * randf(), 0), Vector3.ZERO, r, life)
func burst(p: Vector3, n: int, speed := 4.0) -> void:
	for j in n:
		var d := Vector3(randf_range(-1, 1), randf_range(0.2, 1.4), randf_range(-1, 1)) * speed * randf_range(0.4, 1.0)
		if j % 5 < 2: one(0, p, d, randf_range(0.025, 0.05), randf_range(0.4, 0.9), p.y - 1.4)
		else: one(1, p, d * 0.9, randf_range(0.03, 0.08), randf_range(0.4, 0.8), p.y - 1.4)

func _floor(p: Vector3) -> float: return solid.floor_at(p) if solid else -INF      # the floor under p, if somebody has told whom to ask
func _put(i: int) -> void:
	var v := _v[i]; var l := v.length(); var k := _k[i]; var st: float = 1.0 + l * WAYS[k][3]; var way := v / l if l > 0.3 else Vector3.UP
	if k in [0, 4, 9]: way = Vector3(sin(_t[i] * 11.0 + i), cos(_t[i] * 9.0 + i), sin(_t[i] * 7.0))                    # these tumble
	way = way.normalized(); var x := way.cross(Vector3.RIGHT if absf(way.x) < 0.8 else Vector3.UP).normalized(); var a := _t[i] / _life[i]; var s := _s[i]
	if k in [0, 1, 4, 9]: s *= clampf((1.0 - a) * 4.0, 0.0, 1.0)
	elif k == 3: s *= 0.6 + 1.0 * a
	elif k == 7: s *= sin(PI * minf(1.0, a * 0.8 + 0.2))
	multimesh.set_instance_transform(i, Transform3D(Basis(x, way, x.cross(way)).scaled(Vector3.ONE * s), _p[i])); multimesh.set_instance_custom_data(i, Color(k, a, fmod(i * 0.618, 1.0), st))
func _process(dt: float) -> void:
	for i in MOST:
		if _life[i] <= 0.0: continue
		_t[i] += dt
		if _t[i] >= _life[i]: _life[i] = 0.0; multimesh.set_instance_transform(i, _none); continue
		var w: Array = WAYS[_k[i]]
		if w[0] != 0.0 or w[1] != 0.0:
			_v[i].y -= w[0] * dt; _v[i] *= maxf(0.0, 1.0 - w[1] * dt); _p[i] += _v[i] * dt
			if _p[i].y < _low[i] + 0.4 and _v[i].y < 0.0 and w[0] > 0.0:
				if _low[i] > -1000.0 and _t[i] < 90.0: var f := _floor(_p[i]); if f > -INF: _low[i] = f
				if _p[i].y < _low[i] + 0.02:
					if _k[i] == 1: var s := _s[i]; _k[i] = 10; _t[i] = 0.0; _life[i] = randf_range(4.0, 8.0); _s[i] = s * randf_range(1.6, 2.8); _p[i].y = _low[i] + 0.012 + 0.012 * randf(); _v[i] = Vector3.ZERO
					else: _p[i].y = _low[i] + 0.02; _v[i] = Vector3(_v[i].x * 0.6, -_v[i].y * w[2], _v[i].z * 0.6)
		_put(i)
