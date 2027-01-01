extends RefCounted
## A figure on a page of the interface, in a small picture of its own (not in the land, own light):  var g: RefCounted = people.page(Vector2i(300, 420))
##   g.set_who(who, worn := {}, item := "", off := "")    g.tex -> Texture2D, draw it with picture.icon() as material    g.show(bool) only while the page is open    g.turn  radians, for a finger    g.fig  the Figure: act("wave", 1.2), mood(), say() ...    g.head() nearer: head and shoulders
var tex: Texture2D
var fig: RefCounted
var turn := 0.0:                                                # 0 looks at the reader
	set(v):
		turn = v
		if fig: fig.yaw = v
var view: SubViewport
var cam: Camera3D
var people: Node
var near := false
var on := false
var left := 4                                                   # frames to draw though it is not shown (a portrait)
func setup(p: Node, size: Vector2i) -> void:
	people = p; view = SubViewport.new(); view.size = size; view.own_world_3d = true; view.transparent_bg = true; view.render_target_update_mode = SubViewport.UPDATE_DISABLED; view.msaa_3d = Viewport.MSAA_4X; p.add_child(view); cam = Camera3D.new(); view.add_child(cam); cam.fov = 24.0; cam.current = true; tex = view.get_texture()
func set_who(who: String, worn := {}, item := "") -> void:
	if fig == null or fig.who != who:
		if fig: people.drop(fig)
		fig = people.make(who); fig.page = self; fig.yaw = turn
	fig.wear(worn); fig.hold(item); _aim()
func head() -> void: near = true; if fig: _aim()
func _aim() -> void:
	var tall: float = float(fig.k_.crown); var w := float(view.size.x) / view.size.y; var mid := tall * 0.54; var far := (tall * 1.28) / (2.0 * tan(deg_to_rad(12.0))); if w < 0.6: far *= 0.6 / w
	if near: mid = tall * 0.855; far = tall * 0.50 / (2.0 * tan(deg_to_rad(12.0))) * 0.98
	cam.position = Vector3(0, mid + far * 0.06, far); cam.look_at(Vector3(0, mid, 0))
func show(yes: bool) -> void: on = yes; view.render_target_update_mode = SubViewport.UPDATE_ALWAYS if yes else SubViewport.UPDATE_DISABLED
func once() -> void: view.render_target_update_mode = SubViewport.UPDATE_ONCE
func free_() -> void: people.drop(fig); view.queue_free()
