extends RefCounted
## What grows and stands beside the line. Every stretch of the line (88 m) is one sort of country, the same for everybody in a run; cells of 8 m are thrown out of their number, laid down well outside the picture and forgotten when they have gone by: nothing pops, nothing comes round again.
##   setup(game, pic)   fill() everything at once (under the title, behind the Gulp)   tick() a mesh or two a frame   home(m) here stands the depot: nothing of the fields there   mills() where sails turn
const Mesh_ := preload("res://core/mesh.gd")
const CELL := 8.0
const LONG := 11                                                # cells in a stretch
const AHEAD := 46.0
const LAP := 1.0e6
const SORTS := ["corn", "sun", "stubble", "orchard", "village"]
const LOOK := {                                                 # mesh: how many at most, throws a shadow, how far to both sides of the train it must be there (m)
	"track": [6, false, 40], "tuft": [112, false, 30], "poppy": [22, false, 30], "corn0": [30, false, 38], "corn1": [30, false, 38], "sunflower": [36, false, 38], "rock": [4, true, 34], "hay": [8, true, 36], "pole": [7, true, 46], "wire": [7, false, 46], "fence": [14, true, 36], "bush": [8, true, 40],
	"scarecrow": [3, true, 36], "cowf": [6, true, 40], "barn": [3, false, 46], "house": [4, false, 46], "mill": [3, false, 46], "silo": [3, false, 46], "tree": [9, false, 46], "poplar": [7, false, 46]}
var pic: Node
var game: Node
var _node := {}
var _cells := {}                                                # number -> {mesh: 20 numbers a copy}
var _sort := {}                                                 # stretch -> sort
var _mills := {}
var _had := {}                                                  # mesh -> first cell it shows
var _next := 0
var _homes: Array[float] = []
func setup(g: Node) -> void: game = g; pic = g.pic
func begin() -> void:
	for n: String in LOOK: var q: Array = LOOK[n]; var b := PackedFloat32Array(); b.resize(q[0] * 20); var i: MultiMeshInstance3D = pic.put(Mesh_.get_("land/mesh/" + n), b, "land", q[1]); _node[n] = i; _count(i, 0)
	for q: Array in [["ridge", [[-34, 7.2, -25.5, 1.0], [34, 7.2, -25.5, 1.0]], 136.0, 0.62], ["hill", [[-24, 16.0, -31.0, 1.0], [24.0, 16.0, -31.0, 1.0]], 96.0, 0.25]]:
		var b := PackedFloat32Array(); for p: Array in q[1]: b.append_array(pic.stand(p[0], p[1], p[2], p[3], 0.0, Color.WHITE, q[2], q[3]))
		pic.put(Mesh_.get_("land/mesh/" + q[0]), b, "land")
func _count(i: MultiMeshInstance3D, n: int) -> void:
	i.multimesh.visible_instance_count = n; i.visible = n > 0; if i.has_meta("twin"): var c: MultiMeshInstance3D = i.get_meta("twin"); c.multimesh.visible_instance_count = n; c.visible = n > 0
func home(m: float) -> void: _homes = [m]; _cells.clear(); _mills.clear()
func fill() -> void:
	_had.clear(); for n: String in LOOK: _lay(n)
func tick() -> void:
	for k in 2:
		_next = (_next + 1) % LOOK.size(); var n: String = LOOK.keys()[_next]; if _had.get(n, -999) != _first(n): _lay(n)
func _first(n: String) -> int: return floori((game.dist - LOOK[n][2]) / CELL)
func _lay(n: String) -> void:
	var a := _first(n); _had[n] = a; var b := PackedFloat32Array(); var most: int = LOOK[n][0]
	for i in range(a, a + ceili(LOOK[n][2] * 2.0 / CELL) + 2): var c: Dictionary = _cell(i); if c.has(n): b.append_array(c[n])
	var k := mini(b.size() / 20, most); b.resize(most * 20); var i: MultiMeshInstance3D = _node[n]; i.multimesh.buffer = b; if i.has_meta("twin") and i.get_meta("twin").multimesh != i.multimesh: i.get_meta("twin").multimesh.buffer = b
	_count(i, k); if _cells.size() > 40: for j: int in _cells.keys(): if j < a - 8: _cells.erase(j); _mills.erase(j)
func sort(i: int) -> String:                                     # what sort of country a stretch is; decided once, when it is first needed
	if not _sort.has(i):
		var r: int = hash([i, game.S.run[0] if game.S.run else 5]); var k: String = ["corn", "sun", "stubble", "corn", "village", "orchard", "stubble", "sun"][absi(r) % 8]
		if k == _sort.get(i - 1, ""): k = SORTS[(SORTS.find(k) + 1) % 5]
		_sort[i] = k
	return _sort[i]
func _cell(i: int) -> Dictionary:
	if _cells.has(i): return _cells[i]
	var o := {}; var r := RandomNumberGenerator.new(); r.seed = hash([i, 77]); var x0 := i * CELL; var s := sort(floori(float(i) / LONG)); var j := posmod(i, LONG); var free := true; for m in _homes: if absf(x0 + 4.0 - m) < 25.0: free = false
	var add := func(n: String, x: float, z: float, k := 1.0, y := -0.22, turn := 0.0, c := Color.WHITE) -> void:
		if not o.has(n): o[n] = PackedFloat32Array()
		o[n].append_array(pic.stand(x0 + x, y, z, k, turn, c, LAP, 1.0))
	if posmod(i * 8, 18) < 8: add.call("track", -posmod(i * 8, 18), 0.0, 1.0, 0.0)
	for k in 4: add.call("tuft", r.randf() * 8.0, r.randf_range(2.9, 8.8), r.randf_range(0.7, 1.3))
	for k in 5: add.call("tuft", (k + r.randf()) * 1.6, r.randf_range(10.6, 14.5), r.randf_range(1.5, 2.1), -0.22, 0.0, Color(1.75, 0.86, 0.40) if k % 2 else Color(1.9, 1.15, 0.6))      # stubble in the gold at the lower edge: only seen when the eye stands far off
	for k in 2: add.call("tuft", r.randf() * 8.0, r.randf_range(-8.3, -2.9), r.randf_range(0.6, 1.0))
	if r.randf() < 0.45: add.call("poppy", r.randf() * 8.0, r.randf_range(4.0, 8.0) if r.randf() < 0.5 else r.randf_range(-8.4, -5.0), r.randf_range(0.8, 1.2))
	if posmod(i * 8, 16) == 0: add.call("pole", 0.0, -8.5); add.call("wire", 0.0, -8.5)
	if not free: _cells[i] = o; return o
	if r.randf() < 0.14: add.call("rock", r.randf() * 8.0, -9.0, r.randf_range(0.6, 0.85), -0.3, r.randf_range(-0.5, 0.5))
	match s:
		"corn", "sun":
			for row in 3:                                          # a wall of it, three rows, closer the further
				var z: float = [-10.9, -12.3, -13.8][row]; var x := r.randf() * 1.5; var step: float = [3.4, 3.0, 2.8][row] * (1.0 if s == "corn" else 0.92)
				while x < 8.0:
					if row > 0 or r.randf() < 0.6: add.call("sunflower" if s == "sun" else "corn%d" % (r.randi() % 2), x, z + r.randf_range(-0.35, 0.35), r.randf_range(0.85, 1.12) * (1.15 if s == "sun" else 1.0), -0.25)
					x += step
			if j == 3: add.call("mill" if s == "sun" else "barn", 4.0, -16.6 if s == "corn" else -18.0, 0.85 if s == "corn" else 1.0, 0.2)
			if j == 7 or j == 5: add.call("tree", 3.0, -15.8, r.randf_range(0.8, 1.05), 0.2)
			if j == 9: add.call("silo" if r.randf() < 0.6 else "poplar", 2.0, -16.5, 0.9, 0.2)
			if j == 1 and s == "corn": add.call("scarecrow", 3.0, -9.9, 1.0, -0.25)
		"stubble":                                             # cut already: bales, a cow or two, far to see
			if r.randf() < 0.55: var x := r.randf() * 6.0; add.call("hay", x, r.randf_range(-12.5, -9.3), r.randf_range(0.95, 1.15), -0.2, r.randf_range(-0.5, 0.5)); if r.randf() < 0.4: add.call("hay", x + 1.9, -9.9, 1.0, -0.2)
			if j % 2 == 0: add.call("fence", 1.5, -14.2, 1.15, -0.1); add.call("fence", 6.1, -14.2, 1.15, -0.1)
			if r.randf() < 0.35: add.call("cowf", r.randf() * 7.0, -12.9, 0.95, -0.1)
			if j == 2: add.call("scarecrow", 2.0, -11.0, 1.1, -0.2)
			if j == 4: add.call("mill", 4.0, -17.5, 1.0, 0.2)
			if j == 8: add.call("barn", 4.0, -17.0, 0.95, 0.2)
			if j in [1, 6]: add.call("poplar", 5.0, -17.0, r.randf_range(0.8, 1.0), 0.2)
			if j == 10: add.call("tree", 3.0, -16.0, 1.0, 0.2)
		"orchard":
			add.call("tree", r.randf_range(1.0, 2.5), -11.9, r.randf_range(0.62, 0.72), -0.2); if j % 3: add.call("tree", r.randf_range(5.0, 6.5), -15.0, r.randf_range(0.7, 0.8), 0.0)
			add.call("fence", 2.0, -9.9, 1.0, -0.2); if r.randf() < 0.7: add.call("fence", 6.2, -9.9, 1.0, -0.2)
			if r.randf() < 0.3: add.call("bush", 5.5, -10.6, 0.8, -0.2)
			if j == 5: add.call("house", 4.0, -17.0, 1.0, 0.2)
		"village":
			match j:
				1, 6: add.call("house", 4.0, -14.6, 0.95, 0.0)
				3: add.call("barn", 3.0, -15.0, 0.9, 0.0)
				4, 9: add.call("poplar", 4.0, -14.8, 0.9, 0.0)
				5: add.call("mill", 2.0, -16.5, 1.05, 0.2)
				8: add.call("silo", 3.0, -15.0, 0.95, 0.0)
				_: add.call("tree", 4.0, -14.5, r.randf_range(0.7, 0.9), 0.0)
			if j % 4 != 2: add.call("fence", 2.0, -10.4, 1.0, -0.2); add.call("fence", 6.0, -10.4, 1.0, -0.2)
			if r.randf() < 0.4: add.call("bush", r.randf() * 8.0, -11.3, 0.9, -0.2)
			if r.randf() < 0.25: add.call("cowf", r.randf() * 7.0, -12.2, 0.9, -0.1)
	if o.has("mill"): var q: PackedFloat32Array = o.mill; _mills[i] = [q[3], q[7], q[11], q[0]]
	_cells[i] = o; return o
func mills() -> Array: return _mills.values()
