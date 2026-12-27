extends MeshInstance3D
## The light a blade draws through the air of the room (seen from outside; the hero's own hands have theirs).
## Made by fx.arc(who, hilt, point, colour) (art/fx.gd, group "fx"): each frame of the blow, places in the world; afterwards it fades and frees itself.   col: the light of the weapon
const Look := preload("res://dark/look.gd")
var col := Color(1.6, 1.7, 1.8)
var _pts: Array = []
var _still := 0.0
var _im := ImmediateMesh.new()
func _init() -> void: mesh = _im; top_level = true; material_override = Look.shader("magic/arc"); material_override.render_priority = 7; extra_cull_margin = 4.0
func over() -> bool: return _still > 0.12                       # that blow is done: the next one begins a new arc
func edge(hilt: Vector3, point: Vector3) -> void:
	if _pts and _pts[-1][1] == point: return                         # two in the group "fx" pass it on
	_pts.append([hilt, point]); _still = 0.0; if _pts.size() > 14: _pts.pop_front()
func _process(dt: float) -> void: step(dt)
func step(dt: float) -> void:
	_still += minf(dt, 0.05); material_override.set_shader_parameter("col", col); material_override.set_shader_parameter("k", clampf((_still - 0.05) / 0.22, 0.0, 1.0)); _im.clear_surfaces()
	if _still > 0.27: queue_free(); return
	if _pts.size() < 2: return
	_im.surface_begin(Mesh.PRIMITIVE_TRIANGLES); var n := _pts.size()
	for i in n - 1:
		var a: Array = _pts[i]; var b: Array = _pts[i + 1]; var u := float(i) / (n - 1); var v := float(i + 1) / (n - 1)
		for q: Array in [[a[0], u, 0], [a[1], u, 1], [b[1], v, 1], [a[0], u, 0], [b[1], v, 1], [b[0], v, 0]]: _im.surface_set_uv(Vector2(q[1], q[2])); _im.surface_add_vertex(q[0])
	_im.surface_end()
