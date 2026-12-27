extends "res://dark/hollow/hollow.gd"
## A Hollow in chains, on his knees between two stakes.  act("beg", s)   act("loose", 0..1) he gets up, his sword in his hand again   cut = which arm is free   stare 0..1 = he looks at eye (his own space): one who means well looks at the floor
var cut := [false, false]
var stare := 0.0
var eye := Vector3(0, 1.5, 3)
var fear := 0.0                                                 # somebody is close
func _build(id: int) -> void: super(id); mat.set_shader_parameter("dye", Color(0.80, 0.74, 0.56)); hang("cuffr", "forer", Vector3(0, -0.20, 0.09)); hang("cuffl", "arml", Vector3(0.10, -0.28, -0.05))
func _act(name_: String, k: float, dt: float) -> void:
	if name_ == "loose": var u := smoothstep(0.15, 0.85, k); rig.rest(); _knees(1.0 - u); _stand(u); rig.size("handr", Vector3.ONE * maxf(0.02, smoothstep(0.35, 0.6, k))); rig.size("forel", Vector3.ONE * maxf(0.02, smoothstep(0.35, 0.6, k))); rig.pose(dt, 9.0); return
	if name_ != "beg": super(name_, k, dt); return
	rig.rest(); _knees(1.0); rig.size("handr", Vector3.ONE * 0.02); rig.size("forel", Vector3.ONE * 0.02); rig.pose(dt, 5.0 + 6.0 * fear)
func _knees(w: float) -> void:
	var t := clock; var b := sin(t * 1.1); var tug := maxf(0.0, sin(t * 0.55)) * maxf(0.0, sin(t * 7.0)) * (0.25 + 0.75 * fear); var look_ := clampf(atan2(eye.x, eye.z), -1.0, 1.0)
	rig.shift("hips", Vector3(0.03 * sin(t * 0.55), -0.44 + 0.012 * b, 0.0) * w); rig.turn("hips", Vector3(0.10, 0.05 * tug, 0.03 * sin(t * 0.55)) * w)
	rig.turn("chest", Vector3(lerpf(0.50, 0.12, stare) + 0.05 * b + 0.10 * tug, 0.10 * stare * look_, 0.05 * tug) * w); rig.turn("head", Vector3(lerpf(0.55, -0.42, stare) + 0.03 * b, look_ * stare * 0.8, (0.18 if stare < 0.5 else 0.30) + 0.05 * sin(t * 0.8)) * w)
	for s: String in ["r", "l"]:
		var g := -1.0 if s == "r" else 1.0; var free: bool = cut[0 if s == "r" else 1]
		if not free: rig.turn("arm" + s, Vector3(0.10 + 0.05 * b, 0, g * (1.62 + 0.10 * tug)) * w); rig.turn("fore" + s, Vector3(-0.10, 0, g * 0.30) * w)
		elif stare > 0.5: rig.turn("arm" + s, Vector3(-1.45 + 0.10 * sin(t * 2.3), 0, g * 0.10) * w); rig.turn("fore" + s, Vector3(-0.15 + 0.1 * sin(t * 3.1), 0, 0) * w)      # it is already on its way to a throat
		else: rig.turn("arm" + s, Vector3(-0.35, 0, g * -0.25) * w); rig.turn("fore" + s, Vector3(-1.2, 0, g * -0.4) * w)      # holds itself
	rig.turn("legr", Vector3(-0.16, 0, -0.10) * w); rig.turn("shinr", Vector3(1.62, 0, 0) * w); rig.turn("legl", Vector3(-0.16, 0, 0.10) * w); rig.turn("shinl", Vector3(1.62, 0, 0) * w)
	rig.turn("coatf", Vector3(-0.5 + 0.03 * b, 0, 0) * w); rig.turn("coatf2", Vector3(0.9, 0, 0) * w); rig.turn("coatb", Vector3(0.05, 0, 0) * w); rig.turn("coatb2", Vector3(0.7, 0, 0) * w)
