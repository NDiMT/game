extends "res://game/monster.gd"
## A swarm: swings to and fro before one's face, dives through, one after the other, and comes round again. Quiet: hangs under the vault.
var _turn := 0.0
func begins() -> void: _turn = id * 2.4
func think(dt: float) -> void:
	var h: Dictionary = prey(); var home := p
	if h.is_empty(): _idle(); return
	_turn += dt * (1.1 if id % 2 else -1.1); var far := Vector2(h.p.x - p.x, h.p.z - p.z).length()
	var a_: float = h.yaw + sin(_turn) * 0.8; home = about(h, h.p + Vector3(-sin(a_), 0, -cos(a_)) * (4.0 + sin(_turn * 2.3) * 0.8))
	if far < 5.5 and far > 2.0 and may_strike() and play.solid.sees(middle(), h.p + Vector3.UP * 1.3):
		yaw = atan2(p.x - h.p.x, p.z - h.p.z); var to: Vector3 = p + forward() * minf(k.moves.dive.leap, far + 2.4)
		var a := Vector3(p.x, p.y + 1.6, p.z); var b: Vector3 = play.solid.move(a, to - p, 0.3); begin("dive", Vector3(b.x, p.y, b.z)); return
	walk_to(home, k.speed, dt)
func strikes() -> void: _loud(p)
func sweeps(_s: float) -> void: if body_meets_me(0.55): hurt_me("dive")
func landed() -> void: rest = randf_range(1.6, 3.0)
func every_tick(dt: float) -> void:
	var goal: float = 1.95 if state in ["sleep", "pace"] else 1.25 if state != "strike" else 0.8
	up = lerpf(up, goal, minf(1.0, dt * 7.0)); super(dt)
