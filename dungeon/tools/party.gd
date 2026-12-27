extends Node
## One player seen, his friends as bots in the same process: for --write-movie.  cls=knight,mage,cleric (the first is filmed) path= kit= secs= life=
const World := preload("res://tools/sim_world.gd")
const Parts := preload("res://tools/sim_parts.gd")
const Play := preload("res://game/play.gd")
const Input_ := preload("res://core/input.gd")
const Bot := preload("res://game/bot.gd")
const Book := preload("res://game/book.gd")
const Look := preload("res://core/look.gd")
const Hud := preload("res://ui/hud.gd")
const Files := preload("res://core/files.gd")
var a := {}
var men := []
var t := 0.0
var sent := false
const NAMES := ["you", "Morty", "Ash", "Grim"]
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): var k := s.split("=", true, 1); a[k[0]] = k[1] if k.size() > 1 else "1"
	Look.dark = a.get("look", "dark") != "old"; if Look.dark: load("res://dark/pack.gd").fill(); load("res://dark/rooms/kit.gd").baked("")
	Book.on = false; Book._read().teeth = 0; World.bus.clear(); seed(int(a.get("seed", "1")))
	var c: PackedStringArray = a.cls.split(",")
	for i in c.size():
		var m := {"id": "p%d" % i, "cls": c[i], "seen": i == 0}
		m.look = Look.make() if i == 0 else Parts.Look.new(); if i == 0 and Look.dark: m.look.settle(a)
		add_child(m.look); m.input = Input_.new(); m.input.look = m.look; add_child(m.input); m.input.set_process(false); m.input.set_process_input(false)
		m.link = Parts.SimLink.new(); m.play = null; men.append(m); m.link.open(Parts.Line.new(m.id, 30, 10, 0), "BONE", i == 0)
func start(m: Dictionary, i: int) -> void:
	m.play = Play.new(); m.play.cls = m.cls; m.play.called = NAMES[i]
	if not m.seen: m.play.bare = Parts.Bare.new()
	else: m.look.theme(0); Look.play = m.play
	add_child(m.play); m.play.setup(m.look, m.input, m.link); m.input.on = m.seen
	if m.seen: m.hud = Hud.new(); m.look.hud.add_child(m.hud); m.hud.setup(m.play)
	for s in m.link.seats: m.play._seated(s)
	if a.has("life"): m.play.me.most = float(a.life); m.play.me.life = m.play.me.most
	m.bot = Bot.new(m.play, {"skill": float(a.get("skill", "1.2")), "pick": "good", "seed": hash([a.get("seed", "1"), m.id])}); m.input.bot = m.bot
	if m.link.is_host(): m.play.begin(int(a.get("seed", "1")))
func _process(dt: float) -> void:
	t += dt; World.clock += roundi(dt * 1000.0); Files.warm(3000)
	for i in men.size():
		var m: Dictionary = men[i]
		if m.play == null:
			m.link.poll(dt)
			if m.link.status == "in": start(m, i)
			continue
		m.bot.drive(m.input, dt); m.play.tick(dt)
	if t > 1.0 and not sent:
		sent = true
		for id in str(a.get("kit", "")).split("+", false): men[0].play.me.take(id)
		if a.has("path"):
			var p := []; for x in a.path.split(","): p.append(int(x))
			for m in men: m.play._enter(p, false)
			men[0].play.host.enter()
	if t > float(a.get("secs", "20")): get_tree().quit()
