extends SceneTree
## What falls and what becomes of it:   tools/gd.sh 100 -s tests/drops_test.gd -- rooms=200 from=0
##   rates over so many real rooms, places (apart, on firm ground, reachable, not at doors), one press takes one, all sums of gold right, and two machines on a bad line that do not disturb each other
const World := preload("res://tools/sim_world.gd")
const Parts := preload("res://tools/sim_parts.gd")
const Play := preload("res://game/play.gd")
const Input_ := preload("res://core/input.gd")
const Book := preload("res://game/book.gd")
const Run := preload("res://game/run.gd")
const Room := preload("res://world/room.gd")
const Gear := preload("res://game/gear.gd")
const Drops := preload("res://game/drops.gd")
const Table := preload("res://game/table.gd")
const DT := 1.0 / 30.0
var bad := 0
var a := {}
var men := []
func ok(c: bool, s: String) -> void: if not c: bad += 1; if bad < 40: print("BAD ", s)
func man(i: int, cls: String, lag: float, loss: float) -> Dictionary:
	var m := {"id": "p%d" % i, "cls": cls}; m.look = Parts.Look.new(); root.add_child(m.look); m.input = Input_.new(); m.input.look = m.look; root.add_child(m.input); m.input.set_process(false); m.input.set_process_input(false)
	m.link = Parts.SimLink.new(); m.play = null; men.append(m); m.link.open(Parts.Line.new(m.id, lag, lag * 0.5, loss), "DROP", i == 0); return m
func turn(n := 1) -> void:
	for k in n:
		World.clock += roundi(DT * 1000.0)
		for m in men:
			if m.play == null:
				m.link.poll(DT)
				if m.link.status == "in":
					m.play = Play.new(); m.play.bare = Parts.Bare.new(); m.play.cls = m.cls; root.add_child(m.play); m.play.setup(m.look, m.input, m.link); m.play.called = m.id; for s in m.link.seats: m.play._seated(s)
					if m.link.is_host(): m.play.begin(7)
				continue
			m.play.tick(DT)
func _initialize() -> void:
	for s in OS.get_cmdline_user_args(): var k := s.split("=", true, 1); a[k[0]] = k[1] if k.size() > 1 else "1"
	Book.on = false; Book._read().teeth = 999; World.bus.clear(); World.clock = 1000; seed(4); _rates(); _king_and_chest(); _two(); print("DROPS bad ", bad); quit(int(bad > 0))

func _path(play: Node, seed_: int, n: int) -> Array:
	var p := []; for i in n: p.append(1 + hash([seed_, i]) % maxi(1, Run.offers(seed_, p).size()))
	return p
func _rates() -> void:
	var m := man(0, "knight", 0.0, 0.0); turn(6); var play: Node = m.play; var by := [0, 0, 0, 0, 0]; var slots := {}; var large := []; var small := []; var elite := 0; var elites := 0; var dead := 0; var all := int(a.get("rooms", "200")); var least := 9.0; var far := 0.0; var n := 0; var empty := 0; var i := int(a.get("from", "0"))
	while n < all:
		i += 1; var seed_ := 100 + i; play.seed_ = seed_; play.cls = Table.CLASSES[i % 4]; play.me.become(play.cls); var p := _path(play, seed_, 1 + i % 7); var spec: Dictionary = Run.chain(seed_, p)[-1]
		if not spec.kind in ["fight", "elite"]: continue
		n += 1; play._enter(p, false); play.host.enter(); play.me.kit.gold = 100; var had: int = play.fallen.total.gold; turn(1); play.host.set_phase("fight"); play.phase_is("fight")
		var kinds := [];
		if play.den: kinds = play.monsters.values().map(func(x): return [x.id, x.kind, x.rule, x.p])
		else:
			var q: Array = play.host.places(); for w: Dictionary in spec.waves: for k: String in w: for j in int(w[k]): kinds.append([9000 + kinds.size(), k.get_slice(":", 0), k.get_slice(":", 1) if k.contains(":") else "", q[(kinds.size() * 7) % q.size()]])
		for x in play.monsters.values(): x.queue_free()
		play.monsters.clear()
		for k: Array in kinds:
			var was: int = play.drops.size(); play.add_monster(k[0], k[1], k[3], 0.0, k[2]); play._dies(k[0], "p0", false, false); play._dies(k[0], "p0", false, false); dead += 1
			if k[2] != "" or k[1] == "clerk": elites += 1; elite += int(play.drops.size() > was)
		play._fell = play.me.p; play.fallen.cleared(play._fell); var earned: int = play.me.kit.gold; var l: Array = play.drops; (large if play.den else small).append(l.size()); empty += int(l.is_empty())
		for d: Dictionary in l:
			var g: Dictionary = Gear.look(d.id); by[g.rare] += 1; slots[g.slot] = slots.get(g.slot, 0) + 1; ok(g.slot != "weapon" or play.Items.WEAPONS[g.fam]["for"] == play.cls, "%s for a %s" % [d.id, play.cls])
			for e: Dictionary in l: if not is_same(d, e): least = minf(least, d.p.distance_to(e.p))
			ok(play.solid.floor_at(d.p) > -50.0 and absf(play.solid.floor_at(d.p) - d.p.y) < 0.02, "in a pit: %s in %s" % [d.p, spec.shape]); ok(play.solid.fits(d.p, 0.4), "in a wall: %s in %s" % [d.p, spec.shape]); ok(play.nav.reach(Room.from_door(Room.door(play.room, 0), Vector3(0, 0, -1.6)), d.p), "out of reach: %s in %s" % [d.p, spec.shape]); ok(Room.passage_at(play.room, d.p.x, d.p.z) < 0, "in a passage")
		# one is taken by walking up and pressing once, the rest melts at the door
		var count := l.size(); var kit: RefCounted = play.me.kit
		if count:
			var d: Dictionary = l[0]; var slot: String = Gear.look(d.id).slot; var old: String = kit.weapon.id if slot == "weapon" else kit.worn[slot]; play.me.place(d.p, 0.0); play.phase = "clear"; var g0: int = kit.gold; for x in l: x.t = 9.0
			play.fallen.tick(DT); ok(is_same(play.near_drop(), d), "the one under his feet is near"); ok(play.usable() in ["loot", play.events.icon()], "use would take it: " + play.usable()); play._use_again = 0
			if play.usable() == "loot": play.use()
			else: play.fallen.take()
			ok(play.drops.size() == count - 1, "one press, one thing"); ok((kit.weapon.id if slot == "weapon" else kit.worn[slot]) == d.id, "he wears it"); ok(kit.gold == g0 + Gear.melt(old), "the old one was paid for: %d, %d" % [kit.gold - g0, Gear.melt(old)])
		var sum := 0; for x: Dictionary in play.drops: sum += Gear.melt(x.id)
		var g1: int = kit.gold; var got: int = play.fallen.leave(); ok(got == sum and kit.gold == g1 + sum and play.drops.is_empty(), "what stayed melts: %d %d" % [got, sum]); ok(play.fallen.total.gold - had == kit.gold - earned, "the books are right: %d %d" % [play.fallen.total.gold - had, kit.gold - earned])
		far = maxf(far, count)
	ok(least >= 1.2, "too close: %.2f" % least); ok(elite == elites, "every elite leaves something: %d of %d" % [elite, elites]); var s := func(x: Array) -> float: return float(x.reduce(func(p, q): return p + q, 0)) / maxi(1, x.size())
	print("RATES rooms %d (large %d) dead %d  a large place %.2f, a small one %.2f, most %d, none in %d  rarity %s  slots %s  closest %.2f  %d elites" % [n, large.size(), dead, s.call(large), s.call(small), far, empty, by, slots, least, elites]); ok(not large or s.call(large) > 1.3 and s.call(large) < 3.0, "1 to 3 in a large place, so 8 to 14 on a floor")
	for g in by.size() - 1: ok(by[g] >= by[g + 1] - 6, "rarer is rarer")

func _king_and_chest() -> void:
	var play: Node = men[0].play; var good := 0
	for i in 20:
		play.seed_ = 500 + i; play.fallen.leave(); play.monsters.clear(); play.fallen._fell({"id": 77, "kind": "it", "rule": "", "p": play.me.p, "mid": play.me.p}); ok(play.drops.size() == 3, "the King leaves three"); good += int(play.drops.any(func(d): return Gear.look(d.id).rare >= 3))
	ok(good == 20, "one of the King's is epic at least: %d of 20" % good); play.fallen.leave(); play.fallen.spill(play.me.p, 2, 1.0, "chest"); play.fallen.spill(play.me.p, 2, 1.0, "chest"); ok(play.drops.size() == 2, "a chest gives two, once"); play.fallen.leave()
	play.me.kit.gold = 50; play.wall = [{"id": "w:mace:fire:2:9", "p": play.me.p + play.me.forward() * 1.2 + Vector3.UP * 1.5, "price": 52, "sold": false}]; play.fallen.tick(DT); ok(play.usable() == "buy", "the wall: " + play.usable()); ok(not play.fallen.buy() and play.me.kit.gold == 50, "two gold short"); play.me.kit.gold = 60; var old: String = play.me.kit.weapon.id; ok(play.fallen.buy() and play.me.kit.weapon.id == "w:mace:fire:2:9" and play.me.kit.gold == 8 + Gear.melt(old) and play.wall[0].sold, "bought"); play.fallen.tick(DT); ok(play.usable() != "buy", "only once"); play.wall[0].sold = false; play.wall[0].p = play.me.p - play.me.forward() * 6.0; play.fallen.tick(DT); ok(play.usable() != "buy", "not from across the room"); play.wall = []
	for m in men: m.link.close(); m.play.close()
	men.clear(); World.bus.clear()

func _two() -> void:                                             # the same dead, two purses
	var x := man(0, "knight", 120.0, 0.08); var y := man(1, "mage", 120.0, 0.08); turn(120); ok(x.play != null and y.play != null and y.play.step() == 0 and x.play.others.size() == 1, "two are in"); if y.play == null: return
	var p := [1]; for i in 8: if Run.offers(7, []).size() > i and Run.offers(7, [])[i].kind == "fight": p = [i + 1]; break
	x.play._enter(p, false); x.play.host.enter(); turn(60); ok(y.play.path == x.play.path, "the friend follows"); var ids: Array = x.play.monsters.keys(); var seen := {}; var sums := [0, 0]
	for m in [x, y]: m.play.me.life = 9999.0; m.play.me.most = 9999.0
	for id in ids: x.play.link.tell("dead", [id, "p0", false, false]); if x.play.monsters.has(id): x.play.monsters[id].hp = 0.0; turn(3)
	turn(90); var lx: Array = x.play.drops.map(func(d): return d.id); var ly: Array = y.play.drops.map(func(d): return d.id); print("TWO dead %d  knight %s  mage %s" % [ids.size(), lx, ly]); ok(lx != ly, "each his own")
	for l in [[lx, "knight"], [ly, "mage"]]: for id in l[0]: ok(not id.begins_with("w:") or Items_(id) == l[1], "%s for a %s" % [id, l[1]])
	x.play.fallen.put("w:mace:fire:3:3111", x.play.me.p + x.play.me.forward() * 1.5); y.play.fallen.put("a:helm:ash:2:50", y.play.me.p + y.play.me.forward() * 1.5); var before: int = y.play.drops.size(); turn(20); var nx: Dictionary = x.play.drops[-1]; x.play.fallen.take(nx); turn(60)
	ok(y.play.drops.size() == before, "what one takes the other keeps"); ok(str(y.play.arms.get("p0", "")).begins_with("w:mace:fire:3"), "but he sees it in his hand: %s" % [y.play.arms]); y.play.fallen.take(y.play.drops[-1]); turn(60); ok(y.play.me.kit.worn.helm == "a:helm:ash:2:50", "the friend wears his")
	var g: int = x.play.me.kit.gold; var gy: int = y.play.me.kit.gold; for d in x.play.drops: sums[0] += Gear.melt(d.id)
	for d in y.play.drops: sums[1] += Gear.melt(d.id)
	x.play.phase_is("clear"); var q: Array = x.play.path + [1]; x.play._enter(q, false); x.play.host.enter(); turn(90); ok(y.play.path == q, "on they go"); ok(x.play.me.kit.gold - g == sums[0], "his melted: %d %d" % [x.play.me.kit.gold - g, sums[0]]); ok(y.play.me.kit.gold - gy == sums[1], "hers melted: %d %d" % [y.play.me.kit.gold - gy, sums[1]])
	for m in men: m.link.close(); m.play.close()
	men.clear()
func Items_(id: String) -> String: return preload("res://game/items.gd").WEAPONS[Gear.look(id).fam]["for"]
