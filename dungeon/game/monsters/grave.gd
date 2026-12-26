extends "res://game/monster.gd"
## One of ITs roots, in the second part of the fight: stands still and feeds it. While one stands, hardly anything gets through to IT.
func begins() -> void: rest = 5.0 + id % 3 * 1.5
func think(_dt: float) -> void: if rest <= 0.0: begin("feed", p)
func strikes() -> void: play.flash("nova", p, p, 2.0)
func landed() -> void:
	rest = 9.0
	if play.monsters.size() < 7 + play.link.seats.size() * 2: play.host.born(["slimelet", "bats"][randi() % 2], p + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized() * 1.4, self)
func died_here() -> void: play.host.root_gone()
