extends "res://dark/nave/nave.gd"
## Hands and Hollow in the real place: out=<png> at=x,y,z,yaw,pitch act=<deed> k=<seconds after it> hollow=state:k:x:z:turn[,...] speed=
func _shoot() -> void:
	var dt := 1.0 / 60.0; var h: Node3D = load("res://dark/arms/hands.gd").new(); look.cam.add_child(h); h.setup("knight"); for i in 40: h.move(0.0, 0.0, Vector2.ZERO, 0.0, dt)
	if a.has("nohands"): h.visible = false
	if a.has("act"): h.act(a.act)
	for i in roundi(float(a.get("k", "0")) / dt): h.move(float(a.get("speed", "0")), i * dt * 9.0, Vector2.ZERO, 0.0, dt)
	var id := 1
	for s in str(a.get("hollow", "")).split(",", false):
		var q := s.split(":"); var n: Node3D = load("res://dark/hollow/hollow.gd").new(); look.world.add_child(n); n.step_ = dt; n.setup(id, 1.0); id += 1; n.position = Vector3(float(q[2]), 0, float(q[3])); n.rotation.y = deg_to_rad(float(q[4]) if q.size() > 4 else 0.0)
		for i in 60: n.set_state("idle", i * dt)
		var k := float(q[1]); if q[0] in ["idle", "walk"]: for i in roundi(k / dt): n.set_state(q[0], i * dt)
		elif q[0] == "strike": for i in 54: n.set_state("wind", i / 53.0)
		if q[0] == "strike": for i in 18: n.set_state("strike", minf(k, i / 17.0))
		elif not q[0] in ["idle", "walk"]: for i in 54: n.set_state(q[0], k * i / 53.0)
		n.set_process(false)
	super()
