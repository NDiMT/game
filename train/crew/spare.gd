extends RefCounted
## Mr Spare, the tailor's dummy who shoots when one plays alone (mount l2; game.S.spare = [s still wound, angle]). He turns as his key turns; run down he hangs his head. When a friend joins he bows, sits down and is gone.
## train.spare_kick (1 on each shot, fx sets it) throws him back. Drawn only when train.gd has stopped drawing its own helper.
const Mesh_ := preload("res://core/mesh.gd")
const Fig := preload("res://picture/fig.gd")
const M := preload("res://crew/moves.gd")
enum {STAND, BODY, HEAD, KEY, GUN, TIE, TAPE, TAPE2, HAT}
const SIZE := 1.30
var game: Node
var _g := Fig.new(0.35, 0.5, 1.0)
var _a := 0.0
var _av := 0.0
var _kick := 0.0
var _kv := 0.0
var _hang := 0.0                                                # 0 wound .. 1 run down
var _hv := 0.0
var _key := 0.0
var _was := 0.0
var _bye := 9.0
var _up := 0.0
var _flash := 0.0
func setup(g: Node) -> void: game = g
func pose(dt: float) -> void:
	var S: RefCounted = game.S; var here: bool = not S.spare.is_empty(); var pic: Node = game.pic; if not game.deck.mounts.has("l2") or game.train.get("_help") != null: return
	if here: _bye = 0.0; _up = minf(1.0, _up + dt / 0.45)
	else:
		_bye += dt; if _bye > 2.3 or _up <= 0.0 or S.phase == "home": _up = 0.0; _bye = 9.0; return
	var left: float = S.spare[0] if here else 9.0; var s := minf(dt, 0.02); var kick: float = game.train.get("spare_kick") if game.train.get("spare_kick") is float else 0.0
	if left > _was + 1.0: _flash = 1.0; _kv -= 4.0                # wound up: stands to attention
	if kick > 0.9: _kv += 13.0; game.train.spare_kick = 0.0
	_was = left; _flash = maxf(0.0, _flash - dt * 2.0); _kv += (-_kick * 260.0 - _kv * 15.0) * s; _kick += _kv * s
	_hv += (((1.0 if left <= 0.0 else clampf(1.0 - left / 5.0, 0.0, 1.0) * 0.45) - _hang) * 120.0 - _hv * 9.0) * s; _hang += _hv * s
	var to: float = PI / 2 - float(S.spare[1]) if here else 0.0; _av += (angle_difference(_a, to) * 220.0 - _av * 19.0) * s; _a += _av * s; _key += dt * (0.0 if left <= 0.0 else 3.2 + 26.0 * _flash) * (-1.0 if _flash > 0.1 else 1.0)
	var bow := M.bell(0.0, 0.35, 0.75, 1.1, _bye); var sit := M.s_(1.2, 1.5, _bye); var go := 1.0 - M.s_(2.1, 2.3, _bye); var t: float = pic.t; var tick := sin(floorf(t * 4.0) * 1.9) * (1.0 - clampf(_hang, 0.0, 1.0)); var top := M.back_(_up)
	_g.bone(STAND, Transform3D(Basis(Vector3.UP, 0.4) * Basis.from_scale(Vector3(1.0 + 0.5 * sit, lerpf(1.0, 0.42, sit), 1.0 + 0.5 * sit)), Vector3.ZERO)); var y := Basis(Vector3.UP, _a)
	var body := Transform3D(y * Fig.R(-22.0 * _kick * 3.0 + 26.0 * _hang + 62.0 * bow, 0, 2.5 * tick + 10.0 * _hang) * Fig.sq(1.0 - 0.5 * _kick - 0.1 * sit), Vector3(0, lerpf(0.72, 0.30, sit), 0) - y * Vector3(0, 0, 0.45 * _kick)); _g.bone(BODY, body)
	var head := body * Transform3D(Fig.R(44.0 * _hang + 30.0 * _kick * 3.0, 9.0 * tick - 14.0, 8.0 * tick + 16.0 * _hang), Vector3(0, 0.74, 0.02)); _g.bone(HEAD, head); _g.bone(HAT, head * Transform3D(Fig.R(-8.0 + 40.0 * bow, 0, 7), Vector3(0, 0.385 + maxf(0.0, _kv) * 0.03, 0)))
	_g.bone(KEY, body * Transform3D(Basis(Vector3.BACK, _key), Vector3(0, 0.40, -0.30))); _g.bone(GUN, body * Transform3D(Fig.R(62.0 * _hang - 14.0 * _kick * 3.0 + 50.0 * sit - 20.0 * bow, 0, 0), Vector3(0.38, 0.52, 0.05 - 0.9 * _kick)))
	var tie: bool = S.unlocks.has(game.data.no("unlocks", "helper_1")); _g.bone(TIE, body * Transform3D(Basis.from_scale(Vector3.ONE * (1.15 if tie else 0.0001)), Vector3(0, 0.64, 0.17))); _g.p(TAPE2, body * Vector3(-0.27, 0.42, 0.24)); _g.p(TAPE, body * Vector3(-0.20 - 0.05 * sin(t * 3.0), 0.02, 0.30 + 0.06 * sin(t * 4.0)))
	pic.figure(Mesh_.get_("crew/mesh/spare"), _g, game.train.lean(game.deck.mounts.l2.p) * Transform3D(Basis.from_scale(Vector3.ONE * SIZE * maxf(0.001, top * go)), game.deck.mounts.l2.p), Color.WHITE, Color(0, 0.5 * _flash * _flash, 0))
