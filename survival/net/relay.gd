extends RefCounted
## Through server/relay.js: ws(s)://host[:port]/CODE?new=1. Text frames are the relay speaking, binary ones carry [length of name][name][bytes].
var url := "ws://127.0.0.1:7777"
var state := "closed"
var why := ""
var me := ""
var inbox := []
var most := 2900
var _ws: WebSocketPeer
var _t := 0.0
var _code := ""
var _tries := 0

func open(code: String, create: bool) -> void:
	_code = code; state = "opening"; _t = 0.0; _dial(create)
func _dial(create: bool) -> void:
	_ws = WebSocketPeer.new(); _ws.inbound_buffer_size = 1 << 17; _ws.outbound_buffer_size = 1 << 17
	if _ws.connect_to_url("%s/%s%s" % [url.trim_suffix("/"), _code, "?new=1" if create else ""]) != OK: _fail("unreachable")
func _fail(s: String) -> void: state = "failed"; why = s

func poll(dt: float) -> void:
	if _ws == null: return
	_ws.poll(); _t += dt
	while _ws.get_available_packet_count() > 0:
		var b := _ws.get_packet()
		if _ws.was_string_packet():
			var d: Variant = JSON.parse_string(b.get_string_from_utf8())
			if not d is Dictionary: continue
			if d.has("me"): me = str(d.me); state = "up"
			if d.has("no"): _fail(str(d.no))
			if d.has("in"): inbox.append(["in", str(d.in)])
			if d.has("out"): inbox.append(["out", str(d.out)])
		elif b.size() > 2 and b.size() > b[0] + 1: inbox.append(["msg", b.slice(1, 1 + b[0]).get_string_from_utf8(), b.slice(1 + b[0])])
	if _ws.get_ready_state() == WebSocketPeer.STATE_CLOSED:
		if state == "opening": _fail("unreachable")
		elif state == "up": _fail("lost")
	elif state == "opening" and _t > 9.0: _fail("unreachable")

func send(b: PackedByteArray) -> void:
	if state == "up" and _ws.get_current_outbound_buffered_amount() < 16000: _ws.send(b)
func close() -> void:
	if _ws: _ws.close(); _ws.poll()
	state = "closed"
