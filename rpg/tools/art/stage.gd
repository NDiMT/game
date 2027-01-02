extends Node
## Contact sheets of figures in the game's own camera, light and palette, many in one run. ART's looking glass.
## tools/art/stage.sh out=<png> set="hound:walk:0.4,hound:wind:0.9:30 ..." cell=100x110 cols=8 dist=3.4 zoom=3 theme=0 shape=nave at=15,1.55,17 eye=1.55 aim=0.8
##   a figure: kind : state : k (seconds or 0..1; "0.2-1.4" = passes through on the way there) : turn in degrees : weapon, how, mark<bits> or rule<name>
##   kinds: monsters of art/visuals.gd | hero-knight hero-ranger ... | hands-knight ... | prop-<thing> | arm-<family>:<element>:<grade>:<turn>[:draw] | sign-<kind>:<lead>:<pay> | fx-<kind>:shot or zone or flash:<seconds>:<turn>:<size> | tomb (a dead one: state die)
const Look := preload("res://core/look.gd")
const Room := preload("res://world/room.gd")
const View := preload("res://world/view.gd")
var a := {}
var look: CanvasLayer
var view: Node3D
var base := Vector3(15, 0, 17)
func num(k: String, d: float) -> float: return float(a.get(k, str(d)))

func _ready() -> void:
	seed(5)
	for s in OS.get_cmdline_user_args():
		var k := s.split("=", true, 1)
		if k.size() == 2: a[k[0]] = k[1]
	look = Look.new(); add_child(look); look.theme(int(num("theme", 0)))
	var r := Room.make({"shape": a.get("shape", "nave"), "seed": int(num("seed", 1)), "kind": "fight", "step": 1})
	for q in 3: await get_tree().process_frame
	view = View.new(); look.world.add_child(view); view.setup(r); view.step(); view.activate()
	if a.has("at"): var q: PackedStringArray = a.at.split(","); base = Vector3(float(q[0]), float(q[1]), float(q[2]))
	else: base = Vector3(r.w * 0.75, 0, r.h * 0.75 + 1.5)
	base.y = Room.height(r, base.x, base.z)
	for q in 4: await get_tree().process_frame
	var cell: PackedStringArray = a.get("cell", "100x110").split("x"); var cw := int(cell[0]); var ch := int(cell[1])
	var set_: PackedStringArray = a.get("set", "").replace(" ", ",").split(",", false); var cols := mini(int(num("cols", 8)), set_.size()); var rows := ceili(set_.size() / float(cols))
	var sheet := Image.create_empty(cols * (cw + 1), rows * (ch + 1), false, Image.FORMAT_RGBA8); sheet.fill(Color(0.4, 0.1, 0.3))
	for i in set_.size():
		var img: Image = await one(set_[i].split(":")); img.convert(Image.FORMAT_RGBA8)
		var y0 := (img.get_height() - ch) / 2; if a.has("low"): y0 = img.get_height() - ch
		sheet.blit_rect(img, Rect2i((img.get_width() - cw) / 2, y0, cw, ch), Vector2i((i % cols) * (cw + 1), (i / cols) * (ch + 1)))
	var z := int(num("zoom", 3)); sheet.resize(sheet.get_width() * z, sheet.get_height() * z, Image.INTERPOLATE_NEAREST)
	sheet.save_png(a.get("out", "/tmp/stage.png")); get_tree().quit()

func one(s: PackedStringArray) -> Image:
	var kind := s[0]; var state: String = s[1] if s.size() > 1 else "idle"; var ks: String = s[2] if s.size() > 2 else "0.5"
	var turn := deg_to_rad(float(s[3])) if s.size() > 3 and s[3] != "" else 0.0; var extra: String = s[4] if s.size() > 4 else ""
	var from := 0.0; var to := float(ks) if ks.is_valid_float() or ks.contains("-") else 0.5
	if ks.contains("-"): from = float(ks.get_slice("-", 0)); to = float(ks.get_slice("-", 1))
	var dist := num("dist", 3.4); var eye := base + Vector3(0, num("eye", 1.55), 0)
	look.cam.position = eye; look.cam.rotation = Vector3(0, 0, 0)
	var aim := base + Vector3(0, num("aim", 0.75), -dist); look.cam.rotation.x = atan2(aim.y - eye.y, dist)
	if a.has("level"): look.cam.rotation.x = 0.0
	var fx: Node = null; var warm_ := 0; var n: Node3D; var hands := kind.begins_with("hands-"); var hero := kind.begins_with("hero-")
	if hands:
		n = load("res://art/hands.gd").new(); look.cam.add_child(n); n.setup(kind.get_slice("-", 1))
		if extra != "": n.arm("w:" + extra.replace("_", ":")); warm_ += 40
	elif hero:
		n = load("res://art/hero.gd").new(); look.world.add_child(n); n.setup(int(num("seat", 1)), kind.get_slice("-", 1))
		if extra == "carry": n.carry(true); var sk: Node3D = load("res://art/skull.gd").new(); n.anchors.arm.add_child(sk); sk.setup(2)
		elif extra != "": n.arm("w:" + extra.replace("_", ":")); warm_ += 40
	elif kind == "skull": n = load("res://art/skull.gd").new(); look.world.add_child(n); n.setup(int(num("seat", 1)))
	elif kind.begins_with("prop-"): n = load("res://art/props.gd").make({"kind": kind.substr(5), "id": 3}); look.world.add_child(n)
	elif kind.begins_with("sign-"): n = load("res://art/signs.gd").make({"kind": kind.substr(5), "lead": state, "pay": "" if s.size() < 3 else ks, "risk": 1}, 3); look.world.add_child(n)
	elif kind.begins_with("fx-"): n = Node3D.new(); look.world.add_child(n)
	elif kind.begins_with("arm-"):                                    # arm-sword : element : grade : turn
		n = load("res://art/arm.gd").new(); look.world.add_child(n); n.setup(("shield:%s" % ks) if kind == "arm-shield" else "w:%s:%s:%s" % [kind.substr(4), state, ks], 25); n.loaded = extra != "empty"; n.draw = 1.0 if extra == "draw" else 0.0
	else:
		n = load("res://art/visuals.gd").make(kind, int(num("id", 3))); look.world.add_child(n)
		if extra.begins_with("mark"): fx = load("res://art/fx.gd").new(); look.world.add_child(fx); n.mark(int(extra.substr(4)))
		elif extra.begins_with("rule"): n.rule(extra.substr(4))
		elif extra != "": n.set("how", extra)
	if kind.begins_with("arm-"): n.position = base + Vector3(0, num("h", 0.9), -dist); n.rotation = Vector3(num("tilt", 0.0), turn, num("roll", -0.35))
	elif kind.begins_with("sign-"): n.position = base + Vector3(0, 1.6, -dist)
	elif not hands: n.position = base + Vector3(0, 0, -dist); n.rotation.y = turn
	var dt := 1.0 / 60.0; var warm := int(num("warm", 40)) + warm_; var span := maxf(to - from, 0.0)
	var frames := warm + (0 if span == 0.0 else ceili(span * num("len", 1.0) / dt)); var die := false
	if kind.begins_with("fx-"): fx = load("res://art/fx.gd").new(); look.world.add_child(fx); frames = maxi(1, int(to / dt)); warm = 0
	var f := -1
	RenderingServer.render_loop_enabled = false                       # only the last pictures are drawn
	while f < frames:
		f += 1
		var k := to if span == 0.0 else lerpf(from, to, clampf(float(f - warm) / maxf(1, frames - warm), 0, 1))
		if hands or hero:
			if f == warm and state not in ["idle", "walk"]: n.act(state)
			var sp := 4.5 if state == "walk" else 0.0
			if hands: n.move(sp, f * dt * 9.0, Vector2.ZERO, 0.0, dt)
			else: n.pose(sp, 0.0, 0.0, dt)
			if f >= warm + int(to / dt) and state not in ["idle", "walk"]: break
		elif kind.begins_with("fx-"):
			var S := load("res://art/spells.gd"); var what := kind.substr(3); var big := float(extra) if extra != "" else 1.6
			if f == 0:
				if state == "flash": S.burst(look.world, fx, view.light, what, n.position + Vector3.UP * num("h", 0.0), n.position + Vector3(num("tx", 0.0), 1.0, -num("tz", 0.0)), big)
				else: var o: Node3D = S.shot(what) if state == "shot" else S.zone(what, big); n.add_child(o); o.name = "o"
				if state == "shot": n.position += Vector3.UP * num("h", 1.2) + n.basis.z * to * num("v", 8.0)
			if state == "shot": n.position -= n.basis.z * num("v", 8.0) * dt
			if state == "zone": n.get_node("o").age(f * dt / num("life", 2.0))
		elif kind == "skull" and f != warm: pass
		elif kind == "skull": n.bite()
		elif kind.begins_with("arm-"): n.pose(dt)
		elif n.has_method("set_state"):
			if state == "die":
				if f < warm: n.set_state("idle", f * dt)
				elif f == warm: n.die(); frames = 99999
				if f >= warm + int(to * n.last / dt): break
			else: n.set_state(state, k if span > 0.0 or state not in ["idle", "walk", "sleep"] else f * dt)
		view.light.tick(dt, eye); await get_tree().process_frame
		if (hands or hero) and state not in ["idle", "walk"]: frames = maxi(frames, warm + int(to / dt) + 1)
	RenderingServer.render_loop_enabled = true; n.process_mode = Node.PROCESS_MODE_DISABLED
	if fx: fx.process_mode = Node.PROCESS_MODE_DISABLED
	if kind.begins_with("fx-"): for c in look.world.get_children(): if c != view: c.process_mode = Node.PROCESS_MODE_DISABLED
	view.light.tick(0.0, eye); await get_tree().process_frame; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw
	var img: Image = look.picture()
	n.queue_free(); if fx: fx.queue_free()
	for c in look.world.get_children(): if c.get_script() == load("res://art/spell.gd"): c.queue_free()
	await get_tree().process_frame
	return img
