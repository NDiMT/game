extends Node
## A row of one creature under the game's own light: tools/shot.sh creatures/bake/stage.tscn 1266x585 kind=skulk hour=12 pitch=25 far=7 turns=0,40,90,180 act=wind secs=0,.2,.4 out=/x.png      without acts: as sculpted
const Body := preload("res://creatures/body.gd")
const M := preload("res://core/mesh.gd")
var args := {}
var pic: Node
var body: RefCounted = Body.new()
var moves: RefCounted
var n := 0
class Country extends Node:
	func height_at(_x: float, _z: float) -> float: return 0.0
func _ready() -> void:
	for a: String in OS.get_cmdline_user_args(): args[a.get_slice("=", 0)] = a.get_slice("=", 1)
	pic = load("res://picture/picture.gd").new(); add_child(pic); pic.setup({"shot": 1, "tier": args.get("tier", "high")}); body.setup(pic)
	var land := Image.create_empty(4, 4, false, Image.FORMAT_RGBAF); land.fill(Color(0, 0, 0, 1)); var soil := Image.create_empty(4, 4, false, Image.FORMAT_RGBA8); soil.fill(Color(1, 0, 0, 0)); pic.maps(ImageTexture.create_from_image(land), ImageTexture.create_from_image(soil))
	pic.put(M.of("floor", [["disc", Vector3(0, -0.5, 0), Vector3.ZERO, Vector3(60, 0.5, 60), args.get("ground", "a8b050"), {"through": 0.0, "dark": 0.0, "polish": 0.1}]]), M.one(Transform3D()), "thing")
	if args.has("fire"): pic.put(M.get_("country/mesh/flame"), M.one(Transform3D(Basis(), Vector3(0, 0.1, 2.6))), "thing")
func _process(dt: float) -> void:
	n += 1; pic.tick(dt); var data := preload("res://core/data.gd"); var t := preload("res://core/clock.gd").new(); t.setup(data.read("day"), 5); pic.day(t.at_hour(481.0, float(args.get("hour", "12"))), t)
	pic.see(Vector3(0, float(args.get("up", "0.6")), 0), 0.0, deg_to_rad(float(args.get("pitch", "24"))), float(args.get("far", "7")), 38.0)
	pic.fires([[Vector3(0, 0.9, 2.6), 9.0]] if args.has("fire") else [], [])
	var k: String = args.get("kind", "hopkin"); var turns: PackedStringArray = str(args.get("turns", "-35,-110,180,0")).split(","); var secs: PackedStringArray = str(args.get("secs", "")).split(",", false); body.begin(); var many := maxi(turns.size(), secs.size()); var gap := float(args.get("gap", "1.6"))
	for i in many:
		var x := Transform3D(Basis(Vector3.UP, deg_to_rad(float(turns[i % turns.size()]))), Vector3((i - (many - 1) * 0.5) * gap, 0, 0)); var g: Array[Transform3D] = []; var c := [Color.WHITE, 0.0, float(args.get("glow", "0")), 0.0]
		if args.has("act") or args.has("speed"):
			if moves == null: moves = load("res://creatures/moves.gd").new()
			var b: Object = load("res://creatures/creatures.gd").Beast.new(); b.kind = k; b.id = 3; b.act = args.get("act", ""); b.tell = int(args.get("tell", "0")); b.speed = float(args.get("speed", "0")); b.busy = int(args.get("busy", "0")); var s := float(secs[i % secs.size()]) if secs else 0.3; var f := 1.0 / 30.0; var at := -1.0      # a second of quiet before, so that springs are at rest
			b.act = args.get("before", ""); b.t = 1.0
			while at < s:
				if at < 0.0 and at + f >= 0.0: b.act = args.get("act", ""); b.t = 0.0
				at += f; b.t += f; moves.pose(b, f)
			x = Transform3D(x.basis, x.origin) * moves.off; g = moves.g.duplicate(); c = [Color.WHITE, 0.0, moves.glow, 0.0]
		else: for j in body.rig(k).n: g.append(Transform3D())
		body.add(k, x, c[0], c[1], c[2], c[3], g)
	body.done()
	if n == 8: await RenderingServer.frame_post_draw; pic.picture().save_png(args.get("out", "/tmp/stage.png")); print("SHOT ", args.get("out", "")); get_tree().quit()
