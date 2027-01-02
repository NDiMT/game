extends RefCounted
## Alone. Also the pattern every transport follows:
##   open(code, create)      begin; state goes "opening" -> "up", or "failed" with a reason in why
##   poll(dt)                every frame
##   inbox                   what happened, to be emptied by the reader: ["in", peer], ["out", peer], ["msg", peer, bytes]
##   send(bytes)             everyone gets the newest one; it may be lost, and an older one may be skipped
##   close()
##   me                      my own name in the room, the same on every machine
var state := "closed"
var why := ""
var me := "me"
var inbox := []
var most := 2900                                               # bytes a message may have
func open(_code: String, _create: bool) -> void: state = "up"
func poll(_dt: float) -> void: pass
func send(_b: PackedByteArray) -> void: pass
func close() -> void: state = "closed"
