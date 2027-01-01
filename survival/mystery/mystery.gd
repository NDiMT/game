extends Node
## What is told by the world, never in words. data/mystery.json has the whole truth; this folder shows what of it can be seen.
##   places.gd   the five cots, the house, the Signal, somebody's camp, the four notes; what happens when one knocks, lies, looks, fits, lights       night.gd  the count, what sinks, the anchor: all of it follows from the world's clock and from facts, so that late joiners and a new host see the same
##   odd.gd      footprints, drag marks, the fish of the morning, the net of light, low mind, remarks       glass.gd  drawings, words from the dark, the glow of a far fire at the edge of the glass, the last line       veil.gdshader  what is made of light
## The game calls: setup(game) tick(dt) think(dt) did(who, verb, thing) part_(day, part) heard(who, ask) seen(word, args) lights() warm(pic)
## Facts (in every save, on every machine):
##   m:sig [lens, crank, wick, planks, resin]   m:lens id of the glass on the fifth pillow   m:camp day of the first visit   m:soup {who: day}
##   m:sink [clock, fire x z, spoon x z, chair x z, case x z, shoe x z]   m:case "shut" "open" "gone_shut" "gone_open"   m:caseid   m:drag [x, z]   m:small [clock, kind, x, z]
##   m:anchor [clock, x, z, seat x z]   m:up true: what hangs on the chain answers   m:prints [day, x, z]   m:fish id   m:tune true   m:beam clock of the last time it was lit again
const M := preload("res://core/mesh.gd")
const MINE := ["house", "house:opened", "spoon", "stair", "stair:opened", "tally", "teacup", "teacup:emptied", "signal", "suitcase", "suitcase:emptied", "anchor", "larder", "larder:emptied", "late_camp", "late_camp:emptied", "cot:cracked", "wet_fish"]
var game: Node
var pic: Node
var world: RefCounted
var places: RefCounted = preload("res://mystery/places.gd").new()
var night: RefCounted = preload("res://mystery/night.gd").new()
var odd: RefCounted = preload("res://mystery/odd.gd").new()
var glass: RefCounted = preload("res://mystery/glass.gd").new()
var rng := RandomNumberGenerator.new()
var hush := 0.0                                                 # 0..1 how still everything is just now (wind, crickets, flames)
var ripple := 0.0                                               # what the events want of the net of light; goes back by itself
var _nodes := {}
var _was := {}
var _veil: ShaderMaterial
var _net := true                                               # COUNTRY paints g_ripple
var _wait := 0

func _init() -> void: _looks()
## How my things look: country/looks.gd keeps what is once made, so I say it before it is asked
func _looks() -> void:
	var l: Variant = load("res://country/looks.gd"); var made: Variant = l.get("_l"); if not made is Dictionary: return
	for k: String in MINE:
		var n := "mystery/mesh/" + k.replace(":", "_"); if not M.has(n): n = "mystery/mesh/" + k.get_slice(":", 0)
		made[k] = [{"key": n.get_file(), "mesh": M.get_(n), "coarse": M.get_(n, 1), "size": 1.0, "tint": Color.WHITE, "lift": 0.0}]
	for k: String in ["cot", "footprints", "late_camp:gone", "suitcase:gone", "wet_fish:gone"]: made[k] = []      # the cots I draw myself: each is worn in the shape of somebody else
func setup(g: Node) -> void:
	drop(); game = g; pic = g.picture; world = g.world; rng.seed = hash([world.seed_, "m"]); glass.setup(self); places.setup(self); night.setup(self); odd.setup(self)
	if not world.learnt.is_connected(_learnt): world.learnt.connect(_learnt)
func _learnt(k: String, v: Variant) -> void: if k.begins_with("m:"): places.learnt(k, v); odd.learnt(k, v)
func drop() -> void:
	for k: String in _nodes: if is_instance_valid(_nodes[k]): pic.drop(_nodes[k])
	_nodes.clear(); _was.clear(); hush = 0.0; ripple = 0.0
func fact(k: String, or_: Variant = null) -> Variant: return world.fact("m:" + k, or_)
func tell(k: String, v: Variant) -> void: world.tell("m:" + k, v)
func say(what: String, args := []) -> void: game.link.tell("m", [what] + args)
func to(who: String, what: String, args := []) -> void: game.link.tell("m", [what] + args, who)
func day() -> int: return game.time.day(world.clock)
func part() -> String: return game.time.part(world.clock)
func sound(n: String, at: Variant = null, loud := 1.0) -> void: game.sound.play(n, at, loud)
func living() -> Array: var l: Array = game.players.keys().filter(func(k: String) -> bool: return not game.players[k].dead and game.players[k].p.x < 200.0); l.sort(); return l
func near_me(p: Vector3) -> float: return Vector2(p.x - game.me.p.x, p.z - game.me.p.z).length()
func land(x: float, z: float) -> Vector3: return Vector3(x, game.country.height_at(x, z), z)
## The fire that somebody sits at: [place, true], or where the first of us is: [place, false]
func fire() -> Array:
	var best := INF; var o := [game.me.p, false]
	for k: String in living():
		for t: Object in world.lights():
			var l: float = t.p.distance_to(game.players[k].p); if t.p.x < 200.0 and l < 26.0 and l < best and world.reach(t) > 0.0: best = l; o = [t.p, true]
		if best == INF and not o[1]: o[0] = game.players[k].p
	return o
## Free ground r0..r1 from p (host)
func spot(p: Vector3, r0: float, r1: float, room := 1.0, dir := INF) -> Vector3:
	for k in 60:
		var a := rng.randf() * TAU if dir == INF else dir + rng.randf_range(-0.2, 0.2) * (1 + k / 6); var r := rng.randf_range(r0, r1); var q := land(p.x + cos(a) * r, p.z + sin(a) * r)
		if game.country.shore(q.x, q.z) > 2.0 and game.country.walk_at(q.x, q.z) and world.room(q, room): return q
	return land(p.x + r0, p.z)

# ------------------------------------------------------------------ hooks of the game
func tick(dt: float) -> void:
	if world != game.world: return
	if game.args.has("myst") and game.is_host(): _wait += 1; if _wait == 6: load("res://mystery/tools/test.gd").run(self, str(game.args.myst))      # pictures of what comes late
	ripple = move_toward(ripple, 0.0, dt * 0.35); hush = move_toward(hush, 0.0, dt * 0.5); places.tick(dt); night.tick(dt); odd.tick(dt); glass.tick(dt)
	if _net: RenderingServer.global_shader_parameter_set("g_ripple", clampf(maxf(ripple, odd.net), 0.0, 1.0))
	if "hush" in game.sound: game.sound.hush = hush
func _process(_dt: float) -> void:                              # after the game's own frame: what is to win over it
	if game == null or game.state not in ["play", "over"] or world != game.world: return
	night.look()
	if hush > 0.0 or odd.sway > 0.0: RenderingServer.global_shader_parameter_set("g_wind", lerpf(maxf(float(game.time.weather(world.clock).wind), odd.sway), 0.0, hush))
func think(dt: float) -> void: if world == game.world: places.think(dt); night.think(dt); odd.think(dt)
func part_(d: int, p: String) -> void: if game and world == game.world: places.part(d, p); night.part(d, p); odd.part(d, p)
func did(who: String, verb: String, t: Object) -> bool: return places.did(who, verb, t)
func heard(who: String, a: Array) -> bool: return places.heard(who, a) if world == game.world else false
func may(_who: String, _verb: String, _t: Object) -> String: return ""
func glimpse(_t: Object) -> String: return ""
func seen(what: String, args: Array) -> void: if world == game.world: if not places.seen(what, args): night.seen(what, args)
func lights() -> Array: return places.lights() + night.lights() if game and world == game.world else []
func took_over() -> void: rng.randomize()
func warm(p: Node) -> Array:                                    # my one shader, drawn once under the cover
	var n: MultiMeshInstance3D = p.put(grid(), M.one(Transform3D(Basis().scaled(Vector3.ONE * 0.01), Vector3.ZERO), Color.WHITE, Color(2, 1, 0, 0)), "spark"); n.material_override = veil(); return [n]

# ------------------------------------------------------------------ drawing
func veil() -> ShaderMaterial:
	if _veil == null: _veil = ShaderMaterial.new(); _veil.shader = load("res://mystery/veil.gdshader"); _veil.render_priority = 8
	return _veil
## n copies under a name; the buffer may change every frame, [] = nothing to see
func put(name_: String, mesh: String, buf: PackedFloat32Array, mat := "thing", casts := true) -> void:
	if game.people.pic == null: return                             # a test without a window
	var n: Variant = _nodes.get(name_)
	if buf.is_empty(): if n and n.visible: pic.show_(n, false)
	if buf.is_empty(): return
	if n == null:
		var m: Mesh = grid() if mesh == "grid" else grid(44) if mesh == "wide" else ball() if mesh == "ball" else pic.quad() if mesh == "quad" else M.get_(mesh if mesh.contains("/") else "mystery/mesh/" + mesh); var solid := mesh not in ["grid", "wide", "ball", "quad"]
		n = pic.put(m, buf, mat if mat != "veil" else "spark", casts and mat == "thing", M.get_(mesh if mesh.contains("/") else "mystery/mesh/" + mesh, 1) if solid and casts else null); _nodes[name_] = n; if mat == "veil": n.material_override = veil()
		_was[name_] = buf; return
	if not n.visible: pic.show_(n, true)
	if _was.get(name_) != buf: _was[name_] = buf; pic.set_buf(n, buf)
static var _ball: ArrayMesh
static func ball() -> Mesh:
	if _ball: return _ball
	var s := SphereMesh.new(); s.radius = 1.0; s.height = 2.0; s.radial_segments = 28; s.rings = 14; var a := s.get_mesh_arrays(); var n: int = a[Mesh.ARRAY_VERTEX].size(); var c := PackedColorArray(); c.resize(n); c.fill(Color.WHITE)
	var r := []; r.resize(Mesh.ARRAY_MAX); for k: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_INDEX]: r[k] = a[k]
	r[Mesh.ARRAY_TEX_UV2] = a[Mesh.ARRAY_TEX_UV]; r[Mesh.ARRAY_COLOR] = c; _ball = ArrayMesh.new(); _ball.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, r); return _ball
static var _grids := {}
static func grid(k := 12) -> ArrayMesh:                         # a flat square of k x k, one metre: it bends with the land
	if _grids.has(k): return _grids[k]
	var v := PackedVector3Array(); var n := PackedVector3Array(); var uv := PackedVector2Array(); var c := PackedColorArray(); var ix := PackedInt32Array()
	for z in k + 1: for x in k + 1: v.append(Vector3(float(x) / k - 0.5, 0, float(z) / k - 0.5)); n.append(Vector3.UP); uv.append(Vector2.ONE); c.append(Color.WHITE)
	for z in k: for x in k: var i := z * (k + 1) + x; ix.append_array([i, i + 1, i + k + 2, i, i + k + 2, i + k + 1])
	var r := []; r.resize(Mesh.ARRAY_MAX); r[Mesh.ARRAY_VERTEX] = v; r[Mesh.ARRAY_NORMAL] = n; r[Mesh.ARRAY_TEX_UV] = uv; r[Mesh.ARRAY_TEX_UV2] = uv; r[Mesh.ARRAY_COLOR] = c; r[Mesh.ARRAY_INDEX] = ix
	var g := ArrayMesh.new(); g.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, r); _grids[k] = g; return g
static func at(p: Vector3, size := 1.0, turn := 0.0) -> Transform3D: return Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * size), p)
static func flat(p: Vector3, size: float, c: Color, strong: float, n := 0.0, mode := 3.0, turn := 0.0) -> PackedFloat32Array: return M.one(at(p, size, turn), c, Color(mode, strong, n, 0))
static func halo(p: Vector3, size: float, c: Color, strong: float, n := 0.0) -> PackedFloat32Array: return M.one(at(p, size), c, Color(1, n, strong, 0))
