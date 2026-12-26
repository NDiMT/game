extends RefCounted
# IONE'S BODY: how she is seen to move. world.gd says where she is and what she does (the fields below, anew each moment); here her two clips, standing and walking, are mixed
# by her true speed, her steps paced by the ground she covers, and over them what no clip has: feet that stay where they stand while her knees give, the lean into her way and
# round its bends, arms that lag, a leap, a fall, a look toward what she thinks of. The model looks along +x, its right is +z; lengths here are the model's own (hk makes them metres).

const HALF := 0.5208; const STEP := 0.344; const LONG := 1.14                     # one step of the walk clip: its time, the ground it covers (measured on the standing foot), how much longer she steps than it
var sk: Skeleton3D; var tree: AnimationTree; var hk := 1.0; var b := {}
var speed := 0.0; var ahead := 9.0; var turning := 0.0; var gaze := Vector2.ZERO      # how fast she goes, how far to where she stops, how fast she turns, where she looks (sideways from her front, up)
var air := -1.0; var fear := 0.0; var fall := 0.0; var sink := 0.0                  # in a leap: how far through it (0 to 1, else -1); losing her footing; falling; taken by the water
var moved := Vector3.ZERO; var climb := 0.0                                       # how far she has gone over the ground since the last time, in the world; how steep it is
var hands := Vector3.ZERO; var wide := 0.05; var tip := 0.0; var grip := 0.0; var weight := 0.0      # what she takes hold of, in the world, how far apart her hands on it, how far she has turned it; how much she has it; how much of her weight hangs on it
var rock := Vector2.ZERO; var shift := Vector2.ZERO                                # how what she stands on slopes: she shifts her weight against it
var root := Vector3.ZERO; var steep := 0.0; var held := [false, false]; var spot := [Vector3.ZERO, Vector3.ZERO]; var slack := [Vector3.ZERO, Vector3.ZERO]      # her feet: where each stands on the ground, and how far that is from where the clip would have it
var knees := 0.0; var kv := 0.0; var phase := 0.0; var w := 0.0; var was := 0.0; var push := 0.0; var bank := 0.0; var gz := Vector2.ZERO; var lag := Vector2.ZERO; var lv := Vector2.ZERO; var up := 0.0; var from := 0.0; var into := 0.0; var t := 0.0

func make(hero: Node3D, scale: float) -> void:
	hk = scale; sk = hero.find_children("*", "Skeleton3D", true, false)[0]; var ap: AnimationPlayer = hero.find_child("AnimationPlayer", true, false); for n in ["walk", "idle"]: ap.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	for i in sk.get_bone_count(): b[sk.get_bone_name(i).trim_prefix("mixamorig_")] = i
	var g := AnimationNodeBlendTree.new(); for n in ["idle", "walk"]: var a := AnimationNodeAnimation.new(); a.animation = n; g.add_node(n, a)
	for n in ["at", "rest"]: g.add_node(n, AnimationNodeTimeSeek.new())
	g.add_node("mix", AnimationNodeBlend2.new()); g.connect_node("at", 0, "walk"); g.connect_node("rest", 0, "idle"); g.connect_node("mix", 0, "rest"); g.connect_node("mix", 1, "at"); g.connect_node("output", 0, "mix")
	tree = AnimationTree.new(); tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL; tree.tree_root = g; hero.add_child(tree); tree.anim_player = tree.get_path_to(ap); tree.active = true

func long() -> float: return LONG * (1.0 + 0.4 * smoothstep(1.9, 3.4, speed))
func ground(m: float) -> void:                                                # she has gone m metres on: her feet with it; before she stops the steps are made a little longer or shorter, so that they come together just there
	var s := m / hk / STEP / long() * HALF; if ahead < 2.4 and ahead > 0.05: var n := ahead / hk / STEP / long() * HALF; var e := (phase + n - 0.03) / HALF; s *= clampf((roundf(e) * HALF - phase + 0.03) / n, 0.78, 1.28)
	phase = fmod(phase + s, HALF * 4.0)
func land(v: float) -> void: kv += v                                          # she comes down: her knees give
func leap() -> void: from = phase; into = ceilf((phase + 0.10 - 0.24) / HALF) * HALF + 0.24      # the next long stride of the clip: she flies in it

func _turn(n: String, q: Quaternion) -> void:                                   # turns a bone about axes of the whole model
	var i: int = b[n]; var p := sk.get_bone_parent(i); var P := sk.get_bone_global_pose(p).basis.get_rotation_quaternion() if p >= 0 else Quaternion.IDENTITY; sk.set_bone_pose_rotation(i, P.inverse() * q * P * sk.get_bone_pose_rotation(i))
func _foot(s: String, to: Vector3) -> void:                                     # hip, knee and ankle so that the foot stands at a place, lying as it lay
	var u: int = b[s + "UpLeg"]; var l: int = b[s + "Leg"]; var f: int = b[s + "Foot"]; var U := sk.get_bone_global_pose(u); var L := sk.get_bone_global_pose(l); var F := sk.get_bone_global_pose(f); var P := sk.get_bone_global_pose(b.Hips).basis
	var a := U.origin; var k := L.origin - a; var e := F.origin - L.origin; var la := k.length(); var lb := e.length(); var d := to - a; var D := clampf(d.length(), 0.08, la + lb - 0.0004); var n := d.normalized()
	var c := k - n * k.dot(n) + Vector3(0.012, 0, 0); c = (c - n * c.dot(n)).normalized(); var x := (la * la - lb * lb + D * D) / (2.0 * D); var K := n * x + c * sqrt(maxf(la * la - x * x, 0.0))
	U.basis = Basis(Quaternion(k.normalized(), K.normalized())) * U.basis; L.basis = Basis(Quaternion(e.normalized(), (n * D - K).normalized())) * L.basis
	sk.set_bone_pose_rotation(u, (P.inverse() * U.basis).get_rotation_quaternion()); sk.set_bone_pose_rotation(l, (U.basis.inverse() * L.basis).get_rotation_quaternion()); sk.set_bone_pose_rotation(f, (L.basis.inverse() * F.basis).get_rotation_quaternion())

func _hand(s: String, e: float) -> void:                                        # shoulder and elbow so that the hand comes to what she takes hold of, the elbow out and down
	var u: int = b[s + "Arm"]; var l: int = b[s + "ForeArm"]; var U := sk.get_bone_global_pose(u); var L := sk.get_bone_global_pose(l); var F := sk.get_bone_global_pose(b[s + "Hand"]).origin; var P := sk.get_bone_global_pose(sk.get_bone_parent(u)).basis
	var a := U.origin; var k := L.origin - a; var f := F - L.origin; var la := k.length(); var lb := f.length(); var d := F.lerp(sk.global_transform.affine_inverse() * hands + Vector3(0, e * sin(tip), -e * cos(tip)) * wide / hk, grip) - a; var D := clampf(d.length(), 0.08, la + lb - 0.0004); var n := d.normalized()
	var c := Vector3(0, -1, -0.6 * e); c = (c - n * c.dot(n)).normalized(); var x := (la * la - lb * lb + D * D) / (2.0 * D); var K := n * x + c * sqrt(maxf(la * la - x * x, 0.0))
	U.basis = Basis(Quaternion(k.normalized(), K.normalized())) * U.basis; L.basis = Basis(Quaternion(f.normalized(), (n * D - K).normalized())) * L.basis
	sk.set_bone_pose_rotation(u, (P.inverse() * U.basis).get_rotation_quaternion()); sk.set_bone_pose_rotation(l, (U.basis.inverse() * L.basis).get_rotation_quaternion())

func _stands(i: int, p: Vector3, dt: float) -> Vector3:                          # a foot that is down stays just where it is, whatever she does over it, on a stair too, till it is lifted
	var B := sk.global_transform.basis; var o := B * p; var fw := Vector3(B.x.x, 0, B.x.z).normalized(); var c := root + o + Vector3(0, steep * fw.dot(o), 0); var ph := fmod(phase + (HALF if i == 1 else 0.0), HALF * 2.0)
	var still := speed < 0.2 and absf(turning) < 1.2 and w < 0.45; var down := air < 0.0 and fall <= 0.0 and (still or w < 0.3 or ph > 0.76 or ph < 0.21)
	if down:
		if not held[i]: spot[i] = c + slack[i]; held[i] = true
		slack[i] = (spot[i] - c).limit_length(0.30); if still and slack[i].length() > 0.03: slack[i] *= exp(-dt * 5.0)
		spot[i] = c + slack[i]
	else: held[i] = false; slack[i] *= exp(-dt * 13.0)
	return sk.global_transform.affine_inverse() * (sk.global_transform.origin + (c + slack[i] - root))
func pose(dt: float) -> void:
	t += dt; var r := 1.0 - exp(-dt * 9.0); var fl := air >= 0.0
	# the mix of standing and walking goes with her speed; turning where she stands she treads round
	var go := maxf(smoothstep(0.05, 0.75, speed), 0.42 * smoothstep(1.0, 3.2, absf(turning))); if speed < 0.3 and not fl: phase = fmod(phase + minf(absf(turning), 5.0) * 0.11 * dt * (1.0 - fall), HALF * 4.0)
	if fl: go = 1.0; phase = lerpf(from, into, smoothstep(0.0, 0.55, air))
	w += (go * (1.0 - fall) - w) * (1.0 - exp(-dt * (13.0 if go > w else 9.0)))
	var acc := (speed - was) / maxf(dt, 0.004); was = speed; push += (clampf(acc * 0.012, -0.07, 0.08) - push) * r; bank += (clampf(-turning * (0.25 + speed) * 0.018, -0.10, 0.10) - bank) * r; gz += (gaze - gz) * (1.0 - exp(-dt * 4.0)); up += ((1.0 if fl else 0.0) - up) * (1.0 - exp(-dt * (16.0 if fl else 7.0)))
	# her knees: a damped spring that bends them when she lands or gathers herself
	var to := 0.055 * smoothstep(0.0, 1.0, fear) + 0.085 * weight; var q := 1.0 + 2.0 * dt * 0.62 * 13.0; var hh := dt * 169.0; var det := 1.0 / (q + dt * hh); var kn := (q * knees + dt * kv + dt * hh * to) * det; kv = (kv + hh * (to - knees)) * det; knees = clampf(kn, -0.012, 0.16)
	q = 1.0 + 2.0 * dt * 0.45 * 8.0; hh = dt * 64.0; det = 1.0 / (q + dt * hh); var lt := Vector2(-push * 2.2, bank * 1.6); var ln := (lag * q + lv * dt + lt * dt * hh) * det; lv = (lv + (lt - lag) * hh) * det; lag = ln      # her arms follow a moment later
	tree.set("parameters/at/seek_request", fposmod(phase, HALF * 4.0)); tree.set("parameters/rest/seek_request", 2.1 - 1.9 * cos(t * 0.75));      # (of the standing clip only its quiet beginning, to and fro: later in it she treads about and stands with her knees bent)
	tree.set("parameters/mix/blend_amount", clampf(w, 0.0, 1.0)); tree.advance(dt)
	var A := sk.get_bone_global_pose(b.LeftFoot).origin; var B := sk.get_bone_global_pose(b.RightFoot).origin; var h := sk.get_bone_pose_position(b.Hips); var k := lerpf(1.0, long() * (1.12 if fl else 1.0), w)
	var bend := maxf(knees, 0.0) + 0.006 * w; var sw := (0.013 * sin(t * 0.47) + 0.006 * sin(t * 0.83 + 1.0)) * (1.0 - w) * (1.0 - fall); shift += (rock * 0.35 - shift) * (1.0 - exp(-dt * 3.0)); var sd := sk.global_transform.basis.orthonormalized().inverse() * Vector3(shift.x, 0, shift.y); sw += clampf(sd.z, -0.03, 0.03); h.z += sw; h.y -= bend + absf(sw) * 0.12; h.x -= 0.45 * bend - clampf(sd.x, -0.03, 0.03); sk.set_bone_pose_position(b.Hips, h)
	var lean := 0.030 * minf(speed, 2.2) * w + push + 3.2 * bend + 0.05 * up - 0.16 * fall - 0.42 * weight      # forward: into her way, over her bent knees
	_turn("Hips", Quaternion(Vector3(0, 0, -1), 0.35 * lean) * Quaternion(Vector3(1, 0, 0), 0.4 * bank - 1.6 * sw))
	root += moved; steep += (climb * w - steep) * r
	if fall < 0.99:
		var z := 1.0 - fall; _foot("Left", A.lerp(_stands(0, Vector3(h.x + (A.x - h.x) * k, A.y + 0.03 * up * _back(A.x), A.z), dt), z)); _foot("Right", B.lerp(_stands(1, Vector3(h.x + (B.x - h.x) * k, B.y + 0.03 * up * _back(B.x), B.z), dt), z))
	_turn("Spine1", Quaternion(Vector3(0, 0, -1), 0.65 * lean - 0.22 * fall) * Quaternion(Vector3(1, 0, 0), 0.5 * bank + 2.4 * sw) * Quaternion(Vector3.UP, 0.18 * gz.x))
	# where she looks: first her head, a little of her neck and shoulders with it
	_turn("Neck", Quaternion(Vector3.UP, 0.30 * gz.x) * Quaternion(Vector3(0, 0, 1), 0.35 * gz.y)); _turn("Head", Quaternion(Vector3.UP, 0.42 * gz.x) * Quaternion(Vector3(0, 0, 1), 0.55 * gz.y + 0.5 * lean + 0.30 * fall))
	# her arms: out from her sides in a leap or as she loses her footing, up and open in a fall, borne up by the water
	var o := (0.55 * up + 0.72 * fear) * (1.0 - fall); var wv := 0.30 * fear * sin(t * 5.5) * (1.0 - fall)
	for s in [["Left", 1.0, lerpf(1.55, 1.95, sink)], ["Right", -1.0, lerpf(1.10, 1.70, sink)]]:
		var e: float = s[1]; _turn(s[0] + "Arm", Quaternion(Vector3(1, 0, 0), e * (o + fall * (s[2] + 0.10 * sin(t * 1.9 + e)) + 0.03 * w + e * wv) - lag.y) * Quaternion(Vector3(0, 0, 1), lag.x + 0.30 * fall + 0.12 * up))
		_turn(s[0] + "ForeArm", Quaternion(Vector3(1, 0, 0), e * (-0.25 * up - 0.30 * fear * (1.0 - fall) + fall * lerpf(0.45, 0.75, sink))) * Quaternion(Vector3(0, 0, 1), 0.10 * w + 0.15 * up + 0.2 * fear + lag.x * 0.6))
	if grip > 0.0: _hand("Left", 1.0); _hand("Right", -1.0)
	if fall > 0.0:                                                              # falling, one knee drawn up, the other leg trailing
		_turn("LeftUpLeg", Quaternion(Vector3(0, 0, 1), fall * lerpf(0.75, 0.45, sink))); _turn("LeftLeg", Quaternion(Vector3(0, 0, -1), fall * lerpf(0.95, 0.70, sink))); _turn("RightUpLeg", Quaternion(Vector3(0, 0, 1), fall * lerpf(-0.05, 0.12, sink))); _turn("RightLeg", Quaternion(Vector3(0, 0, -1), fall * lerpf(0.35, 0.40, sink)))
		for s in ["LeftFoot", "RightFoot"]: _turn(s, Quaternion(Vector3(0, 0, -1), 0.6 * fall))
func _back(x: float) -> float: return 1.0 if x < 0.0 else 0.0
