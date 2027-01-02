extends Node
## Records what really comes out of the engine (tape=<file.wav> behind --, with hear=1 also what was asked for). Works headless with blank=1: godot --headless --path . -- blank=1 dry=1 bot=1 skill=.7 tape=/x.wav secs=50 hear=1. Stops and quits after secs.
var _to := ""
var _fx := AudioEffectRecord.new()
var _t := 0.0
var _on := false
func begin(to: String) -> Node: _to = to; AudioServer.add_bus_effect(0, _fx); return self
func _process(dt: float) -> void:
	if not _on:
		if not get_parent()._ready: return
		_on = true; _fx.set_recording_active(true); print("TAPE %.3f begins" % get_parent()._t)
	_t += dt; var a: Dictionary = get_parent().get_parent().args; if _t < float(a.get("secs", "50")): return
	_fx.set_recording_active(false); _fx.get_recording().save_to_wav(_to); var s := get_parent(); print("TAPE %.3f ends; the ear took %.0f us a frame" % [s._t, float(s._used) / maxi(s._ticks, 1)]); set_process(false); get_tree().quit()
