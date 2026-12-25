@tool
class_name Horizon
extends Node3D
## What you see over the walls: other roofs, trees and coconut palms, and rice fields behind them.
## Each kind is one simple shape drawn many times, without shadows, so all of it costs little.

const NEAR := 17.0  ## metres from the middle of a street
const FAR := 120.0

@export var routes: Array[Path3D] = []

var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_random.seed = 77
	for street: Street in get_parent().find_children("*", "Street", true, false):
		routes.append(street.route)
	var roofs: Array[Transform3D] = []
	var walls: Array[Color] = []
	var crowns: Array[Transform3D] = []
	var greens: Array[Color] = []
	var palms: Array[Transform3D] = []
	var light: Array[Color] = []
	var pastel: Array[Color] = [Color(0.86, 0.74, 0.56), Color(0.70, 0.76, 0.78), Color(0.82, 0.62, 0.50), Color(0.74, 0.78, 0.66), Color(0.88, 0.84, 0.74)]
	for i in 1500:
		var at := Vector3(_random.randf_range(-FAR, FAR), 0, _random.randf_range(-FAR - 40, FAR + 30))
		var away := _from_street(at)
		if away < NEAR or away > 95.0:
			continue
		var turn := Basis(Vector3.UP, _random.randf() * TAU)
		if away < 60.0 and i % 5 == 0 and away > 21.0:
			roofs.append(Transform3D(turn * Basis().scaled(Vector3(_random.randf_range(6, 9), _random.randf_range(3.3, 7.2), _random.randf_range(6, 9))), at))
			walls.append(pastel[_random.randi() % pastel.size()])
		elif i % 5 < 4 and (away < 70.0 or i % 2):
			var size := _random.randf_range(2.6, 5.2)
			crowns.append(Transform3D(turn * Basis().scaled(Vector3(size, size * _random.randf_range(0.75, 1.0), size)), at + Vector3.UP * size * 0.62))
			greens.append(Color(0.62, 0.72, 0.55).lerp(Color(0.95, 0.95, 0.75), _random.randf()))
		if i % 6 == 1:
			palms.append(Transform3D(turn * _random.randf_range(0.8, 1.25), at + Vector3(2, 0, 1)))
			light.append(Color.WHITE)
	_many(_house(), roofs, walls)
	_many(_crown(), crowns, greens)
	_many(_palm(), palms, light)


func _from_street(at: Vector3) -> float:
	var nearest := INF
	for route in routes:
		nearest = minf(nearest, route.curve.get_closest_point(at).distance_to(at))
	for area in MainRoad.FIELDS:
		if area.grow(6.0).has_point(Vector2(at.x, at.z)):
			return 0.0
	# the yards of the mosque and the church, and the temple tower
	for spot: Vector3 in [Vector3(-14, 0, 40), Vector3(10, 0, 92), Vector3(3, 0, -99), Vector3(-22, 0, -99), Vector3(26, 0, -92)]:
		nearest = minf(nearest, spot.distance_to(at) - 2.0)
	return nearest


func _many(mesh: ArrayMesh, spots: Array[Transform3D], colors: Array[Color]) -> void:
	var copies := MultiMesh.new()
	copies.transform_format = MultiMesh.TRANSFORM_3D
	copies.use_colors = true
	copies.mesh = mesh
	copies.instance_count = spots.size()
	for i in spots.size():
		copies.set_instance_transform(i, spots[i])
		copies.set_instance_color(i, colors[i])
	var part := MultiMeshInstance3D.new()
	part.multimesh = copies
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	part.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(part)


## A flat-roofed house of size 1, with a parapet and dark windows.
func _house() -> ArrayMesh:
	var kit := MeshKit.new()
	var wall := Materials.clay()
	kit.box(wall, Vector3(1, 1, 1), _at(0, 0.5, 0), Color.WHITE, 0.004)
	kit.box(wall, Vector3(1.03, 0.03, 1.03), _at(0, 0.90, 0), Color(0.9, 0.88, 0.84), 0.0)
	for face in 4:
		for i in 3:
			kit.box(Materials.window() if (face + i) % 2 else wall, Vector3(0.12, 0.20, 0.01), Transform3D(Basis(Vector3.UP, face * PI / 2), Basis(Vector3.UP, face * PI / 2) * Vector3((i - 1) * 0.28, 0.62, 0.502)), Color(1.0, 0.78, 0.46) if (face + i) % 2 else Color(0.3, 0.26, 0.22), 0.0)
	return kit.mesh()


## A round tree of leaf cards around soft balls, dark below and light on top.
func _crown() -> ArrayMesh:
	var material: ShaderMaterial = Materials.leaves().duplicate()
	material.set_shader_parameter("sway", 0.0)
	material.set_shader_parameter("roundness", 0.0)
	var kit := MeshKit.new()
	var inner := PackedVector2Array([Vector2(0, -0.35), Vector2(0.55, -0.15), Vector2(0.72, 0.15), Vector2(0.5, 0.50), Vector2(0, 0.68)])
	kit.lathe(Materials.clay(), inner, Transform3D(), Color(0.20, 0.33, 0.12), 9)  # so that nobody sees through the crown
	kit.tube(Materials.bark(), PackedVector3Array([Vector3(0, -0.85, 0), Vector3(0.03, -0.2, 0)]), PackedFloat32Array([0.07, 0.05]), Color(0.9, 0.8, 0.7), 5)
	var mesh := kit.mesh()
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 170:
		var up := lerpf(-0.45, 1.0, (i + 0.5) / 170.0)
		var a := i * 2.39996
		var way := Vector3(cos(a) * sqrt(maxf(1.0 - up * up, 0.0)), up, sin(a) * sqrt(maxf(1.0 - up * up, 0.0)))
		var middle := way * (0.80 + 0.16 * sin(way.x * 7.0) * sin(way.z * 6.0 + way.y * 5.0)) * Vector3(1.0, 0.72, 1.0)
		var leaf_up := (way + Vector3(_random.randfn(), _random.randfn(), _random.randfn()) * 0.55).normalized()
		var side := leaf_up.cross(Vector3(_random.randfn(), _random.randfn(), _random.randfn())).normalized() * 0.21
		var shade := lerpf(0.62, 1.15, clampf(up * 0.6 + 0.4, 0.0, 1.0)) * _random.randf_range(0.85, 1.1)
		var corners: Array[Vector3] = [middle - side, middle + side, middle + side + leaf_up * 0.42, middle - side + leaf_up * 0.42]
		var uvs: Array[Vector2] = [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
		for k: int in [0, 2, 1, 0, 3, 2]:
			tool.set_uv(uvs[k])
			tool.set_normal(way)
			tool.set_color(Color(shade, shade, shade))
			tool.add_vertex(corners[k])
	tool.commit(mesh)
	mesh.surface_set_material(mesh.get_surface_count() - 1, material)
	return mesh


func _palm() -> ArrayMesh:
	var kit := MeshKit.new()
	kit.tube(Materials.bark(), PackedVector3Array([Vector3.ZERO, Vector3(0.3, 4.5, 0.1), Vector3(0.9, 9.0, 0.2)]), PackedFloat32Array([0.22, 0.14, 0.10]), Color(0.52, 0.46, 0.40), 5)
	var top := Vector3(0.9, 9.0, 0.2)
	for i in 11:
		var a := TAU * i / 11
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-sin(a), 0, cos(a))
		var rise := 0.9 - 0.5 * (i % 3)
		var before := top
		for k in 6:
			var t := (k + 1) / 6.0
			var next := top + out * 3.2 * t * (1.0 - 0.15 * t) + Vector3.UP * 3.0 * (rise * t * 0.6 - 0.75 * t * t)
			var wide := 0.42 * sin(PI * (0.15 + 0.8 * (t - 0.08)))
			for way: float in [-1.0, 1.0]:
				kit.quad(Greenery.leaf_material(), [before, before + side * way * wide + Vector3.DOWN * wide * 0.7, next + side * way * wide + Vector3.DOWN * wide * 0.7, next], Color(0.28, 0.38, 0.14))
			before = next
	return kit.mesh()


static func _at(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(x, y, z))
