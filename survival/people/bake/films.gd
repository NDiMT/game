extends Node
## tools/shot.sh people/bake/films.tscn WxH out=/x.png who=odile,tuva act=chop secs=0.6 n=8 [cell=210x260 far=5 pitch=12 turn=25 hour=12 item=axe off=lid wear=pack:pack,head:good_hat speed=0 mood= deep= dead=1 lies=1 from=0 to=1 fire=1 zoom=1 look= bind=1]
## One row a person, n pictures from `from` to `to` of the act. game=1: the camera of the game (17 m, 50 degrees).
const P := preload("res://picture/picture.gd")
const M := preload("res://core/mesh.gd")
var a := {}
var pic: Node
var people: Node
class Flat extends Node:
	var world: Object = null
	func height_at(_x: float, _z: float) -> float: return 0.0
func g(k: String, d: Variant) -> Variant: return a.get(k, d)
func _ready() -> void:
	for s: String in OS.get_cmdline_user_args(): a[s.get_slice("=", 0)] = s.substr(s.find("=") + 1) if s.contains("=") else "1"
	for k: String in ["new", "shot"]: a.erase(k)
	var data: RefCounted = load("res://core/data.gd").new(); pic = P.new(); add_child(pic); pic.setup({"tier": "high"}); var land := Flat.new(); add_child(land)
	var gi := Image.create_empty(4, 4, false, Image.FORMAT_RF); gi.fill(Color(0, 0, 0)); var so := Image.create_empty(4, 4, false, Image.FORMAT_RGBA8); so.fill(Color(1, 0, 0, 0)); pic.maps(ImageTexture.create_from_image(gi), ImageTexture.create_from_image(so))
	var clock: RefCounted = load("res://core/clock.gd").new(); clock.setup(data.day, 5); var c: float = clock.at_hour(clock.at(2, "dawn"), float(g("hour", "11")))
	people = load("res://people/people.gd").new(); add_child(people); people.setup(data, pic, land)
	var whos := str(g("who", "odile")).split(","); if whos[0] == "all": whos = PackedStringArray(people.bodies())
	var ground := M.of("st_ground", [["disc", Vector3(0, -0.05, 0), Vector3.ZERO, Vector3(60, 0.1, 60), str(g("land", "a9a24e")), {"through": 0.1, "polish": 0.1, "dark": 0.0}]]); pic.put(ground, M.one(Transform3D()), "thing")
	var fires := []; if a.has("fire"): fires = [[Vector3(0.0, 0.5, 1.5), 7.0]]; pic.put(load("res://country/looks.gd").layers("campfire")[0].mesh, M.one(Transform3D(Basis(), Vector3(0, 0, 1.5))), "thing"); pic.put(load("res://country/looks.gd").layers("campfire")[1].mesh, M.one(Transform3D(Basis(), Vector3(0, 0.1, 1.5))), "thing")
	var n := int(g("n", "8")); var cell := Vector2i(int(str(g("cell", "210x260")).get_slice("x", 0)), int(str(g("cell", "210x260")).get_slice("x", 1))); var sheet := Image.create_empty(cell.x * n, cell.y * whos.size(), false, Image.FORMAT_RGB8)
	get_window().size = cell; await get_tree().process_frame; pic.warm_begin()
	var act: String = g("act", ""); var secs := float(g("secs", "0.7")); var from := float(g("from", "0")); var to := float(g("to", "1")); var dt := 1.0 / 60.0; var speed := float(g("speed", "0")); var game := a.has("game"); var ms := 0.0; var many := 0
	for r in whos.size():
		var f: RefCounted = people.make(whos[r]); f.p = Vector3(0, 0, 0); f.hold(str(g("item", ""))); var on := {"off": str(g("off", "")), "head": "", "body": "", "hands": "", "feet": "", "pack": ""}; for q: String in str(g("wear", "")).split(",", false): on[q.get_slice(":", 0)] = q.get_slice(":", 1)
		f.wear(on); f.mood(str(g("mood", ""))); f.deep = float(g("deep", "0")); f.burden(str(g("load", "light"))); if a.has("fire") and not a.has("cold"): f.warm_at = Vector3(0, 0, 1.5)
		var yaw := deg_to_rad(float(g("turn", "25"))); var t := 0.0; var pre := 1.2; f.yaw = 0.0
		if a.has("fid"): f._fid_wait = 99.0
		for i in n:
			var goal := pre + (from + (to - from) * i / maxf(1, n - 1)) * secs
			while t < goal + 0.0001:
				if t < pre and t + dt >= pre:
					if a.has("fid") and a.fid != "-": f._fid = str(whos[r]) + str(a.fid); f._fid_t = 0.0
					if a.has("dead"): f.ghost(true)
					if a.has("lies"): f.lie(true)
					if a.has("say"): f.say(9.0)
					for q: String in act.split("+", false): if q != act.split("+")[-1]: f.act(q, 1.0); for z in 20: f.tick(dt); f.pose(dt)
					if act != "": f.act(act.split("+")[-1], secs, Vector3(0, 0, float(g("at", "1.0"))) if a.has("at") else null)
				if speed != 0.0: f.speed = absf(speed); f.p += Basis(Vector3.UP, deg_to_rad(float(g("way", "0")))) * Vector3(0, 0, speed * dt)
				var u := Time.get_ticks_usec(); people._slow = 9.0; people.tick(dt); ms += Time.get_ticks_usec() - u; many += 1; t += dt
			pic.t = t; pic.day(c, clock); pic.fires(fires, [])
			var mid: Vector3 = f.p + Vector3(float(g("mx", "0")), float(g("mid", "0.95")), 0); if game: pic.see(mid, yaw, deg_to_rad(50), 17.0 / float(g("zoom", "1")))
			else: pic.see(mid, yaw, deg_to_rad(float(g("pitch", "12"))), float(g("far", "5.2")), 26.0)
			pic.tick(dt); people.tick(0.0001); await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; var im: Image = pic.picture(); im.convert(Image.FORMAT_RGB8); if im.get_size() != cell: im.resize(cell.x, cell.y)
			sheet.blit_rect(im, Rect2i(Vector2i.ZERO, cell), Vector2i(i * cell.x, r * cell.y))
		people.drop(f)
	sheet.save_png(str(g("out", "/tmp/film.png"))); print("FILM ", a.get("out"), " ms a figure ", snappedf(ms / maxf(1, many) / 1000.0, 0.001)); get_tree().quit()
