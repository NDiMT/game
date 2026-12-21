## EIDOLON, the puddles: the reflection prototype in a dry marble city after rain (the owner, 20/12: "does it need
## water everywhere? can't it be just small puddles?", then of four frames painted of it: "make them playable in the
## prototype").
##
## In every puddle you do not see yourself: you see the world beyond the glass, and Ione in it, half a second behind
## you. Four moments:
##   1 the first puddle: she wakes kneeling at one, and in it Ione kneels; walking on, each puddle shows Ione with her.
##   2 the bridge that is only in the water: at the gorge's lip, stand still and look into the long puddle: Ione walks
##     out on a bridge the gorge does not have, and once the water has shown it, it holds you.
##   3 the amphora: carry it to the blank wall and pour (tap): in the new puddle the wall has a doorway, Ione stands in
##     it; the wall remembers it in light, and opens.
##   4 the lamp through the water: kneel at the fountain and hold: the lamp goes down through the surface into Ione's
##     hands; she carries it to the gate of her world, and ours opens. Into its light: EIDOLON.
##
## Layers: 1 the world (both eyes), 2 beyond the glass (only the water's eye), 4 her (only the eye), 8 the water (only
## the eye), 16 only this world (only the eye: the door's stone, the bridge's light, the doorway's trace, the rings).
## Run: godot --path eidolon-reflection      Autoplay and stills: -- auto, SHOTS="name@seconds,...", SHOT_DIR, QUIT_AT,
## CHECKPOINT=gorge|court|wall|yard|fountain|gate, NO_MUSIC=1
extends Node3D

const L_ENV := 1
const L_OTHER := 2
const L_HERO := 4
const L_WATER := 8
const L_REAL := 16
const LAG := 0.5            # (how far behind her Ione is)
const MAX_SPEED := 2.1
const SUN := Vector3(-0.5, 0.42, 0.75)      # (the low sun behind her at the left: the walls before her lit warm, the shadows long ahead)
const PAL_MARBLE := ["f4e6dc", "e2cfc6", "c6b0b6", "9e8794"]
const PAL_STATUE := ["fdf6f2", "efe2e0", "d3c0c9", "ab97ad"]
const PAL_OTHER := ["fff4e6", "f6e3d6", "e2cdc6", "c4aeb0"]
const PAL_CLAY := ["dc9068", "c06f50", "9d5545", "6f3c37"]
const PAL_BRONZE := ["d0aa70", "a98654", "7f6142", "57432f"]

# the ground, all at one height: [x0, x1, z0, z1]
const FLOORS := [[-9.0, 9.0, -26.0, 6.0], [-6.9, 6.9, -50.5, -36.0], [-10.0, 10.0, -75.6, -51.5]]
const STUMP_N := [-1.3, 1.3, -27.3, -26.0]
const STUMP_F := [-1.3, 1.3, -36.0, -34.7]
const BRIDGE := [-1.3, 1.3, -36.0, -26.0]
const DOORWAY := [-1.15, 1.15, -51.5, -50.5]
const BEYOND := [-2.0, 2.0, -79.0, -75.6]
# the puddles: [x, z, radius across, radius along, seed]
const PUDDLES := [[0.0, -0.95, 1.45, 1.0, 1.0], [1.6, -8.0, 1.5, 1.05, 2.0], [-1.2, -13.8, 1.7, 1.2, 3.0], [0.9, -19.6, 1.25, 0.95, 4.0],
	[0.0, -24.95, 2.7, 1.0, 5.0], [0.0, -49.15, 2.3, 1.3, 6.0], [-4.6, -42.0, 0.8, 0.6, 7.0], [5.6, -21.8, 0.9, 0.7, 8.0]]
const P_GORGE := 4
const P_WALL := 5
const FOUNTAIN := Vector3(0.0, 0.42, -63.0)
const FOUNT_R := 2.1
const POUR_AT := Vector3(0.0, 0.0, -47.25)
const GIVE_AT := Vector3(0.0, 0.0, -60.35)
const AMPHORA_AT := Vector3(4.2, 0.62, -40.0)
const LAMP_AT := Vector3(-4.6, 0.97, -55.4)
const GATE_Z := -75.6
const START := Vector3(0.0, 0.0, 0.55)

var cam: Camera3D
var rvp: SubViewport
var rcam: Camera3D
var sky: MeshInstance3D
var pano: Node3D
var mistsea: MeshInstance3D
var gmat: ShaderMaterial
var pud_mats: Array = []
var fount_mat: ShaderMaterial
var hero: Node3D
var hap: AnimationPlayer
var hskel: Skeleton3D
var hhand := -1
var ione: Node3D
var iap: AnimationPlayer
var iskel: Skeleton3D
var ihand := -1
var ione_mats: Array = []
var ghost_mat: ShaderMaterial
var door_mat: ShaderMaterial
var trace_mat: ShaderMaterial
var door_glow: MeshInstance3D
var veil_mat: ShaderMaterial
var gate_glow: MeshInstance3D
var fires: Array = []
var amphora: Node3D
var amph_stream: MeshInstance3D
var lamp: Node3D
var lamp_twin: Node3D
var rings: Array = []
var ring_i := 0
var blockers: Array = []
var motes: CPUParticles3D

var t := 0.0
var pos := Vector3.ZERO
var yaw := PI
var speed := 0.0
var state := "kneel"      # kneel, rise, free, pour, give, end
var state_t := 0.0
var cam_yaw := PI
var cam_eye := Vector3.ZERO
var cam_look := Vector3.ZERO
var peek := 0.0
var peek_eye := Vector3.ZERO
var peek_look := Vector3.ZERO
var peek_mirror := 0.0
var hist: Array = []
var ione_mode := "mirror"      # mirror, lead, rejoin, hold
var ione_pos := Vector3.ZERO
var ione_yaw := PI
var ione_clip := ""
var ione_path: Array = []
var ione_wait := ""
var rejoin_t := 0.0
var calm := 0.0
var still_t := 0.0
var bridge_k := 0.0
var bridge_on := false
var pour_fill := 0.0
var door_trace := 0.0
var door_open := 0.0
var door_wait := 0.0
var gate_open := 0.0
var gate_opening := false
var fires_k := 0.0
var item := ""
var amph_state := "plinth"      # plinth, carried, pour, down
var lamp_state := "altar"      # altar, carried, give, twin
var give_t := 0.0
var pour_t := 0.0
var mirror_h := 0.0
var ripples := PackedVector4Array()
var rip_i := 0
var step_t := 0.0
var touch_id := -1
var touch_t0 := 0.0
var touch_p0 := Vector2.ZERO
var touch_moved := 0.0
var hold_done := false
var key_t0 := -1.0
var joy_o := Vector2.ZERO
var joy_v := Vector2.ZERO
var hud: Control
var joy_draw: Control
var slot_draw: Control
var title: Label
var hint: Label
var hint_want := ""
var fade: ColorRect
var mus: Array = []
var mus_cur := 0
var mus_name := ""
var moved_once := false
var auto := false
var auto_i := 0
var auto_wait := 0.0
var shots := {}
var shot_dir := ""
var quit_at := -1.0
var end_t := -1.0
var shaders := {}


func _ready() -> void:
	auto = "auto" in OS.get_cmdline_user_args()
	shot_dir = OS.get_environment("SHOT_DIR")
	for s in OS.get_environment("SHOTS").split(",", false):
		var kv := s.split("@"); if kv.size() == 2: shots[kv[0]] = float(kv[1])
	if OS.get_environment("QUIT_AT") != "": quit_at = float(OS.get_environment("QUIT_AT"))
	for i in 16: ripples.append(Vector4(0, 0, -100, 0))
	_env()
	_sky()
	_world()
	_hero()
	_ione()
	_things()
	_hud()
	_music_setup()
	pos = START; yaw = PI; cam_yaw = PI
	_intro_cam(0.0)
	if OS.get_environment("SKIP") == "1": state = "free"; hap.play("idle"); title.modulate.a = 0.0; fade.color.a = 0.0; _place_cam(true)
	var cp := OS.get_environment("CHECKPOINT")
	if cp != "": _checkpoint(cp)
	print("IV puddles ready")


func _sh(nm: String) -> Shader:
	if not shaders.has(nm): shaders[nm] = load("res://shaders/%s.gdshader" % nm)
	return shaders[nm]


# ------------------------------------------------------------------ the world

func _env() -> void:
	var we := WorldEnvironment.new(); var e := Environment.new()
	e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.97, 0.86, 0.74)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	e.adjustment_enabled = true; e.adjustment_contrast = 1.14; e.adjustment_saturation = 1.12; e.adjustment_brightness = 0.98
	we.environment = e; add_child(we)
	var sd := SUN.normalized(); RenderingServer.global_shader_parameter_set("sun_dir", sd)
	RenderingServer.global_shader_parameter_set("haze_col", Vector3(0.97, 0.88, 0.80))
	RenderingServer.global_shader_parameter_set("haze_hi", Vector3(0.86, 0.80, 0.88))
	RenderingServer.global_shader_parameter_set("haze_d", Vector2(32.0, 640.0))
	var sun := DirectionalLight3D.new(); sun.name = "Sun"
	sun.shadow_enabled = true; sun.directional_shadow_max_distance = 55.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.shadow_blur = 1.5; sun.shadow_bias = 0.04; sun.shadow_normal_bias = 1.5
	add_child(sun)
	sun.global_transform = Transform3D(Basis.looking_at(-sd, Vector3.UP), Vector3.ZERO)
	cam = Camera3D.new(); cam.cull_mask = L_ENV | L_HERO | L_WATER | L_REAL; cam.near = 0.08; cam.far = 3000.0; cam.current = true
	add_child(cam)
	rvp = SubViewport.new(); rvp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; rvp.size = Vector2i(640, 360)
	rvp.msaa_3d = Viewport.MSAA_DISABLED
	add_child(rvp)
	rcam = Camera3D.new(); rcam.cull_mask = L_ENV | L_OTHER; rcam.near = 0.08; rcam.far = 3000.0
	rvp.add_child(rcam); rcam.current = true


func _set_layer(n: Node, layer: int, shadows := true) -> void:
	if n is VisualInstance3D: (n as VisualInstance3D).layers = layer
	if n is GeometryInstance3D and not shadows: (n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in n.get_children(): _set_layer(c, layer, shadows)


func _other_mat(ao_k := 0.5) -> ShaderMaterial:
	# the stone beyond the glass: a little warmer and lighter, a glow in it
	var m := _stone_mat(PAL_OTHER, ao_k, 0.15); m.set_shader_parameter("glow", 0.16)
	m.set_shader_parameter("shade_mul", Color(0.9, 0.82, 0.86))
	return m


func _stone_mat(pal: Array, ao_k := 0.6, veins := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = _sh("stone")
	m.set_shader_parameter("c_top", Color(pal[0])); m.set_shader_parameter("c_lit", Color(pal[1]))
	m.set_shader_parameter("c_mid", Color(pal[2])); m.set_shader_parameter("c_dark", Color(pal[3]))
	m.set_shader_parameter("ao_k", ao_k); m.set_shader_parameter("veins", veins)
	return m


func _skin(n: Node, m: Material) -> void:
	if n is MeshInstance3D: (n as MeshInstance3D).material_override = m
	for c in n.get_children(): _skin(c, m)


func _glow_mat(col: Color, k: float) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = _sh("glow"); m.set_shader_parameter("col", col); m.set_shader_parameter("k", k)
	return m


func _glow(at: Vector3, sz: Vector2, col: Color, k: float, layer: int, parent: Node = null) -> MeshInstance3D:
	var g := MeshInstance3D.new(); g.mesh = QuadMesh.new(); g.scale = Vector3(sz.x, sz.y, 1)
	g.material_override = _glow_mat(col, k); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(parent if parent != null else self).add_child(g); g.position = at; g.layers = layer
	return g


func _box(center: Vector3, size: Vector3, mat: Material, layer := L_ENV, parent: Node = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = size; mi.mesh = bm; mi.material_override = mat
	(parent if parent != null else self).add_child(mi); mi.position = center; mi.layers = layer
	return mi


func _boxes_mesh(list: Array) -> ArrayMesh:
	# many boxes as one mesh: [center, size] each
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for b in list:
		var c: Vector3 = b[0]; var s: Vector3 = b[1] * 0.5
		var faces := [[Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)], [Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1)],
			[Vector3(0, 1, 0), Vector3(0, 0, 1), Vector3(1, 0, 0)], [Vector3(0, -1, 0), Vector3(0, 0, -1), Vector3(1, 0, 0)],
			[Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0)], [Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)]]
		for f in faces:
			var nn: Vector3 = f[0]; var u: Vector3 = f[1]; var v: Vector3 = f[2]
			var o := c + nn * s
			var us := u * s; var vs := v * s
			var p := [o - us - vs, o + us - vs, o + us + vs, o - us + vs]
			for idx in [0, 2, 1, 0, 3, 2]:
				st.set_normal(nn); st.set_color(Color(1, 1, 1)); st.add_vertex(p[idx])
	return st.commit()


func _lathe(profile: Array, n := 32) -> ArrayMesh:
	# a turned thing from its profile [[radius, y], ...], bottom to top
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in profile.size() - 1:
		var a: Vector2 = Vector2(profile[i][0], profile[i][1]); var b: Vector2 = Vector2(profile[i + 1][0], profile[i + 1][1])
		for k in n:
			var t0 := TAU * k / n; var t1 := TAU * (k + 1) / n
			var p00 := Vector3(cos(t0) * a.x, a.y, sin(t0) * a.x); var p01 := Vector3(cos(t1) * a.x, a.y, sin(t1) * a.x)
			var p10 := Vector3(cos(t0) * b.x, b.y, sin(t0) * b.x); var p11 := Vector3(cos(t1) * b.x, b.y, sin(t1) * b.x)
			for p in [p00, p10, p11, p00, p11, p01]: st.set_color(Color(1, 1, 1)); st.add_vertex(p)
	st.generate_normals()
	return st.commit()


func _prop(nm: String, at: Vector3, height: float, face: Vector3, mat: Material, layer := L_ENV) -> Node3D:
	# a statue made from a picture: unit high, facing its own +x
	var s3: Node3D = (load("res://props/%s.glb" % nm) as PackedScene).instantiate()
	add_child(s3); _skin(s3, mat); _set_layer(s3, layer, layer != L_OTHER)
	s3.scale = Vector3(height, height, height); s3.position = at + Vector3(0, height * 0.5, 0)
	s3.rotation.y = atan2(-face.z, face.x)
	return s3


func _kit(nm: String, at: Vector3, sc: float, yaw_: float, mat: Material, layer := L_ENV) -> Node3D:
	var k3: Node3D = (load("res://world/kit/%s.glb" % nm) as PackedScene).instantiate()
	add_child(k3); _skin(k3, mat); _set_layer(k3, layer)
	k3.scale = Vector3(sc, sc, sc); k3.position = at; k3.rotation.y = yaw_
	return k3


func _world() -> void:
	gmat = ShaderMaterial.new(); gmat.shader = _sh("ground")
	var mm := _stone_mat(PAL_MARBLE, 0.55, 0.25)
	var sm := _stone_mat(PAL_STATUE, 0.6, 0.0)
	# the hilltops: the plaza, the court beyond the gorge, the yard of the fountain; their sides go down into the mist
	for f in [[-9.0, 9.0, -26.0, 10.0], [-7.5, 7.5, -51.5, -36.0], [-10.0, 10.0, -79.0, -51.5]]:
		_box(Vector3((f[0] + f[1]) * 0.5, -15.0, (f[2] + f[3]) * 0.5), Vector3(f[1] - f[0], 30.0, f[3] - f[2]), gmat)
	# the plaza's colonnades, some broken, their architrave over them where it still lies
	var zs := [1.5, -3.5, -8.5, -13.5, -18.5, -23.5]
	for side in [-1.0, 1.0]:
		for i in zs.size():
			var broken: bool = (side < 0 and i == 3) or (side > 0 and i == 5)
			var x: float = side * 6.8
			_kit("col_broken" if broken else "col_lod", Vector3(x, 0, zs[i]), 0.9, float(i) * 0.7 + side, mm)
			blockers.append([x, zs[i], 0.62])
		for i in zs.size() - 1:
			var a := i; var b := i + 1
			if (side < 0 and (a == 3 or b == 3)) or (side > 0 and (a == 5 or b == 5)): continue
			var ar := _kit("arch", Vector3(side * 6.8, 7.2, (zs[a] + zs[b]) * 0.5), 1.0, PI * 0.5, mm)
			ar.scale = Vector3(1.25, 0.95, 0.95)
	# the portico she wakes before, at the plaza's head behind her
	for s3 in 3:
		_box(Vector3(0, 0.18 + s3 * 0.36, 6.4 + s3 * 0.45), Vector3(12.4 - s3 * 0.6, 0.36, 2.2), mm)
	for x in [-4.6, -1.55, 1.55, 4.6]:
		_kit("col_lod", Vector3(x, 0, 5.0), 0.95, x * 0.4, mm)
		blockers.append([x, 5.0, 0.62])
	_box(Vector3(0, 7.6 + 0.45, 5.0), Vector3(11.2, 0.9, 1.6), mm)
	var ppd: Node3D = (load("res://props/pediment.glb") as PackedScene).instantiate()
	add_child(ppd); _skin(ppd, mm); _set_layer(ppd, L_ENV)
	ppd.position = Vector3(0, 8.5, 5.0); ppd.rotation.y = PI * 0.5; ppd.scale = Vector3(1.7, 2.3, 11.6)
	_box(Vector3(0, 4.0, 8.6), Vector3(11.6, 8.0, 0.8), gmat)      # (the temple's wall behind its portico)
	# fallen drums, statues on their plinths by the plaza's sides
	for st in [["statue_welcome", Vector3(-8.4, 0, -6.0), 2.5, Vector3(1, 0, 0.3)], ["statue_standing", Vector3(8.4, 0, -16.0), 2.6, Vector3(-1, 0, 0.4)],
			["statue_kneeling", Vector3(-8.2, 0, -21.0), 1.9, Vector3(1, 0, 0.6)], ["statue_seated", Vector3(8.3, 0, 0.5), 2.2, Vector3(-1, 0, 0.5)]]:
		var at: Vector3 = st[1]
		_box(at + Vector3(0, 0.45, 0), Vector3(1.3, 0.9, 1.3), mm)
		_prop(st[0], at + Vector3(0, 0.9, 0), st[2], st[3], sm)
		blockers.append([at.x, at.z, 0.95])
	# the gorge: the bridge's stumps at either lip, its pedestals broken
	_box(Vector3(0, -0.3, (STUMP_N[2] + STUMP_N[3]) * 0.5), Vector3(2.6, 0.6, STUMP_N[3] - STUMP_N[2]), gmat)
	_box(Vector3(0, -0.3, (STUMP_F[2] + STUMP_F[3]) * 0.5), Vector3(2.6, 0.6, STUMP_F[3] - STUMP_F[2]), gmat)
	for p in [Vector3(-1.85, 0.25, -26.55), Vector3(1.85, 0.32, -26.55), Vector3(-1.85, 0.2, -35.5), Vector3(1.85, 0.28, -35.5)]:
		_box(Vector3(p.x, p.y * 0.5, p.z), Vector3(0.75, p.y, 0.75), mm)
	var frag := _boxes_mesh([[Vector3(-1.2, 0.45, -26.6), Vector3(0.13, 0.9, 0.13)], [Vector3(-1.2, 0.3, -27.05), Vector3(0.13, 0.6, 0.13)],
		[Vector3(1.2, 0.45, -26.6), Vector3(0.13, 0.9, 0.13)], [Vector3(-1.2, 0.96, -26.4), Vector3(0.2, 0.12, 0.6)],
		[Vector3(-1.2, 0.45, -35.4), Vector3(0.13, 0.9, 0.13)], [Vector3(1.2, 0.45, -35.4), Vector3(0.13, 0.9, 0.13)], [Vector3(1.2, 0.3, -34.95), Vector3(0.13, 0.6, 0.13)]])
	var fm := MeshInstance3D.new(); fm.mesh = frag; fm.material_override = mm; add_child(fm); fm.layers = L_ENV
	# the court beyond the gorge: low parapets at its sides, and the blank wall
	for side in [-1.0, 1.0]:
		_box(Vector3(side * 7.25, 0.5, -43.0), Vector3(0.5, 1.0, 14.0), gmat)
	_box(Vector3(-4.325, 2.6, -51.0), Vector3(6.35, 5.2, 1.0), gmat)
	_box(Vector3(4.325, 2.6, -51.0), Vector3(6.35, 5.2, 1.0), gmat)
	_box(Vector3(0.0, 4.55, -51.0), Vector3(2.3, 1.3, 1.0), gmat)
	_box(Vector3(0.0, 5.35, -51.0), Vector3(15.4, 0.3, 1.3), mm)      # (its cornice)
	door_mat = gmat.duplicate() as ShaderMaterial
	_box(Vector3(0.0, 1.95, -51.0), Vector3(2.3, 3.9, 1.0), door_mat, L_REAL)      # (the door's stone: only in this world)
	# beyond the glass the wall has its doorway: a carved frame, and warm light in the opening
	var om := _other_mat()
	var df := MeshInstance3D.new(); df.mesh = _boxes_mesh([[Vector3(-1.32, 1.95, -50.45), Vector3(0.34, 3.9, 0.16)], [Vector3(1.32, 1.95, -50.45), Vector3(0.34, 3.9, 0.16)],
		[Vector3(0, 4.15, -50.42), Vector3(3.3, 0.5, 0.22)], [Vector3(0, 4.5, -50.45), Vector3(3.0, 0.2, 0.16)]])
	df.material_override = om; add_child(df); df.layers = L_OTHER; df.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_glow(Vector3(0, 1.9, -51.4), Vector2(3.6, 5.2), Color(1.0, 0.86, 0.62), 0.9, L_OTHER)
	# the doorway's trace on the closed stone, and the light as it opens (only in this world)
	var tq := MeshInstance3D.new(); var tqm := QuadMesh.new(); tqm.size = Vector2(3.4, 4.9); tq.mesh = tqm
	trace_mat = ShaderMaterial.new(); trace_mat.shader = _sh("trace"); tq.material_override = trace_mat
	tq.position = Vector3(0, 2.45, -50.46); tq.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(tq); tq.layers = L_REAL
	door_glow = _glow(Vector3(0, 1.9, -50.3), Vector2(4.4, 6.0), Color(1.0, 0.88, 0.66), 0.0, L_REAL)
	_bridge()
	_yard(mm, sm)
	_far_temples(mm)
	_mists()


func _bridge() -> void:
	# beyond the glass the bridge is whole: its deck, its balustrades, statues at its head and halfway
	var parts: Array = [[Vector3(0, -0.3, -31.0), Vector3(2.6, 0.6, 10.0)]]
	for side in [-1.0, 1.0]:
		var x: float = side * 1.2
		parts.append([Vector3(x, 0.06, -31.0), Vector3(0.24, 0.12, 10.0)])
		parts.append([Vector3(x, 0.97, -31.0), Vector3(0.22, 0.12, 10.0)])
		var z := -26.2
		while z > -35.9:
			parts.append([Vector3(x, 0.5, z), Vector3(0.12, 0.85, 0.12)]); z -= 0.42
		for pz in [-26.3, -31.0, -35.7]:
			parts.append([Vector3(x, 0.55, pz), Vector3(0.36, 1.1, 0.36)])
	var mesh := _boxes_mesh(parts)
	var other := MeshInstance3D.new(); other.mesh = mesh; other.material_override = _other_mat()
	add_child(other); other.layers = L_OTHER; other.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var om := _other_mat(0.6)
	for side in [-1.0, 1.0]:
		var p1 := _box(Vector3(side * 1.85, 0.55, -26.55), Vector3(0.75, 1.1, 0.75), om, L_OTHER)
		p1.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_prop("statue_standing" if side < 0 else "statue_welcome", Vector3(side * 1.85, 1.1, -26.55), 2.5, Vector3(-side * 0.25, 0, 1), om, L_OTHER)
		_prop("statue_kneeling", Vector3(side * 1.75, 0.0, -31.2), 1.6, Vector3(-side, 0, 0.2), om, L_OTHER)
		_glow(Vector3(side * 1.2, 1.4, -31.0), Vector2(1.4, 1.4), Color(1.0, 0.85, 0.65), 0.5, L_OTHER)
	# in this world, once the water has shown it: its light
	var gh := MeshInstance3D.new(); gh.mesh = mesh
	ghost_mat = ShaderMaterial.new(); ghost_mat.shader = _sh("ghost"); gh.material_override = ghost_mat
	gh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(gh); gh.layers = L_REAL
	for i in 10:
		var r := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(1.8, 1.8); r.mesh = pm
		var rm := ShaderMaterial.new(); rm.shader = _sh("ring"); r.material_override = rm
		r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(r); r.layers = L_REAL; r.position = Vector3(0, -50, 0)
		rings.append([r, rm, 99.0])


func _yard(mm: Material, sm: Material) -> void:
	# the yard of the fountain: a peristyle, veiled statues, the altar with the lamp, the fountain, the gate at its end
	var zs := [-54.5, -59.0, -63.5, -68.0, -72.5]
	for side in [-1.0, 1.0]:
		for i in zs.size():
			_kit("col_lod", Vector3(side * 8.4, 0, zs[i]), 0.8, float(i) * 0.9 + side * 2.0, mm)
			blockers.append([side * 8.4, zs[i], 0.55])
		for i in zs.size() - 1:
			var ar := _kit("arch", Vector3(side * 8.4, 6.4, (zs[i] + zs[i + 1]) * 0.5), 1.0, PI * 0.5, mm)
			ar.scale = Vector3(1.125, 0.85, 0.85)
	for st in [["statue_standing", Vector3(-6.0, 0, -57.4), 2.3, Vector3(1, 0, -0.4)], ["statue_welcome", Vector3(6.0, 0, -57.4), 2.4, Vector3(-1, 0, -0.4)],
			["statue_kneeling", Vector3(-6.0, 0, -69.5), 1.8, Vector3(1, 0, 0.5)], ["observer_veiled", Vector3(6.0, 0, -69.5), 2.2, Vector3(-1, 0, 0.5)]]:
		var at: Vector3 = st[1]
		_box(at + Vector3(0, 0.4, 0), Vector3(1.1, 0.8, 1.1), mm)
		_prop(st[0], at + Vector3(0, 0.8, 0), st[2], st[3], sm)
		blockers.append([at.x, at.z, 0.85])
	# the altar, and on it the lamp
	var alt := MeshInstance3D.new(); alt.mesh = _lathe([[0.34, 0.0], [0.34, 0.08], [0.28, 0.12], [0.24, 0.16], [0.22, 0.8], [0.3, 0.84], [0.33, 0.92], [0.33, 0.97], [0.0, 0.97]], 28)
	alt.material_override = mm; add_child(alt); alt.position = Vector3(LAMP_AT.x, 0, LAMP_AT.z); alt.layers = L_ENV
	blockers.append([LAMP_AT.x, LAMP_AT.z, 0.45])
	# the fountain: a round basin of still water
	var fb := MeshInstance3D.new()
	fb.mesh = _lathe([[FOUNT_R, 0.04], [FOUNT_R, 0.55], [FOUNT_R + 0.06, 0.6], [2.5, 0.6], [2.56, 0.54], [2.47, 0.47], [2.47, 0.1], [2.6, 0.05], [2.6, 0.0]], 64)
	fb.material_override = mm; add_child(fb); fb.position = Vector3(FOUNTAIN.x, 0, FOUNTAIN.z); fb.layers = L_ENV
	var ff := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = FOUNT_R; cm.bottom_radius = FOUNT_R; cm.height = 0.05; ff.mesh = cm
	ff.material_override = _stone_mat(["bcaeb8", "a99ba8", "958797", "7a6c7e"], 0.0, 0.0); add_child(ff)
	ff.position = Vector3(FOUNTAIN.x, 0.05, FOUNTAIN.z); ff.layers = L_ENV
	blockers.append([FOUNTAIN.x, FOUNTAIN.z, 2.55])
	var w := MeshInstance3D.new(); var wm := PlaneMesh.new(); wm.size = Vector2(FOUNT_R * 2.1, FOUNT_R * 2.1); w.mesh = wm
	fount_mat = _puddle_mat(Vector2(FOUNT_R, FOUNT_R), 0.0); fount_mat.set_shader_parameter("round_k", 1.0)
	fount_mat.set_shader_parameter("tint", Color(0.62, 0.6, 0.7))
	w.material_override = fount_mat; w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(w); w.position = FOUNTAIN; w.layers = L_WATER
	# the gate at the yard's end: two great piers, a lintel, a pediment, a veil; the braziers beside it
	_box(Vector3(-2.75, 3.7, GATE_Z - 0.5), Vector3(1.5, 7.4, 1.8), gmat)
	_box(Vector3(2.75, 3.7, GATE_Z - 0.5), Vector3(1.5, 7.4, 1.8), gmat)
	_box(Vector3(0, 7.95, GATE_Z - 0.5), Vector3(7.2, 1.1, 2.0), mm)
	for side in [-1.0, 1.0]:
		_box(Vector3(side * 6.7, 2.2, GATE_Z - 0.5), Vector3(6.6, 4.4, 1.0), gmat)
	var pd: Node3D = (load("res://props/pediment.glb") as PackedScene).instantiate()
	add_child(pd); _skin(pd, mm); _set_layer(pd, L_ENV)
	pd.position = Vector3(0, 8.5, GATE_Z - 0.5); pd.rotation.y = PI * 0.5; pd.scale = Vector3(1.9, 2.2, 7.6)
	var vm := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(4.0, 7.4); q.subdivide_width = 10; q.subdivide_depth = 24
	vm.mesh = q; veil_mat = ShaderMaterial.new(); veil_mat.shader = _sh("veil"); vm.material_override = veil_mat
	vm.position = Vector3(0, 3.7, GATE_Z - 0.3); vm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(vm); vm.layers = L_ENV
	gate_glow = _glow(Vector3(0, 3.7, GATE_Z - 0.8), Vector2(7.0, 10.0), Color(1.0, 0.93, 0.8), 0.0, L_ENV)
	var bz := _stone_mat(PAL_BRONZE, 0.3, 0.0)
	for side in [-1.0, 1.0]:
		var br := MeshInstance3D.new()
		br.mesh = _lathe([[0.32, 0.0], [0.3, 0.1], [0.08, 0.2], [0.06, 1.9], [0.12, 1.95], [0.42, 2.1], [0.46, 2.25], [0.0, 2.2]], 20)
		br.material_override = bz; add_child(br); br.position = Vector3(side * 3.6, 0, GATE_Z + 1.0); br.layers = L_ENV
		blockers.append([side * 3.6, GATE_Z + 1.0, 0.45])
		fires.append(_glow(Vector3(side * 3.6, 2.55, GATE_Z + 1.0), Vector2(1.4, 1.9), Color(1.0, 0.62, 0.3), 0.0, L_OTHER))


func _far_temples(mm: Material) -> void:
	# temples on their own hilltops, rising out of the mist off the plaza's sides
	for tp in [[Vector3(-27.0, -1.4, -14.0), PI * 0.5, 6], [Vector3(28.0, -2.2, -42.0), -PI * 0.5, 6], [Vector3(-30.0, -3.0, -66.0), PI * 0.42, 5]]:
		var c: Vector3 = tp[0]; var yw: float = tp[1]; var nc: int = tp[2]
		var root := Node3D.new(); add_child(root); root.position = c; root.rotation.y = yw
		var w := float(nc - 1) * 3.0 + 4.0
		_box(Vector3(0, -15.0, -3.0), Vector3(w + 6.0, 30.0, 14.0), gmat, L_ENV, root)
		for s in 3:
			_box(Vector3(0, 0.2 + s * 0.4, -3.0 + s * 0.4), Vector3(w + 2.4 - s * 0.8, 0.4, 9.0 - s * 0.8), mm, L_ENV, root)
		var top := 1.2
		for i in nc:
			var x := -float(nc - 1) * 1.5 + i * 3.0
			var k3: Node3D = (load("res://world/kit/col_lod.glb") as PackedScene).instantiate()
			root.add_child(k3); _skin(k3, mm); _set_layer(k3, L_ENV); k3.position = Vector3(x, top, 0); k3.scale = Vector3.ONE * 1.05
			var k4: Node3D = (load("res://world/kit/col_lod.glb") as PackedScene).instantiate()
			root.add_child(k4); _skin(k4, mm); _set_layer(k4, L_ENV); k4.position = Vector3(x, top, -6.0); k4.scale = Vector3.ONE * 1.05
		var ar := _box(Vector3(0, top + 8.4 + 0.5, -3.0), Vector3(w + 0.4, 1.0, 7.6), mm, L_ENV, root)
		var pd: Node3D = (load("res://props/pediment.glb") as PackedScene).instantiate()
		root.add_child(pd); _skin(pd, mm); _set_layer(pd, L_ENV)
		pd.position = Vector3(0, top + 9.4, 0.4); pd.rotation.y = PI * 0.5; pd.scale = Vector3(2.0, 2.6, w + 0.8)
		_shadowless(root)


func _shadowless(n: Node) -> void:
	if n is GeometryInstance3D: (n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in n.get_children(): _shadowless(c)


func _mists() -> void:
	# the sea of mist far below, and banks of it rising at the hilltops' edges and in the gorge
	mistsea = MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(900, 900); mistsea.mesh = pm
	var msm := ShaderMaterial.new(); msm.shader = _sh("mistsea"); mistsea.material_override = msm
	mistsea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mistsea); mistsea.position = Vector3(0, -11.0, -40); mistsea.layers = L_ENV
	var banks: Array = []
	for i in 9: banks.append([-28.0 + i * 7.0, -31.0 - (i % 2) * 1.5, 13.0, 9.0, 0.8])
	for z in [-2.0, -12.0, -22.0]:
		banks.append([-14.0, z, 12.0, 8.0, 0.7]); banks.append([14.0, z - 4.0, 12.0, 8.0, 0.7])
	for z in [-40.0, -48.0]:
		banks.append([-12.5, z, 10.0, 7.0, 0.7]); banks.append([12.5, z, 10.0, 7.0, 0.7])
	for z in [-56.0, -66.0, -76.0]:
		banks.append([-15.0, z, 12.0, 8.0, 0.7]); banks.append([15.0, z, 12.0, 8.0, 0.7])
	banks.append([0.0, -84.0, 30.0, 10.0, 0.75])
	var sh := _sh("mist")
	for i in banks.size():
		var b: Array = banks[i]
		var m3 := MeshInstance3D.new(); m3.mesh = QuadMesh.new()
		var mt := ShaderMaterial.new(); mt.shader = sh; mt.set_shader_parameter("seed", float(i) * 3.7); mt.set_shader_parameter("k", b[4])
		mt.set_shader_parameter("col", Color(1.0, 0.92, 0.86))
		m3.material_override = mt; m3.position = Vector3(b[0], -7.5, b[1]); m3.scale = Vector3(b[2], b[3], 1)
		m3.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m3); m3.layers = L_ENV


func _sky() -> void:
	sky = MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 2400.0; sm.height = 4800.0; sm.radial_segments = 48; sm.rings = 24
	sky.mesh = sm; var m := ShaderMaterial.new(); m.shader = _sh("sky"); sky.material_override = m
	m.set_shader_parameter("top", Color(0.70, 0.66, 0.79)); m.set_shader_parameter("mid", Color(0.87, 0.76, 0.76))
	m.set_shader_parameter("hz", Color(0.97, 0.85, 0.73)); m.set_shader_parameter("below", Color(0.90, 0.81, 0.77))
	m.set_shader_parameter("sun_c", Color(0.6, 0.5, 0.38)); m.set_shader_parameter("cloud_k", 0.0)
	sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sky); sky.layers = L_ENV
	# the painting ahead: the far hills, the temples, the mountain and its pillar of light, over a sea of mist; and
	# its companion behind her, the low sun in it
	pano = Node3D.new(); add_child(pano)
	_pano_part(load("res://world/panorama.jpg"), 0.0)
	if ResourceLoader.exists("res://world/panorama_back.jpg"): _pano_part(load("res://world/panorama_back.jpg"), PI)


func _pano_part(tex: Texture2D, turn: float) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var R := 1500.0; var span := deg_to_rad(160.0)
	var H := R * span * float(tex.get_height()) / float(tex.get_width())
	var y_top := H * 0.53; var y_bot := -H * 0.47
	var n := 48
	for i in n:
		var u0 := float(i) / n; var u1 := float(i + 1) / n
		var a0 := turn - span * 0.5 + span * u0; var a1 := turn - span * 0.5 + span * u1
		var p0 := Vector3(sin(a0) * R, 0, -cos(a0) * R); var p1 := Vector3(sin(a1) * R, 0, -cos(a1) * R)
		var v := [[p0 + Vector3(0, y_top, 0), Vector2(u0, 0)], [p1 + Vector3(0, y_top, 0), Vector2(u1, 0)], [p1 + Vector3(0, y_bot, 0), Vector2(u1, 1)], [p0 + Vector3(0, y_bot, 0), Vector2(u0, 1)]]
		for idx in [0, 1, 2, 0, 2, 3]:
			st.set_uv(v[idx][1]); st.add_vertex(v[idx][0])
	var mi := MeshInstance3D.new(); mi.mesh = st.commit()
	var pm := ShaderMaterial.new(); pm.shader = _sh("panorama"); pm.set_shader_parameter("tex", tex); mi.material_override = pm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.extra_cull_margin = 5000.0
	pano.add_child(mi); mi.layers = L_ENV


func _puddle_mat(rad: Vector2, seed_: float) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = _sh("puddle")
	m.set_shader_parameter("refl_tex", rvp.get_texture()); m.set_shader_parameter("rad", rad); m.set_shader_parameter("seed", seed_)
	return m


func _things() -> void:
	# the puddles
	for i in PUDDLES.size():
		var p: Array = PUDDLES[i]
		var mi := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(p[2] * 2.6, p[3] * 2.6); mi.mesh = pm
		var m := _puddle_mat(Vector2(p[2], p[3]), p[4])
		if i == P_WALL: m.set_shader_parameter("fill", 0.0)
		mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi); mi.position = Vector3(p[0], 0.006, p[1]); mi.layers = L_WATER
		pud_mats.append(m)
	# the amphora on its plinth by the bridge's far end
	var mm := _stone_mat(PAL_MARBLE, 0.55, 0.2)
	_box(Vector3(AMPHORA_AT.x, 0.31, AMPHORA_AT.z), Vector3(0.75, 0.62, 0.75), mm)
	blockers.append([AMPHORA_AT.x, AMPHORA_AT.z, 0.55])
	amphora = Node3D.new(); add_child(amphora)
	var am := MeshInstance3D.new()
	am.mesh = _lathe([[0.0, 0.0], [0.06, 0.0], [0.08, 0.03], [0.055, 0.07], [0.13, 0.17], [0.18, 0.31], [0.175, 0.4], [0.13, 0.47], [0.07, 0.52], [0.05, 0.56], [0.058, 0.6], [0.07, 0.62], [0.045, 0.62], [0.04, 0.56], [0.0, 0.56]], 24)
	am.material_override = _stone_mat(PAL_CLAY, 0.2, 0.0); amphora.add_child(am); am.layers = L_ENV
	var hd := _boxes_mesh([[Vector3(0.11, 0.5, 0), Vector3(0.025, 0.13, 0.03)], [Vector3(-0.11, 0.5, 0), Vector3(0.025, 0.13, 0.03)], [Vector3(0.09, 0.565, 0), Vector3(0.06, 0.025, 0.03)], [Vector3(-0.09, 0.565, 0), Vector3(0.06, 0.025, 0.03)]])
	var hm := MeshInstance3D.new(); hm.mesh = hd; hm.material_override = am.material_override; amphora.add_child(hm); hm.layers = L_ENV
	amphora.position = AMPHORA_AT
	amph_stream = MeshInstance3D.new(); var sq := QuadMesh.new(); sq.size = Vector2(0.05, 1.0); amph_stream.mesh = sq
	var stm := ShaderMaterial.new(); stm.shader = _sh("stream"); amph_stream.material_override = stm
	amph_stream.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(amph_stream); amph_stream.layers = L_ENV; amph_stream.visible = false
	# the lamp, burning on its altar; and its twin beyond the glass, that comes to Ione
	lamp = _make_lamp(L_ENV); lamp.position = LAMP_AT
	lamp_twin = _make_lamp(L_OTHER); lamp_twin.visible = false
	# motes rising only beyond the glass: seen in the water, never in the air
	motes = CPUParticles3D.new(); motes.amount = 70; motes.lifetime = 8.0; motes.preprocess = 8.0
	motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; motes.emission_box_extents = Vector3(9, 0.2, 9)
	motes.direction = Vector3(0, 1, 0); motes.spread = 25.0; motes.gravity = Vector3(0, 0.05, 0)
	motes.initial_velocity_min = 0.12; motes.initial_velocity_max = 0.35
	motes.scale_amount_min = 0.05; motes.scale_amount_max = 0.13
	var mq := QuadMesh.new(); motes.mesh = mq
	motes.material_override = _glow_mat(Color(1.0, 0.82, 0.6), 1.5)
	add_child(motes); _set_layer(motes, L_OTHER, false)


func _make_lamp(layer: int) -> Node3D:
	var root := Node3D.new(); add_child(root)
	var b := MeshInstance3D.new()
	b.mesh = _lathe([[0.0, 0.0], [0.05, 0.0], [0.085, 0.015], [0.095, 0.035], [0.08, 0.055], [0.03, 0.06], [0.022, 0.075], [0.0, 0.075]], 20)
	var cm := _stone_mat(PAL_CLAY, 0.2, 0.0); b.material_override = cm; root.add_child(b)
	var nz := MeshInstance3D.new(); nz.mesh = _boxes_mesh([[Vector3(0.11, 0.035, 0), Vector3(0.07, 0.03, 0.045)], [Vector3(-0.1, 0.05, 0), Vector3(0.03, 0.05, 0.018)]])
	nz.material_override = cm; root.add_child(nz)
	var fl := _glow(Vector3(0.14, 0.09, 0), Vector2(0.34, 0.5), Color(1.0, 0.72, 0.38), 1.4, layer, root)
	var fl2 := _glow(Vector3(0.14, 0.12, 0), Vector2(1.6, 1.6), Color(1.0, 0.75, 0.45), 0.35, layer, root)
	fl.name = "flame"; fl2.name = "halo"
	_set_layer(root, layer, layer != L_OTHER)
	return root


# ------------------------------------------------------------------ her, and Ione beyond the glass

func _body_mat(bands: Color, marble: Color, rim: float, glow: float) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = _sh("hero")
	m.set_shader_parameter("bands", bands); m.set_shader_parameter("marble", marble)
	m.set_shader_parameter("rim_k", rim); m.set_shader_parameter("glow", glow)
	return m


func _apply_mat(n: Node, m: Material) -> void:
	if n is MeshInstance3D: (n as MeshInstance3D).material_override = m
	for c in n.get_children(): _apply_mat(c, m)


func _prep_anims(ap: AnimationPlayer) -> void:
	for nm in ["walk", "idle"]:
		if ap.has_animation(nm): ap.get_animation(nm).loop_mode = Animation.LOOP_LINEAR


func _find_hand(sk: Skeleton3D) -> int:
	for i in sk.get_bone_count():
		if sk.get_bone_name(i).ends_with("RightHand"): return i
	return -1


func _hero() -> void:
	hero = (load("res://hero/ione.glb") as PackedScene).instantiate(); add_child(hero)
	_apply_mat(hero, _body_mat(Color(0.76, 0.32, 0.235), Color(0.975, 0.965, 0.955), 0.3, 0.0))
	_set_layer(hero, L_HERO)
	hap = hero.find_child("AnimationPlayer", true, false) as AnimationPlayer
	_prep_anims(hap)
	hap.play("rise"); hap.seek(0.0, true); hap.pause()
	hskel = hero.find_child("Skeleton3D", true, false) as Skeleton3D
	if hskel != null: hhand = _find_hand(hskel)


func _ione() -> void:
	ione = (load("res://hero/ione.glb") as PackedScene).instantiate(); add_child(ione)
	var m := _body_mat(Color(0.62, 0.07, 0.12), Color(0.99, 0.9, 0.9), 0.55, 0.12)
	m.set_shader_parameter("rim_col", Color(1.0, 0.62, 0.55)); m.set_shader_parameter("shade_mul", Color(0.8, 0.66, 0.78))
	_apply_mat(ione, m); ione_mats = [m]
	_set_layer(ione, L_OTHER, false)
	iap = ione.find_child("AnimationPlayer", true, false) as AnimationPlayer
	_prep_anims(iap)
	iap.play("rise"); iap.seek(0.0, true); iap.pause(); ione_clip = "rise"
	iskel = ione.find_child("Skeleton3D", true, false) as Skeleton3D
	if iskel != null: ihand = _find_hand(iskel)
	_glow(Vector3(0, 1.0, 0), Vector2(1.6, 2.4), Color(1.0, 0.45, 0.4), 0.22, L_OTHER, ione)


func _hand_pos(sk: Skeleton3D, bone: int, body: Node3D) -> Vector3:
	if sk == null or bone < 0: return body.global_position + Vector3(0, 0.9, 0)
	return (sk.global_transform * sk.get_bone_global_pose(bone)).origin


# ------------------------------------------------------------------ the screen

func _hud() -> void:
	var cl := CanvasLayer.new(); add_child(cl)
	hud = Control.new(); hud.set_anchors_preset(Control.PRESET_FULL_RECT); hud.mouse_filter = Control.MOUSE_FILTER_IGNORE; cl.add_child(hud)
	joy_draw = Control.new(); joy_draw.set_anchors_preset(Control.PRESET_FULL_RECT); joy_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joy_draw.draw.connect(_draw_joy); hud.add_child(joy_draw)
	var vg := ColorRect.new(); vg.set_anchors_preset(Control.PRESET_FULL_RECT); vg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vsh := Shader.new(); vsh.code = "shader_type canvas_item;\nvoid fragment(){ vec2 q = UV - 0.5; q.x *= 1.25; float v = smoothstep(0.32, 0.85, length(q)); COLOR = vec4(0.42, 0.26, 0.34, v * 0.34); }"
	var vmt := ShaderMaterial.new(); vmt.shader = vsh; vg.material = vmt; hud.add_child(vg); hud.move_child(vg, 0)
	slot_draw = Control.new(); slot_draw.set_anchors_preset(Control.PRESET_FULL_RECT); slot_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot_draw.draw.connect(_draw_slot); hud.add_child(slot_draw)
	var fv := FontVariation.new(); fv.base_font = load("res://fonts/CormorantGaramond-Variable.ttf"); fv.variation_opentype = {"wght": 520}
	title = Label.new(); title.text = "EIDOLON"; title.add_theme_font_override("font", fv)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; title.set_anchors_preset(Control.PRESET_FULL_RECT)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; title.add_theme_color_override("font_color", Color(1, 0.97, 0.94))
	title.add_theme_color_override("font_shadow_color", Color(0.45, 0.32, 0.42, 0.35)); title.add_theme_constant_override("shadow_offset_y", 2)
	title.modulate.a = 0.0; title.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.add_child(title)
	hint = Label.new(); hint.text = "touch the screen"; hint.add_theme_font_override("font", fv)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; hint.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hint.add_theme_color_override("font_color", Color(1, 0.97, 0.94, 0.9))
	hint.add_theme_color_override("font_shadow_color", Color(0.4, 0.28, 0.36, 0.45)); hint.add_theme_constant_override("shadow_offset_y", 1)
	hint.modulate.a = 0.0; hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(hint)
	fade = ColorRect.new(); fade.color = Color(1, 0.97, 0.95, 1.0); fade.set_anchors_preset(Control.PRESET_FULL_RECT); fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(fade)
	_layout_hud()
	get_viewport().size_changed.connect(_layout_hud)


func _layout_hud() -> void:
	var vs := get_viewport().get_visible_rect().size
	var u := minf(vs.x, vs.y)
	title.add_theme_font_size_override("font_size", int(u * 0.13))
	title.offset_top = -vs.y * 0.36; title.offset_bottom = -vs.y * 0.36
	hint.add_theme_font_size_override("font_size", int(u * 0.045))
	hint.offset_top = -u * 0.17; hint.offset_bottom = -u * 0.08


func _draw_joy() -> void:
	if touch_id < 0 or state != "free": return
	var u := minf(get_viewport().get_visible_rect().size.x, get_viewport().get_visible_rect().size.y)
	var r := u * 0.09
	joy_draw.draw_arc(joy_o, r, 0, TAU, 48, Color(1, 1, 1, 0.3), 2.0, true)
	joy_draw.draw_circle(joy_o + joy_v * r, r * 0.28, Color(1, 1, 1, 0.38))


func _draw_slot() -> void:
	# the thing she carries, in a round slot at the top right; it breathes when it can be used here
	if item == "" or state == "end": return
	var vs := get_viewport().get_visible_rect().size; var u := minf(vs.x, vs.y)
	var r := u * 0.062; var c := Vector2(vs.x - u * 0.1, u * 0.1)
	var ready := _action_ready() != ""
	var pulse := 0.5 + 0.5 * sin(t * 4.0) if ready else 0.0
	slot_draw.draw_circle(c, r * (1.0 + pulse * 0.08), Color(1, 1, 1, 0.16 + pulse * 0.12))
	slot_draw.draw_arc(c, r * (1.0 + pulse * 0.08), 0, TAU, 48, Color(1, 1, 1, 0.5 + pulse * 0.3), 2.0, true)
	var clay := Color(0.78, 0.4, 0.27)
	if item == "amphora":
		var sc := r * 1.45
		var prof := [[0.08, -0.48], [0.06, -0.36], [0.13, -0.24], [0.2, -0.08], [0.19, 0.09], [0.13, 0.22], [0.06, 0.34], [0.04, 0.44], [0.09, 0.48]]
		var pts := PackedVector2Array()
		for p in prof: pts.append(c + Vector2(p[0], -p[1]) * sc)
		for i in range(prof.size() - 1, -1, -1): pts.append(c + Vector2(-prof[i][0], -prof[i][1]) * sc)
		slot_draw.draw_colored_polygon(pts, clay)
		for s in [-1.0, 1.0]:
			slot_draw.draw_arc(c + Vector2(s * 0.12, -0.33) * sc, r * 0.14, 0, TAU, 16, clay, 2.0, true)
	elif item == "lamp":
		var pts := PackedVector2Array()
		for i in 24:
			var a := TAU * i / 24.0
			pts.append(c + Vector2(cos(a) * r * 0.42, sin(a) * r * 0.16) + Vector2(-r * 0.05, r * 0.22))
		slot_draw.draw_colored_polygon(pts, clay)
		slot_draw.draw_colored_polygon(PackedVector2Array([c + Vector2(r * 0.25, r * 0.12), c + Vector2(r * 0.55, r * 0.16), c + Vector2(r * 0.55, r * 0.26), c + Vector2(r * 0.25, r * 0.3)]), clay)
		slot_draw.draw_circle(c + Vector2(r * 0.55, -r * 0.05), r * 0.16, Color(1.0, 0.8, 0.45, 0.85))
		slot_draw.draw_circle(c + Vector2(r * 0.55, -r * 0.12), r * 0.08, Color(1.0, 0.95, 0.8, 0.95))


func _input(ev: InputEvent) -> void:
	var u := minf(get_viewport().get_visible_rect().size.x, get_viewport().get_visible_rect().size.y)
	if ev is InputEventScreenTouch:
		var st := ev as InputEventScreenTouch
		if st.pressed and touch_id < 0:
			touch_id = st.index; joy_o = st.position; joy_v = Vector2.ZERO
			touch_t0 = t; touch_p0 = st.position; touch_moved = 0.0; hold_done = false
			_on_touch()
		elif not st.pressed and st.index == touch_id:
			touch_id = -1; joy_v = Vector2.ZERO
			if t - touch_t0 < 0.32 and touch_moved < u * 0.035 and not hold_done: _on_tap()
		joy_draw.queue_redraw()
	elif ev is InputEventScreenDrag:
		var sd := ev as InputEventScreenDrag
		if sd.index == touch_id:
			touch_moved = maxf(touch_moved, sd.position.distance_to(touch_p0))
			var d := sd.position - joy_o; var r := u * 0.09
			if d.length() > r * 1.6: joy_o = sd.position - d.normalized() * r * 1.6; d = sd.position - joy_o      # (the ring follows the thumb)
			joy_v = d / r
			if joy_v.length() > 1.0: joy_v = joy_v.normalized()
			joy_draw.queue_redraw()
	elif ev is InputEventKey:
		var k := ev as InputEventKey
		if k.keycode in [KEY_E, KEY_SPACE, KEY_ENTER]:
			if k.pressed and not k.echo: key_t0 = t; hold_done = false; _on_touch()
			elif not k.pressed:
				if key_t0 >= 0.0 and t - key_t0 < 0.32 and not hold_done: _on_tap()
				key_t0 = -1.0
		elif k.pressed and not k.echo: _on_touch()


func _on_touch() -> void:
	_music_unlock()
	if state == "kneel" and state_t > 1.2: _begin_rise()
	elif state == "end" and end_t > 9.0: get_tree().reload_current_scene()


func _on_tap() -> void:
	var a := _action_ready()
	if a == "pour": _pour_start()
	elif a == "give": _give_start()


func _on_hold() -> void:
	_on_tap()


func _action_ready() -> String:
	if state != "free": return ""
	if item == "amphora" and Vector2(pos.x - POUR_AT.x, pos.z - POUR_AT.z).length() < 2.9: return "pour"
	if item == "lamp" and Vector2(pos.x - FOUNTAIN.x, pos.z - FOUNTAIN.z).length() < 4.6: return "give"
	return ""


# ------------------------------------------------------------------ music: the Theme as she wakes, the still sea's
# piece on after it, the Lament from the gate of light

func _music_setup() -> void:
	for i in 2:
		var p := AudioStreamPlayer.new(); p.volume_db = -80.0; add_child(p); mus.append(p)
	if OS.get_environment("NO_MUSIC") == "1": mus = []


func _music_unlock() -> void:
	if mus_name == "" and not mus.is_empty(): _music_to("theme", 0.0, 2.0)


func _music_to(nm: String, from := 0.0, fade_s := 4.0) -> void:
	if mus.is_empty() or nm == mus_name: return
	mus_name = nm
	var old: AudioStreamPlayer = mus[mus_cur]; mus_cur = 1 - mus_cur
	var p: AudioStreamPlayer = mus[mus_cur]
	var s: AudioStream = load("res://music/%s.ogg" % nm)
	if s is AudioStreamOggVorbis: (s as AudioStreamOggVorbis).loop = false
	p.stream = s; p.volume_db = -40.0; p.play(from)
	var tw := create_tween(); tw.set_parallel(true)
	tw.tween_property(p, "volume_db", -3.0, fade_s).set_trans(Tween.TRANS_SINE)
	if old.playing: tw.tween_property(old, "volume_db", -60.0, fade_s).set_trans(Tween.TRANS_SINE)
	tw.chain().tween_callback(func(): if old != mus[mus_cur]: old.stop())


func _music_tick() -> void:
	if mus.is_empty() or mus_name == "": return
	var p: AudioStreamPlayer = mus[mus_cur]
	if not p.playing or (p.stream != null and p.get_playback_position() > p.stream.get_length() - 4.5):
		if mus_name == "theme": _music_to("still_sea", 0.0, 4.0)
		elif mus_name == "still_sea": _music_to("theme", 0.0, 4.0)


# ------------------------------------------------------------------ where she may walk

func _in(r: Array, x: float, z: float) -> bool:
	return x >= r[0] and x <= r[1] and z >= r[2] and z <= r[3]


func ground(x: float, z: float) -> float:
	for b in blockers:
		if Vector2(x - b[0], z - b[1]).length() < float(b[2]): return NAN
	for f in FLOORS:
		if _in(f, x, z): return 0.0
	if _in(STUMP_N, x, z) or _in(STUMP_F, x, z): return 0.0
	if bridge_k > 0.55 and _in(BRIDGE, x, z): return 0.0
	if door_open > 0.6 and _in(DOORWAY, x, z): return 0.0
	if gate_open > 0.6 and _in(BEYOND, x, z): return 0.0
	return NAN


func _try_move(d: Vector3) -> void:
	for cand in [d, Vector3(d.x, 0, 0), Vector3(0, 0, d.z)]:
		var np: Vector3 = pos + cand
		if is_nan(ground(np.x, np.z)): continue
		pos.x = np.x; pos.z = np.z
		return


# ------------------------------------------------------------------ each frame

func _process(dt: float) -> void:
	dt = minf(dt, 0.1)
	t += dt; state_t += dt
	RenderingServer.global_shader_parameter_set("t_game", t)
	match state:
		"kneel":
			calm = 1.0; RenderingServer.global_shader_parameter_set("calm", calm)
			title.modulate.a = clampf((state_t - 0.6) / 2.0, 0.0, 1.0)
			hint.modulate.a = clampf((state_t - 2.5) / 1.5, 0.0, 0.8)
			fade.color.a = maxf(0.0, 1.0 - state_t / 2.2)
			_intro_cam(dt)
			if auto and state_t > 2.0: _begin_rise()
		"rise":
			title.modulate.a = maxf(0.0, title.modulate.a - dt * 0.5); hint.modulate.a = maxf(0.0, hint.modulate.a - dt)
			fade.color.a = maxf(0.0, fade.color.a - dt)
			var L := hap.get_animation("rise").length
			var k := clampf(hap.current_animation_position / L, 0.0, 1.0)
			_intro_cam(dt, smoothstep(0.25, 1.0, k))
			if not hap.is_playing() or hap.current_animation_position >= L - 0.05:
				state = "free"; state_t = 0.0; hap.play("idle", 0.4)
				hint.text = "drag to walk"
		"free":
			_free(dt)
		"pour":
			_pour(dt)
		"give":
			_give(dt)
		"end":
			_end(dt)
	_hold_tick()
	_hints(dt)
	_record()
	_ione_tick(dt)
	_world_tick(dt)
	_items_tick(dt)
	_refl_cam()
	_music_tick()
	sky.global_position = cam.global_position
	pano.global_position = cam.global_position
	hero.global_transform = Transform3D(Basis(Vector3.UP, yaw), pos)
	slot_draw.queue_redraw()
	for k in shots.keys():
		if t >= float(shots[k]): _shot(k); shots.erase(k)
	if quit_at > 0.0 and t >= quit_at: get_tree().quit()


func _hold_tick() -> void:
	# a touch held still, or a key held: a hold
	if hold_done: return
	var held := false
	if touch_id >= 0 and t - touch_t0 > 0.45 and touch_moved < minf(get_viewport().get_visible_rect().size.x, get_viewport().get_visible_rect().size.y) * 0.035: held = true
	if key_t0 >= 0.0 and t - key_t0 > 0.45: held = true
	if held and _action_ready() != "":
		hold_done = true; _on_hold()


func _hints(dt: float) -> void:
	var want := ""
	if state == "kneel": want = "touch the screen" if state_t > 2.5 else ""
	elif state == "free":
		if not moved_once and state_t > 1.0: want = "drag to walk"
		elif not bridge_on and Vector2(pos.x, pos.z + 24.0).length() < 3.4 and still_t < 0.5: want = "stand still, and look"
		elif _action_ready() == "pour": want = "tap to pour"
		elif _action_ready() == "give": want = "hold to give"
	if want != "" and hint.text != want and hint.modulate.a < 0.05: hint.text = want
	var on := want != "" and hint.text == want
	hint.modulate.a = move_toward(hint.modulate.a, 0.85 if on else 0.0, dt * (1.2 if on else 2.0))


func _begin_rise() -> void:
	print("IV puddles rise")
	state = "rise"; state_t = 0.0
	hap.speed_scale = 1.35; hap.play("rise"); hap.seek(0.0, true)


func _input_dir() -> Vector3:
	var inp := joy_v
	var kv := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
	for kk in [[KEY_A, Vector2(-1, 0)], [KEY_D, Vector2(1, 0)], [KEY_W, Vector2(0, -1)], [KEY_S, Vector2(0, 1)]]:
		if Input.is_physical_key_pressed(kk[0]): kv += kk[1]
	if kv.length() > 0.0: inp = kv.normalized()
	var f := Vector3(sin(cam_yaw), 0, cos(cam_yaw)); var r := Vector3(-f.z, 0, f.x)
	return r * inp.x + f * (-inp.y)


func _free(dt: float) -> void:
	var dir := _input_dir()
	if auto: dir = _auto_dir(dt)
	var amt := minf(dir.length(), 1.0)
	if amt > 0.05: moved_once = true
	_walk(dir, amt, dt)
	# stillness: the water settles, and what is beyond the glass shows
	if speed < 0.08: still_t += dt
	else: still_t = 0.0
	calm = move_toward(calm, 1.0 if still_t > 0.4 else 0.0, dt * (0.8 if still_t > 0.4 else 2.5))
	RenderingServer.global_shader_parameter_set("calm", calm)
	# the gorge: looking into the long puddle at its lip
	if not bridge_on and ione_mode == "mirror" and still_t > 1.1 and Vector2(pos.x, pos.z + 24.0).length() < 2.6:
		_bridge_show()
	# the lamp brought near the fountain: beyond the glass Ione comes round the basin to kneel on its far rim
	if item == "lamp" and ione_mode == "mirror" and Vector2(pos.x - FOUNTAIN.x, pos.z - FOUNTAIN.z).length() < 8.5: _fount_meet()
	# things to pick up: walking to them
	if item == "" and amph_state == "plinth" and Vector2(pos.x - AMPHORA_AT.x, pos.z - AMPHORA_AT.z).length() < 1.3: item = "amphora"; amph_state = "carried"
	if item == "" and lamp_state == "altar" and Vector2(pos.x - LAMP_AT.x, pos.z - LAMP_AT.z).length() < 1.3: item = "lamp"; lamp_state = "carried"
	# into the gate's light: the end
	if gate_open > 0.7 and pos.z < GATE_Z - 0.3: _end_start()
	_peek_tick(dt)
	_place_cam(false, dt)


func _walk(dir: Vector3, amt: float, dt: float) -> void:
	var target := MAX_SPEED * amt
	speed = move_toward(speed, target, dt * (3.5 if target > speed else 5.0))
	if amt > 0.05:
		var ty := atan2(dir.x, dir.z)
		yaw = lerp_angle(yaw, ty, 1.0 - exp(-dt * 7.0))
		var dd := absf(angle_difference(cam_yaw, yaw))
		if dd < 2.2: cam_yaw = lerp_angle(cam_yaw, yaw, 1.0 - exp(-dt * 0.9 * amt))
	if speed > 0.01:
		var mv := Vector3(sin(yaw), 0, cos(yaw)) * speed * dt
		if amt > 0.05: mv = dir.normalized() * speed * dt
		var before := pos
		_try_move(mv)
		if (pos - before).length() < mv.length() * 0.2: speed *= 0.5
	pos.y = 0.0
	if speed > 0.15:
		if hap.current_animation != "walk": hap.play("walk", 0.3)
		hap.speed_scale = clampf(speed / 1.15, 0.5, 2.0)
	else:
		if hap.current_animation != "idle": hap.play("idle", 0.35)
		hap.speed_scale = 1.0
	# her steps: in a puddle they ring out over it; on the bridge of light, a ring of light
	if speed > 0.3:
		step_t -= dt
		if step_t <= 0.0:
			step_t = 0.42 / clampf(speed / 1.2, 0.7, 1.6)
			if _in_puddle(pos.x, pos.z): _ripple(pos.x, pos.z, 1.0)
			if bridge_on and _in(BRIDGE, pos.x, pos.z) and pos.z < -26.9 and pos.z > -34.8: _ring(pos)


func _in_puddle(x: float, z: float) -> bool:
	for i in PUDDLES.size():
		var p: Array = PUDDLES[i]
		var f := pour_fill if i == P_WALL else 1.0
		if f > 0.05 and Vector2((x - p[0]) / (p[2] * f), (z - p[1]) / (p[3] * f)).length() < 1.0: return true
	return false


func _peek_tick(dt: float) -> void:
	# standing still at a puddle, the eye comes down over it to look in
	var want := false
	if state == "pour": want = true; _peek_pose(P_WALL)
	elif state == "give": want = true; _peek_pose(-1)
	elif still_t > 0.65:
		var best := 99.0
		for i in PUDDLES.size():
			var p: Array = PUDDLES[i]
			if i == P_WALL and pour_fill < 0.5: continue
			var c := Vector2(p[0], p[1]); var dv := Vector2(pos.x, pos.z) - c
			var reach := maxf(p[2], p[3]) + 1.5
			if i != P_GORGE and i != P_WALL and still_t < 1.0: continue
			if dv.length() < reach and dv.length() < best:
				best = dv.length(); want = true
				_peek_pose(i)
		if not want and Vector2(pos.x - FOUNTAIN.x, pos.z - FOUNTAIN.z).length() < 4.4:
			want = true; _peek_pose(-1)
	peek = move_toward(peek, 1.0 if want else 0.0, dt * (0.9 if want else 1.6))


func _peek_pose(i: int) -> void:
	if i == P_GORGE:      # (low over the water, looking along it: the bridge's reflection lies near the far edge)
		peek_eye = Vector3(pos.x * 0.4 + 1.55, 0.82, -22.75); peek_look = Vector3(-0.35, 0.22, -29.5)
	elif i == P_WALL:
		peek_eye = Vector3(0.95, 1.55, -45.5); peek_look = Vector3(0.0, 0.25, -49.9)
	elif i == -1:
		peek_eye = Vector3(1.1, 2.0, -57.6); peek_look = Vector3(0.0, 0.4, -62.6)
	else:
		var p: Array = PUDDLES[i]
		var c := Vector3(p[0], 0.0, p[1])
		var away := Vector3(pos.x - c.x, 0, pos.z - c.z)
		if away.length() < 0.3: away = -Vector3(sin(yaw), 0, cos(yaw))
		away = away.normalized()
		# from beyond the puddle, looking back at her across it: in the water, not her, Ione
		var side := Vector3(-away.z, 0, away.x)
		peek_eye = c - away * (maxf(p[2], p[3]) + 2.5) + side * 0.9 + Vector3(0, 1.15, 0)
		peek_look = c + away * 0.45 + Vector3(0, 0.35, 0)


func _place_cam(snap := false, dt := 0.016) -> void:
	var vs := get_viewport().get_visible_rect().size
	var portrait := vs.y > vs.x
	cam.keep_aspect = Camera3D.KEEP_WIDTH if portrait else Camera3D.KEEP_HEIGHT
	cam.fov = 66.0 if portrait else 52.0
	var f := Vector3(sin(cam_yaw), 0, cos(cam_yaw))
	var back := 5.4 if portrait else 4.6
	var eye := pos + Vector3(0, 2.15, 0) - f * back
	var look := pos + Vector3(0, 0.85, 0) + f * 2.4
	var k := smoothstep(0.0, 1.0, peek)
	eye = eye.lerp(peek_eye, k); look = look.lerp(peek_look, k)
	if snap: cam_eye = eye; cam_look = look
	else:
		cam_eye = cam_eye.lerp(eye, 1.0 - exp(-dt * 3.2)); cam_look = cam_look.lerp(look, 1.0 - exp(-dt * 4.0))
	cam.global_transform = Transform3D(Basis.looking_at(cam_look - cam_eye, Vector3.UP), cam_eye)


func _intro_cam(dt: float, k := 0.0) -> void:
	# at first, from beyond the puddle before her: she kneels at its edge, and in it, Ione
	var front := Vector3(sin(yaw), 0, cos(yaw))
	var side := Vector3(-front.z, 0, front.x)
	var e0 := pos + front * 4.0 + side * 1.15 + Vector3(0, 0.92, 0)
	var l0 := pos + front * 0.9 + Vector3(0, 0.22, 0)
	var vs := get_viewport().get_visible_rect().size
	var portrait := vs.y > vs.x
	cam.keep_aspect = Camera3D.KEEP_WIDTH if portrait else Camera3D.KEEP_HEIGHT
	cam.fov = 66.0 if portrait else 52.0
	var f := Vector3(sin(cam_yaw), 0, cos(cam_yaw))
	var e1 := pos + Vector3(0, 2.15, 0) - f * (5.4 if portrait else 4.6)
	var l1 := pos + Vector3(0, 0.85, 0) + f * 2.4
	var kk := smoothstep(0.0, 1.0, k)
	var mid := pos + side * 5.2 + front * 1.5 + Vector3(0, 1.3, 0)      # (round her side, not through her)
	var a := e0.lerp(mid, kk); var b := mid.lerp(e1, kk); var eye := a.lerp(b, kk)
	var look := l0.lerp(l1, kk)
	eye.x += sin(t * 0.25) * 0.12 * (1.0 - kk); eye.y += sin(t * 0.31) * 0.04 * (1.0 - kk)
	cam_eye = eye; cam_look = look
	cam.global_transform = Transform3D(Basis.looking_at(look - eye, Vector3.UP), eye)


func _refl_cam() -> void:
	# the water's eye: the eye turned over about the water it looks into (the puddles' ground, or the fountain's water)
	var near_f := Vector2(cam_look.x - FOUNTAIN.x, cam_look.z - FOUNTAIN.z).length() < 6.0 or Vector2(pos.x - FOUNTAIN.x, pos.z - FOUNTAIN.z).length() < 5.0
	mirror_h = FOUNTAIN.y if near_f else 0.006
	RenderingServer.global_shader_parameter_set("mirror_h", mirror_h)
	var tr := cam.global_transform
	var o := tr.origin; var fw := -tr.basis.z; var up := tr.basis.y
	var o2 := Vector3(o.x, 2.0 * mirror_h - o.y, o.z); var f2 := Vector3(fw.x, -fw.y, fw.z); var u2 := Vector3(up.x, -up.y, up.z)
	rcam.global_transform = Transform3D(Basis.looking_at(f2, u2), o2)
	rcam.keep_aspect = cam.keep_aspect; rcam.fov = cam.fov; rcam.near = cam.near; rcam.far = cam.far
	var vs := get_viewport().get_visible_rect().size
	var sc := 0.5 if maxf(vs.x, vs.y) > 1700.0 else 0.75
	var want := Vector2i(maxi(64, int(vs.x * sc)), maxi(64, int(vs.y * sc)))
	if rvp.size != want: rvp.size = want


# ------------------------------------------------------------------ the amphora: pouring a window

func _pour_start() -> void:
	state = "pour"; pour_t = 0.0; speed = 0.0; amph_state = "pour"
	hap.play("idle", 0.3); hap.speed_scale = 1.0


func _pour(dt: float) -> void:
	pour_t += dt
	# to the spot before the wall, facing it
	var d := Vector2(POUR_AT.x - pos.x, POUR_AT.z - pos.z)
	if pour_t < 1.2 and d.length() > 0.05:
		var mv := d.normalized() * minf(d.length(), 1.2 * dt); pos.x += mv.x; pos.z += mv.y
		if hap.current_animation != "walk": hap.play("walk", 0.25)
		hap.speed_scale = 0.8
	elif hap.current_animation != "idle": hap.play("idle", 0.35); hap.speed_scale = 1.0
	yaw = lerp_angle(yaw, PI, 1.0 - exp(-dt * 5.0)); cam_yaw = lerp_angle(cam_yaw, PI, 1.0 - exp(-dt * 3.0))
	pour_fill = smoothstep(1.4, 4.4, pour_t)
	if pour_t > 1.4 and pour_t < 4.2 and fmod(pour_t, 0.35) < dt: _ripple(0.0, -48.25, 0.8)
	if pour_t > 2.4 and ione_mode == "mirror": _door_show()
	if pour_t > 5.0:
		state = "free"; state_t = 0.0; item = ""; amph_state = "down"
		amphora.global_transform = Transform3D(Basis(Vector3.UP, 0.6), pos + Vector3(-0.85, 0.0, -0.35))
		still_t = 1.0
	_peek_tick(dt)
	_place_cam(false, dt)


# ------------------------------------------------------------------ the lamp: passed through the water

func _give_start() -> void:
	state = "give"; give_t = -1.0; speed = 0.0; lamp_state = "give"
	if ione_mode == "mirror": _fount_meet()


func _fount_meet() -> void:
	# round the basin, then up onto its far rim, where she kneels facing her across the water; then to the gate
	ione_mode = "lead"; ione_wait = ""
	var sx := 3.0 if ione_pos.x >= 0.0 else -3.0
	ione_path = [[Vector3(sx, 0.0, -61.0), ""], [Vector3(sx, 0.0, -65.5), ""], [Vector3(sx * 0.12, 0.0, -66.0), ""], [Vector3(0.0, 0.6, -65.28), "kneel"],
		[Vector3(0.0, 0.6, -65.28), "rise"], [Vector3(0.0, 0.0, -66.3), ""], [Vector3(0.0, 0.0, -70.5), ""], [Vector3(0.0, 0.0, -74.3), "gate"]]


func _give(dt: float) -> void:
	var d := Vector2(GIVE_AT.x - pos.x, GIVE_AT.z - pos.z)
	if give_t < 0.0:
		# to the basin's rim first
		if d.length() > 0.06:
			var mv := d.normalized() * minf(d.length(), 1.3 * dt); pos.x += mv.x; pos.z += mv.y
			yaw = lerp_angle(yaw, atan2(d.x, d.y), 1.0 - exp(-dt * 6.0))
			if hap.current_animation != "walk": hap.play("walk", 0.25)
			hap.speed_scale = 0.85
		else:
			give_t = 0.0; hap.play("kneel", 0.5); hap.speed_scale = 1.0
	elif give_t < 1.0 and not (ione_mode == "lead" and ione_wait == "kneel"):
		give_t = minf(give_t + dt, 0.6)      # (she waits, the lamp in her hands, until Ione kneels across the water)
	else:
		give_t += dt
		if give_t > 9.0 and hap.current_animation == "kneel":
			hap.play("rise", 0.4); hap.speed_scale = 2.2; hap.seek(2.4, true)
		if give_t > 9.0 and (hap.current_animation != "rise" or not hap.is_playing()):
			state = "free"; state_t = 0.0; hap.play("idle", 0.4); hap.speed_scale = 1.0
	yaw = lerp_angle(yaw, PI, 1.0 - exp(-dt * 4.0)) if give_t >= 0.0 else yaw
	cam_yaw = lerp_angle(cam_yaw, PI, 1.0 - exp(-dt * 3.0))
	_peek_tick(dt)
	_place_cam(false, dt)


func _items_tick(dt: float) -> void:
	# the amphora: on its plinth, at her side, pouring, set down
	if amph_state == "carried":
		var h := _hand_pos(hskel, hhand, hero)
		amphora.global_transform = Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, 0.12), h + Vector3(0, -0.5, 0))
	elif amph_state == "pour":
		var fwd := Vector3(sin(yaw), 0, cos(yaw)); var right := Vector3(-fwd.z, 0, fwd.x)
		var tilt := smoothstep(0.5, 1.4, pour_t) * (1.0 - smoothstep(4.2, 4.9, pour_t))
		var base := pos + fwd * 0.42 + Vector3(0, 0.82, 0) + right * 0.12
		var b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -tilt * 1.9)
		amphora.global_transform = Transform3D(b, base - b * Vector3(0, 0.3, 0))
		var spout: Vector3 = amphora.global_transform * Vector3(0, 0.62, 0)
		var on := tilt > 0.85 and pour_t < 4.3
		amph_stream.visible = on
		if on:
			var land := Vector3(spout.x, 0.0, spout.z) + fwd * 0.08
			var mid := (spout + land) * 0.5; var len := spout.y
			amph_stream.global_transform = Transform3D(Basis(Vector3.UP, yaw + PI * 0.5).scaled(Vector3(1, len, 1)), mid)
			(amph_stream.material_override as ShaderMaterial).set_shader_parameter("k", 1.0)
	else:
		amph_stream.visible = false
	# the lamp: on its altar, in her hand, given down through the water, in Ione's hand
	if lamp_state == "carried":
		lamp.global_transform = Transform3D(Basis(Vector3.UP, yaw - PI * 0.5), _hand_pos(hskel, hhand, hero) + Vector3(0, 0.02, 0))
	elif lamp_state == "give":
		var g := maxf(give_t, 0.0)
		var hand := _hand_pos(hskel, hhand, hero)
		var over := Vector3(0.0, 0.95, -61.6); var surf := Vector3(0.0, FOUNTAIN.y, -61.75)
		var p := hand.lerp(over, smoothstep(0.6, 2.4, g)).lerp(surf, smoothstep(2.6, 4.4, g))
		lamp.global_transform = Transform3D(Basis(Vector3.UP, -PI * 0.5), p)
		var gone := smoothstep(4.0, 4.6, g)
		lamp.scale = Vector3.ONE * (1.0 - gone * 0.999)
		if g > 4.0 and not lamp_twin.visible: lamp_twin.visible = true
		if g > 4.6: lamp.visible = false; item = ""
		if lamp_twin.visible:
			var ih := _hand_pos(iskel, ihand, ione)
			var k := smoothstep(4.0, 6.4, g)
			lamp_twin.global_transform = Transform3D(Basis(Vector3.UP, PI * 0.5), surf.lerp(ih + Vector3(0, 0.02, 0), k))
			if g > 6.6: lamp_state = "twin"
		if g > 4.0 and fmod(g, 0.5) < dt: _ripple(surf.x, surf.z, 0.7)
	elif lamp_state == "twin":
		lamp_twin.global_transform = Transform3D(Basis(Vector3.UP, ione_yaw - PI * 0.5), _hand_pos(iskel, ihand, ione) + Vector3(0, 0.02, 0))


# ------------------------------------------------------------------ Ione: half a second behind, or leading the way

func _record() -> void:
	hist.append([t, pos, yaw, hap.current_animation, hap.current_animation_position, hap.speed_scale])
	while hist.size() > 2 and float(hist[1][0]) < t - 3.0: hist.pop_front()


func _lagged() -> Array:
	var tt := t - LAG
	for i in range(hist.size() - 1, -1, -1):
		if float(hist[i][0]) <= tt:
			if i + 1 < hist.size():
				var a: Array = hist[i]; var b: Array = hist[i + 1]
				var w := clampf((tt - float(a[0])) / maxf(float(b[0]) - float(a[0]), 1e-4), 0.0, 1.0)
				return [(a[1] as Vector3).lerp(b[1], w), lerp_angle(float(a[2]), float(b[2]), w), a[3], a[4], a[5]]
			return [hist[i][1], hist[i][2], hist[i][3], hist[i][4], hist[i][5]]
	return [hist[0][1], hist[0][2], hist[0][3], hist[0][4], hist[0][5]]


func _ione_play(clip: String, blend := 0.3) -> void:
	if clip == "" or clip == ione_clip: return
	ione_clip = clip; iap.play(clip, blend)


func _ione_tick(dt: float) -> void:
	var lg := _lagged()
	match ione_mode:
		"mirror":
			ione_pos = lg[0]; ione_yaw = lg[1]
			_ione_play(String(lg[2]))
			if ione_clip == "rise" or ione_clip == "kneel":
				if String(lg[2]) == ione_clip: iap.seek(float(lg[3]), true)
				iap.speed_scale = 0.0
			else:
				iap.speed_scale = float(lg[4])
		"lead":
			_lead_step(dt)
		"rejoin":
			rejoin_t += dt
			var w := smoothstep(0.0, 1.0, rejoin_t / 1.4)
			ione_pos = ione_pos.lerp(lg[0], w); ione_yaw = lerp_angle(ione_yaw, float(lg[1]), w)
			_ione_play("walk" if ione_pos.distance_to(lg[0]) > 0.15 else String(lg[2]))
			iap.speed_scale = 1.0
			if rejoin_t > 1.4: ione_mode = "mirror"
		"hold":
			pass
	ione.global_transform = Transform3D(Basis(Vector3.UP, ione_yaw), ione_pos)
	(ione_mats[0] as ShaderMaterial).set_shader_parameter("glow", 0.12 + 0.05 * sin(t * 1.7))


func _lead_step(dt: float) -> void:
	# Ione walks her own way, beyond the glass, and waits where she must
	if ione_path.is_empty(): return
	var tgt: Vector3 = ione_path[0][0]; var key: String = ione_path[0][1]
	var d := Vector2(tgt.x - ione_pos.x, tgt.z - ione_pos.z)
	if d.length() > 0.06 and ione_wait == "":
		var sp := (2.3 if ione_path.size() > 4 else 1.1) * dt
		var stp := d.normalized() * minf(sp, d.length())
		ione_pos.x += stp.x; ione_pos.z += stp.y
		ione_pos.y = move_toward(ione_pos.y, tgt.y, dt * 1.2)
		ione_yaw = lerp_angle(ione_yaw, atan2(d.x, d.y), 1.0 - exp(-dt * 6.0))
		_ione_play("walk"); iap.speed_scale = 0.95
		return
	if ione_wait == "": ione_wait = key; _lead_arrive(key)
	if _lead_ok(ione_wait, dt):
		ione_wait = ""; ione_path.pop_front()
		if ione_path.is_empty(): ione_mode = "rejoin"; rejoin_t = 0.0


func _lead_arrive(key: String) -> void:
	if key == "kneel" or key == "door" or key.begins_with("wait") or key == "gate":
		_ione_play("kneel" if key == "kneel" else "idle", 0.5); iap.speed_scale = 1.0


func _lead_ok(key: String, dt: float) -> bool:
	# what she waits for, turned toward her
	if key == "": return true
	var to_her := Vector2(pos.x - ione_pos.x, pos.z - ione_pos.z)
	if key != "gate": ione_yaw = lerp_angle(ione_yaw, atan2(to_her.x, to_her.y), 1.0 - exp(-dt * 3.0))
	match key:
		"wait_bridge":
			if bridge_k < 0.01: bridge_k = 0.001
			return pos.z < -27.2 and bridge_k >= 1.0
		"wait_mid": return pos.z < -31.4
		"wait_far": return pos.z < -35.4
		"door":
			door_wait += dt
			return pos.z < -51.2
		"kneel":
			if lamp_state == "twin" and give_t > 7.2:
				_ione_play("rise", 0.4); iap.speed_scale = 2.2; iap.seek(2.4, true)
				return true
			return false
		"rise":
			return not iap.is_playing() or iap.current_animation_position > iap.get_animation("rise").length - 0.1
		"gate":
			ione_yaw = lerp_angle(ione_yaw, PI, 1.0 - exp(-dt * 3.0))
			if not gate_opening: gate_opening = true; _music_to("lament", 0.0, 5.0)
			return false
	return true


func _bridge_show() -> void:
	# the water has settled: beyond the glass the bridge is there; Ione steps out onto it, and waits for you
	bridge_on = true; ione_mode = "lead"; ione_wait = ""
	ione_path = [[Vector3(0.0, 0.0, -26.4), ""], [Vector3(0.0, 0.0, -29.2), "wait_bridge"], [Vector3(0.0, 0.0, -33.4), "wait_mid"],
		[Vector3(0.0, 0.0, -37.6), "wait_far"]]


func _door_show() -> void:
	# in the new puddle the wall has its doorway; Ione walks into it and stands there
	ione_mode = "lead"; ione_wait = ""
	ione_path = [[Vector3(0.6, 0.0, -49.6), ""], [Vector3(0.0, 0.0, -50.95), "door"], [Vector3(0.0, 0.0, -53.5), ""]]


# ------------------------------------------------------------------ the world's moments

func _ripple(x: float, z: float, k: float) -> void:
	ripples[rip_i] = Vector4(x, z, t, k); rip_i = (rip_i + 1) % ripples.size()


func _ring(at: Vector3) -> void:
	var r: Array = rings[ring_i]; ring_i = (ring_i + 1) % rings.size()
	(r[0] as MeshInstance3D).position = Vector3(at.x, 0.03, at.z); r[2] = 0.0


func _world_tick(dt: float) -> void:
	# the bridge's light, once the water has shown it
	if bridge_k > 0.0 and bridge_k < 1.0: bridge_k = minf(1.0, bridge_k + dt / 2.6)
	ghost_mat.set_shader_parameter("k", bridge_k)
	for r in rings:
		r[2] = float(r[2]) + dt
		(r[1] as ShaderMaterial).set_shader_parameter("age", r[2])
	# the doorway: its trace as Ione stands in it, then the stone goes into light
	var in_door := ione_mode == "lead" and ione_wait == "door"
	if in_door or door_trace > 0.0: door_trace = minf(1.0, door_trace + dt / 1.8)
	if door_trace >= 1.0 and door_open < 1.0: door_open = minf(1.0, door_open + dt / 2.6)
	trace_mat.set_shader_parameter("k", door_trace * (1.0 - smoothstep(0.6, 1.0, door_open) * 0.85))
	door_mat.set_shader_parameter("dissolve", door_open)
	(door_glow.material_override as ShaderMaterial).set_shader_parameter("k", sin(door_open * PI) * 1.2 + door_open * 0.25)
	# the gate: lit beyond the glass, opening here
	if gate_opening: fires_k = minf(1.0, fires_k + dt / 1.2)
	for f in fires: ((f as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("k", fires_k * (1.3 + sin(t * 9.0 + f.position.x) * 0.15))
	if gate_opening and fires_k >= 1.0 and gate_open < 1.0: gate_open = minf(1.0, gate_open + dt / 3.5)
	veil_mat.set_shader_parameter("open", smoothstep(0.0, 1.0, gate_open))
	(gate_glow.material_override as ShaderMaterial).set_shader_parameter("k", gate_open * (0.95 + sin(t * 1.3) * 0.08))
	# the puddles: as large as their water, their ripples
	var arr := PackedVector4Array()
	for i in PUDDLES.size():
		var p: Array = PUDDLES[i]
		var f := pour_fill if i == P_WALL else 1.0
		arr.append(Vector4(p[0], p[1], p[2] * f, p[3] * f))
	gmat.set_shader_parameter("puds", arr)
	pud_mats[P_WALL].set_shader_parameter("fill", maxf(pour_fill, 0.0))
	for m in pud_mats: (m as ShaderMaterial).set_shader_parameter("ripples", ripples)
	fount_mat.set_shader_parameter("ripples", ripples)
	motes.global_position = Vector3(pos.x, 0.1, pos.z - 5.0)
	var lf := lamp.find_child("flame", true, false) as MeshInstance3D
	if lf != null: (lf.material_override as ShaderMaterial).set_shader_parameter("k", 1.3 + sin(t * 11.0) * 0.15)


func _end_start() -> void:
	if state == "end": return
	state = "end"; end_t = 0.0
	hud.move_child(title, -1)
	print("IV puddles end")
	_music_to("lament", 0.0, 3.0)


func _end(dt: float) -> void:
	end_t += dt
	var d := Vector2(0.0 - pos.x, -78.2 - pos.z)
	if d.length() > 0.05:
		yaw = lerp_angle(yaw, atan2(d.x, d.y), 1.0 - exp(-dt * 5.0))
		var mv := d.normalized() * minf(d.length(), 0.9 * dt); pos.x += mv.x; pos.z += mv.y
		if hap.current_animation != "walk": hap.play("walk", 0.3)
		hap.speed_scale = 0.8
	else:
		if hap.current_animation != "idle": hap.play("idle", 0.5)
	_place_cam(false, dt)
	fade.color = Color(1, 0.97, 0.95, smoothstep(1.5, 5.0, end_t))
	title.add_theme_color_override("font_color", Color(0.42, 0.3, 0.38))
	title.add_theme_color_override("font_shadow_color", Color(1, 1, 1, 0.0))
	title.modulate.a = smoothstep(5.0, 7.5, end_t)


# ------------------------------------------------------------------ autoplay (for stills and checks)

const AUTO_PATH := [
	[0.3, -3.2], [1.5, -6.6], [1.7, -10.4], ["pause"], [-0.6, -12.2], [-1.1, -16.2], [0.4, -21.0], [0.0, -23.7], ["bridge"],
	[0.0, -29.0], [0.0, -33.0], [0.0, -37.0], [3.5, -39.5], ["take"], [1.2, -44.5], [0.0, -47.3], ["pour"], ["door"],
	[0.0, -50.9], [0.0, -52.6], [-4.0, -54.8], ["take"], [-1.2, -58.6], [0.0, -60.3], ["give"], ["gate"],
	[3.4, -62.0], [3.3, -66.5], [0.0, -71.5], [0.0, -76.8],
]


func _auto_dir(dt: float) -> Vector3:
	if auto_i >= AUTO_PATH.size(): return Vector3.ZERO
	var w: Array = AUTO_PATH[auto_i]
	if w[0] is String:
		var done := false
		match String(w[0]):
			"bridge": done = bridge_k >= 1.0 and ione_mode == "lead" and ione_wait == "wait_bridge"
			"take": done = item != ""
			"pour":
				if state == "free" and _action_ready() == "pour" and auto_wait <= 0.0: auto_wait = 1.0; _on_tap()
				done = amph_state == "down"
			"door": done = door_open >= 1.0
			"give":
				if state == "free" and _action_ready() == "give" and auto_wait <= 0.0: auto_wait = 1.0; _on_hold()
				done = lamp_state == "twin" and state == "free"
			"gate": done = gate_open >= 1.0
			"pause":
				auto_wait += dt * 2.0
				done = auto_wait > 2.9
		auto_wait = maxf(0.0, auto_wait - dt)
		if done: auto_i += 1; auto_wait = 0.0
		return Vector3.ZERO
	var d := Vector3(float(w[0]) - pos.x, 0, float(w[1]) - pos.z)
	if d.length() < 0.35: auto_i += 1; return Vector3.ZERO
	return d.normalized() * 0.75


func _checkpoint(cp: String) -> void:
	state = "free"; hap.play("idle"); title.modulate.a = 0.0; fade.color.a = 0.0; moved_once = true
	var at := {"gorge": [Vector3(0.0, 0.0, -23.7), 8], "court": [Vector3(0.0, 0.0, -37.0), 12], "wall": [Vector3(0.0, 0.0, -45.0), 15],
		"yard": [Vector3(0.0, 0.0, -52.6), 20], "fountain": [Vector3(-1.2, 0.0, -58.6), 23], "gate": [Vector3(3.4, 0.0, -62.0), 26]}
	if not at.has(cp): return
	pos = at[cp][0]; auto_i = at[cp][1]; yaw = PI; cam_yaw = PI
	if cp != "gorge": bridge_on = true; bridge_k = 1.0
	if cp in ["wall"]: item = "amphora"; amph_state = "carried"
	if cp in ["yard", "fountain", "gate"]:
		amph_state = "down"; amphora.global_transform = Transform3D(Basis(Vector3.UP, 0.6), Vector3(-0.85, 0.0, -47.6)); pour_fill = 1.0; door_trace = 1.0; door_open = 1.0
	if cp == "fountain": item = "lamp"; lamp_state = "carried"
	if cp == "gate":
		lamp_state = "twin"; lamp.visible = false; lamp_twin.visible = true; gate_opening = true; fires_k = 1.0; gate_open = 1.0
		ione_mode = "lead"; ione_path = [[Vector3(0.0, 0.0, -74.3), "gate"]]; ione_pos = Vector3(0, 0, -74.3)
	ione_pos = pos if ione_mode == "mirror" else ione_pos
	hist.clear(); _record(); _place_cam(true)


func _shot(nm: String) -> void:
	if shot_dir == "": return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(shot_dir.path_join(nm + ".png"))
	print("SHOT ", nm, " t=", snappedf(t, 0.1), " pos=", pos, " state=", state, " ione=", ione_mode, "/", ione_wait, " item=", item)
