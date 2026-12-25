@tool
class_name CoconutPalm
extends StaticBody3D
## A coconut palm for the yards: a leaning, ringed trunk and drooping leaves that move in the wind.

@export var tree_seed := 1
@export_range(6.0, 12.0) var high := 9.0

var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_random.seed = tree_seed
	var kit := MeshKit.new()
	var lean := Vector3(_random.randf_range(-1.0, 1.0), 0, _random.randf_range(-1.0, 1.0))
	var path := PackedVector3Array()
	var radii := PackedFloat32Array()
	for i in 25:
		var t := i / 24.0
		path.append(lean * t * t + Vector3.UP * high * t)
		radii.append(lerpf(0.17, 0.10, t) + 0.10 * exp(-t * 14.0) + (0.008 if i % 2 else 0.0))
	kit.tube(Materials.bark(), path, radii, Color(0.62, 0.57, 0.50), 10)
	var top := path[24]
	for i in 9:
		var a := _random.randf() * TAU
		var at := Transform3D(Basis(), top + Vector3(cos(a) * 0.20, -0.22 - 0.10 * (i % 3), sin(a) * 0.20))
		kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0, -0.13), Vector2(0.09, -0.08), Vector2(0.115, 0.0), Vector2(0.08, 0.09), Vector2(0, 0.13)]), at,
			Color(0.42, 0.44, 0.16).lerp(Color(0.60, 0.42, 0.18), _random.randf()), 9)
	kit.commit(self)
	_fronds(top)
	var shape := CylinderShape3D.new()
	shape.radius = 0.2
	shape.height = 4.0
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = 2.0
	add_child(collision)


func _fronds(top: Vector3) -> void:
	var kit := MeshKit.new()
	var material: ShaderMaterial = Materials.leaves().duplicate()
	material.set_shader_parameter("use_leaf", false)
	material.set_shader_parameter("middle", to_global(top - Vector3.UP * 1.5))
	material.set_shader_parameter("roundness", 0.45)
	material.set_shader_parameter("sway", 0.07)
	for i in 19:
		var a := TAU * i / 19 * 1.9 + _random.randf_range(-0.2, 0.2)
		var rise := lerpf(1.15, -0.35, i / 18.0)
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-sin(a), 0, cos(a))
		var length := _random.randf_range(2.7, 3.3)
		var green := Color(0.24, 0.36, 0.13).lerp(Color(0.46, 0.44, 0.18), clampf(i / 18.0 + _random.randf_range(-0.2, 0.2), 0, 1) * 0.7)
		var rib := PackedVector3Array()
		for k in 13:
			var t := k / 12.0
			rib.append(top + out * length * t * (1.0 - 0.18 * t) + Vector3.UP * length * (rise * t * 0.62 - 0.72 * t * t))
		kit.tube(Materials.bark(), rib, PackedFloat32Array([0.03, 0.028, 0.025, 0.022, 0.02, 0.018, 0.016, 0.014, 0.012, 0.010, 0.008, 0.006, 0.004]), Color(0.52, 0.50, 0.26), 4)
		for k in 34:
			var t := 0.10 + 0.9 * k / 33.0
			var place := rib[mini(int(t * 12), 11)].lerp(rib[mini(int(t * 12), 11) + 1], fposmod(t * 12, 1.0) if t < 1.0 else 1.0)
			var reach := 0.62 * sin(PI * (0.12 + 0.80 * t)) + 0.08
			for way: float in [-1.0, 1.0]:
				var tip := place + (side * way * 0.80 + out * 0.42).normalized() * reach + Vector3.DOWN * reach * 0.62
				var middle := place.lerp(tip, 0.45) + Vector3.UP * reach * 0.10
				var wide := out * 0.026
				kit.quad(material, [place - wide * 0.4, place + wide * 0.4, middle + wide, middle - wide], green)
				kit.quad(material, [middle - wide, middle + wide, tip + wide * 0.1, tip - wide * 0.1], green)
	var part := kit.commit(self)
	part.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # it falls behind the houses, where nobody sees it
