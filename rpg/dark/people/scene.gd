extends Node
## People in a real room of the game (a tool).  tools/shot.sh dark/people/scene.tscn 844x390 out=/x.png room=chapel:merchant:nave:candle who="0;face=1;wears=priest@x,z,turn|..." eye=x,y,z at=x,y,z fov=50 key=x,y,z,strength
##   x z from the middle of the room, turn in degrees (0 = looks along +z); own candles: lamps="x,y,z,strength,reach|.."
const Look := preload("res://core/look.gd")
const Room := preload("res://world/room.gd")
const View := preload("res://world/view.gd")
const Person := preload("res://dark/people/person.gd")
var a := {"out": "/tmp/x.png", "room": "nave:treasure:nave:candle", "who": "0@0,0,0", "eye": "0,1.62,2", "at": "0,1.4,0", "fov": "50", "seed": "1", "tier": "high", "gain": "1.0"}
func _v(s: String) -> PackedFloat64Array: return s.split_floats(",")
func _ready() -> void:
	load("res://dark/pack.gd").fill(); load("res://dark/rooms/kit.gd").baked("")
	for s in OS.get_cmdline_user_args(): var k := s.split("=", true, 1); if k.size() == 2: a[k[0]] = k[1]
	seed(4); Look.dark = true; var look := Look.make(); look.settle({"tier": a.tier}); add_child(look); await get_tree().process_frame
	var s: PackedStringArray = a.room.split(":"); var spec := {"shape": s[0], "seed": int(a.seed), "kind": s[1], "step": 1, "floor": 0, "at": 2, "place": s[2], "mood": s[3]}; if s.size() > 4: spec.end = s[4]
	var r := Room.make(spec); if a.has("clear"): r.things = r.things.filter(func(t): return t.kind == "pillar")
	var v := View.new(); look.world.add_child(v); v.setup(r); while not v.step(20000): pass
	v.activate(); look.theme(0); look.gain = float(a.gain); var c: Vector2 = r.inner.get_center(); var o := Vector3(c.x, 0, c.y); o.y = Room.height(r, o.x, o.z); print("middle ", o, " size ", r.inner.size)
	for l: String in str(a.get("lamps", "")).split("|", false): var q := _v(l); v.light.lamp(o + Vector3(q[0], q[1], q[2]), Color(1.0, 0.58, 0.24) if q.size() < 8 else Color(q[5], q[6], q[7]), q[3], q[4], q.size() < 8, 0.10, false)
	var folk := []; var eye := _v(a.eye); look.cam.position = o + Vector3(eye[0], eye[1], eye[2]); var at := _v(a.at); look.cam.look_at(o + Vector3(at[0], at[1], at[2])); look.fov = float(a.fov); look.cam.fov = look.fov
	for w: String in str(a.who).split("|", false):
		var q := w.get_slice("@", 0).split(";"); var who := {"body": int(q[0])}; for i in range(1, q.size()): var x := q[i].get_slice("=", 1); who[q[i].get_slice("=", 0)] = float(x) if x.is_valid_float() else x
		var p := Person.new(); look.world.add_child(p); p.make(who, str(who.get("wears", "linen"))); var z := _v(w.get_slice("@", 1)); p.position = o + Vector3(z[0], 0, z[1]); p.position.y = Room.height(r, p.position.x, p.position.z); p.rotation.y = deg_to_rad(z[2]); p.mood(str(who.get("mood", "calm"))); folk.append(p); p._t = randf() * 9.0
		if who.has("armour"): p.wear({"helm": "", "chest": "a:chest:%s:2" % who.armour, "hands": "a:hands:%s:2" % who.armour, "feet": "a:feet:%s:2" % who.armour}, true)
		if who.has("arm"): p.arm(str(who.arm).replace("/", ":"))
		if not who.has("away"): p.look_at_point(look.cam.position + Vector3(0, 0.03, 0))
		if who.has("act"): p.act(str(who.act))
		p.set_meta("who", who); p.set_process(false)
	if a.has("talk"): var t := _v(a.talk); folk[int(t[2]) if t.size() > 2 else 0].lit_for_talk(v.light, look.cam.position, t[0], t[1])
	if a.has("own"): v.light.own = v.light.own * float(a.own)
	var bodies := []
	for i in 70:
		bodies = []
		for p in folk: var who: Dictionary = p.get_meta("who"); p.pose(0.0, 0.016 if not who.has("act") else float(who.get("when", 0.8)) / 70.0); p._blink = 3.0; p._dart = Vector2.ZERO; bodies.append_array(p.capsules())
		v.light.bodies = bodies
		if i > 57: v.light.tick(0.05, look.cam.position); await get_tree().process_frame
	await RenderingServer.frame_post_draw; var img: Image = look.picture(); var z := int(a.get("zoom", "1")); if z > 1: img.resize(img.get_width() * z, img.get_height() * z, Image.INTERPOLATE_NEAREST)
	img.save_png(a.out); get_tree().quit()
