extends RefCounted
## Materials. who: number of the outline a picture gets (0 = the building, no outline). See WHO.
const WHO := {"player": 10, "hands": 20, "monster": 24, "thing": 190, "sign": 180, "item": 230}   # first number of each kind; monsters 24..179, things 190..229

static var _kept := {}

static func shader(name: String) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://art/%s.gdshader" % name)
	return m
static func world(who := 0) -> ShaderMaterial:                 # shared: stone and things
	if not _kept.has(who):
		var m := shader("world"); m.set_shader_parameter("who", float(who)); _kept[who] = m
	return _kept[who]
static func flesh(who: int) -> ShaderMaterial:                 # its own copy: hurt, die, angry, wob are set on it
	var m := shader("flesh"); m.set_shader_parameter("who", float(who))
	return m
static func plain(name: String) -> ShaderMaterial:             # shared: flame, blob, spark
	if not _kept.has(name): _kept[name] = shader(name)
	return _kept[name]
