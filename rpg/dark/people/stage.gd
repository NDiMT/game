extends Node
## Looking at people: dark/people/shot.sh out=/x.png set="0;face=1;age=.3;hair=short:turn:does:cam,..." cols=3   one cell = look (body;name=value..) : turn : a doing=k+.. : d<metres>+y<height>+h<eye>+fov<degrees>+x<aside>
const Look := preload("res://dark/look.gd")
const Light := preload("res://dark/light.gd")
const Person := preload("res://dark/people/person.gd")
var args := {}
var look: CanvasLayer
var light: Node
var floor_: MeshInstance3D
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): var i := a.find("="); if i > 0: args[a.left(i)] = a.substr(i + 1)
	seed(5); look = Look.new(); add_child(look); look.gain = float(args.get("gain", "1.15")); for k in ["fog", "mist", "dense"]: look.air.set_shader_parameter(k, 0.0)
	look.set_process(false); look.out.set_shader_parameter("gain", look.gain); light = Light.new(); look.world.add_child(light); light.moon_at = Vector3(0, 1.0, 0); light.moon_wide = 5.0; light.every = 1; light.moon *= float(args.get("moon", "0.4")); light.moon_dir = Vector3(0.42, -0.62, 0.66).normalized()
	var key := float(args.get("key", "9")); light.lamp(Vector3(-1.9, 2.25, 1.15), Color(1.0, 0.55, 0.24), key * .55, 11.0, true, 0.0, false); light.lamp(Vector3(1.9, 2.3, -1.5), Color(0.36, 0.56, 1.0), float(args.get("rim", "5")), 9.0, false, 0.0, false); light.lamp(Vector3(1.6, 1.5, 2.6), Color(0.55, 0.62, 0.8), float(args.get("fill", ".6")), 9.0, false, 0.0, false)
	look.cam.environment.background_color = Color(str(args.get("bg", "05060a")))
	var sets := str(args.get("set", "0:20")).split(","); var cols := mini(int(args.get("cols", "3")), sets.size()); var pics: Array[Image] = []
	for s in sets: pics.append(await _cell(s.split(":")))
	var w := pics[0].get_width(); var h := pics[0].get_height(); var out := Image.create_empty(cols * w, ceili(float(pics.size()) / cols) * h, false, Image.FORMAT_RGB8)
	for i in pics.size(): pics[i].convert(Image.FORMAT_RGB8); out.blit_rect(pics[i], Rect2i(0, 0, w, h), Vector2i(i % cols * w, i / cols * h))
	var zoom := int(args.get("zoom", "1")); if zoom > 1: out.resize(out.get_width() * zoom, out.get_height() * zoom, Image.INTERPOLATE_NEAREST)
	out.save_png(str(args.get("out", "/tmp/x.png"))); get_tree().quit()
const CH := ["blinkl", "blinkr", "wide", "squint", "sorrow", "frown", "browl", "browr", "open", "ee", "oo", "smile", "sad", "press", "sneer", "chin"]
func _tris(m: Mesh) -> int: return m.surface_get_array_index_len(0) / 3 if m else 0
func _cell(c: PackedStringArray) -> Image:
	while c.size() < 4: c.append("")
	var q := c[0].split(";"); var who := {"body": int(q[0])}; var cast: Dictionary = load("res://people/people.gd").CAST; if cast.has(q[0]): who = cast[q[0]].look.duplicate(); who.wears = cast[q[0]].wears      # a name of the cast instead of a body
	for i in range(1, q.size()): var k := q[i].get_slice("=", 0); var v := q[i].get_slice("=", 1); who[k] = float(v) if v.is_valid_float() else v
	var t := Time.get_ticks_usec(); var n := Person.new(); look.world.add_child(n); n.make(who, who.get("wears", "linen")); var t2 := Time.get_ticks_usec()
	if who.has("armour"): var set_ := str(who.armour); n.wear({"helm": "a:helm:%s:2" % set_ if not who.has("nohelm") else "", "chest": "a:chest:%s:2" % set_, "hands": "a:hands:%s:2" % set_, "feet": "a:feet:%s:2" % set_}, true)
	if who.has("arm"): n.arm(str(who.arm).replace("/", ":"))
	n.rotation.y = deg_to_rad(float(c[1])); n._t = 3.0; n.mood(str(who.get("mood", "calm"))); if who.has("at"): var at := str(who.at).split("/"); n.look_at_point(Vector3(float(at[0]), float(at[1]), float(at[2])))
	if who.has("act"): n.act(str(who.act))
	if who.has("sit"): n.sit(true, float(who.sit)); n._down = 1.0; var b := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(1.2, float(who.sit), 0.4); b.mesh = bm; b.position = Vector3(0, float(who.sit) * 0.5, -0.32); n.add_child(b); b.scale = Vector3.ONE / n.scale; b.material_override = n.mat.duplicate()
	for i in 60: n.pose(float(who.get("speed", 0.0)), 0.016 if not who.has("act") else float(who.get("when", 0.8)) / 60.0); n._blink = 3.0
	if args.has("info"): print("made in ", (t2 - t) / 1000.0, " ms; triangles skin ", _tris(n.skin.mesh), " hair ", _tris(n.hair.mesh), " clothes ", _tris(n._mesh.mesh))
	var d := n.does.duplicate(); for e in c[2].split("+", false): d[CH.find(e.get_slice("=", 0))] = float(e.get_slice("=", 1)) if "=" in e else 1.0
	n.flesh.set_shader_parameter("does", d); if args.has("show"): n.flesh.set_shader_parameter("show", int(args.show)); n.mat.set_shader_parameter("show", 4)
	var dist := 0.75; var y := 1.66; var high := 1.68; var x := 0.0; var fov := 26.0
	for e in c[3].split("+", false):
		if e.begins_with("fov"): fov = float(e.substr(3))
		elif e.begins_with("d"): dist = float(e.substr(1))
		elif e.begins_with("y"): y = float(e.substr(1))
		elif e.begins_with("h"): high = float(e.substr(1))
		elif e.begins_with("x"): x = float(e.substr(1))
	look.cam.position = Vector3(x, high, dist); look.cam.look_at(Vector3(x, y, 0)); look.cam.fov = fov; look.fov = fov
	n.set_process(false); light.bodies = n.capsules()
	for i in 4: light.tick(0.0, look.cam.position); await get_tree().process_frame; await RenderingServer.frame_post_draw
	var img: Image = look.picture(); n.free(); return img
