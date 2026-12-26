extends "res://tower.gd"
var got_ := ""
func call_to(n: String) -> void: got_ = "tap " + n
func _drain(n: String) -> void: got_ = "sluice " + places[n].sluice
