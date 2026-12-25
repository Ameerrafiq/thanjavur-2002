@tool
class_name Gopuram
extends Node3D
## The temple tower at the end of the lane: seven storeys that get smaller, each with its own row
## of pillars, niches, figures and small domes, and a barrel roof with brass pots.

const STOREYS := 7
const STONE: Array[Color] = [Color(0.80, 0.62, 0.44), Color(0.74, 0.55, 0.39)]
const EDGE := Color(0.90, 0.80, 0.62)
const PAINT: Array[Color] = [Color(0.62, 0.24, 0.20), Color(0.28, 0.46, 0.50), Color(0.72, 0.52, 0.22), Color(0.36, 0.44, 0.28)]


func _ready() -> void:
	var kit := MeshKit.new()
	var plaster := Materials.plaster()
	var wide := 11.0
	var deep := 7.0
	kit.box(plaster, Vector3(wide, 4.6, deep), _at(0, 2.3, 0), Color(0.62, 0.50, 0.39), 0.05, 1.0, 0.02)
	for i in 8:
		if i != 3 and i != 4:
			kit.box(plaster, Vector3(0.45, 4.3, 0.25), _at((i - 3.5) * wide / 7.6, 2.2, deep / 2 + 0.05), Color(0.68, 0.56, 0.43), 0.05)
	kit.box(Materials.iron(), Vector3(2.5, 3.6, 0.10), _at(0, 1.8, deep / 2 + 0.03), Color(0.10, 0.07, 0.05), 0.02)
	_edge(kit, 4.6, wide, deep)
	var y := 4.75
	for storey in STOREYS:
		wide *= 0.875
		deep *= 0.86
		var high := 2.45 - storey * 0.15
		_storey(kit, storey, y, wide, deep, high)
		y += high
	_roof(kit, y, wide, deep)
	var part := kit.commit(self)
	part.set_instance_shader_parameter("wall_top", 30.0)


func _storey(kit: MeshKit, storey: int, y: float, wide: float, deep: float, high: float) -> void:
	var plaster := Materials.plaster()
	var stone := STONE[storey % 2]
	kit.box(plaster, Vector3(wide, high, deep), _at(0, y + high / 2, 0), stone, 0.03)
	var niches := maxi(5, 9 - storey)
	niches += 1 - niches % 2
	var step := wide / niches
	var front := deep / 2
	for i in niches:
		var x := (i - (niches - 1) / 2.0) * step
		var middle := i == niches / 2
		var tall := high * (0.66 if middle else 0.52)
		var paint := PAINT[(i + storey) % PAINT.size()]
		kit.box(plaster, Vector3(step * 0.62, tall, 0.16), _at(x, y + tall / 2 + 0.06, front + 0.02), Color(0.16, 0.10, 0.08) if middle else paint.darkened(0.3), 0.02)
		for side: float in [-1.0, 1.0]:
			kit.lathe(plaster, PackedVector2Array([Vector2(0.075, 0), Vector2(0.05, 0.08), Vector2(0.05, tall - 0.12), Vector2(0.085, tall)]),
				_at(x + side * step * 0.36, y + 0.06, front + 0.14), EDGE, 7)
		if not middle:  # a standing figure
			var size := tall * 0.86
			kit.lathe(plaster, PackedVector2Array([Vector2(0.10, 0), Vector2(0.075, 0.30), Vector2(0.10, 0.52), Vector2(0.12, 0.66), Vector2(0.04, 0.75), Vector2(0.065, 0.85), Vector2(0.05, 0.94), Vector2(0.0, 1.05)]),
				_at(x, y + 0.08, front + 0.16) * Transform3D(Basis().scaled(Vector3(size, size, size)), Vector3.ZERO), paint.lightened(0.25), 8)
		# a small dome on the edge above every niche
		var dome := step * (0.46 if middle else 0.36)
		kit.lathe(plaster, PackedVector2Array([Vector2(1.0, 0), Vector2(1.08, 0.18), Vector2(0.95, 0.55), Vector2(0.55, 0.92), Vector2(0.16, 1.08), Vector2(0.16, 1.2), Vector2(0.0, 1.45)]),
			_at(x, y + high - 0.02, front - 0.02) * Transform3D(Basis().scaled(Vector3(dome, dome, dome) * 0.85), Vector3.ZERO), stone.lightened(0.12) if i % 2 else paint.lightened(0.12), 10)
	_edge(kit, y + high - 0.18, wide, deep)


func _edge(kit: MeshKit, y: float, wide: float, deep: float) -> void:
	kit.box(Materials.plaster(), Vector3(wide + 0.50, 0.13, deep + 0.50), _at(0, y, 0), EDGE, 0.05)
	kit.box(Materials.plaster(), Vector3(wide + 0.26, 0.12, deep + 0.26), _at(0, y + 0.11, 0), EDGE.darkened(0.12), 0.04)


func _roof(kit: MeshKit, y: float, wide: float, deep: float) -> void:
	var plaster := Materials.plaster()
	var radius := deep * 0.56
	var lying := Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(wide / 2, y + radius * 0.55, 0))
	kit.lathe(plaster, PackedVector2Array([Vector2(0, 0), Vector2(radius * 1.08, 0.0), Vector2(radius * 1.08, 0.18), Vector2(radius, 0.22), Vector2(radius, wide - 0.22),
		Vector2(radius * 1.08, wide - 0.18), Vector2(radius * 1.08, wide), Vector2(0, wide)]), lying, STONE[0], 26)
	for i in 7:
		kit.lathe(Materials.brass(), PackedVector2Array([Vector2(0.10, 0), Vector2(0.20, 0.10), Vector2(0.24, 0.26), Vector2(0.10, 0.44), Vector2(0.13, 0.50), Vector2(0.05, 0.62), Vector2(0.0, 1.0)]),
			_at((i - 3) * wide / 7.6, y + radius * 1.52, 0), Color(0.86, 0.64, 0.28), 12)


static func _at(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(x, y, z))
