extends RefCounted
## Through the page the game is shown on: web/index.html keeps window.Net, which sits on the page's own room. Only in the web build.
var state := "closed"
var why := ""
var me := ""
var inbox := []
var most := 2900                                               # as base64 inside one 4 KiB object
var _net: JavaScriptObject
var _cb: JavaScriptObject

static func here() -> bool:                                    # is there a page that can do it? Known a moment after the start
	if not OS.has_feature("web"): return false
	var n := JavaScriptBridge.get_interface("Net")
	return n != null and bool(n.ready)

func open(code: String, create: bool) -> void:
	state = "opening"
	if not OS.has_feature("web"): state = "failed"; why = "unreachable"; return
	_net = JavaScriptBridge.get_interface("Net"); _cb = JavaScriptBridge.create_callback(_heard)
	_net.open(code, create, _cb)

func _heard(a: Array) -> void:
	match str(a[0]):
		"up": me = str(a[1]); state = "up"
		"fail": state = "failed"; why = str(a[1])
		"in": inbox.append(["in", str(a[1])])
		"out": inbox.append(["out", str(a[1])])
		"msg":
			var s := str(a[2])
			if s.length() < 6000: inbox.append(["msg", str(a[1]), Marshalls.base64_to_raw(s)])

func poll(_dt: float) -> void: pass
func send(b: PackedByteArray) -> void:
	if state == "up": _net.send(Marshalls.raw_to_base64(b))
func close() -> void:
	if _net: _net.close()
	state = "closed"
