extends RefCounted
## The camera: never turns, follows me and leans to where I aim and to where it happens. Everything is seen from +z, above.
##   nudge(v) a push that swings back     punch(k) nearer for a blink     shake 0..1     jump()     look(place, secs, far) show something
const HOME := 30.0                                               # at a platform and on the title: a place with roofs and lanterns, not a deck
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
var _free := 0.0
var _pitch := HOME
func nudge(v: Vector3) -> void: _pushv += v * 30.0
func punch(k: float) -> void: _inv += k * 30.0
func jump() -> void: at = Vector3.INF
func look(p: Vector3, secs: float, far_ := 17.0) -> void: _show = {"p": p, "t": secs, "far": far_}
func tick(dt: float, g: Node) -> void:
	var d: RefCounted = g.deck; var mid: float = (d.tail() + d.nose()) * 0.5; var half: float = (d.nose() - d.tail()) * 0.5; var me: RefCounted = g.me; var title: bool = g.state != "play"; var to := Vector3(0.5, 1.2, 1.0) if title else Vector3(lerpf(me.p.x, mid, 0.5), 1.2, 1.3 + me.p.z * 0.3); var z := 14.2 if title else 15.6
	if not title:
		to.x = clampf(to.x, me.p.x - 6.0, me.p.x + 6.0); if half > 9.0: z += (half - 9.0) * 0.45
		var lean := Vector3.ZERO
		if me.at >= 0: lean = Vector3(cos(me.aim) * 2.4, 0, sin(me.aim) * (3.0 if sin(me.aim) < 0.0 else 2.2))
		else:                                                   # towards the side where more of them are
			var n := 0.0; for f: Object in g.foes.all: if not f.dead and not f.aboard(): lean += Vector3(clampf(f.p.x - to.x, -8, 8) * 0.06, 0, clampf(f.p.z, -8, 8) * (0.16 if f.p.z > 0.0 else 0.34)); n += 1.0
			if n > 0.0: lean = (lean / maxf(1.0, n * 0.7)).limit_length(2.6); lean.x = clampf(lean.x, -1.6, 1.6); lean.z = clampf(lean.z, -2.5, 0.9)      # the far side needs more: there the bars hang over their heads
		for f: Object in g.foes.all: if f.boss and not f.dead: z += 3.2; lean.z += 1.9 if f.side == 1 else -3.2 if f.side == -1 else 0.0; lean.x += 2.5 if f.side == 2 else 0.0
		if g.foes.all.any(func(f: Object) -> bool: return not f.dead and f.def.get("lane", "") == "tail" and f.p.x > d.tail() - 9.0): to.x = maxf(minf(to.x, d.tail() + 5.2), me.p.x - 8.0); lean.x = minf(lean.x, 0.0)      # whoever robs me from behind is to be seen doing it
		if g.deck.platform: lean = Vector3(0, 0, 1.6); to.x = me.p.x * 0.7; z = 15.0
		if me.off > 0.0: to.x = d.tail() + 1.0
		_lean = _lean.lerp(lean, 1.0 - exp(-dt * (4.0 if me.at >= 0 else 1.6)))
	else: _lean = Vector3.ZERO
	if _show: _show.t -= dt; to = _show.p; z = _show.far; if _show.t <= 0.0: _show = {}
	to += _lean; at = to if not at.is_finite() else at.lerp(to, 1.0 - exp(-dt * 5.0)); far = z if absf(z - far) > 30.0 else move_toward(far, z, dt * clampf(absf(z - far) * 2.0, 0.6, 30.0))        # it arrives, and then the size of everything stands still
	var s := minf(dt, 0.02); _pushv += (-_push * 800.0 - _pushv * 38.0) * s; _push += _pushv * s; _inv += (-_in * 700.0 - _inv * 34.0) * s; _in += _inv * s; shake = maxf(0.0, shake - dt * 2.8)
	var t := Time.get_ticks_msec() * 0.001; var k := shake * shake; var q := Vector3(sin(t * 61.0) + 0.5 * sin(t * 97.0), cos(t * 71.0), 0.6 * sin(t * 83.0)) * k * 0.22
	var ride := Vector3(0, 0.018 * sin(g.dist * 1.9), 0) if g.speed > 1.0 else Vector3.ZERO
	_pitch = move_toward(_pitch, HOME if (title or d.platform) and not _show else PITCH, dt * 9.0); var p := deg_to_rad(_pitch)
	var e := at + q + _push + ride; _free = move_toward(_free, 1.0 if _show else 0.0, dt * 2.0)        # how far away the deck is does not change when one leans over it: the size of things stays, and with it every pixel
	g.picture.see(e, 0.0, p, (far + (2.08 - e.dot(Vector3(0, sin(p), cos(p)))) * (1.0 - _free)) * (1.0 - _in * 0.05), FOV)
