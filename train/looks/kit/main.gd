extends Node3D
## PEN: one moment of the fight, alive. Settings behind "--": shot=file at=second cam=play|close|free night=1 ui=1 strip=file
const Kit := preload("res://kit.gd"); const Scene := preload("res://scene.gd")
var o := {}; var k; var s; var cam: Camera3D; var n := 0; var t := 0.0; var strip := []; var ui: Control; var pic: SubViewport
func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var q := a.split("="); o[q[0]] = q[1] if q.size() > 1 else "1"
	# the 3D picture has a glass of its own: colours pass through as painted, and its size can shrink on a weak phone
	pic = SubViewport.new(); pic.msaa_3d = Viewport.MSAA_4X; pic.size = get_window().size; pic.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(pic); var tr := TextureRect.new(); tr.texture = pic.get_texture(); tr.set_anchors_preset(Control.PRESET_FULL_RECT); tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; var c0 := CanvasLayer.new(); c0.layer = -1; add_child(c0); c0.add_child(tr)
	get_viewport().disable_3d = true; var world := Node3D.new(); pic.add_child(world)
	cam = Camera3D.new(); cam.cull_mask = 1; world.add_child(cam); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0); cam.environment = e
	k = Kit.new(world); s = Scene.new(); s.build(k, self, o.has("night")); view(o.get("cam", "play"))
	if o.has("ui"): var l := CanvasLayer.new(); add_child(l); ui = preload("res://thumbs.gd").new(); l.add_child(ui)
	t = float(o.get("at", "1.1")); s.pose(t); print("TRI ", k.count(), " CAST ", k.cast_tris, " NODES ", k.nodes)
func view(w: String) -> void:
	cam.fov = 35.0; cam.near = 1.0; cam.far = 400.0
	match w:
		"close": look(Vector3(-2.9, 1.75, 1.3), 30.0, 0.0, 9.0)
		"move": look(Vector3(-1.6, 1.2, 2.2), 37.0, 0.0, 15.0)
		"free": look(Vector3(float(o.get("x", "0")), float(o.get("y", "1.5")), float(o.get("z", "0"))), float(o.get("pitch", "20")), float(o.get("yaw", "0")), float(o.get("far", "9")))
		_: look(Vector3(-2.2, 1.2, 1.5), 37.0, 0.0, 19.0)
func look(p: Vector3, pitch: float, yaw: float, far: float) -> void:
	var b := Basis.from_euler(Vector3(deg_to_rad(-pitch), deg_to_rad(yaw), 0)); cam.transform = Transform3D(b, p + b.z * far)
func _process(dt: float) -> void:
	n += 1
	if o.has("strip"):
		var i := (n - 1) / 3; var ts := [0.90, 1.02, 1.10, 1.25, 1.42, 1.60]
		if i < ts.size(): s.pose(ts[i])
		if n % 3 == 0:
			strip.append(get_viewport().get_texture().get_image())
			if strip.size() == 6:
				var w: int = strip[0].get_width(); var h: int = strip[0].get_height(); var im := Image.create_empty(w * 3 + 24, h * 2 + 12, false, Image.FORMAT_RGB8); im.fill(Color("1d0f2b"))
				for j in 6: strip[j].convert(Image.FORMAT_RGB8); im.blit_rect(strip[j], Rect2i(0, 0, w, h), Vector2i((j % 3) * (w + 12), (j / 3) * (h + 12)))
				im.save_png(o.strip); get_tree().quit()
		return
	if o.has("shot"):
		if n == 4:
			if o.has("cost"):
				var u := Time.get_ticks_usec(); var l := []
				for i in 300: var v := Time.get_ticks_usec(); s.pose(i * .01); l.append(Time.get_ticks_usec() - v)
				u = Time.get_ticks_usec() - u; print("POSE us mean ", u / 300, " first ", l[0]); l.sort(); print("half ", l[150], " 95% ", l[285], " top ", l.slice(294))
			print("DRAWS ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " PRIMS ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
			get_viewport().get_texture().get_image().save_png(o.shot); get_tree().quit()
		return
	t += dt; s.pose(.3 + fposmod(t - .3, 2.4))
