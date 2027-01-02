extends Node
## tools/shot.sh people/bake/faces.tscn 844x390 out=/x.png     the portraits and the figure of the character page, as the interface gets them
func _ready() -> void:
	var out := "/tmp/f.png"; var data: RefCounted = load("res://core/data.gd").new(); var pic: Node = load("res://picture/picture.gd").new(); add_child(pic); pic.setup({"tier": "high"})
	for s: String in OS.get_cmdline_user_args(): if s.begins_with("out="): out = s.substr(4)
	var land: Node = Node.new(); add_child(land); var people: Node = load("res://people/people.gd").new(); add_child(people); people.setup(data, pic, land); var c := CanvasLayer.new(); c.layer = 50; add_child(c); var bg := ColorRect.new(); bg.color = Color("3a2c50"); bg.size = Vector2(2000, 2000); c.add_child(bg); var l := []; var mat: ShaderMaterial = pic.icon()
	while not people.prepare(): pass
	var i := 0
	for w: String in people.bodies():
		var r := TextureRect.new(); r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.texture = people.portrait(w); r.material = mat; r.position = Vector2(8 + i * 100, 8); r.size = Vector2(96, 96); r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; c.add_child(r)
		var g: RefCounted = people.page(Vector2i(260, 360)); g.set_who(w, [{"off": "lid", "head": "", "body": "", "hands": "", "feet": "", "pack": "pack"}, {"off": "", "head": "", "body": "", "hands": "", "feet": "", "pack": ""}, {"off": "", "head": "slate_cap", "body": "slate_vest", "hands": "hide_gloves", "feet": "", "pack": ""}, {"off": "hand_lamp", "head": "good_hat", "body": "", "hands": "", "feet": "", "pack": ""}][i], ["axe", "spade", "maul", ""][i]); g.show(true); g.fig.yaw = 0.35; l.append(g)
		var q := TextureRect.new(); q.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; q.texture = g.tex; q.material = mat; q.position = Vector2(8 + i * 205, 108); q.size = Vector2(200, 277); q.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; c.add_child(q); i += 1
	for k in 60: people.tick(1.0 / 60.0); await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out); get_tree().quit()
