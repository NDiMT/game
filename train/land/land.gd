extends Node
## The land that flies past.   setup(game) prepare() tick(dt)   tunnel 0..1 how dark it is   bend the curve   lamps [[place, reach, colour], ..] what shines beside the line (fx.gd hands them to the picture)
##   fields.gd  what grows and stands beside the line        place.gd  tunnel, bridge, beam, curve        gulp.gd  the Gulp and its storm        depot.gd  depot, platform, shop, shed, strangers        meshes: make/*.py
## Everything beyond z -7.5 rolls down to a horizon (g_roll). Ground lies at y -.22. What belongs to one place of the line is drawn at x = its metre - game.dist.
const Mesh_ := preload("res://core/mesh.gd")
var game: Node
var pic: Node
var tunnel := 0.0
var bend := 0.0
var lamps: Array = []
var fields := preload("res://land/fields.gd").new()
var place := preload("res://land/place.gd").new()
var gulp := preload("res://land/gulp.gd").new()
var depot := preload("res://land/depot.gd").new()
var _day := 0.0
var _hour := 19.0
var _home := -1.0e9
var _flashed := false
func setup(g: Node) -> void: game = g; pic = g.pic; for q: RefCounted in [fields, place, gulp, depot]: q.setup(g)
func prepare() -> bool:
	if pic == null: return true
	for q: RefCounted in [fields, place, gulp, depot]: q.begin()
	_home = game.S.plat; fields.home(_home); fields.fill(); return true
func tick(dt: float) -> void:
	var S: RefCounted = game.S; var k := ""; var x := 99.0; var e := 99.0; if S.feat: k = game.data.id("features", S.feat[0]); x = S.feat[1] - game.dist; e = S.feat[2] - game.dist
	var inside := k == "tunnel" and x < 4.0 and e > -3.0; tunnel = move_toward(tunnel, 1.0 if inside else 0.0, dt * 2.5); if pic == null: return
	if S.phase == "home" and S.plat != _home: _home = S.plat; place.clear(); fields.home(_home); fields.fill(); _hour = 19.0      # only ever while the Gulp is shut over us, or when a game begins
	var b := 0.0; if k == "curve": var q := clampf((game.dist + 2.0 - S.feat[1] + 10.0) / (S.feat[2] - S.feat[1] + 20.0), 0.0, 1.0); b = -S.feat[3] * 0.0085 * sin(q * PI)
	bend = lerpf(bend, b, 1.0 - exp(-dt * 4.0)); fields.tick(); lamps = place.tick(dt); gulp.tick(dt)
	pic.land({"dist": game.dist, "speed": game.speed, "bend": bend, "cut": place.cut, "wind": clampf(game.speed / 16.0, 0.1, 1.0)}); _light(dt, S); _sails(); lamps.append_array(depot.tick(dt)); _wind()
func _light(dt: float, S: RefCounted) -> void:                   # the hours of the region: gold at first, evening for her, night only in the belly of the Gulp. From the depot one drives through a quick night into the morning
	var c := 0.0; if S.run: c = float(game.host.column())
	var to := 15.2 + c * 0.40; var wet := 0.0; var f: String = game.data.id("fights", S.fight[0]) if S.fight else ""
	if S.phase == "home" or S.phase == "over" or game.state != "play": to = 19.0
	elif S.phase == "fight" and f == "in_the_gulp": to = 20.9; wet = 1.0
	elif S.phase == "fight" and f == "aunt_thresher": to = 19.4; wet = 0.0
	elif S.phase == "fight" and c >= 5.0 and absi(hash([S.run[0], S.run[1]])) % 4 == 0: wet = 0.45      # a shower now and then in the later fights
	gulp.storm = move_toward(gulp.storm, wet, dt * 0.35); _hour = lerpf(_hour, to, 1.0 - exp(-dt * 0.9)); _day -= dt; var z: float = gulp.beat()
	if _day >= 0.0 and not _flashed and z <= 0.0: return
	_day = 0.05; if _flashed: pic._said = Vector3.INF
	pic.day(_hour, gulp.storm * 0.55, tunnel * 0.8); _flashed = z > 0.0
	if z > 0.0: pic.G("g_lit", Vector3(0.50, 0.67, 0.99).lerp(Vector3(1.15, 1.12, 1.18), z)); pic.G("g_shd", Vector3(0.27, 0.32, 0.66).lerp(Vector3(0.30, 0.26, 0.62), z))
func _sails() -> void:
	var t: float = pic.t * 0.9
	for q: Array in fields.mills():
		var x: float = q[0] - game.dist; if absf(x) < 48.0: pic.draw(Mesh_.get_("land/mesh/sails"), Transform3D(Basis(Vector3.BACK, -t + q[0]).scaled(Vector3.ONE * q[3]), Vector3(x, q[1] + 5.5 * q[3], q[2] + 1.72 * q[3])), Color.WHITE, Color(0, 0, 0, 0), false)
static func rnd(i: float) -> float: return fposmod(sin(i * 127.1 + 11.7) * 43758.5453, 1.0)
func _wind() -> void:                                            # long dry dabs over the field, nothing over the faces
	var k := clampf(game.speed / 14.0, 0.0, 1.3); if k < 0.15 or tunnel > 0.5: return
	var t: float = game.dist / 14.0; var c := Color("#fff2cf").lerp(Color("#bfe6f2"), pic.night); var air: bool = place.cut.z < 0.0 and place.cut.x < game.dist + 14.0 and place.cut.y > game.dist - 14.0
	for i in 9: var a := fposmod(rnd(i) - t * (1.1 + 0.5 * rnd(i + 2)), 1.0); var far_ := i % 2 == 0; pic.dab(Vector3(-20 + 40 * a, 0.3 + (3.0 if far_ else 0.2) * rnd(i + 31), -4.5 - 4.0 * rnd(i + 17) if far_ else 7.0 + 2.2 * rnd(i + 17)), Vector3((3.0 + 3.0 * rnd(i + 5)) * k, 0, 0), 0.15, c, rnd(i), pic.WIND)
	if not air: for i in 8: var a := fposmod(rnd(i + 90) - t * 1.9, 1.0); pic.dab(Vector3(-18 + 36 * a, -0.12, 2.9 + 4.6 * rnd(i + 8)), Vector3((4.0 + 3.0 * rnd(i + 1)) * k, 0, 0), 0.17, Color([0xe6ee9cff, 0x7fa84aff][i % 2]).lerp(Color("#5f86a8"), pic.night), rnd(i), pic.WIND)
