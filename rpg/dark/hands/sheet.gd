extends Node
## Many weapons on one sheet:   SIZE=1200x900 TIME=100 dark/hands/sheet.sh out=/x.png ids="w:axe:-:1:4,w:axe:fire:3:5,..." cols=6 cell=200x260 [turn=60] [far=1] [all=1 24 families in three cuts] [grid=axe,icon 5 x 5 rarity by element] [icons=fam,fam only those, each in five elements, one row a family, on a flat ground: for dark/ui/bake/weapons.sh]
const Look := preload("res://dark/look.gd"); const Light := preload("res://dark/light.gd"); const Arm := preload("res://dark/hands/arm.gd")
const FAMS := ["sword", "mace", "spear", "flail", "axe", "greatsword", "bow", "crossbow", "knives", "longbow", "repeater", "chakram", "wand", "staff", "tome", "skulls", "orb", "lantern", "censer", "bell", "candlestick", "beads", "mace2", "icon"]
## what of it is shown: [middle, height, turn, tilt]
const VIEW := {"sword": [Vector3(0, 0.38, 0), 1.30, 78, 0], "mace": [Vector3(0, 0.20, 0), 1.0, 40, 0], "spear": [Vector3(0, 0.75, 0), 1.65, 78, 0], "flail": [Vector3(0, -0.02, -0.10), 1.0, 78, 0], "axe": [Vector3(0, 0.20, -0.03), 1.08, 78, 0], "greatsword": [Vector3(0, 0.54, 0), 1.95, 78, 0], "bow": [Vector3(0, 0, -0.05), 1.15, 70, 0], "longbow": [Vector3(0, 0, -0.05), 1.7, 70, 0], "crossbow": [Vector3(0, 0.01, -0.24), 0.86, 215, 32], "repeater": [Vector3(0, 0.06, -0.06), 0.60, 235, 22], "knives": [Vector3(0, 0.08, 0), 0.42, 70, 0], "chakram": [Vector3(0, 0, -0.10), 0.62, 62, 0],
	"wand": [Vector3(0, 0.15, 0), 0.68, 30, 0], "staff": [Vector3(0, 0.42, 0), 1.25, 60, 0], "tome": [Vector3(0, 0.05, -0.05), 0.52, 160, 48], "skulls": [Vector3(0, 0.02, 0), 0.62, 180, 0], "orb": [Vector3(0, 0, 0), 0.34, 25, 14], "lantern": [Vector3(0, 0.09, -0.06), 0.80, 50, 0], "censer": [Vector3(0, 0.0, -0.06), 0.72, 50, 0], "bell": [Vector3(0, 0.09, 0), 0.52, 20, 0], "candlestick": [Vector3(0, 0.30, 0), 1.42, 75, 0], "beads": [Vector3(0, -0.20, -0.02), 0.62, 60, 0], "mace2": [Vector3(0, 0.22, 0), 1.12, 70, 0], "icon": [Vector3(0, 0.17, 0), 0.92, 20, 0]}
const LEAN := {"axe": 38, "greatsword": 45, "mace2": 42, "icon": 12, "chakram": 0, "lantern": -8, "repeater": 0, "orb": 0}
var args := {}
static func pick(f: String, e: String, rare: int, cut: int, metal: int) -> String:      # a seed that looks like that
	for i in 400: var id := "w:%s:%s:%d:%d" % [f, e, rare, 3 + i]; var l: Dictionary = load("res://game/gear.gd").look(id); if l.cut == cut and l.metal == metal and l.cord != 1: return id
	return "w:%s:%s:%d:3" % [f, e, rare]
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): var i := a.find("="); if i > 0: args[a.left(i)] = a.substr(i + 1)
	seed(5); var look: CanvasLayer = Look.new(); look.cold = true; add_child(look); look.gain = 1.2; for k in ["fog", "mist", "dense"]: look.air.set_shader_parameter(k, 0.0)
	look.set_process(false); look.out.set_shader_parameter("gain", look.gain); var light: Node = Light.new(); look.world.add_child(light); light.moon_at = Vector3(0, 1, 0); light.moon_wide = 6.0; light.moon_dir = Vector3(0.42, -0.62, 0.66).normalized(); light.every = 1
	light.lamp(Vector3(-2.0, 2.4, 2.4), Color(1.0, 0.62, 0.32), 9.0, 11.0, false, 0.0, false); light.lamp(Vector3(2.4, 2.4, -1.2), Color(0.42, 0.60, 1.0), 9.0, 9.0, false, 0.0, false); light.lamp(Vector3(1.8, 0.4, 2.6), Color(0.60, 0.64, 0.8), 3.0, 9.0, false, 0.0, false)
	var ids := []; var cols := int(args.get("cols", "6"))
	if args.has("all"): cols = 12; for f: String in (FAMS if args.all == "1" else str(args.all).split(",")): for c in 3: ids.append("w:%s:-:%s:%d" % [f, args.get("rare", "1"), int(args.get("seed", "0")) * 3 + c + 3 * (FAMS.find(f) + 1)])
	elif args.has("grid"): cols = 5; for f in str(args.grid).split(","): for r in 5: for e in ["-", "fire", "frost", "spark", "rot"]: ids.append("w:%s:%s:%d:%d" % [f, e, r, int(args.get("seed", "7"))])
	elif args.has("icons"): cols = 5; load("res://dark/hands/glow.gd").still = true; for f in str(args.icons).split(","): for e in ["-", "fire", "frost", "spark", "rot"]: ids.append(pick(f, e, 2, {"repeater": 1, "orb": 2, "lantern": 0, "icon": 0, "mace2": 0, "chakram": 0}.get(f, 0), 4 if f in ["icon", "mace2"] else 1))
	else: ids = Array(str(args.get("ids", "w:axe:-:1:3")).split(","))
	var size := Vector2i(int(str(args.get("cell", "150x220")).get_slice("x", 0)), int(str(args.get("cell", "150x220")).get_slice("x", 1))); var rows := ceili(ids.size() / float(cols)); var sheet := Image.create_empty(cols * size.x, rows * size.y, false, Image.FORMAT_RGB8)
	look.fov = 30.0; look.cam.fov = 30.0; look.cam.environment.background_color = Color(str(args.get("bg", "141a24"))); var most := 0
	for i in ids.size():
		var a: Node3D = Arm.new(); look.world.add_child(a); a.setup(ids[i], 0, not args.has("far")); if args.has("gauge"): a.flare = 1.0
		if a.fam == "skulls": a.wide = -0.145
		var v: Array = VIEW[a.fam]; var turn := deg_to_rad(float(args.get("turn", str(v[2])))); a.basis = Basis(Vector3.RIGHT, deg_to_rad(v[3])) * Basis(Vector3.UP, turn); a.position = Vector3(0, 1.0, 0) - a.basis * (v[0] as Vector3)
		if a.fam == "flail": a.basis = Basis(Vector3.BACK, deg_to_rad(-52)) * a.basis; a.position = Vector3(-0.13, 1.0, 0)
		if a.fam == "beads" or a.fam == "censer": a.position.y = 1.0 - (v[0] as Vector3).y + 0.0
		if args.has("icons"): var z := Basis(Vector3.BACK, -deg_to_rad(LEAN.get(a.fam, 0))); a.basis = z * a.basis; a.position = Vector3(0, 1.0, 0) - a.basis * (v[0] as Vector3); look.out.set_shader_parameter("bloom", 0.0); a.open = 1.0
		for k in 50: a.pose(1.0 / 60.0)
		look.cam.position = Vector3(0, 1.0, float(v[1]) * 0.5 / tan(deg_to_rad(15.0))); look.cam.look_at(Vector3(0, 1.0, 0)); a.pose(1.0 / 60.0)
		for q in 3: light.tick(0.0, look.cam.position); await get_tree().process_frame; await RenderingServer.frame_post_draw
		var im: Image = look.picture(); im.convert(Image.FORMAT_RGB8); var h := im.get_height(); var w := mini(im.get_width(), h * size.x / size.y); var c := im.get_region(Rect2i((im.get_width() - w) / 2, 0, w, h)); c.resize(size.x, size.y, Image.INTERPOLATE_LANCZOS); sheet.blit_rect(c, Rect2i(Vector2i.ZERO, size), Vector2i(i % cols * size.x, i / cols * size.y)); most = maxi(most, int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))); a.free()
	sheet.save_png(str(args.get("out", "/tmp/x.png"))); print("SHEET ", ids.size(), " most triangles ", most); get_tree().quit()
