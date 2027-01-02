extends SceneTree
## Fingers that come down, stay and go while pages open and close: godot --headless --path . -s play/tests/fingers.gd
func _initialize() -> void:
	var I: Node = load("res://core/input.gd").new(); root.add_child(I); I.on = true; var w := Vector2(DisplayServer.window_get_size()); var a := Vector2(w.x * .2, w.y * .6); var far := Vector2(14, 0); var bad := 0
	var see := func(ok: bool, t: String) -> int: print("ok  " if ok else "BAD ", t); return 0 if ok else 1
	I._point(0, 0, a); I._point(0, 1, a + far); bad += see.call(I.move.x > .2, "the thumb walks"); I._point(0, 2, a + far); bad += see.call(I.move == Vector2.ZERO, "and stands when it goes")
	I._point(0, 0, a); I._point(0, 1, a + far); I.clear(); bad += see.call(I.move == Vector2.ZERO, "a page clears it"); I._point(0, 1, a + far * .9); I._point(0, 1, a + far * 2.0); bad += see.call(I.move.x > .2, "the thumb that stayed down walks on"); I._point(0, 2, a); bad += see.call(I.move == Vector2.ZERO and I.stick.is_empty(), "and lets go")
	I.on = false; I._point(0, 0, a); I.on = true; I._point(0, 1, a + far); I._point(0, 1, a + far * 2.0); bad += see.call(I.move.x > .2, "down before the game listened"); I._point(0, 2, a)
	I._point(0, 0, a); I._point(0, 1, a + far); I._point(0, 0, a); I._point(0, 1, a - far); bad += see.call(I.move.x < -.2, "an end that never came"); I._point(0, 2, a); bad += see.call(I.move == Vector2.ZERO and I._f.is_empty(), "nothing is left")
	I._point(0, 0, a); I._point(0, 1, a + far); I._point(1, 0, a); I._point(1, 1, a - far); bad += see.call(I.move.x > .2, "a second finger on the left does not take it"); I._point(0, 2, a); I._point(1, 1, a + far); bad += see.call(I.move.x > .2, "until the first one goes"); I._point(1, 2, a)
	print("FINGERS bad ", bad); quit()
