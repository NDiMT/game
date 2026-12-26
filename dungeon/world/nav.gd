extends RefCounted
## Ways for monsters over a grid of 0.75 m. Doors do not count as walls here; whoever walks checks solid.gd.

const STEP := 0.75
var grid := AStarGrid2D.new()
var solid: RefCounted

func _init(s: RefCounted) -> void:
	solid = s
	var f: Dictionary = s.f
	grid.region = Rect2i(0, 0, f.w * 4, f.h * 4)
	grid.cell_size = Vector2(STEP, STEP); grid.offset = Vector2(STEP, STEP) * 0.5
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for id in s.shut: s.shut[id] = false
	for y in f.h * 4:
		for x in f.w * 4:
			var in_rock: bool = f.region[(y / 4) * f.w + x / 4] < 0
			var p := Vector2(x + 0.5, y + 0.5) * STEP
			if in_rock or s.resolve(p, 0.38).distance_to(p) > 0.1: grid.set_point_solid(Vector2i(x, y))
	for id in s.shut: s.shut[id] = true

func _near(p: Vector3) -> Vector2i:
	var c := Vector2i(floori(p.x / STEP), floori(p.z / STEP))
	if grid.is_in_boundsv(c) and not grid.is_point_solid(c): return c
	var best := c; var bd := INF
	for dx in range(-2, 3):
		for dy in range(-2, 3):
			var q := c + Vector2i(dx, dy)
			if grid.is_in_boundsv(q) and not grid.is_point_solid(q):
				var d := (Vector2(q) + Vector2(0.5, 0.5)).distance_to(Vector2(p.x, p.z) / STEP)
				if d < bd: bd = d; best = q
	return best

## Next point to walk to, from a towards b. Straight when nothing is in the way.
func toward(a: Vector3, b: Vector3, r := 0.4) -> Vector3:
	if clear(a, b, r): return b
	var ca := _near(a); var cb := _near(b)
	if not grid.is_in_boundsv(ca) or not grid.is_in_boundsv(cb): return b
	var way := grid.get_point_path(ca, cb, true)
	for i in range(mini(way.size() - 1, 6), 0, -1):          # the farthest point one can walk to directly
		var q := Vector3(way[i].x, a.y, way[i].y)
		if clear(a, q, r): return q
	if way.size() > 1 and not clear(a, Vector3(way[1].x, 0, way[1].y), r * 0.7) and Vector2(a.x, a.z).distance_to(way[0]) > 0.12:
		return Vector3(way[0].x, a.y, way[0].y)              # first out of the corner
	return Vector3(way[1].x, a.y, way[1].y) if way.size() > 1 else b

func clear(a: Vector3, b: Vector3, r: float) -> bool:
	var d := Vector3(b.x - a.x, 0, b.z - a.z)
	if d.length() < 0.01: return true
	var s := Vector3(-d.z, 0, d.x).normalized() * r * 0.8
	return solid.ray(a + s, b + s, true) >= 1.0 and solid.ray(a - s, b - s, true) >= 1.0
