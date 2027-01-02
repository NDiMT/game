extends Node
## The lamps of one room. The engine's lights are not used: art/shade.gdshaderinc reads a small texture of lamps and, for every lamp that hangs still,
## a picture of the floor plan with what it reaches, so that pillars and corners throw shadows that cost one texture read.
##   setup(room) -> jobs          once, while the room is prepared; the jobs are called in order, a few per frame
##   activate()                   when it becomes the room one is in
##   add(place, strength, sec)    a flash; sec <= 0 stays until moved or removed. Returns a number for move(), remove()
##   tick(dt, eye)                every frame

const Room := preload("res://world/room.gd")
const MAX := 12                                                # as in shade.gdshaderinc
const SIDE := 128                                              # texels of one lamp's plan; 16 of them in one picture
const CELL := 0.25
const PER := 6                                                 # cells in a tile of the room

var lamps: Array = []                                          # still ones: [Vector3, strength, seed, door of its passage or -1]
var dark := {}                                                 # doors whose passage is not to be lit
var flashes := {}
var time := 0.0
var size := Vector2.ONE
var _view: SubViewport
var _n := 0
var _b := PackedByteArray()
var _img: Image
var _tex: ImageTexture
var _next := 1

func setup(r: Dictionary) -> Array:                              # what is left to do, in small pieces
	size = Vector2.ONE * maxf(r.w, r.h) * Room.TILE
	for t in r.torches: lamps.append([Vector3(t.x, t.y, t.z), 2.6 if t.in == 0 else 1.6, lamps.size() * 1.7, t.in - 1])
	for t in r.things:
		if t.kind == "wheel": lamps.append([Vector3(t.x, t.y - 0.1, t.z), 3.6, lamps.size() * 1.7, -1])
	for t in r.things:
		if t.kind in ["candles", "shrine"] and lamps.size() < 16: lamps.append([Vector3(t.x, t.y + (0.95 if t.kind == "candles" else 1.9), t.z), 0.7, lamps.size() * 1.7, -1])
	if r.has("boss") and r.spec.get("kind", "") == "boss":                  # its own ring of candles (art/dress.gd), and something above that has no name
		var b: Array = r.boss; lamps.append([Vector3(b[0], b[1] + 4.4, b[2] + 1.5), 11.0, 3.1, -1]); for s in [-2.4, 2.4]: lamps.append([Vector3(b[0] + s, b[1] + 0.9, b[2] + 1.0), 3.0, s, -1])
	if lamps.size() > 16: lamps = lamps.slice(0, 13) + lamps.slice(-3)
	# what stands in the way: red = up to the ceiling, green = height / 8 + 0.5
	_n = ceili(size.x / CELL); _b = PackedByteArray(); _b.resize(_n * _n * 2)
	var jobs := []
	for y in range(0, _n / PER, 2): jobs.append(_rows.bind(r, y, mini(y + 2, _n / PER)))
	return jobs + [_things.bind(r), _reach]

func _rows(r: Dictionary, from: int, to: int) -> void:
	for y in range(from, to):
		for x in _n / PER:
			var inside: bool = x < r.w and y < r.h; var h: float = r.hgt[y * r.w + x] if inside else Room.ROCK
			var g := int(clampf(h / 8.0 + 0.5, 0, 1) * 255); var rock := 255 if h == Room.ROCK else 0; var ramp: bool = inside and r.ramp[y * r.w + x]
			for j in PER:
				for i in PER:
					var k := ((y * PER + j) * _n + x * PER + i) * 2
					_b[k] = rock; _b[k + 1] = g if not ramp else int((Room.height(r, (x * PER + i + 0.5) * CELL, (y * PER + j + 0.5) * CELL) / 8.0 + 0.5) * 255)

func _things(r: Dictionary) -> void:
	var n := _n
	for t in r.things:
		var d: Dictionary = Room.THINGS[t.kind]
		if d.r <= 0.0: continue
		var ends := [0.0]
		if d.has("long"): ends = [-d.long, 0.0, d.long]
		for e in ends:
			var c := Vector2(t.x + cos(t.yaw) * e, t.z - sin(t.yaw) * e); var q: float = d.r - 0.06
			for y in range(floori((c.y - q) / CELL), ceili((c.y + q) / CELL)):
				for x in range(floori((c.x - q) / CELL), ceili((c.x + q) / CELL)):
					if Vector2((x + 0.5) * CELL, (y + 0.5) * CELL).distance_to(c) > q: continue
					var k := (y * n + x) * 2
					if d.h > 2.5: _b[k] = 255
					else: _b[k + 1] = maxi(_b[k + 1], int(((t.y + d.h * 0.9) / 8.0 + 0.5) * 255))

func _reach() -> void:
	var n := _n; var b := _b
	var plan := ImageTexture.create_from_image(Image.create_from_data(n, n, false, Image.FORMAT_RG8, b))
	var m := ShaderMaterial.new(); m.shader = load("res://art/reach.gdshader")
	var at := PackedVector4Array(); at.resize(16)
	for i in lamps.size(): at[i] = Vector4(lamps[i][0].x, lamps[i][0].y, lamps[i][0].z, 1.0)
	m.set_shader_parameter("plan", plan); m.set_shader_parameter("lamps", at); m.set_shader_parameter("size", size.x)
	_view = SubViewport.new(); _view.size = Vector2i(SIDE, SIDE) * 4; _view.disable_3d = true; _view.render_target_update_mode = SubViewport.UPDATE_ONCE
	var c := ColorRect.new(); c.size = _view.size; c.material = m
	_view.add_child(c); add_child(_view)
	_img = Image.create_empty(MAX, 2, false, Image.FORMAT_RGBAF); _tex = ImageTexture.create_from_image(_img)

func shine(door: int, on: bool) -> void:                        # the torch of a passage
	if on: dark.erase(door)
	else: dark[door] = true

func activate() -> void:
	RenderingServer.global_shader_parameter_set("g_reach", _view.get_texture())
	RenderingServer.global_shader_parameter_set("g_plan", Vector4(1.0 / size.x, 1.0 / size.y, 0, 0))
	RenderingServer.global_shader_parameter_set("g_lights", _tex)

func add(p: Vector3, strength: float, sec := 0.0) -> int:
	flashes[_next] = [p, strength, sec, sec]; _next += 1
	return _next - 1
func move(id: int, p: Vector3) -> void:
	if flashes.has(id): flashes[id][0] = p
func remove(id: int) -> void: flashes.erase(id)

func tick(dt: float, eye: Vector3) -> void:
	time += dt
	var list := []                                                 # [distance, place, strength, tile]
	for id in flashes.keys():
		var f: Array = flashes[id]; var s: float = f[1]
		if f[3] > 0.0:
			f[2] -= dt
			if f[2] <= 0.0: flashes.erase(id); continue
			s *= f[2] / f[3]
		list.append([-1.0, f[0], s, -1])
	for i in lamps.size():
		var l: Array = lamps[i]
		if dark.has(l[3]): continue
		var fl := 1.0 + 0.07 * sin(time * 11.0 + l[2] * 9.0) + 0.06 * sin(time * 23.7 + l[2] * 5.0)
		list.append([eye.distance_to(l[0]), l[0], l[1] * fl, i])
	list.sort_custom(func(a, b): return a[0] < b[0])
	var cut: float = list[MAX][0] if list.size() > MAX else 99.0       # the farthest ones fade before they are dropped
	for i in MAX:
		if i >= list.size(): _img.set_pixel(i, 0, Color(0, 0, 0, 0)); continue
		var l: Array = list[i]; var s: float = l[2] * clampf((cut - l[0]) / 3.0, 0.0, 1.0)
		_img.set_pixel(i, 0, Color(l[1].x, l[1].y, l[1].z, s))
		_img.set_pixel(i, 1, Color(l[3] % 4 if l[3] >= 0 else -1, l[3] / 4 if l[3] >= 0 else -1, 0, 0))
	_tex.update(_img)
