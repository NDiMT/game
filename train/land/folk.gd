extends RefCounted
## Who waits beside the line. Each has one body (make/folk.py) and a handful of bones; here stands how they breathe, look and fidget.
##   draw(who, key, where, mood)     who: dobbin lint rivet cow piano small heron     key tells two of a kind apart     mood {see: a place they look at, glad 0..1, still, hat}
const Mesh_ := preload("res://core/mesh.gd")
const Fig := preload("res://picture/fig.gd")
enum {B, H, HL, HR, EL, ER, SL, SR, JAW, LID, PUP, X0, X1, FOOT, HAT}
const AWAY := Vector3(0, -300, 0)
const K := {                                                    # where things sit when nothing happens: body; on the body: head, left shoulder (the right one mirrored), hands, arm length; in the head: eyes, hat; open how far the lids are up
	"dobbin": {"b": Vector3(0, 0.84, 0), "h": Vector3(0, 0.92, 0.34), "s": Vector3(0.42, 0.26, 0.14), "l": Vector3(0.62, -0.10, 0.42), "r": Vector3(-0.66, 0.34, 0.46), "arm": 0.62, "eye": Vector3(0, 0.07, 0.19), "hat": Vector3(0, 0.19, -0.05), "open": 96.0},
	"lint": {"b": Vector3(0, 0.96, 0), "h": Vector3(0, 0.76, 0.04), "s": Vector3(0.36, 0.24, 0.06), "l": Vector3(0.50, -0.14, 0.40), "r": Vector3(-0.58, 0.30, 0.34), "arm": 0.64, "eye": Vector3(0, 0.03, 0.20), "hat": Vector3(0, 0.20, 0), "open": 70.0},
	"rivet": {"b": Vector3(0, 0.72, 0), "h": Vector3(0, 0.74, 0.12), "s": Vector3(0.44, 0.20, 0.14), "l": Vector3(0.56, -0.12, 0.40), "r": Vector3(-0.60, 0.10, 0.44), "arm": 0.60, "eye": Vector3(0, 0.04, 0.225), "hat": Vector3.ZERO, "open": 106.0},
	"cow": {"b": Vector3(0, 0.64, 0), "h": Vector3(-1.42, 0.72, 0.42), "s": Vector3.ZERO, "l": Vector3.ZERO, "r": Vector3.ZERO, "arm": 0.0, "eye": Vector3(0, 0.22, 0.20), "hat": Vector3.ZERO, "open": 38.0},
	"piano": {"b": Vector3(0, 0.98, 0), "h": AWAY, "s": Vector3(0.95, 0.0, 0.42), "l": Vector3(1.30, -0.16, 0.66), "r": Vector3(-1.25, 0.20, 0.72), "arm": 0.66, "eye": Vector3(0, 0.24, 1.47), "hat": Vector3.ZERO, "open": 76.0},
	"small": {"b": Vector3(0, 0.74, 0), "h": AWAY, "s": Vector3(0.66, -0.02, 0.25), "l": Vector3(0.94, 0.10, 0.40), "r": Vector3(-0.94, 0.10, 0.40), "arm": 0.50, "eye": Vector3(0, 0.22, 0.52), "hat": Vector3.ZERO, "open": 100.0},
	"heron": {"b": Vector3(0, 1.30, 0), "h": Vector3(0, 1.10, 0.34), "s": Vector3(0.28, 0.16, 0.10), "l": Vector3(0.30, 0.10, 0.52), "r": Vector3(-0.34, 0.24, 0.46), "arm": 0.62, "eye": Vector3(0, 0.06, 0.10), "hat": Vector3(0, 0.12, 0), "open": 112.0}}
var pic: Node
var _f := {}
class One:
	var fig := Fig.new(0.25, 0.5, 1.0); var turn := 0.0; var glad := 0.0; var t := randf() * 20.0
func setup(g: Node) -> void: pic = g.pic
func begin() -> void: for n: String in K.keys() + ["rivet2"]: Mesh_.get_("land/mesh/" + n)
func draw(who: String, key: String, x: Transform3D, dt: float, mood := {}) -> void:
	if absf(x.origin.x) > 24.0: return
	if not _f.has(key): _f[key] = One.new()
	var o: One = _f[key]; var f := o.fig; var k: Dictionary = K[who]; o.t += dt; var t := o.t; var see: Vector3 = x.affine_inverse() * (mood.get("see", x * Vector3(0, 1, 4)) as Vector3)
	o.turn = lerpf(o.turn, clampf(atan2(see.x, see.z), -0.9, 0.9), 1.0 - exp(-dt * 4.0)); o.glad = move_toward(o.glad, float(mood.get("glad", 0.0)), dt * 3.0); var glad := o.glad; var br := sin(t * 1.9); var hop := glad * absf(sin(t * 7.0))
	var b: Vector3 = k.b + Vector3(0, 0.012 * br + 0.10 * hop, 0); var lean := Fig.R(2.0 * br, rad_to_deg(o.turn) * 0.25, 2.2 * sin(t * 0.8)); var h: Vector3 = k.h; var nod := Fig.R(3.0 * sin(t * 1.3) + 6.0 * hop, rad_to_deg(o.turn) * 0.75, 5.0 * sin(t * 0.6)); var l: Vector3 = k.l; var r: Vector3 = k.r; var jaw := Transform3D(Basis(), AWAY); var eye := B if h == AWAY else H; var bt := Transform3D(lean, b); var turnl := Fig.R(-20, 0, 0); var turnr := Fig.R(-20, 0, 0)
	match who:
		"dobbin": r += Vector3(-0.05, 0.22 * glad + 0.03 * sin(t * 1.1), 0.1); turnr = lean.inverse() * Fig.R(7.0 * sin(t * 1.7), 0, 9.0 * sin(t * 1.3)); f.bone(X0, bt * Transform3D(Basis(), Vector3(0, 0.40, -0.02))); l.y += 0.03 * sin(t * 1.4)
		"lint": r += Vector3(0.06 * sin(t * 5.0), 0.16 * glad, 0); turnr = Fig.R(-15, 0, 22.0 * sin(t * (3.2 + 4.0 * glad))); f.bone(X0, bt * Transform3D(Fig.R(-6.0 - 10.0 * glad * absf(sin(t * 16.0)) + 2.0 * br, 0, 0), Vector3(0, 0.12, -0.44))); l = l.lerp(Vector3(0.32, 0.02, 0.48), 0.5 + 0.5 * sin(t * 0.7))
		"rivet":
			var w := fposmod(t * 0.9, 1.0); var up := smoothstep(0.0, 0.55, w) - smoothstep(0.62, 0.72, w); r += Vector3(0.10, 0.62 * up, 0.12 - 0.2 * up); turnr = Fig.R(-20 - 50.0 * up, 70, 0); l = Vector3(0.24, -0.06, 0.62)
			if w > 0.66 and w - dt * 0.9 <= 0.66 and mood.has("bang"): for i in 5: pic.born(mood.bang, Vector3(randf_range(-2, 2), randf_range(1, 3.2), randf_range(-0.5, 2)), pic.STAR, randf_range(0.10, 0.2), 0.35, Color("#ffd24a"), 8.0)
		"cow":
			var c := fposmod(t * 0.55, 1.0); var ch := TAU * c; h += Vector3(0, 0.03 * sin(t * 1.0), 0); nod = Fig.R(14.0 + 3.0 * sin(t * 1.1), rad_to_deg(o.turn) * 0.6, 4.0 * sin(t * 0.5)); jaw = Transform3D(nod, b + h) * Transform3D(Fig.R(6.0 + 7.0 * sin(ch), 0, 0), Vector3(0.07 * cos(ch), -0.14 - 0.03 * maxf(0.0, sin(ch)), 0.20)); f.bone(SL, bt * Transform3D(Basis(), Vector3(-0.92, 0.22, 0.10)))
			var s := maxf(0.0, sin(t * 0.9)) ; var tail := b + Vector3(1.75 + 0.1 * s, 0.10 + 0.75 * s, 0.35 + 0.25 * sin(t * 5.0) * s); f.p(X0, b + Vector3(1.30, 0.30, 0.0)); f.bone(X1, Transform3D(Fig.R(0, 0, 60.0 * s), tail)); f.bend(ER, X0, X1, 0.85, Vector3(0.5, 1, 0))
		"piano":
			var open_ := 9.0 + 9.0 * maxf(0.0, sin(t * 2.1)) * maxf(0.0, sin(t * 0.5)) + 10.0 * hop; jaw = bt * Transform3D(Fig.R(-open_, 0, 0), Vector3(0, 0.27, -1.05)); turnl = lean.inverse(); r += Vector3(0, 0.10 * sin(t * 2.2), 0); turnr = Fig.R(-10, 0, 20.0 * sin(t * 2.2))
		"small": var q := 1.0 + 0.05 * sin(t * 3.0) + 0.14 * hop; bt = Transform3D(lean * Fig.sq(q), k.b + Vector3(0, 0.5 * hop + 0.05 * sin(t * 3.0), 0)); l.y += 0.3 * hop; r.y += 0.3 * hop
		"heron": var peck := pow(maxf(0.0, sin(t * 0.8)), 8.0); h += Vector3(0.05 * sin(t * 0.9), -0.10 * peck, 0.16 * peck); nod = Fig.R(8.0 + 26.0 * peck, rad_to_deg(o.turn) * (1.0 - peck) + 18.0 * sin(floorf(t * 0.7) * 2.4), 0); f.bone(X0, bt * Transform3D(Basis(), Vector3(0, 0.30, 0.10))); r += Vector3(0.24, 0.02 * sin(t * 14.0), 0.10) * (0.4 + 0.6 * float(peck < 0.1)); turnl = Fig.R(0, -14, 0)
	var ht := Transform3D(nod, bt * h) if h != AWAY else Transform3D(Basis(), AWAY); f.bone(B, bt); f.bone(H, ht); f.bone(JAW, jaw); f.bone(FOOT, Transform3D()); var to: Transform3D = jaw if who == "piano" else bt if eye == B else ht
	var shut := 1.0 if fposmod(t, 3.7) < 0.13 else 0.0; f.bone(LID, to * Transform3D(Fig.R(-float(k.open) * (1.0 - shut) * (1.0 + 0.15 * glad), 0, 0), k.eye)); f.bone(PUP, to * Transform3D(Basis(), (k.eye as Vector3) + Vector3(0.022 * sin(t * 0.9), 0.012 * sin(t * 0.7), 0)))
	f.bone(HAT, ht * Transform3D(Fig.R(-8.0 * hop, 0, 3.0 * sin(t * 1.9)), k.hat) if mood.get("hat", true) else Transform3D(Basis(), AWAY))
	if k.arm > 0.0:
		var s: Vector3 = k.s; f.bone(SL, bt * Transform3D(Basis(), s)); f.bone(SR, bt * Transform3D(Basis(), Vector3(-s.x, s.y, s.z))); f.bone(HL, bt * Transform3D(turnl, l)); f.bone(HR, bt * Transform3D(turnr, r)); f.bend(EL, SL, HL, k.arm, Vector3(0.7, -1, -0.3)); f.bend(ER, SR, HR, k.arm, Vector3(-0.7, -1, -0.3))
	if who in ["dobbin", "heron"]: f.bend(X1, X0, H, {"dobbin": 0.62, "heron": 1.05}[who], Vector3(0, 0.1, 1) if who == "heron" else Vector3(0, -0.2, 1))
	if who == "cow": f.bend(EL, SL, H, 0.9, Vector3(0, 1, 0))
	pic.figure(Mesh_.get_("land/mesh/" + str(mood.get("body", who))), f, x)
