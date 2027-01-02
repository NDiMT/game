extends Node
## Paints the faces on the signs over the doors, once, from the real models: art/signs.png.bin, a strip of 72 x 46 pictures (red = brightness, alpha = there), in the order of art/signs.gd FACES.
## tools/art/portraits.sh [look=<png>]
const Look := preload("res://core/look.gd")
const Room := preload("res://world/room.gd")
const View := preload("res://world/view.gd")
const Signs := preload("res://art/signs.gd")
const W := 72; const H := 46
#            how far, how high one looks, turn, state, k, how
const POSE := {"slime": [3.3, 0.62, 15, "idle", 0.5], "slimelet": [3.0, 0.72, 15, "idle", 0.5], "bats": [2.3, 0.42, 12, "idle", 0.12], "imp": [2.4, 0.68, 15, "idle", 0.5], "hound": [2.9, 0.76, 38, "idle", 0.6], "watcher": [3.4, 0.88, 18, "idle", 0.5], "boulder": [4.2, 0.72, 20, "idle", 0.5], "clerk": [3.6, 1.36, 15, "idle", 0.8], "it": [8.4, 1.85, 0, "wind", 0.8], "shrine": [4.1, 1.32, 0], "merchant": [2.5, 1.42, 38], "treasure": [2.6, 0.38, 25], "unknown": [2.0, 0.5, 0]}
func _ready() -> void:
	seed(3); var a := {}
	for s in OS.get_cmdline_user_args(): var k := s.split("=", true, 1); if k.size() == 2: a[k[0]] = k[1]
	var look := Look.new(); add_child(look); var plain := Shader.new(); plain.code = "shader_type canvas_item;uniform sampler2D src:filter_nearest;void fragment(){vec3 c=texelFetch(src,ivec2(FRAGCOORD.xy),0).rgb;COLOR=vec4(c.r,step(.004,c.b),0.,1.);}"; look._mat.shader = plain; var r := Room.make({"shape": "nave", "seed": 1, "kind": "fight", "step": 1}); var v := View.new(); look.world.add_child(v); v.setup(r); v.step(); v.activate(); v.visible = false; var base := Vector3(r.w * 0.75, 0, r.h * 0.75 + 1.5)
	var o := Image.create_empty(W * Signs.FACES.size(), H, false, Image.FORMAT_RGBA8)
	for i in Signs.FACES.size():
		var id: String = Signs.FACES[i]; var p: Array = POSE[id]; var n: Node3D
		match id:
			"shrine", "treasure": n = load("res://art/props.gd").make({"kind": "chest" if id == "treasure" else "shrine", "id": 3}); for m in n.find_children("*", "MeshInstance3D", true, false): m.material_override = load("res://art/mats.gd").flesh(99)
			"merchant": n = load("res://art/merchant.gd").new()
			"unknown": n = Node3D.new()
			_: n = load("res://art/visuals.gd").make(id, 3)
		if id == "treasure":
			n.act("open", 0.8); for j in 5: var c := MeshInstance3D.new(); c.mesh = load("res://core/files.gd").mesh("shots/pile"); c.material_override = load("res://art/mats.gd").flesh(98); n.add_child(c); c.position = [Vector3(-0.1, 0.36, 0.0), Vector3(0.14, 0.34, 0.05), Vector3(0.6, 0, 0.3), Vector3(-0.62, 0, 0.35), Vector3(0.25, 0, 0.62)][j]
		look.world.add_child(n); n.position = base + Vector3(0, 0, -float(p[0])); n.rotation.y = deg_to_rad(p[2]); look.cam.position = base + Vector3(0, float(p[1]) + 0.15, 0); look.cam.rotation = Vector3(-0.05, 0, 0)
		for f in 60:
			if p.size() > 3 and n.has_method("set_state"): n.set_state(p[3], p[4])
			v.light.tick(0.016, base); await get_tree().process_frame
		await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw
		var img: Image = look.picture(); var z := 2 if img.get_height() > 300 else 1; var cx := img.get_width() / 2; var cy := img.get_height() / 2
		var s := 1.55                                                 # four pixels of the picture make about one and a half here
		for y in H:
			for x in W:
				var sum := 0.0; var there := 0
				for k in 4:
					var q := Vector2i(int(cx + (x - W * 0.5 + (k % 2) * 0.5) * s * z), int(cy + (y - H * 0.5 + (k / 2) * 0.5) * s * z)); if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height(): continue
					var c := img.get_pixelv(q); if c.g > 0.5: there += 1; sum += c.r
				if there >= 2: o.set_pixel(i * W + x, y, Color(minf(1.0, pow(Color(sum / there, 0, 0).linear_to_srgb().r, 1.22) * 1.25), 0, 0, 1))
		n.queue_free(); await get_tree().process_frame
	var f := FileAccess.open("res://art/signs.png.bin", FileAccess.WRITE); var b := o.save_png_to_buffer(); f.store_buffer(b); f.close(); print("signs ", b.size(), " bytes"); if a.has("look"): o.resize(o.get_width() * 2, o.get_height() * 2, Image.INTERPOLATE_NEAREST); o.save_png(a.look)
	get_tree().quit()
