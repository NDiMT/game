extends Node3D
## Looks at models without the game:  tools/shot.sh train/tools/show.tscn 1266x585 see=train/mesh/gun,train/mesh/ammo_jam out=/x.png [cols=6 gap=1.6 far=9 pitch=38 turn=0 size=1 night=1 tier=high]
const Mesh_ := preload("res://core/mesh.gd")
const Fig := preload("res://picture/fig.gd")
var a := {}
var pic: Node
var n := 0
func _ready() -> void:
	for s: String in OS.get_cmdline_user_args(): a[s.get_slice("=", 0)] = s.substr(s.find("=") + 1)
	pic = load("res://picture/picture.gd").new(); add_child(pic); pic.setup({"tier": a.get("tier", "high")}); pic.day(22.0 if a.has("night") else 12.0); pic.land({"dist": 0.0}); pic.warm_begin()
func _process(dt: float) -> void:
	pic.tick(dt); pic.run(0.02); var l: PackedStringArray = a.see.split(","); var c := int(a.get("cols", mini(l.size(), 6))); var g := float(a.get("gap", "1.6")); var rows := ceili(float(l.size()) / c); var mid := Vector3((c - 1) * g * 0.5, float(a.get("up", "0.1")), (rows - 1) * g * 0.6)
	pic.see(mid, 0.0, deg_to_rad(float(a.get("pitch", "38"))), float(a.get("far", str(maxf(c * g * 1.35, rows * g * 2.0)))), 38.0); pic.draw(Mesh_.of("show_floor", [["box", Vector3(0, -0.56, 0), Vector3.ZERO, Vector3(90, 0.1, 90), "d9a566", {"ink": 0}]]), Transform3D(), Color.WHITE)
	for i in l.size():
		var p := Vector3((i % c) * g, 0, (i / c) * g * 1.2); var q := l[i].split("@"); var t := float(q[1]) if q.size() > 1 else float(a.get("turn", "0")); var f := Fig.new(0.0, 1.0, 1.0); pic.figure(Mesh_.get_(q[0]), f, Transform3D(Fig.R(0, t, 0) * float(a.get("size", "1")), p))
	pic.flush(); pic.warm(); n += 1
	if n == 12: await RenderingServer.frame_post_draw; pic.picture().save_png(a.get("out", "/tmp/show.png")); var s := ""; for k in l: s += "%s %d  " % [k.get_slice("@", 0).get_file(), Mesh_.get_(k.get_slice("@", 0)).get_meta("t")]
	if n == 13: print(pic.stats()); get_tree().quit()
