extends "res://game/monster.gd"
## One of ITs roots, in the second part of the fight: stands still and feeds it. While one stands, hardly anything gets through to IT.
## In a large place three of them are what holds the dead there up: cut them and it is over. One that feels you near lets something crawl out, three times at most.
var _gave := 0
func begins() -> void: rest = 5.0 + id % 3 * 1.5
func think(_dt: float) -> void:
	if rest <= 0.0 and (play.den.is_empty() or _gave < 3 and play.host.heroes().any(func(h): return h.p.distance_to(p) < 10.0) and not play.host.full()): begin("feed", p)
func strikes() -> void: play.flash("nova", p, p, 2.0)
func landed() -> void:
	rest = 9.0; _gave += 1
	if play.den or play.monsters.size() < 7 + play.link.seats.size() * 2: play.host.born(["slimelet", "bats"][randi() % 2], p + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized() * 1.4, self)
func died_here() -> void: play.host.root_gone()
