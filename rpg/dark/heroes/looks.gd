extends RefCounted
## The colours of the four friends. One owned colour each, that reads at 15 m: knight crimson, ranger moss green, mage cold blue, cleric old gold and white.
const DYE := {                                                  # cloth, second cloth and ground of the braid, third cloth, dyed leather (linear)
	"knight": [Vector3(0.190, 0.010, 0.016), Vector3(0.085, 0.006, 0.012), Vector3(0.05, 0.05, 0.06), Vector3(0.05, 0.022, 0.012)],
	"ranger": [Vector3(0.034, 0.066, 0.015), Vector3(0.026, 0.032, 0.016), Vector3(0.20, 0.20, 0.155), Vector3(0.060, 0.036, 0.016)],
	"mage": [Vector3(0.018, 0.058, 0.166), Vector3(0.012, 0.028, 0.074), Vector3(0.15, 0.19, 0.27), Vector3(0.030, 0.028, 0.045)],
	"cleric": [Vector3(0.275, 0.262, 0.222), Vector3(0.130, 0.070, 0.018), Vector3(0.052, 0.026, 0.014), Vector3(0.060, 0.034, 0.018)]}
const STEEL := {"knight": Vector3(0.44, 0.54, 0.70), "ranger": Vector3(0.40, 0.46, 0.48), "mage": Vector3(0.36, 0.46, 0.66), "cleric": Vector3(0.52, 0.52, 0.52)}
const EYES := {"knight": Vector3(1.4, 0.36, 0.05), "ranger": Vector3(0.12, 1.1, 0.03), "mage": Vector3(0.05, 0.42, 1.5), "cleric": Vector3(1.3, 0.75, 0.16)}
const SPELL := {"knight": Vector3(1.0, 0.40, 0.10), "ranger": Vector3(0.45, 1.0, 0.25), "mage": Vector3(0.18, 0.55, 1.0), "cleric": Vector3(1.0, 0.62, 0.18)}
const WIDE := {"mage": [["robb", Vector3(0, 0.9, 0), Vector3(0, 0.2, 0), 0.25]], "cleric": [["robb", Vector3(0, 0.9, 0), Vector3(0, 0.2, 0), 0.25]], "knight": [["cape2", Vector3(0.03, 0.98, -0.17), Vector3(0.03, 0.4, -0.2), 0.13]], "ranger": [["cape2", Vector3(0, 0.98, -0.17), Vector3(0, 0.5, -0.2), 0.13]]}
static func material(cls: String, near := false) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://dark/look.gd").reads("hands/gear"); m.set_shader_parameter("dark_density", 288.0 if near else 64.0); m.set_shader_parameter("near", 1.0 if near else 0.0); m.set_shader_parameter("calm", 0.35 if near else 0.4)
	m.set_shader_parameter("dye", DYE.get(cls, DYE.knight)); m.set_shader_parameter("steel", STEEL.get(cls, STEEL.knight)); m.set_shader_parameter("eyes", EYES.get(cls, EYES.knight)); m.set_shader_parameter("spell", SPELL.get(cls, SPELL.knight)); m.set_shader_parameter("grade", 2); m.set_shader_parameter("who", ["", "knight", "ranger", "mage", "cleric"].find(cls)); return m
