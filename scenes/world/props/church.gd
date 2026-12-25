@tool
class_name Church
extends StaticBody3D
## A white and blue church as in many towns of Tamil Nadu: two towers with spires, a round window of coloured glass
## and a long nave with a tiled roof. It faces +Z. The origin is the middle of its front.

const WHITE := Color(0.92, 0.90, 0.85)
const BLUE := Color(0.38, 0.56, 0.70)
const PALE_BLUE := Color(0.70, 0.80, 0.86)
const GOLD := Color(0.86, 0.66, 0.30)
const GLASS: Array[Color] = [Color(0.85, 0.16, 0.14), Color(0.14, 0.34, 0.80), Color(0.95, 0.68, 0.14), Color(0.16, 0.58, 0.34), Color(0.58, 0.20, 0.62)]
const NAVE := 8.4
const LONG := 20.0
const TOWER := 5.0  ## the towers stand this far from the middle

var light_lines: Array[PackedVector3Array] = []


func _ready() -> void:
	var kit := MeshKit.new()
	_front(kit)
	_nave(kit)
	for side: float in [-1.0, 1.0]:
		_tower(kit, side * TOWER)
	for step in 4:
		kit.box(Materials.polished(), Vector3(4.8 - step * 0.5, 0.16, 2.0 - step * 0.45), _at(0, 0.08 + step * 0.16, 1.0 - step * 0.22), Color(0.62, 0.59, 0.55), 0.025, 0.7, 0.004)
	_ramp(4.4, Vector2(2.05, 0.0), Vector2(0.60, 0.64))
	_block(Vector3(3.3, 0.64, 0.6), Vector3(0, 0.32, 0.30))
	kit.commit(self).set_instance_shader_parameter("wall_top", 12.0)
	_block(Vector3(NAVE, 9.0, LONG), Vector3(0, 4.5, -LONG / 2))
	for side: float in [-1.0, 1.0]:
		_block(Vector3(3.3, 12.0, 3.3), Vector3(side * TOWER, 6.0, -1.3))


func _front(kit: MeshKit) -> void:
	var lime := Materials.fresh_plaster()
	kit.box(lime, Vector3(NAVE, 7.4, 0.7), _at(0, 3.7, -0.35), WHITE, 0.03, 0.8, 0.01)
	# the stepped gable above, with a cross
	var gable: Array[Vector2] = [Vector2(6.6, 0.55), Vector2(5.4, 0.55), Vector2(4.1, 0.60), Vector2(2.7, 0.65), Vector2(1.5, 0.60)]
	var y := 7.4
	for row in gable:
		kit.box(lime, Vector3(row.x, row.y, 0.6), _at(0, y + row.y / 2, -0.35), WHITE, 0.05)
		kit.box(lime, Vector3(row.x + 0.25, 0.10, 0.76), _at(0, y + row.y, -0.35), BLUE, 0.03)
		y += row.y
	_cross(kit, Vector3(0, y + 0.1, -0.35), 1.5)
	for level: float in [3.75, 7.35]:
		kit.box(lime, Vector3(NAVE + 0.1, 0.22, 0.95), _at(0, level, -0.35), BLUE, 0.05)
		kit.box(lime, Vector3(NAVE + 0.1, 0.10, 1.10), _at(0, level + 0.15, -0.35), WHITE, 0.03)
	# the door: three pointed arches, one inside the other
	for ring in 3:
		kit.arch(lime, _at(0, 0.60, 0.06 + 0.16 * (2 - ring)), Vector3(3.3 - ring * 0.45, 3.08, 0.18), 2.85 - ring * 0.45, 1.55, 1.42 - ring * 0.14, 0.75, [BLUE, WHITE, PALE_BLUE][ring])
	kit.box(Materials.wood(), Vector3(2.1, 2.9, 0.06), _at(0, 2.05, 0.04), Color(0.38, 0.24, 0.16), 0.02)
	for leaf: float in [-1.0, 1.0]:
		for row in 4:
			kit.box(Materials.wood(), Vector3(0.78, 0.52, 0.06), _at(leaf * 0.5, 0.98 + row * 0.62, 0.08), Color(0.46, 0.30, 0.19), 0.02)
		kit.tube(Materials.brass(), PackedVector3Array([Vector3(leaf * 0.10, 1.55, 0.14), Vector3(leaf * 0.10, 1.95, 0.14)]), PackedFloat32Array([0.02]), GOLD, 6)
		# pillars beside the door, and a niche window on each side
		kit.lathe(lime, PackedVector2Array([Vector2(0.24, 0), Vector2(0.24, 0.35), Vector2(0.15, 0.45), Vector2(0.13, 2.75), Vector2(0.22, 2.95), Vector2(0.22, 3.10)]), _at(leaf * 1.95, 0.55, 0.38), WHITE, 16)
		_window(kit, Transform3D(Basis(), Vector3(leaf * 2.95, 1.35, 0.03)), 0.62, 1.2)
	_rose(kit, Vector3(0, 5.62, 0.04), 1.25)
	# strings of light: along the steps of the gable, round the window and over the door
	var steps := PackedVector3Array([Vector3(-NAVE / 2, 7.55, 0.2)])
	y = 7.4
	for row in gable:
		y += row.y
		steps.append(Vector3(-row.x / 2 - 0.1, y - row.y + 0.15, 0.15))
		steps.append(Vector3(-row.x / 2 - 0.1, y + 0.08, 0.15))
	for i in range(steps.size() - 1, -1, -1):
		steps.append(Vector3(-steps[i].x, steps[i].y, steps[i].z))
	light_lines.append(steps)
	var ring_line := PackedVector3Array()
	for i in 25:
		ring_line.append(Vector3(cos(TAU * i / 24) * 1.55, 5.62 + sin(TAU * i / 24) * 1.55, 0.12))
	light_lines.append(ring_line)
	var door := PackedVector3Array()
	for point in MeshKit.arch_line(3.0, 2.15, 1.5, 0.75, 14):
		door.append(Vector3(point.x, point.y, 0.55))
	light_lines.append(door)


## Twelve petals of coloured glass between white stone.
func _rose(kit: MeshKit, at: Vector3, radius: float) -> void:
	var glass := Materials.light("glass", 1.0, 0.22)
	for i in 12:
		var a := TAU * i / 12
		var b := TAU * (i + 1) / 12
		for ring in 3:
			var near := radius * [0.20, 0.46, 0.74][ring] as float
			var far := radius * [0.43, 0.71, 0.97][ring] as float
			kit.quad(glass, [at + Vector3(cos(a) * near, sin(a) * near, 0), at + Vector3(cos(a) * far, sin(a) * far, 0), at + Vector3(cos(b) * far, sin(b) * far, 0), at + Vector3(cos(b) * near, sin(b) * near, 0)], GLASS[(i + ring * 2) % 5])
		kit.tube(Materials.fresh_plaster(), PackedVector3Array([at + Vector3(cos(a), sin(a), 0) * radius * 0.18 + Vector3.BACK * 0.03, at + Vector3(cos(a), sin(a), 0) * radius + Vector3.BACK * 0.03]), PackedFloat32Array([0.035]), WHITE, 6)
	var lying := Transform3D(Basis(Vector3.RIGHT, PI / 2), at)
	for ring: float in [0.18, 0.45, 0.73, 1.0]:
		var line := PackedVector3Array()
		for i in 33:
			line.append(at + Vector3(cos(TAU * i / 32) * radius * ring, sin(TAU * i / 32) * radius * ring, 0.03))
		kit.tube(Materials.fresh_plaster(), line, PackedFloat32Array([0.045 if ring < 1.0 else 0.10]), WHITE if ring < 1.0 else BLUE, 7)
	kit.lathe(glass, PackedVector2Array([Vector2(radius * 0.18, 0), Vector2(0, 0.05)]), lying, GLASS[2], 12)


## A tall pointed window of coloured glass, "at" the middle of its sill.
func _window(kit: MeshKit, at: Transform3D, wide: float, spring: float) -> void:
	var glass := Materials.light("glass", 1.0, 0.22)
	var rise := wide * 0.85
	kit.arch(Materials.fresh_plaster(), at, Vector3(wide + 0.36, spring + rise + 0.22, 0.16), wide, spring, rise, 0.75, BLUE)
	kit.box(Materials.fresh_plaster(), Vector3(wide + 0.5, 0.12, 0.26), at * _at(0, -0.06, 0.03), WHITE, 0.03)
	var rows := 5
	for row in rows:
		for side in 2:
			var y0 := spring * row / (rows - 1.0)
			var y1 := spring * (row + 1) / (rows - 1.0)
			var x0 := (side - 1) * wide / 2
			if row < rows - 1:
				kit.quad(glass, [at * Vector3(x0 + 0.02, y0 + 0.015, 0), at * Vector3(x0 + wide / 2 - 0.02, y0 + 0.015, 0), at * Vector3(x0 + wide / 2 - 0.02, y1 - 0.015, 0), at * Vector3(x0 + 0.02, y1 - 0.015, 0)], GLASS[(row + side * 2) % 5])
	var line := MeshKit.arch_line(wide, spring, rise, 0.75, 8)
	for i in 8:
		kit.quad(glass, [at * Vector3(line[i].x, spring + 0.015, 0), at * Vector3(line[i + 1].x, spring + 0.015, 0), at * Vector3(line[i + 1].x, line[i + 1].y, 0), at * Vector3(line[i].x, line[i].y, 0)], GLASS[2 if i < 4 else 0])


func _nave(kit: MeshKit) -> void:
	var lime := Materials.fresh_plaster()
	kit.box(lime, Vector3(NAVE - 0.4, 6.6, LONG - 0.8), _at(0, 3.3, -LONG / 2 - 0.4), WHITE.darkened(0.03), 0.03, 1.0, 0.012)
	for side: float in [-1.0, 1.0]:
		var turn := Basis(Vector3.UP, side * PI / 2)
		for i in 5:
			var z := -4.6 - i * 3.4
			_window(kit, Transform3D(turn, Vector3(side * (NAVE / 2 - 0.18), 1.9, z)), 1.1, 2.0)
			kit.box(lime, Vector3(0.9, 4.6, 0.5), _at(side * (NAVE / 2 + 0.15), 2.3, z - 1.7), WHITE, 0.05)
			kit.box(lime, Vector3(0.55, 1.3, 0.5), Transform3D(Basis(Vector3.BACK, side * 0.35), Vector3(side * (NAVE / 2 - 0.02), 5.0, z - 1.7)), PALE_BLUE, 0.05)
		# the roof
		var slope := Basis(Vector3.BACK, -side * 0.62)
		kit.box(Materials.clay(), Vector3(5.6, 0.14, LONG - 0.7), Transform3D(slope, Vector3(side * 2.2, 8.05, -LONG / 2 - 0.4)), Color(0.60, 0.29, 0.19), 0.03, 0.5, 0.02)
		for row in 11:
			kit.box(Materials.clay(), Vector3(0.10, 0.10, LONG - 0.6), Transform3D(slope, Vector3(side * 2.2, 8.05, -LONG / 2 - 0.4)) * _at((row - 5) * 0.5, 0.08, 0), Color(0.52, 0.24, 0.16), 0.04)


func _tower(kit: MeshKit, x: float) -> void:
	var lime := Materials.fresh_plaster()
	var z := -1.3
	var y := 0.0
	for level in 3:
		var wide := 3.2 - level * 0.28
		var high := [4.0, 3.9, 3.5][level] as float
		kit.box(lime, Vector3(wide, high, wide), _at(x, y + high / 2, z), WHITE, 0.03, 0.9, 0.01)
		for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			kit.box(lime, Vector3(0.42, high, 0.42), _at(x + corner.x * (wide / 2 - 0.10), y + high / 2, z + corner.y * (wide / 2 - 0.10)), PALE_BLUE if level % 2 else WHITE, 0.05)
		kit.box(lime, Vector3(wide + 0.45, 0.20, wide + 0.45), _at(x, y + high - 0.06, z), BLUE, 0.05)
		kit.box(lime, Vector3(wide + 0.62, 0.10, wide + 0.62), _at(x, y + high + 0.08, z), WHITE, 0.03)
		for face in 4:
			var turn := Basis(Vector3.UP, face * PI / 2)
			var place := Transform3D(Basis(), Vector3(x, 0, z)) * Transform3D(turn, turn * Vector3(0, y, wide / 2 + 0.02))
			if level < 2:
				_window(kit, place * _at(0, 1.15, 0.0), 0.80, 1.35)
			else:  # louvres in front of the bells
				kit.arch(lime, place * _at(0, 0.45, 0.0), Vector3(1.75, 2.45, 0.18), 1.30, 1.25, 0.95, 0.75, BLUE)
				kit.box(Materials.iron(), Vector3(1.28, 2.1, 0.02), place * _at(0, 1.5, 0), Color(0.09, 0.07, 0.06), 0.004)
				for k in 8:
					kit.box(Materials.wood(), Vector3(1.28, 0.17, 0.03), place * Transform3D(Basis(Vector3.RIGHT, 0.7), Vector3(0, 0.62 + k * 0.20, 0.05)), Color(0.40, 0.50, 0.55), 0.006)
		light_lines.append(PackedVector3Array([Vector3(x - wide / 2 - 0.25, y + high - 0.2, z + wide / 2 + 0.28), Vector3(x + wide / 2 + 0.25, y + high - 0.2, z + wide / 2 + 0.28)]))
		y += high
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:  # small pinnacles
		kit.lathe(lime, PackedVector2Array([Vector2(0.20, 0), Vector2(0.20, 0.5), Vector2(0.26, 0.58), Vector2(0.10, 1.1), Vector2(0.0, 1.55)]), _at(x + corner.x * 1.25, y + 0.1, z + corner.y * 1.25), PALE_BLUE, 8)
	kit.lathe(lime, PackedVector2Array([Vector2(1.18, 0.0), Vector2(1.10, 0.35), Vector2(0.80, 1.6), Vector2(0.42, 3.4), Vector2(0.10, 4.9), Vector2(0.0, 5.0)]), _at(x, y + 0.1, z), BLUE, 8)
	for i in 8:
		var a := TAU * i / 8
		kit.tube(lime, PackedVector3Array([Vector3(x + cos(a) * 1.18, y + 0.1, z + sin(a) * 1.18), Vector3(x + cos(a) * 0.80, y + 1.7, z + sin(a) * 0.80), Vector3(x + cos(a) * 0.42, y + 3.5, z + sin(a) * 0.42), Vector3(x, y + 5.05, z)]), PackedFloat32Array([0.05]), WHITE, 5)
		if i % 2 == 0:
			light_lines.append(PackedVector3Array([Vector3(x + cos(a + 0.39) * 1.20, y + 0.2, z + sin(a + 0.39) * 1.20), Vector3(x, y + 5.0, z)]))
	_cross(kit, Vector3(x, y + 5.0, z), 1.2)


func _cross(kit: MeshKit, foot: Vector3, high: float) -> void:
	kit.lathe(Materials.brass(), PackedVector2Array([Vector2(0.10, 0), Vector2(0.14, 0.08), Vector2(0.05, 0.18)]), Transform3D(Basis(), foot), GOLD, 10)
	kit.box(Materials.brass(), Vector3(high * 0.09, high, high * 0.09), Transform3D(Basis(), foot + Vector3.UP * (high / 2 + 0.1)), GOLD, 0.02)
	kit.box(Materials.brass(), Vector3(high * 0.58, high * 0.09, high * 0.09), Transform3D(Basis(), foot + Vector3.UP * (high * 0.68 + 0.1)), GOLD, 0.02)


func _block(size: Vector3, at: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = at
	add_child(collision)


## A slope that nobody sees, so that the boy walks up steps instead of having to jump.
func _ramp(wide: float, from: Vector2, to: Vector2) -> void:
	var way := to - from  # x is z, y is height
	var shape := BoxShape3D.new()
	shape.size = Vector3(wide, 0.1, way.length())
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.transform = Transform3D(Basis(Vector3.RIGHT, atan2(way.y, -way.x)), Vector3(0, (from.y + to.y) / 2, (from.x + to.x) / 2)).translated_local(Vector3.DOWN * 0.05)
	add_child(collision)


static func _at(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(x, y, z))
