extends RefCounted
## The camera: never turns, follows me and leans to where I aim and to where it happens. Everything is seen from +z, above.
##   nudge(v) a push that swings back     punch(k) nearer for a blink     shake 0..1     jump()     look(place, secs, far) show something
const PITCH := 38.0                                              # with FOV 38 the upper edge looks 19 degrees down: over the field that rolls away (picture.gd g_roll) a sixth of the picture is horizon and sky
const FOV := 38.0
var at := Vector3(0, 1.2, 0)
var far := 17.0
var shake := 0.0
var _push := Vector3.ZERO
var _pushv := Vector3.ZERO
var _in := 0.0
var _inv := 0.0
var _lean := Vector3.ZERO
var _show := {}
func nudge(v: Vector3) -> void: _pushv += v * 30.0
func punch(k: float) -> void: _inv += k * 30.0
func jump() -> void: at = Vector3.INF
func look(p: Vector3, secs: float, far_ := 17.0) -> void: _show = {"p": p, "t": secs, "far": far_}
func tick(dt: float, g: Node) -> void:
	var d: RefCounted = g.deck; var mid: float = (d.tail() + d.nose()) * 0.5; var half: float = (d.nose() - d.tail()) * 0.5; var me: RefCounted = g.me; var title: bool = g.state != "play"; var to := Vector3(0.5, 1.2, 1.0) if title else Vector3(lerpf(me.p.x, mid, 0.5), 1.2, 1.7 + me.p.z * 0.3); var z := 17.5 if title else 17.0
	if not title:
		to.x = clampf(to.x, me.p.x - 6.0, me.p.x + 6.0); if half > 9.0: z += (half - 9.0) * 0.28
		var lean := Vector3.ZERO
		if me.at >= 0: lean = Vector3(cos(me.aim) * 2.4, 0, sin(me.aim) * (3.0 if sin(me.aim) < 0.0 else 2.2))
		else:                                                   # towards the side where more of them are
			var n := 0.0; for f: Object in g.foes.all: if not f.dead and not f.aboard(): lean += Vector3(clampf(f.p.x - to.x, -8, 8) * 0.06, 0, clampf(f.p.z, -8, 8) * 0.16); n += 1.0
			if n > 0.0: lean = (lean / maxf(1.0, n * 0.7)).limit_length(1.6); lean.z = clampf(lean.z, -1.2, 0.9)
		for f: Object in g.foes.all: if f.boss and not f.dead: z += 3.2; lean.z += 1.9 if f.side > 0 else -0.6
		if g.deck.platform: lean = Vector3(0, 0, 1.6); to.x = me.p.x * 0.7; z = 14.8
		if me.off > 0.0: to.x = d.tail() + 1.0
		_lean = _lean.lerp(lean, 1.0 - exp(-dt * (4.0 if me.at >= 0 else 1.6)))
	else: _lean = Vector3.ZERO
	if _show: _show.t -= dt; to = _show.p; z = _show.far; if _show.t <= 0.0: _show = {}
	to += _lean; at = to if not at.is_finite() else at.lerp(to, 1.0 - exp(-dt * 5.0)); far = lerpf(far, z, 1.0 - exp(-dt * 2.0))
	var s := minf(dt, 0.02); _pushv += (-_push * 800.0 - _pushv * 38.0) * s; _push += _pushv * s; _inv += (-_in * 700.0 - _inv * 34.0) * s; _in += _inv * s; shake = maxf(0.0, shake - dt * 2.8)
	var t := Time.get_ticks_msec() * 0.001; var k := shake * shake; var q := Vector3(sin(t * 61.0) + 0.5 * sin(t * 97.0), cos(t * 71.0), 0.6 * sin(t * 83.0)) * k * 0.22
	var ride := Vector3(0, 0.018 * sin(g.dist * 1.9), 0) if g.speed > 1.0 else Vector3.ZERO
	g.picture.see(at + q + _push + ride, 0.0, deg_to_rad(PITCH), far * (1.0 - _in * 0.05), FOV)
