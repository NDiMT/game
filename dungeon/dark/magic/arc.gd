extends MeshInstance3D
## The light a blade draws through the air of the room (seen from outside; the hero's own hands have theirs).
## Made by fx.arc(who, hilt, point, colour) (art/fx.gd, group "fx"): each frame of the blow, places in the world; afterwards it fades and frees itself.   col: the light of the weapon
const Look := preload("res://dark/look.gd")
var col := Color(1.6, 1.7, 1.8)
const ROUND := 4                                               # so many pieces between two frames
const STAYS := 0.17                                            # s a place of the blade shines on
const WIDE := 0.022                                             # m, half of the bright way of the point, where the blade is now
var _pts: Array = []
var _still := 0.0
var _im := ImmediateMesh.new()
func _init() -> void: mesh = _im; top_level = true; material_override = Look.shader("magic/arc"); material_override.render_priority = 7; extra_cull_margin = 4.0
func over() -> bool: return _still > 0.12                       # that blow is done: the next one begins a new arc
func edge(hilt: Vector3, point: Vector3) -> void:
	if _pts and _pts[-1][1] == point: return                         # two in the group "fx" pass it on
	_pts.append([hilt, point, 0.0]); _still = 0.0; if _pts.size() > 14: _pts.pop_front()
func _process(dt: float) -> void: step(dt)
func step(dt: float) -> void:
	_still += minf(dt, 0.05); material_override.set_shader_parameter("col", col); material_override.set_shader_parameter("k", clampf((_still - 0.05) / 0.22, 0.0, 1.0)); _im.clear_surfaces()
	if _still > 0.27: queue_free(); return
	for p: Array in _pts: p[2] += minf(dt, 0.05)
	while _pts.size() > 2 and _pts[1][2] > STAYS: _pts.pop_front()
	if _pts.size() < 2 or _pts[-2][2] > STAYS: return
	_im.surface_begin(Mesh.PRIMITIVE_TRIANGLES); var n := _pts.size(); var l: Array = []; var c := get_viewport().get_camera_3d() if is_inside_tree() else null
	for i in n - 1:                                                  # few frames make corners: between them it goes round
		var o: Array = _pts[maxi(i - 1, 0)]; var a: Array = _pts[i]; var b: Array = _pts[i + 1]; var e: Array = _pts[mini(i + 2, n - 1)]
		for j in ROUND: var w := float(j) / ROUND; l.append([(a[0] as Vector3).cubic_interpolate(b[0], o[0], e[0], w), (a[1] as Vector3).cubic_interpolate(b[1], o[1], e[1], w), lerpf(a[2], b[2], w)])
	l.append(_pts[-1]); n = l.size()
	for i in n - 1:
		var a: Array = l[i]; var b: Array = l[i + 1]; var u := clampf(1.0 - a[2] / STAYS, 0.0, 1.0); var v := clampf(1.0 - b[2] / STAYS, 0.0, 1.0)
		for q: Array in [[a[0], u, 0], [a[1], u, 1], [b[1], v, 1], [a[0], u, 0], [b[1], v, 1], [b[0], v, 0]]: _im.surface_set_uv(Vector2(q[1], q[2])); _im.surface_add_vertex(q[0])
		if c == null: continue                                           # the way of the point itself, turned to the eye: a blow that comes straight at one is no hair either
		var s: Vector3 = ((b[1] - a[1]) as Vector3).cross(c.global_position - (a[1] as Vector3)).normalized() * WIDE; var x := s * u; var y := s * v
		for q: Array in [[a[1] - x, u, 2], [a[1] + x, u, 3], [b[1] + y, v, 3], [a[1] - x, u, 2], [b[1] + y, v, 3], [b[1] - y, v, 2]]: _im.surface_set_uv(Vector2(q[1], q[2])); _im.surface_add_vertex(q[0])
	_im.surface_end()
