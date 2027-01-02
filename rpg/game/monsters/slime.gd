extends "res://game/monster.gd"
## Hops at the nearest, falls into two small ones. Quiet: chews.
func died_here() -> void:
	for i in 2: play.host.born("slimelet", p + Vector3(cos(yaw + PI * i), 0, sin(yaw + PI * i)) * 0.6, self)
