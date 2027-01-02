extends RefCounted
## Pause, settings, the end.
var face: Node
var game: Node
var k: RefCounted
var _back := "pause"
func opened(n: String, _t: Object) -> void: if n == "set": _back = "title" if game.state != "play" else "pause"
func sig() -> Array: return [face.code, game.link.status, game.players.size(), game.sound.on, game.keep.setting("big", false), game.keep.setting("tier", -1), game.sound.get("loud")]
func draw(s: Control) -> void:
	match face.page:
		"pause": _pause(s)
		"set": _settings(s)
		"over": _over(s)
func _pause(s: Control) -> void:
	s.flat(Rect2(Vector2.ZERO, k.w), Color(0.05, 0.03, 0.10, 0.42)); var c: Vector2 = k.w / 2; var r := Rect2(c.x - 150, c.y - 132, 300, 264); s.panel(r); s.say("Day %d" % game.time.day(game.world.clock), Vector2(c.x, r.position.y + 30), 25, {"f": "head", "at": 1}); var y := r.position.y + 54.0
	s.pill("resume", Rect2(c.x - 128, y, 256, 48), "Go on", face.close, {"go": true, "f": "head", "size": 19}); y += 53.0
	if face.code != "": s.nine("slot", Rect2(c.x - 128, y, 256, 46), 12.0); s.pic("u_friends", Rect2(c.x - 120, y + 5, 36, 36)); s.say(" ".join(face.code.split("")), Vector2(c.x + 10, y + 23), 25, {"f": "head", "at": 1, "c": k.GOLD}); s.spot("door", Rect2(c.x - 128, y, 256, 46), _copy)
	else: s.pill("door", Rect2(c.x - 128, y, 256, 46), "Let friends in", _door, {"icon": "u_friends"})
	y += 51.0; s.pill("set", Rect2(c.x - 128, y, 125, 46), "", func() -> void: face.open("set"); game.pause(true), {"icon": "u_gear", "isize": 34.0}); s.pill("photo", Rect2(c.x + 3, y, 125, 46), "", _photo, {"icon": "u_camera", "isize": 36.0}); y += 51.0
	s.pill("home", Rect2(c.x - 128, y, 256, 44), "Save and leave", func() -> void: game.leave(); face.title(), {"icon": "u_door"})
func _door() -> void: face.code = game.open_door(); if face.code == "": face.note = ["There is no line here. Open the game on its page.", 4.0, "failed"]
func _copy() -> void: DisplayServer.clipboard_set(face.code); face.note = ["Copied. Send it to somebody brave.", 3.0, "me"]
func _settings(s: Control) -> void:
	s.flat(Rect2(Vector2.ZERO, k.w), Color(0.05, 0.03, 0.10, 0.42)); var c: Vector2 = k.w / 2; var r := Rect2(c.x - 170, c.y - 128, 340, 256); s.panel(r); var x := r.position.x + 18.0; var y := r.position.y + 18.0; var loud: float = game.sound.loud if game.sound.on else 0.0
	s.pic("u_bell" if loud > 0.0 else "u_bell_off", Rect2(x, y, 44, 44)); for i in 5: var v := i / 4.0; var q := Rect2(x + 56 + i * 50, y, 46, 44); s.slot("loud%d" % i, q, null, _loud.bind(v), {"kind": "slot_on" if loud >= v - 0.01 and (i > 0 or loud <= 0.0) else "slot"}); if i == 0: s.pic("u_x", q.grow(-13), Color(1, 1, 1, 0.8))
	y += 56.0; s.pic("u_light", Rect2(x, y, 44, 44)); var tier: int = int(face.pic.tier); for i in 3: s.pill("tier%d" % i, Rect2(x + 56 + i * 83, y, 80, 44), ["Rich", "Even", "Quick"][i], _tier.bind(i), {"go": tier == i}); 
	y += 56.0; s.pic("u_friends", Rect2(x, y, 44, 44)); s.say(face.who.capitalize() if game.state != "play" else game.me.person.full, Vector2(x + 60, y + 22), 18, {"f": "head"})
	s.pill("back", Rect2(c.x - 70, r.end.y - 62, 140, 46), "Good", func() -> void: face.open(_back); game.pause(_back == "pause"), {"go": true})
func _loud(v: float) -> void:
	game.sound.on = v > 0.0; if v > 0.0: game.sound.loud = v
	game.keep.set_("loud", v); game.sound.play("bell" if v > 0.0 else "", null, 0.5)
func _tier(i: int) -> void: face.pic.set_tier(i); game.keep.set_("tier", i); face.sheet.again()
func loaded() -> void: pass
func settle() -> void:                                         # what was set last time
	var v: Variant = game.keep.setting("loud"); if v is float or v is int: game.sound.on = float(v) > 0.0 and game.sound.on; if float(v) > 0.0: game.sound.loud = float(v)
	var t: Variant = game.keep.setting("tier"); if (t is float or t is int) and not game.args.has("tier"): face.pic.set_tier(clampi(int(t), 0, 2))
var _shoot := 0
func _photo() -> void: face.close(); _shoot = 3; for c: Node in face.pic.hud.get_children(): if c.has_method("look"): c.modulate.a = 0.0
func tick(_dt: float) -> void:
	if _shoot <= 0: return
	_shoot -= 1; if _shoot > 0: return
	var i: Image = face.pic.picture(); for c: Node in face.pic.hud.get_children(): if c.has_method("look"): c.modulate.a = 1.0      # (hud.gd keeps its own)
	if i == null: return
	game.sound.play("page"); var b := i.save_jpg_to_buffer(0.9); if OS.has_feature("web"): JavaScriptBridge.download_buffer(b, "all-hands-below-day-%d.jpg" % game.time.day(game.world.clock), "image/jpeg")
	face.note = ["Everybody blinked.", 2.5, "me"]
func _over(s: Control) -> void:
	s.flat(Rect2(Vector2.ZERO, k.w), Color(0.05, 0.03, 0.10, 0.5)); var c: Vector2 = k.w / 2; var r := Rect2(c.x - 160, c.y - 100, 320, 200); s.panel(r); var d: int = game.time.day(game.world.clock); s.pic("dial", Rect2(c.x - 42, r.position.y - 34, 84, 84)); s.say(str(d), Vector2(c.x, r.position.y + 8), 25, {"f": "head", "at": 1}); s.say("%d day%s" % [d, "" if d == 1 else "s"], Vector2(c.x, r.position.y + 76), 25, {"f": "head", "at": 1}); s.say("Longer than some.", Vector2(c.x, r.position.y + 104), 15, {"at": 1, "c": k.DIM})
	s.pill("home", Rect2(c.x - 100, r.end.y - 62, 200, 46), "To the shore", func() -> void: game.leave(); face.title(), {"go": true})
