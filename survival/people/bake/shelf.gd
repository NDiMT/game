extends Node
## tools/shot.sh people/bake/shelf.tscn 1500x1100 out=/x.png      everything of people/gear side by side
const P := preload("res://picture/picture.gd")
const M := preload("res://core/mesh.gd")
const Gear := preload("res://people/gear.gd")
func _ready() -> void:
	var out := "/tmp/shelf.png"; var far := 9.4; var only := ""
	for s: String in OS.get_cmdline_user_args():
		if s.begins_with("out="): out = s.substr(4)
		if s.begins_with("far="): far = float(s.substr(4))
		if s.begins_with("only="): only = s.substr(5)
	var data: RefCounted = load("res://core/data.gd").new(); var pic := P.new(); add_child(pic); pic.setup({"tier": "high"})
	var gi := Image.create_empty(4, 4, false, Image.FORMAT_RF); gi.fill(Color(0, 0, 0)); var so := Image.create_empty(4, 4, false, Image.FORMAT_RGBA8); so.fill(Color(1, 0, 0, 0)); pic.maps(ImageTexture.create_from_image(gi), ImageTexture.create_from_image(so))
	var clock: RefCounted = load("res://core/clock.gd").new(); clock.setup(data.day, 5)
	pic.put(M.of("st_ground", [["disc", Vector3(0, -3.0, 0), Vector3.ZERO, Vector3(60, 0.1, 60), "a9a24e", {"polish": 0.1, "dark": 0.0}]]), M.one(Transform3D()), "thing")
	var l := ["axe", "pick", "spade", "torch", "torch_lit", "boarding_axe", "maul", "clapper", "spear", "boathook", "toasting_fork", "knife", "fish_knife", "hatpin", "sling", "soup_tin", "lid", "saucer", "hand_lamp", "hide_gloves", "thatch_hat", "slate_cap", "landlord_hat", "good_hat", "straw_slippers", "hide_boots", "slate_clogs", "left_shoes", "basket", "pack", "trunk", "jerkin", "thatch_coat", "slate_vest"]; if only != "": l = Array(only.split(","))
	var w := 10 if only == "" else 4; var i := 0
	for k: String in l:
		var big: float = {"spear": .62, "boathook": .58, "toasting_fork": .75, "knife": 2.2, "fish_knife": 2.2, "hatpin": 1.8, "sling": 1.6, "hand_lamp": 1.7, "soup_tin": 1.9}.get(k, 1.25); if k in ["straw_slippers", "hide_boots", "slate_clogs", "left_shoes", "hide_gloves"]: big = 1.9
		var q: Dictionary = Gear.item(k); pic.put(q.mesh, M.one(Transform3D(Basis(Vector3.UP, 0.45 if l.find(k) > 14 else 0.0).scaled(Vector3.ONE * big), Vector3((i % w - (w - 1) * 0.5) * 1.25, 1.9 - (i / w) * 1.40, 0))), "thing"); i += 1
	pic.day(clock.at_hour(clock.at(2, "dawn"), 11.0), clock); pic.fires([], []); pic.see(Vector3(0, 0.55, 0), 0.0, 0.18, far, 36.0); pic.tick(0.016)
	for j in 4: await RenderingServer.frame_post_draw
	pic.picture().save_png(out); get_tree().quit()
