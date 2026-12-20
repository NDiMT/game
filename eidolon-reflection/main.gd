## EIDOLON, the reflection: a prototype of the journey (the owner, 20/12: "an enchanting Journey, with beautiful
## music, with things that play a lot with the reflection").
##
## You are Theron's image of Ione inside the glass. In every still water you do not see yourself: you see the real
## world beyond the glass, and Ione in it, half a second behind you. Standing still lets the water settle and shows
## what is there; a bridge that is only in the reflection holds you along its line; a plate that is only in the water
## opens the veiled gate when she stands on it; at the end, palm to palm through the water.
##
## Layers: 1 the world (both eyes), 2 the other world (only the reflection's eye: Ione, the bridge, the whole temple,
## the plate, the motes), 3 her (only the eye), 4 the sea (only the eye).
## Run: godot --path eidolon-reflection        Autoplay and stills: -- auto, SHOTS="name@seconds,...", SHOT_DIR, QUIT_AT
extends Node3D

const L_ENV := 1
const L_OTHER := 2
const L_HERO := 4
const L_WATER := 8
const LAG := 0.5            # (how far behind her the reflection is)
const MAX_SPEED := 2.1
const F_H := 0.3
const SUN := Vector3(0.35, 0.32, -0.88)      # (toward the low sun: ahead of her and a little right; she walks into the light)
const PAL_MARBLE := ["f5e7e1", "decdd0", "c6b0bc", "9d8599"]
const PAL_ROCK := ["dcc3c0", "b99ea6", "947c8c", "6f5a6c"]      # (lighter than the levels' rock, in the dawn haze)
const PAL_STONE := ["f3e6e2", "d9c8cc", "b9a6b6", "94809a"]      # (the stones: marble, not brown rock (the owner, 20/12: "marble stones, not brown rocks"))
const PAL_GREEK := ["fbf3ee", "e6d8d9", "c9b7c4", "a491a8"]
const PAL_STATUE := ["fdf6f2", "efe2e0", "d3c0c9", "ab97ad"]
const STATUES := [      # [model, x, foot, z, height, turn]: models face their own +x; colossi rising out of the sea
	["observer_veiled", -30.0, -9.0, -46.0, 46.0, -62.0], ["statue_welcome", 36.0, -6.0, -70.0, 34.0, -118.0],
	["statue_standing", -22.0, -4.0, -95.0, 30.0, -80.0], ["statue_kneeling", 19.0, -3.0, 4.0, 13.0, -150.0],
	["statue_seated", -24.0, -4.0, -10.0, 18.0, -30.0],
	["statue_kneeling", -4.8, -0.9, -13.0, 2.6, -40.0], ["statue_welcome", 4.9, -0.9, -24.0, 3.0, -140.0],
]
const MISTS := [      # [x, z, width, height, strength]: banks of mist on the water, about the feet of what stands in it
	[-30.0, -46.0, 50.0, 12.0, 0.75], [36.0, -70.0, 44.0, 11.0, 0.75], [-22.0, -95.0, 40.0, 10.0, 0.7], [40.0, -30.0, 60.0, 12.0, 0.7],
	[19.0, 4.0, 26.0, 6.0, 0.6], [-24.0, -10.0, 30.0, 7.0, 0.65], [-9.0, -16.0, 10.0, 3.2, 0.45], [9.0, -16.0, 10.0, 3.2, 0.45],
	[0.0, -110.0, 160.0, 16.0, 0.7], [-7.0, -36.0, 12.0, 3.5, 0.5], [7.0, -36.0, 12.0, 3.5, 0.5], [0.0, -76.0, 30.0, 5.0, 0.55],
]

var walk := {}
var cam: Camera3D
var rvp: SubViewport
var rcam: Camera3D
var water_mat: ShaderMaterial
var sky: MeshInstance3D
var hero: Node3D
var hap: AnimationPlayer
var ione: Node3D
var iap: AnimationPlayer
var ione_mats: Array = []
var plate_mat: ShaderMaterial
var plate_glow: MeshInstance3D
var veil_mat: ShaderMaterial
var gate_glow: MeshInstance3D
var motes: CPUParticles3D
var end_glow: MeshInstance3D

var t := 0.0
var pos := Vector3.ZERO
var y_v := 0.0
var yaw := PI
var speed := 0.0
var state := "kneel"      # kneel, rise, free, end
var state_t := 0.0
var cam_yaw := PI
var cam_eye := Vector3.ZERO
var cam_look := Vector3.ZERO
var hist: Array = []
var ione_mode := "mirror"      # mirror, guide, rejoin, end
var ione_pos := Vector3.ZERO
var ione_yaw := PI
var ione_clip := ""
var guide_i := 0
var guide_pts: Array = []
var rejoin_t := 0.0
var calm := 0.0
var still_t := 0.0
var reveal := 0.0
var revealed := false
var gate_open := 0.0
var gate_opening := false
var plate_on := 0.0
var ripples := PackedVector4Array()
var rip_i := 0
var step_t := 0.0
var touch_id := -1
var joy_o := Vector2.ZERO
var joy_v := Vector2.ZERO
var hud: Control
var joy_draw: Control
var title: Label
var hint: Label
var fade: ColorRect
var mus: Array = []
var mus_cur := 0
var mus_name := ""
var moved_once := false
var auto := false
var auto_i := 0
var auto_hold := 0.0
var shots := {}
var shot_dir := ""
var quit_at := -1.0
var end_t := -1.0


func _ready() -> void:
	walk = JSON.parse_string(FileAccess.get_file_as_string("res://world/walk.json"))
	auto = "auto" in OS.get_cmdline_user_args()
	shot_dir = OS.get_environment("SHOT_DIR")
	for s in OS.get_environment("SHOTS").split(",", false):
		var kv := s.split("@"); if kv.size() == 2: shots[kv[0]] = float(kv[1])
	if OS.get_environment("QUIT_AT") != "": quit_at = float(OS.get_environment("QUIT_AT"))
	for i in 24: ripples.append(Vector4(0, 0, -100, 0))
	_env()
	_sky()
	_world()
	_sea()
	_hero()
	_ione()
	_gate()
	_plate()
	_far()
	_hud()
	_music_setup()
	var st: Array = walk.start
	pos = Vector3(st[0], st[1], st[2]); yaw = deg_to_rad(st[3]); cam_yaw = yaw
	_intro_cam(0.0, true)
	if OS.get_environment("SKIP") == "1": state = "free"; hap.play("idle"); _place_cam(true)
	var cp := OS.get_environment("CHECKPOINT")
	if cp != "":
		state = "free"; hap.play("idle"); title.modulate.a = 0.0; fade.color.a = 0.0; moved_once = true
		var at := {"strait": [Vector3(0.0, F_H, -27.8), 5], "cove": [Vector3(0.0, F_H, -42.4), 11], "gate": [Vector3(0.0, 1.95, -50.5), 17]}
		if at.has(cp):
			pos = at[cp][0]; auto_i = at[cp][1]; yaw = PI; cam_yaw = PI
			if cp != "strait": revealed = true; reveal = 1.0; calm = 1.0
			if cp == "gate": gate_open = 1.0; gate_opening = true
		hist.clear(); _place_cam(true)


# ------------------------------------------------------------------ the world

func _env() -> void:
	var we := WorldEnvironment.new(); var e := Environment.new()
	e.background_mode = Environment.BG_COLOR; e.background_color = Color(1.0, 0.9, 0.86)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	we.environment = e; add_child(we)
	var sd := SUN.normalized(); RenderingServer.global_shader_parameter_set("sun_dir", sd)
	var sun := DirectionalLight3D.new(); sun.name = "Sun"
	sun.shadow_enabled = true; sun.directional_shadow_max_distance = 45.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.shadow_blur = 1.5; sun.shadow_bias = 0.04; sun.shadow_normal_bias = 1.5
	sun.light_energy = 1.0
	add_child(sun)
	sun.global_transform = Transform3D(Basis.looking_at(-sd.normalized(), Vector3.UP), Vector3.ZERO)
	cam = Camera3D.new(); cam.cull_mask = L_ENV | L_HERO | L_WATER; cam.near = 0.1; cam.far = 2500.0; cam.current = true
	add_child(cam)
	rvp = SubViewport.new(); rvp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; rvp.size = Vector2i(640, 360)
	rvp.msaa_3d = Viewport.MSAA_DISABLED
	add_child(rvp)
	rcam = Camera3D.new(); rcam.cull_mask = L_ENV | L_OTHER; rcam.near = 0.1; rcam.far = 2500.0
	rvp.add_child(rcam); rcam.current = true


func _set_layer(n: Node, layer: int, shadows := true) -> void:
	if n is VisualInstance3D: (n as VisualInstance3D).layers = layer
	if n is GeometryInstance3D and not shadows: (n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in n.get_children(): _set_layer(c, layer, shadows)


func _stone_mat(pal: Array, ao_k := 0.6, veins := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/stone.gdshader")
	m.set_shader_parameter("c_top", Color(pal[0])); m.set_shader_parameter("c_lit", Color(pal[1]))
	m.set_shader_parameter("c_mid", Color(pal[2])); m.set_shader_parameter("c_dark", Color(pal[3]))
	m.set_shader_parameter("ao_k", ao_k); m.set_shader_parameter("veins", veins)
	return m


func _skin(n: Node, marble: Material, rock: Material) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		mi.material_override = rock if String(mi.name).to_lower().contains("rock") else marble
	for c in n.get_children(): _skin(c, marble, rock)


func _world() -> void:
	var real: Node3D = (load("res://world/real.glb") as PackedScene).instantiate()
	var stones := _stone_mat(PAL_STONE, 0.45, 0.35); stones.set_shader_parameter("water_fade", 1.1)
	add_child(real); _skin(real, _stone_mat(PAL_MARBLE, 0.5, 0.25), stones); _set_layer(real, L_ENV)
	var rk := real.find_child("rock", true, false)      # (no rock: the islands stand on stepped marble, as temples do)
	if rk != null: (rk as Node3D).visible = false
	_crepidoma()
	var greek: Node3D = (load("res://world/greek.glb") as PackedScene).instantiate()
	var gm_ := _stone_mat(PAL_GREEK, 0.5, 0.3); gm_.set_shader_parameter("water_fade", 4.0)
	add_child(greek); _skin(greek, gm_, gm_); _set_layer(greek, L_ENV)
	# the pediments: over the gate's portico, and over the great temple far off
	for pdv in [[Vector3(0.0, F_H + 1.65 + 8.6 + 1.15, -55.6), Vector3(3.0, 3.2, 12.6), PI * 0.5], [Vector3(40.0, 18.7, -20.5), Vector3(4.6, 7.4, 23.0), 0.0]]:
		var pd: Node3D = (load("res://props/pediment.glb") as PackedScene).instantiate()
		add_child(pd); _skin(pd, gm_, gm_); _set_layer(pd, L_ENV)
		pd.position = pdv[0]; pd.rotation.y = pdv[2]; pd.scale = pdv[1]
	# the thousand statues: colossi rising out of the sea, two in the shallows by her way
	var sm_ := _stone_mat(PAL_STATUE, 0.6, 0.0); sm_.set_shader_parameter("water_fade", 3.0)
	for st in STATUES:
		var s3: Node3D = (load("res://props/%s.glb" % st[0]) as PackedScene).instantiate()
		add_child(s3); _skin(s3, sm_, sm_); _set_layer(s3, L_ENV)
		var hgt: float = st[4]
		s3.scale = Vector3(hgt, hgt, hgt); s3.position = Vector3(st[1], st[2] + hgt * 0.5, st[3]); s3.rotation.y = deg_to_rad(st[5])
		if hgt > 8.0: _shadowless(s3)
	# soft banks of mist on the water, about the feet of what stands far off
	var mm := load("res://shaders/mist.gdshader")
	for i in MISTS.size():
		var m3 := MeshInstance3D.new(); var q3 := QuadMesh.new(); q3.size = Vector2(1, 1); m3.mesh = q3
		var mt3 := ShaderMaterial.new(); mt3.shader = mm; mt3.set_shader_parameter("seed", float(i) * 3.7); mt3.set_shader_parameter("k", MISTS[i][4])
		m3.material_override = mt3; m3.position = Vector3(MISTS[i][0], -0.2, MISTS[i][1]); m3.scale = Vector3(MISTS[i][2], MISTS[i][3], 1)
		m3.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m3); m3.layers = L_ENV
	var other: Node3D = (load("res://world/other.glb") as PackedScene).instantiate()
	var om := _stone_mat(["fbf1ec", "ead9d9", "d1bfca", "ab97a9"], 0.5, 0.25)
	om.set_shader_parameter("reveal_k", 1.0); om.set_shader_parameter("glow", 0.04); om.set_shader_parameter("water_fade", 1.2)
	var br: Array = walk.bridge
	om.set_shader_parameter("reveal_box", Vector4(br[0] - 0.7, minf(br[2], br[3]) - 0.8, br[1] + 0.7, maxf(br[2], br[3]) + 0.8))
	add_child(other); _skin(other, om, om); _set_layer(other, L_OTHER, false)
	# light motes that rise only in the reflection: you see them in the water, never in the air
	motes = CPUParticles3D.new(); motes.amount = 110; motes.lifetime = 9.0; motes.preprocess = 9.0
	motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; motes.emission_box_extents = Vector3(16, 0.2, 20)
	motes.direction = Vector3(0, 1, 0); motes.spread = 25.0; motes.gravity = Vector3(0, 0.05, 0)
	motes.initial_velocity_min = 0.12; motes.initial_velocity_max = 0.35
	motes.scale_amount_min = 0.06; motes.scale_amount_max = 0.16
	var q := QuadMesh.new(); q.size = Vector2(1, 1); motes.mesh = q
	var gm := ShaderMaterial.new(); gm.shader = load("res://shaders/glow.gdshader"); gm.set_shader_parameter("col", Color(1.0, 0.82, 0.6)); gm.set_shader_parameter("k", 1.6)
	motes.material_override = gm; motes.position = Vector3(0, 0.1, -14)
	add_child(motes); _set_layer(motes, L_OTHER, false)


func _shadowless(n: Node) -> void:
	if n is GeometryInstance3D: (n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in n.get_children(): _shadowless(c)


func _crepidoma() -> void:
	# under each floor, the stepped marble base of a temple going down into the water, its last step lost in it
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in walk.floors:
		var f: Dictionary = walk.floors[k]
		var poly: Array = f.xz; var h: float = f.h
		var c := Vector2.ZERO
		for p in poly: c += Vector2(p[0], p[1])
		c /= poly.size()
		var top := h - 0.04; var out := 0.0; var stepn := 0
		while top > -0.6 and stepn < 9:
			var rise := 0.34 if h > 1.0 else 0.3
			var bot := top - rise if top - rise > -0.6 else -2.6
			var ring: Array = []
			for p in poly:
				var v := Vector2(p[0], p[1]); var d := (v - c).normalized()
				ring.append(v + d * out)
			var ring2: Array = []
			for p in poly:
				var v := Vector2(p[0], p[1]); var d := (v - c).normalized()
				ring2.append(v + d * (out + 0.34))
			# the tread (from this ring out to the next) and the riser down from it
			for i in ring.size():
				var a: Vector2 = ring[i]; var b: Vector2 = ring[(i + 1) % ring.size()]
				var a2: Vector2 = ring2[i]; var b2: Vector2 = ring2[(i + 1) % ring.size()]
				if stepn > 0 or true:
					_quad(st, Vector3(a.x, top, a.y), Vector3(b.x, top, b.y), Vector3(b2.x, top, b2.y), Vector3(a2.x, top, a2.y))
				_quad(st, Vector3(a2.x, top, a2.y), Vector3(b2.x, top, b2.y), Vector3(b2.x, bot, b2.y), Vector3(a2.x, bot, a2.y))
			out += 0.34; top = bot; stepn += 1
	st.generate_normals()
	var mi := MeshInstance3D.new(); mi.mesh = st.commit()
	var m := _stone_mat(PAL_MARBLE, 0.0, 0.3); m.set_shader_parameter("water_fade", 1.0)
	mi.material_override = m; add_child(mi); mi.layers = L_ENV


func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	for v in [a, b, c, a, c, d]: st.set_color(Color(1, 1, 1)); st.add_vertex(v)


func _sky() -> void:
	sky = MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 1800.0; sm.height = 3600.0; sm.radial_segments = 48; sm.rings = 24
	sky.mesh = sm; var m := ShaderMaterial.new(); m.shader = load("res://shaders/sky.gdshader"); sky.material_override = m
	sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sky); sky.layers = L_ENV


func _sea() -> void:
	var mi := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(3000, 3000)
	mi.mesh = pm; mi.position = Vector3(0, 0, -35)
	water_mat = ShaderMaterial.new(); water_mat.shader = load("res://shaders/water.gdshader")
	water_mat.set_shader_parameter("refl_tex", rvp.get_texture())
	water_mat.set_shader_parameter("sea_mask", load("res://world/sea_mask.png"))
	mi.material_override = water_mat; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi); mi.layers = L_WATER


func _far() -> void:
	# the light far off, where the journey goes: a soft pillar rising out of the haze over the sea
	var gm := ShaderMaterial.new(); gm.shader = load("res://shaders/glow.gdshader"); gm.set_shader_parameter("col", Color(1.0, 0.95, 0.84)); gm.set_shader_parameter("k", 1.2)
	for sz in [[Vector3(70, 40, 1), 6.0], [Vector3(9, 420, 1), 200.0], [Vector3(26, 300, 1), 140.0]]:
		var g := MeshInstance3D.new(); var q := QuadMesh.new(); g.mesh = q; g.material_override = gm
		g.scale = sz[0]; g.position = Vector3(55, sz[1], -650); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(g); g.layers = L_ENV


# ------------------------------------------------------------------ her, and Ione in the water

func _load_body(path: String) -> Node3D:
	var b: Node3D = (load(path) as PackedScene).instantiate()
	add_child(b)
	return b


func _body_mat(bands: Color, marble: Color, rim: float, glow: float) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/hero.gdshader")
	m.set_shader_parameter("bands", bands); m.set_shader_parameter("marble", marble)
	m.set_shader_parameter("rim_k", rim); m.set_shader_parameter("glow", glow)
	return m


func _apply_mat(n: Node, m: Material, list: Array) -> void:
	if n is MeshInstance3D: (n as MeshInstance3D).material_override = m; list.append(n)
	for c in n.get_children(): _apply_mat(c, m, list)


func _prep_anims(ap: AnimationPlayer) -> void:
	for nm in ["walk", "idle"]:
		if ap.has_animation(nm): ap.get_animation(nm).loop_mode = Animation.LOOP_LINEAR


func _hero() -> void:
	hero = _load_body("res://hero/ione.glb")
	_apply_mat(hero, _body_mat(Color(0.76, 0.32, 0.235), Color(0.975, 0.965, 0.955), 0.3, 0.0), [])
	_set_layer(hero, L_HERO)
	hap = hero.find_child("AnimationPlayer", true, false) as AnimationPlayer
	_prep_anims(hap)
	hap.play("rise"); hap.seek(0.0, true); hap.pause()
	print("CLIPS ", hap.get_animation_list(), " rise=", hap.get_animation("rise").length, " walk=", hap.get_animation("walk").length)


func _ione() -> void:
	ione = _load_body("res://hero/ione.glb")
	var m := _body_mat(Color(0.62, 0.07, 0.12), Color(0.99, 0.9, 0.9), 0.55, 0.12)
	m.set_shader_parameter("rim_col", Color(1.0, 0.62, 0.55)); m.set_shader_parameter("shade_mul", Color(0.8, 0.66, 0.78))
	_apply_mat(ione, m, ione_mats); ione_mats = [m]
	_set_layer(ione, L_OTHER, false)
	iap = ione.find_child("AnimationPlayer", true, false) as AnimationPlayer
	_prep_anims(iap)
	iap.play("rise"); iap.seek(0.0, true); iap.pause(); ione_clip = "rise"
	var g := MeshInstance3D.new(); g.mesh = QuadMesh.new(); g.scale = Vector3(1.6, 2.4, 1)
	var gm := ShaderMaterial.new(); gm.shader = load("res://shaders/glow.gdshader"); gm.set_shader_parameter("col", Color(1.0, 0.45, 0.4)); gm.set_shader_parameter("k", 0.22)
	g.material_override = gm; g.position = Vector3(0, 1.0, 0); ione.add_child(g); g.layers = L_OTHER
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _gate() -> void:
	var gp: Array = walk.gate
	var vm := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(3.0, 8.4); q.subdivide_width = 10; q.subdivide_depth = 24
	vm.mesh = q; veil_mat = ShaderMaterial.new(); veil_mat.shader = load("res://shaders/veil.gdshader"); vm.material_override = veil_mat
	vm.position = Vector3(gp[0], gp[1] + 4.2, -55.6); vm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(vm); vm.layers = L_ENV
	gate_glow = MeshInstance3D.new(); gate_glow.mesh = QuadMesh.new(); gate_glow.scale = Vector3(6.0, 11.0, 1)
	var gm := ShaderMaterial.new(); gm.shader = load("res://shaders/glow.gdshader"); gm.set_shader_parameter("col", Color(1.0, 0.93, 0.8)); gm.set_shader_parameter("k", 0.0)
	gate_glow.material_override = gm; gate_glow.position = Vector3(gp[0], gp[1] + 4.2, -55.9)
	gate_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(gate_glow); gate_glow.layers = L_ENV


func _plate() -> void:
	var pl: Array = walk.plate
	var mi := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(pl[2] * 2.4, pl[2] * 2.4); mi.mesh = pm
	plate_mat = ShaderMaterial.new(); plate_mat.shader = load("res://shaders/plate.gdshader"); mi.material_override = plate_mat
	mi.position = Vector3(pl[0], 0.012, pl[1]); mi.rotation.y = 0.3; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi); mi.layers = L_OTHER
	plate_glow = MeshInstance3D.new(); plate_glow.mesh = QuadMesh.new(); plate_glow.scale = Vector3(2.6, 2.6, 1)
	var gm := ShaderMaterial.new(); gm.shader = load("res://shaders/glow.gdshader"); gm.set_shader_parameter("col", Color(1.0, 0.92, 0.78)); gm.set_shader_parameter("k", 0.35)
	plate_glow.material_override = gm; plate_glow.position = Vector3(pl[0], 0.35, pl[1]); plate_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(plate_glow); plate_glow.layers = L_OTHER
	end_glow = MeshInstance3D.new(); end_glow.mesh = QuadMesh.new(); end_glow.scale = Vector3(5, 5, 1)
	var em := ShaderMaterial.new(); em.shader = load("res://shaders/glow.gdshader"); em.set_shader_parameter("col", Color(1.0, 0.9, 0.85)); em.set_shader_parameter("k", 0.0)
	end_glow.material_override = em; var ep: Array = walk.end; end_glow.position = Vector3(ep[0], 0.6, ep[2] - 0.8)
	end_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(end_glow); end_glow.layers = L_OTHER


# ------------------------------------------------------------------ the screen

func _hud() -> void:
	var cl := CanvasLayer.new(); add_child(cl)
	hud = Control.new(); hud.set_anchors_preset(Control.PRESET_FULL_RECT); hud.mouse_filter = Control.MOUSE_FILTER_IGNORE; cl.add_child(hud)
	joy_draw = Control.new(); joy_draw.set_anchors_preset(Control.PRESET_FULL_RECT); joy_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joy_draw.draw.connect(_draw_joy); hud.add_child(joy_draw)
	var fv := FontVariation.new(); fv.base_font = load("res://fonts/CormorantGaramond-Variable.ttf"); fv.variation_opentype = {"wght": 500}
	title = Label.new(); title.text = "EIDOLON"; title.add_theme_font_override("font", fv)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; title.set_anchors_preset(Control.PRESET_FULL_RECT)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; title.add_theme_color_override("font_color", Color(1, 0.97, 0.94))
	title.add_theme_color_override("font_shadow_color", Color(0.45, 0.32, 0.42, 0.35)); title.add_theme_constant_override("shadow_offset_y", 2)
	title.modulate.a = 0.0; title.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.add_child(title)
	hint = Label.new(); hint.text = "touch the screen"; hint.add_theme_font_override("font", fv)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; hint.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hint.add_theme_color_override("font_color", Color(1, 0.97, 0.94, 0.85)); hint.modulate.a = 0.0; hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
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
	hint.add_theme_font_size_override("font_size", int(u * 0.04))
	hint.offset_top = -u * 0.17; hint.offset_bottom = -u * 0.08


func _draw_joy() -> void:
	if touch_id < 0 or state != "free": return
	var u := minf(get_viewport().get_visible_rect().size.x, get_viewport().get_visible_rect().size.y)
	var r := u * 0.09
	joy_draw.draw_arc(joy_o, r, 0, TAU, 48, Color(1, 1, 1, 0.22), 2.0, true)
	joy_draw.draw_circle(joy_o + joy_v * r, r * 0.28, Color(1, 1, 1, 0.3))


func _input(ev: InputEvent) -> void:
	var u := minf(get_viewport().get_visible_rect().size.x, get_viewport().get_visible_rect().size.y)
	if ev is InputEventScreenTouch:
		var st := ev as InputEventScreenTouch
		if st.pressed and touch_id < 0:
			touch_id = st.index; joy_o = st.position; joy_v = Vector2.ZERO
			_on_touch()
		elif not st.pressed and st.index == touch_id:
			touch_id = -1; joy_v = Vector2.ZERO
		joy_draw.queue_redraw()
	elif ev is InputEventScreenDrag:
		var sd := ev as InputEventScreenDrag
		if sd.index == touch_id:
			var d := sd.position - joy_o; var r := u * 0.09
			if d.length() > r * 1.6: joy_o = sd.position - d.normalized() * r * 1.6; d = sd.position - joy_o      # (the ring follows the thumb)
			joy_v = d / r
			if joy_v.length() > 1.0: joy_v = joy_v.normalized()
			joy_draw.queue_redraw()
	elif ev is InputEventKey and (ev as InputEventKey).pressed and not (ev as InputEventKey).echo:
		_on_touch()


func _on_touch() -> void:
	_music_unlock()
	if state == "kneel" and state_t > 1.2: _begin_rise()
	elif state == "end" and end_t > 9.0: get_tree().reload_current_scene()


# ------------------------------------------------------------------ music: the Theme as she wakes, the still sea's
# piece on after it, the Lament from the gate to the end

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

func _pip(p: Vector2, poly: Array) -> bool:
	var inside := false; var j := poly.size() - 1
	for i in poly.size():
		var a := Vector2(poly[i][0], poly[i][1]); var b := Vector2(poly[j][0], poly[j][1])
		if ((a.y > p.y) != (b.y > p.y)) and (p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x): inside = not inside
		j = i
	return inside


func ground(x: float, z: float) -> float:
	var p := Vector2(x, z)
	for r in walk.rocks:
		if p.distance_to(Vector2(r[0], r[1])) < float(r[2]) * 0.82: return NAN
	for c in walk.colonnade:
		if p.distance_to(Vector2(c[0], c[1])) < 0.55: return NAN
	if gate_open < 0.5 and z < -54.95 and z > -57.5 and absf(x) < 3.6: return NAN      # (the veiled gate, shut)
	for k in walk.floors:
		var f: Dictionary = walk.floors[k]
		if _pip(p, f.xz): return float(f.h)
	for fl in walk.flights:
		var a := Vector3(fl[0][0], fl[0][1], fl[0][2]); var b := Vector3(fl[1][0], fl[1][1], fl[1][2])
		var d := Vector2(b.x - a.x, b.z - a.z); var L := d.length(); var dn := d / L
		var q := p - Vector2(a.x, a.z); var tt := q.dot(dn) / L; var lat := absf(q.x * dn.y - q.y * dn.x)
		if tt > -0.02 and tt < 1.02 and lat < float(fl[2]) * 0.5: return lerpf(a.y, b.y, clampf(tt, 0.0, 1.0))
	for k in ["shallows", "cove", "lagoon"]:
		if _pip(p, walk[k]): return -0.12
	var br: Array = walk.bridge
	if reveal > 0.6 and x > br[0] and x < br[1] and z > minf(br[2], br[3]) - 0.3 and z < maxf(br[2], br[3]) + 0.3: return 0.0
	return NAN


func _try_move(d: Vector3) -> void:
	for cand in [d, Vector3(d.x, 0, 0), Vector3(0, 0, d.z)]:
		var np: Vector3 = pos + cand
		var g := ground(np.x, np.z)
		if is_nan(g): continue
		if g - pos.y > 0.55: continue
		pos.x = np.x; pos.z = np.z
		return


# ------------------------------------------------------------------ each frame

func _process(dt: float) -> void:
	dt = minf(dt, 0.1)
	t += dt; state_t += dt
	RenderingServer.global_shader_parameter_set("t_game", t)
	match state:
		"kneel":
			title.modulate.a = clampf((state_t - 0.6) / 2.0, 0.0, 1.0)
			hint.modulate.a = clampf((state_t - 2.5) / 1.5, 0.0, 0.8)
			fade.color.a = maxf(0.0, 1.0 - state_t / 2.2)
			_intro_cam(dt, false)
			if auto and state_t > 2.0: _begin_rise()
		"rise":
			title.modulate.a = maxf(0.0, title.modulate.a - dt * 0.5); hint.modulate.a = maxf(0.0, hint.modulate.a - dt)
			fade.color.a = maxf(0.0, fade.color.a - dt)
			var L := hap.get_animation("rise").length
			var k := clampf(hap.current_animation_position / L, 0.0, 1.0)
			_intro_cam(dt, false, smoothstep(0.25, 1.0, k))
			if not hap.is_playing() or hap.current_animation_position >= L - 0.05:
				state = "free"; state_t = 0.0; hap.play("idle", 0.4)
				hint.text = "drag to walk"
		"free":
			_free(dt)
			if not moved_once: hint.modulate.a = clampf(state_t - 1.0, 0.0, 0.8)
			else: hint.modulate.a = maxf(0.0, hint.modulate.a - dt * 0.6)
		"end":
			_end(dt)
	_record()
	_ione_tick(dt)
	_world_tick(dt)
	_refl_cam()
	_music_tick()
	sky.global_position = Vector3(cam.global_position.x, 0.0, cam.global_position.z)
	hero.global_transform = Transform3D(Basis(Vector3.UP, yaw), pos)
	for k in shots.keys():
		if t >= float(shots[k]): _shot(k); shots.erase(k)
	if quit_at > 0.0 and t >= quit_at: get_tree().quit()


func _begin_rise() -> void:
	state = "rise"; state_t = 0.0
	hap.speed_scale = 1.35; hap.play("rise"); hap.seek(0.0, true)


func _free(dt: float) -> void:
	var inp := joy_v
	var kv := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
	for kk in [[KEY_A, Vector2(-1, 0)], [KEY_D, Vector2(1, 0)], [KEY_W, Vector2(0, -1)], [KEY_S, Vector2(0, 1)]]:
		if Input.is_physical_key_pressed(kk[0]): kv += kk[1]
	if kv.length() > 0.0: inp = kv.normalized()
	var f := Vector3(sin(cam_yaw), 0, cos(cam_yaw)); var r := Vector3(-f.z, 0, f.x)
	var dir := r * inp.x + f * (-inp.y)
	if auto: dir = _auto_dir(dt)
	var amt := minf(dir.length(), 1.0)
	if amt > 0.05: moved_once = true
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
	var g := ground(pos.x, pos.z)
	if not is_nan(g): pos.y = lerpf(pos.y, g, 1.0 - exp(-dt * 14.0))
	# the walk, played as fast as she goes
	if speed > 0.15:
		if hap.current_animation != "walk": hap.play("walk", 0.3)
		hap.speed_scale = clampf(speed / 1.15, 0.5, 2.0)
	else:
		if hap.current_animation != "idle": hap.play("idle", 0.35)
		hap.speed_scale = 1.0
	# her steps on the water
	var in_water := pos.y < 0.08
	if in_water and speed > 0.3:
		step_t -= dt
		if step_t <= 0.0:
			var on_bridge := pos.y > -0.05 and pos.z < -30.9 and pos.z > -41.1
			_ripple(pos.x, pos.z, -1.1 if on_bridge else 1.0); step_t = 0.42 / clampf(speed / 1.2, 0.7, 1.6)
	elif in_water:
		step_t -= dt
		if step_t <= 0.0: _ripple(pos.x, pos.z, 0.3); step_t = 2.4
	# stillness: the water settles, and what is beyond the glass shows
	if speed < 0.08: still_t += dt
	else: still_t = 0.0
	var near_strait := pos.z < -26.5 and pos.z > -31.5
	if still_t > 0.5: calm = minf(1.0, calm + dt * (0.45 if near_strait else 0.3))
	elif not revealed: calm = maxf(0.0, calm - dt * 0.7)
	if near_strait and calm > 0.9 and not revealed: revealed = true; _guide_start()
	if revealed: reveal = minf(1.0, reveal + dt * 0.45); calm = maxf(calm, reveal)
	RenderingServer.global_shader_parameter_set("calm", calm)
	RenderingServer.global_shader_parameter_set("reveal", reveal)
	# the plate in the water: when her image stands on it
	var pl: Array = walk.plate
	var on_plate := Vector2(ione_pos.x - pl[0], ione_pos.z - pl[1]).length() < float(pl[2]) and ione_mode == "mirror"
	plate_on = move_toward(plate_on, 1.0 if on_plate else 0.0, dt * 2.5)
	if on_plate and not gate_opening and plate_on > 0.95: gate_opening = true; _music_to("lament", 0.0, 5.0)
	var ep: Array = walk.end
	if Vector2(pos.x - ep[0], pos.z - ep[2]).length() < 1.6 and gate_open > 0.5: _end_start()
	_place_cam(false, dt)


func _place_cam(snap := false, dt := 0.016) -> void:
	var vs := get_viewport().get_visible_rect().size
	var portrait := vs.y > vs.x
	cam.keep_aspect = Camera3D.KEEP_WIDTH if portrait else Camera3D.KEEP_HEIGHT
	cam.fov = 66.0 if portrait else 52.0
	var f := Vector3(sin(cam_yaw), 0, cos(cam_yaw))
	var back := 5.4 if portrait else 4.6
	var eye := pos + Vector3(0, 2.15, 0) - f * back
	var look := pos + Vector3(0, 0.85, 0) + f * 2.4
	if snap: cam_eye = eye; cam_look = look
	else:
		cam_eye = cam_eye.lerp(eye, 1.0 - exp(-dt * 3.2)); cam_look = cam_look.lerp(look, 1.0 - exp(-dt * 4.0))
	cam.global_transform = Transform3D(Basis.looking_at(cam_look - cam_eye, Vector3.UP), cam_eye)


func _intro_cam(dt: float, snap: bool, k := 0.0) -> void:
	# at first, from over the water before her: she kneels at the edge, and in the water below her, Ione
	var front := Vector3(sin(yaw), 0, cos(yaw))
	var side := Vector3(-front.z, 0, front.x)
	var e0 := pos + front * 6.3 + side * 2.2 + Vector3(0, 0.95, 0)
	var l0 := pos + front * 1.2 + Vector3(0, -0.15, 0)
	var vs := get_viewport().get_visible_rect().size
	var portrait := vs.y > vs.x
	cam.keep_aspect = Camera3D.KEEP_WIDTH if portrait else Camera3D.KEEP_HEIGHT
	cam.fov = 66.0 if portrait else 52.0
	var f := Vector3(sin(cam_yaw), 0, cos(cam_yaw))
	var e1 := pos + Vector3(0, 2.15, 0) - f * (5.4 if portrait else 4.6)
	var l1 := pos + Vector3(0, 0.85, 0) + f * 2.4
	var kk := smoothstep(0.0, 1.0, k)
	# (round her side, not through her)
	var mid := pos + side * 5.2 + front * 1.5 + Vector3(0, 1.3, 0)
	var a := e0.lerp(mid, kk); var b := mid.lerp(e1, kk); var eye := a.lerp(b, kk)
	var look := l0.lerp(l1, kk)
	eye.x += sin(t * 0.25) * 0.15 * (1.0 - kk); eye.y += sin(t * 0.31) * 0.05 * (1.0 - kk)
	cam_eye = eye; cam_look = look
	cam.global_transform = Transform3D(Basis.looking_at(look - eye, Vector3.UP), eye)


func _refl_cam() -> void:
	var tr := cam.global_transform
	var o := tr.origin; var fw := -tr.basis.z; var up := tr.basis.y
	var o2 := Vector3(o.x, -o.y, o.z); var f2 := Vector3(fw.x, -fw.y, fw.z); var u2 := Vector3(up.x, -up.y, up.z)
	rcam.global_transform = Transform3D(Basis.looking_at(f2, u2), o2)
	rcam.keep_aspect = cam.keep_aspect; rcam.fov = cam.fov; rcam.near = cam.near; rcam.far = cam.far
	var vs := get_viewport().get_visible_rect().size
	var sc := 0.5 if maxf(vs.x, vs.y) > 1700.0 else 0.75
	var want := Vector2i(maxi(64, int(vs.x * sc)), maxi(64, int(vs.y * sc)))
	if rvp.size != want: rvp.size = want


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
			if ione_clip == "rise":
				if String(lg[2]) == "rise": iap.seek(float(lg[3]), true)
				if state == "kneel": iap.pause()
			iap.speed_scale = float(lg[4]) if ione_clip != "rise" else 0.0
			if ione_clip == "rise" and state != "kneel": iap.speed_scale = 0.0
		"guide":
			_guide_step(dt)
		"rejoin":
			rejoin_t += dt
			var w := smoothstep(0.0, 1.0, rejoin_t / 1.4)
			ione_pos = ione_pos.lerp(lg[0], w); ione_yaw = lerp_angle(ione_yaw, float(lg[1]), w)
			_ione_play("walk" if ione_pos.distance_to(lg[0]) > 0.15 else String(lg[2]))
			iap.speed_scale = 1.0
			if rejoin_t > 1.4: ione_mode = "mirror"
		"end":
			pass
	ione.global_transform = Transform3D(Basis(Vector3.UP, ione_yaw), ione_pos)
	if not ione_mats.is_empty():
		(ione_mats[0] as ShaderMaterial).set_shader_parameter("glow", 0.12 + 0.05 * sin(t * 1.7) + (end_glow_k() * 1.4))


func end_glow_k() -> float:
	return clampf((end_t - 3.0) / 3.0, 0.0, 1.0) if state == "end" else 0.0


func _guide_start() -> void:
	# the water has settled: the bridge is there, beyond the glass; she steps out onto it, and waits for you
	ione_mode = "guide"; guide_i = 0
	var bz: Array = walk.bridge
	guide_pts = [
		[Vector3(0.0, 0.3, -30.7), 0.0], [Vector3(0.0, 0.95, -31.6), 0.0], [Vector3(0.0, 0.95, -35.6), 1.0],
		[Vector3(0.0, 0.95, -40.6), 0.0], [Vector3(0.0, 0.3, -41.9), 2.0], [Vector3(0.0, 0.3, -42.6), 3.0],
	]


func _guide_step(dt: float) -> void:
	if guide_i >= guide_pts.size():
		return
	var tgt: Vector3 = guide_pts[guide_i][0]; var wait_k := int(guide_pts[guide_i][1])
	var d := tgt - ione_pos; var dh := Vector2(d.x, d.z)
	if dh.length() > 0.08:
		var sp := 1.05 * dt
		var step := dh.normalized() * minf(sp, dh.length())
		ione_pos.x += step.x; ione_pos.z += step.y
		ione_pos.y = lerpf(ione_pos.y, tgt.y, 1.0 - exp(-dt * 6.0))
		ione_yaw = lerp_angle(ione_yaw, atan2(dh.x, dh.y), 1.0 - exp(-dt * 6.0))
		_ione_play("walk"); iap.speed_scale = 0.95
		return
	# there: wait for her, turned toward her
	var to_her := Vector2(pos.x - ione_pos.x, pos.z - ione_pos.z)
	ione_yaw = lerp_angle(ione_yaw, atan2(to_her.x, to_her.y), 1.0 - exp(-dt * 3.0))
	_ione_play("idle"); iap.speed_scale = 1.0
	var go_on := true
	if wait_k == 1: go_on = pos.z < -32.6      # (on the bridge after her)
	elif wait_k == 2: go_on = pos.z < -40.6
	elif wait_k == 3: go_on = pos.z < -41.6
	if go_on:
		guide_i += 1
		if guide_i >= guide_pts.size(): ione_mode = "rejoin"; rejoin_t = 0.0


# ------------------------------------------------------------------ the world's moments

func _ripple(x: float, z: float, k: float) -> void:
	ripples[rip_i] = Vector4(x, z, t, k); rip_i = (rip_i + 1) % ripples.size()


func _world_tick(dt: float) -> void:
	water_mat.set_shader_parameter("ripples", ripples)
	plate_mat.set_shader_parameter("on", plate_on)
	(plate_glow.material_override as ShaderMaterial).set_shader_parameter("k", 0.35 + plate_on * 1.2 + sin(t * 2.0) * 0.08)
	if gate_opening and gate_open < 1.0:
		gate_open = minf(1.0, gate_open + dt / 3.5)
		if randf() < dt * 6.0: _ripple(walk.plate[0] + randf_range(-0.6, 0.6), walk.plate[1] + randf_range(-0.6, 0.6), -0.8)
	veil_mat.set_shader_parameter("open", smoothstep(0.0, 1.0, gate_open))
	(gate_glow.material_override as ShaderMaterial).set_shader_parameter("k", gate_open * (0.9 + sin(t * 1.3) * 0.1))
	motes.global_position = Vector3(pos.x, 0.1, pos.z - 6.0)


func _end_start() -> void:
	if state == "end": return
	state = "end"; end_t = 0.0; ione_mode = "end"
	_music_to("lament", 0.0, 3.0)


func _end(dt: float) -> void:
	end_t += dt
	var ep: Array = walk.end
	var tgt := Vector3(ep[0], ep[1], ep[2])
	var d := Vector2(tgt.x - pos.x, tgt.z - pos.z)
	if end_t < 2.6 and d.length() > 0.05:
		yaw = lerp_angle(yaw, atan2(d.x, d.y), 1.0 - exp(-dt * 6.0))
		var mv := d.normalized() * minf(d.length(), 1.0 * dt); pos.x += mv.x; pos.z += mv.y
		if hap.current_animation != "walk": hap.play("walk", 0.3)
		hap.speed_scale = 0.9
	else:
		yaw = lerp_angle(yaw, PI, 1.0 - exp(-dt * 4.0))
		if hap.current_animation != "kneel": hap.play("kneel", 0.5); hap.speed_scale = 0.8
	pos.y = lerpf(pos.y, ep[1], 1.0 - exp(-dt * 10.0))
	# Ione, beneath her in the water, kneels to her, facing her: palm to palm
	ione_pos = ione_pos.lerp(Vector3(pos.x, ep[1], pos.z - 0.05), 1.0 - exp(-dt * 2.0))
	ione_yaw = lerp_angle(ione_yaw, 0.0, 1.0 - exp(-dt * 1.5))
	if end_t > 2.2: _ione_play("kneel", 0.6); iap.speed_scale = 0.8
	if end_t > 3.0 and fmod(end_t, 0.9) < dt: _ripple(pos.x, pos.z - 0.6, -1.4)
	(end_glow.material_override as ShaderMaterial).set_shader_parameter("k", end_glow_k() * 1.6)
	# the eye comes round before her, low over the water, to see them both
	var front := Vector3(0, 0, -1); var side := Vector3(1, 0, 0)
	var k := smoothstep(1.5, 6.0, end_t)
	var eye := pos.lerp(pos, 0.0) + (front * 5.6 + side * 1.6 + Vector3(0, 0.9, 0))
	var look := pos + front * 1.1 + Vector3(0, -0.2, 0)
	cam_eye = cam_eye.lerp(cam_eye.lerp(eye, k), 1.0 - exp(-dt * 2.0)); cam_look = cam_look.lerp(cam_look.lerp(look, k), 1.0 - exp(-dt * 2.0))
	cam.global_transform = Transform3D(Basis.looking_at(cam_look - cam_eye, Vector3.UP), cam_eye)
	fade.color = Color(1, 0.97, 0.95, smoothstep(8.0, 11.0, end_t))
	title.modulate.a = smoothstep(10.5, 12.5, end_t)


# ------------------------------------------------------------------ autoplay (for stills and checks)

const AUTO_PATH := [
	[0.3, -3.2], [-1.2, -9.0], [0.0, -14.5], [0.0, -20.0], [0.3, -25.0], [0.0, -30.3], ["still"],
	[0.0, -33.0], [0.0, -36.5], [0.0, -40.8], [0.0, -42.6], [3.2, -43.5], [5.6, -44.2], ["gate"],
	[2.6, -44.6], [0.0, -45.6], [0.0, -49.8], [0.0, -54.4], [0.0, -56.4], [0.0, -63.4], [0.0, -67.0],
]


func _auto_dir(dt: float) -> Vector3:
	if auto_i >= AUTO_PATH.size(): return Vector3.ZERO
	var w: Array = AUTO_PATH[auto_i]
	if w[0] is String:
		if w[0] == "still":
			if ione_mode == "guide" and guide_i >= 2: auto_i += 1
			return Vector3.ZERO
		if w[0] == "gate":
			if gate_open >= 1.0: auto_i += 1
			return Vector3.ZERO
	var d := Vector3(float(w[0]) - pos.x, 0, float(w[1]) - pos.z)
	if d.length() < 0.35: auto_i += 1; return Vector3.ZERO
	if ione_mode == "guide" and guide_i < guide_pts.size() and int(guide_pts[guide_i][1]) == 0 and pos.z < -31.0: return Vector3.ZERO      # (she lets Ione go before her)
	return d.normalized() * 0.75


func _shot(nm: String) -> void:
	if shot_dir == "": return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(shot_dir.path_join(nm + ".png"))
	print("SHOT ", nm, " t=", snappedf(t, 0.1), " pos=", pos, " state=", state, " ione=", ione_mode)
