class_name Cow
extends StaticBody3D
## Lakshmi: a white cow with a hump, painted horns, a bell and a string of marigolds. She chews, looks round and swings her tail.
## She looks to +Z.

var _head := Node3D.new()
var _tail := Node3D.new()
var _time := 0.0
var _next_moo := 9.0


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	var kit := MeshKit.new()
	var hide := Color(0.90, 0.86, 0.78)
	var grey := Color(0.56, 0.50, 0.46)
	var skin := Materials.clay()
	var lying := func(y: float, z: float, tilt := 0.0) -> Transform3D: return Transform3D(Basis(Vector3.RIGHT, PI / 2 + tilt).scaled(Vector3(0.86, 1, 1)), Vector3(0, y, z))
	kit.lathe(skin, PackedVector2Array([Vector2(0.0, -0.82), Vector2(0.17, -0.80), Vector2(0.29, -0.68), Vector2(0.345, -0.40), Vector2(0.375, -0.05), Vector2(0.355, 0.32), Vector2(0.30, 0.62), Vector2(0.20, 0.80), Vector2(0.0, 0.86)]), lying.call(1.06, 0.0), hide, 26)
	kit.lathe(skin, PackedVector2Array([Vector2(0.24, 0.0), Vector2(0.20, 0.12), Vector2(0.10, 0.22), Vector2(0.0, 0.25)]), Transform3D(Basis(Vector3.RIGHT, 0.2), Vector3(0, 1.33, 0.46)), hide.darkened(0.06), 18)
	kit.lathe(skin, PackedVector2Array([Vector2(0.24, 0.0), Vector2(0.20, 0.25), Vector2(0.155, 0.52), Vector2(0.14, 0.66)]), Transform3D(Basis(Vector3.RIGHT, 0.95), Vector3(0, 1.12, 0.62)), hide, 18)
	kit.quad(skin, [Vector3(0, 1.32, 1.05), Vector3(0, 0.84, 0.72), Vector3(0, 0.88, 0.30), Vector3(0, 1.1, 0.5)], hide.darkened(0.08))
	kit.lathe(skin, PackedVector2Array([Vector2(0.0, -0.13), Vector2(0.10, -0.09), Vector2(0.17, 0.02), Vector2(0.16, 0.16)]), Transform3D(Basis(), Vector3(0, 0.72, -0.42)), Color(0.86, 0.62, 0.56), 16)
	for x: float in [-1.0, 1.0]:
		for end: Array in [[0.52, 1.0], [-0.58, -1.0]]:
			var z: float = end[0]
			var back: float = end[1]
			kit.tube(skin, PackedVector3Array([Vector3(x * 0.18, 0.98, z), Vector3(x * 0.19, 0.72, z - 0.02 * back), Vector3(x * 0.18, 0.44, z + (0.0 if back > 0 else -0.05)), Vector3(x * 0.18, 0.12, z), Vector3(x * 0.18, 0.07, z + 0.02)]), PackedFloat32Array([0.150, 0.110, 0.062, 0.048, 0.060]), hide.darkened(0.05), 12)
			kit.lathe(Materials.polished(), PackedVector2Array([Vector2(0.075, 0.0), Vector2(0.066, 0.07), Vector2(0.0, 0.08)]), Transform3D(Basis(), Vector3(x * 0.18, 0.0, z + 0.02)), Color(0.20, 0.17, 0.15), 12)
	var beads := Color(0.96, 0.58, 0.10)
	for i in 30:
		var a := TAU * i / 30
		var ring := Transform3D(Basis(Vector3.RIGHT, 0.75), Vector3(0, 1.32, 0.86))
		kit.lathe(skin, PackedVector2Array([Vector2(0.0, -0.028), Vector2(0.034, 0.0), Vector2(0.0, 0.028)]), ring * Transform3D(Basis(Vector3.UP, i), Vector3(cos(a) * 0.21, 0, sin(a) * 0.23)), beads if i % 5 else Color(0.80, 0.16, 0.14), 7)
	kit.commit(self)
	# the head, on its own, so that it can move
	var part := MeshKit.new()
	part.lathe(skin, PackedVector2Array([Vector2(0.0, -0.18), Vector2(0.12, -0.15), Vector2(0.155, -0.02), Vector2(0.135, 0.14), Vector2(0.095, 0.30), Vector2(0.092, 0.40), Vector2(0.0, 0.45)]), Transform3D(Basis(Vector3.RIGHT, 2.05), Vector3.ZERO), hide, 18)
	part.lathe(skin, PackedVector2Array([Vector2(0.096, 0.0), Vector2(0.098, 0.07), Vector2(0.0, 0.12)]), Transform3D(Basis(Vector3.RIGHT, 2.05), Vector3(0, -0.155, 0.305)), grey.darkened(0.3), 14)
	for x: float in [-1.0, 1.0]:
		part.tube(Materials.polished(), PackedVector3Array([Vector3(x * 0.07, 0.10, -0.06), Vector3(x * 0.17, 0.26, -0.08), Vector3(x * 0.13, 0.42, -0.02)]), PackedFloat32Array([0.032, 0.026, 0.008]), Color(0.16, 0.36, 0.62) if x > 0 else Color(0.74, 0.18, 0.16), 10)
		part.tube(skin, PackedVector3Array([Vector3(x * 0.11, 0.05, -0.05), Vector3(x * 0.22, 0.02, -0.07), Vector3(x * 0.33, -0.06, -0.05)]), PackedFloat32Array([0.022, 0.058, 0.012]), hide.darkened(0.12), 9)
		part.lathe(Materials.polished(), PackedVector2Array([Vector2(0.0, -0.030), Vector2(0.027, -0.012), Vector2(0.027, 0.012), Vector2(0.0, 0.030)]), Transform3D(Basis(), Vector3(x * 0.122, 0.0, 0.075)), Color(0.05, 0.035, 0.03), 12)
	part.lathe(Materials.brass(), PackedVector2Array([Vector2(0.055, -0.36), Vector2(0.045, -0.29), Vector2(0.015, -0.25), Vector2(0.0, -0.25)]), Transform3D(Basis(), Vector3(0, -0.02, -0.14)), Color(0.80, 0.60, 0.28), 14)
	part.lathe(skin, PackedVector2Array([Vector2(0.022, 0.0), Vector2(0.0, 0.006)]), Transform3D(Basis(Vector3.RIGHT, 1.0), Vector3(0, 0.075, 0.105)), Color(0.76, 0.10, 0.08), 12)
	part.commit(_head)
	_head.position = Vector3(0, 1.60, 1.17)
	add_child(_head)
	var rope := MeshKit.new()
	rope.tube(skin, PackedVector3Array([Vector3.ZERO, Vector3(0, -0.30, -0.10), Vector3(0, -0.62, -0.07)]), PackedFloat32Array([0.026, 0.016, 0.012]), hide, 7)
	rope.lathe(skin, PackedVector2Array([Vector2(0.0, -0.24), Vector2(0.035, -0.12), Vector2(0.018, 0.0)]), Transform3D(Basis(), Vector3(0, -0.60, -0.07)), Color(0.22, 0.18, 0.16), 9)
	rope.commit(_tail)
	_tail.position = Vector3(0, 1.22, -0.82)
	add_child(_tail)
	for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		mesh.gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC
		mesh.visibility_range_end = 60.0
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.72, 1.5, 2.2)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = Vector3(0, 0.75, 0.15)
	add_child(collision)


func _process(delta: float) -> void:
	_time += delta
	_head.rotation = Vector3(0.10 + 0.05 * sin(_time * 0.8) + 0.018 * sin(_time * 7.0), 0.30 * smoothstep(0.5, 0.95, sin(_time * 0.31)), 0)
	_tail.rotation = Vector3(0.05, 0, 0.42 * sin(_time * 1.7) * smoothstep(-0.2, 0.6, sin(_time * 0.43)))
	_next_moo -= delta
	if _next_moo < 0.0:
		_next_moo = randf_range(20.0, 45.0)
		EventBus.play("moo", _head.global_position)
