extends Node3D
## What burns on a weapon and what flies round it: flames drawn in hard pixels at its wicks and coals, and a few motes in the way of its element (embers rise, frost sinks, sparks jump, rot drips).
## Two draws at most; made by dark/hands/arm.gd. Places are written in FIRE by family: [bone, place from its joint, size, from grade, kind 0 flame 1 star].
const FIRE := {"candlestick": [["all", Vector3(0, 0.800, 0), 0.065, 0, 0], ["all", Vector3(0, 0.745, -0.115), 0.052, 0, 0], ["all", Vector3(0, 0.745, 0.115), 0.052, 0, 0]],
	"censer": [["ball", Vector3(0, 0.150, 0), 0.030, 0, 0]], "wand": [["all", Vector3(0, 0.400, 0), 0.030, 0, 0]], "staff": [["all", Vector3(0, 0.800, 0), 0.050, 0, 0]], "skulls": [["a", Vector3(0, 0.080, 0.015), 0.055, 0, 0], ["b", Vector3(0, 0.080, 0.015), 0.055, 0, 0]], "tome": [["all", Vector3(0, 0.19, -0.05), 0.034, 0, 1]], "lantern": [["ball", Vector3(0, 0.118, 0), 0.036, 0, 0]],
	"candlestick1": [["all", Vector3(0, 0.772, 0.106), 0.040, 0, 0], ["all", Vector3(0, 0.772, -0.106), 0.040, 0, 0], ["all", Vector3(0.092, 0.772, 0.053), 0.040, 0, 0], ["all", Vector3(0.092, 0.772, -0.053), 0.040, 0, 0], ["all", Vector3(-0.092, 0.772, 0.053), 0.040, 0, 0], ["all", Vector3(-0.092, 0.772, -0.053), 0.040, 0, 0]], "candlestick2": [["all", Vector3(0, 0.850, 0), 0.095, 0, 0]],
	"censer1": [["ball", Vector3(0, 0.080, 0), 0.026, 0, 0]], "censer2": [["ball", Vector3(0, 0.100, 0), 0.020, 0, 0]], "wand2": [["all", Vector3(0, 0.404, 0), 0.034, 0, 1]], "staff1": [["all", Vector3(0, 0.715, 0), 0.030, 0, 1]]}
## where the motes come from: a line in the space of the weapon
const LINE := {"axe": [Vector3(0, 0.36, -0.14), Vector3(0, 0.60, -0.14)], "greatsword": [Vector3(0, 0.16, 0), Vector3(0, 1.36, 0)], "mace2": [Vector3(0, 0.42, 0), Vector3(0, 0.60, 0)], "repeater": [Vector3(0, 0.06, -0.36), Vector3(0, 0.06, 0.02)], "icon": [Vector3(-0.12, 0.30, 0), Vector3(0.12, 0.42, 0)], "orb": [Vector3(-0.10, -0.06, 0), Vector3(0.10, 0.08, 0)], "sword": [Vector3(0, 0.15, 0), Vector3(0, 0.92, 0)], "mace": [Vector3(0, 0.36, 0), Vector3(0, 0.56, 0)], "spear": [Vector3(0, 1.0, 0), Vector3(0, 1.45, 0)], "bow": [Vector3(0, -0.4, 0), Vector3(0, 0.4, 0)], "longbow": [Vector3(0, -0.6, 0), Vector3(0, 0.6, 0)], "crossbow": [Vector3(0, 0.05, -0.45), Vector3(0, 0.05, -0.05)], "knives": [Vector3(0, 0.05, 0), Vector3(0, 0.24, 0)], "bell": [Vector3(0, 0.12, 0), Vector3(0, 0.30, 0)], "shield": [Vector3(0, -0.2, -0.05), Vector3(0, 0.2, -0.05)], "tome": [Vector3(-0.1, 0.08, -0.05), Vector3(0.1, 0.08, -0.05)]}
const HOT := {"-": 0, "fire": 1, "frost": 2, "spark": 3, "rot": 4}
static var still := false                                       # no motes: for pictures
var _arm: Node3D
var _mesh: ImmediateMesh
var _mat: ShaderMaterial
var _near := false
var _t := 0.0
var _seed := randf() * 7.0
func setup(arm: Node3D, near: bool) -> void:
	_arm = arm; _near = near; _mesh = ImmediateMesh.new(); var m := MeshInstance3D.new(); m.mesh = _mesh; _mat = ShaderMaterial.new(); _mat.shader = load("res://dark/hands/glow.gdshader"); m.material_override = _mat; m.custom_aabb = AABB(Vector3(-2, -2, -2), Vector3(4, 4, 4)); add_child(m)
	_mat.set_shader_parameter("near", 1.0 if near else 0.0); _mat.set_shader_parameter("tone", arm.shine()); _mat.set_shader_parameter("elem", HOT.get(arm.elem, 0))
func pose(dt: float) -> void:
	_t += dt; _mesh.clear_surfaces(); var fires: Array = FIRE.get(_arm.fam + str(_arm.look.get("cut", 0)), FIRE.get(_arm.fam, [])); var n := 0; var g: int = _arm.grade; var motes := 0
	if _arm.elem != "-": motes = 7 if _near else 4
	elif g == 4: motes = 7 if _near else 4
	elif g == 3: motes = 4 if _near else 2
	elif _arm.fam in ["wand", "staff", "censer", "tome"]: motes = 3 if _near else 2
	if still: motes = 0
	var hot: float = _arm.charge if _arm.loaded else 0.0
	if fires.is_empty() and motes == 0 and hot <= 0.0: visible = false; return
	visible = true; _mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for f: Array in fires:
		if g < f[3]: continue
		var at: Transform3D = _arm.rig.at(f[0]); _quad(at * (f[1] as Vector3), f[2] * (1.0 + 0.9 * _arm.flare), float(f[4]), _seed + n * 0.37); n += 1
	if hot > 0.0:                                                     # the great arrow: its head burns, and light runs along it to there
		var ar: Transform3D = _arm.rig.at("arrow"); var tip := -0.575 if _arm.fam == "bow" else -0.677; _quad(ar * Vector3(0, 0.012, tip), 0.040 * hot, 0.0, _seed)
		for i in 5: var u := fposmod(_t * 0.9 + i * 0.2, 1.0); _quad(ar * Vector3(0, 0.014, lerpf(0.10, tip, u)), (0.007 if _near else 0.02) * hot, 2.55, fposmod(i * 0.317, 1.0))
	for i in motes:
		var life := fposmod(_t * (0.55 + 0.2 * sin(i * 3.1)) + i * 0.618 + _seed, 1.0); var turn_ := floorf(_t * (0.55 + 0.2 * sin(i * 3.1)) + i * 0.618 + _seed); var h := fposmod(sin((turn_ + i * 7.0) * 12.9898) * 43758.5, 1.0); var h2 := fposmod(h * 57.31, 1.0); var p := _source(h)
		_quad(p + Vector3((h2 - 0.5) * 0.05, 0, (fposmod(h2 * 13.7, 1.0) - 0.5) * 0.05), 0.012 if _near else 0.022, 2.0 + life * 0.999, h2)
	_mesh.surface_end()
func _source(h: float) -> Vector3:
	if _arm.fam == "skulls": return (_arm.rig.at("a" if h < 0.5 else "b") as Transform3D) * Vector3(0, 0.05, 0)
	if LINE.has(_arm.fam): var l: Array = LINE[_arm.fam]; return (l[0] as Vector3).lerp(l[1], h)
	return _arm.global_transform.affine_inverse() * (_arm.tip() as Vector3) if _arm.is_inside_tree() else Vector3.ZERO
func _quad(p: Vector3, size: float, kind: float, sd: float) -> void:       # the corners are spread by the shader; colour: what it is, its seed, its size
	for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1)]: _mesh.surface_set_uv(c); _mesh.surface_set_uv2(Vector2(kind, size)); _mesh.surface_set_color(Color(sd - floorf(sd), 0, 0)); _mesh.surface_add_vertex(p)
