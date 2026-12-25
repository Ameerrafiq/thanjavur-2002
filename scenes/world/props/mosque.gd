@tool
class_name Mosque
extends StaticBody3D
## A small-town mosque: a prayer hall with five arches, two minarets, a ribbed green dome and a stone courtyard.
## The hall faces +Z (east), so that people who pray look west, as in Thanjavur. The origin is the middle of its front.

const WHITE := Color(0.91, 0.89, 0.82)
const GREEN := Color(0.17, 0.42, 0.31)
const PALE_GREEN := Color(0.62, 0.76, 0.66)
const GOLD := Color(0.86, 0.64, 0.28)
const WIDE := 15.0
const DEEP := 10.0
const HIGH := 5.2
const TOWER := 7.35  ## the minarets stand this far from the middle

## Where strings of light can hang: along the roof, round the towers and over the dome.
var light_lines: Array[PackedVector3Array] = []


func _ready() -> void:
	var kit := MeshKit.new()
	_hall(kit)
	_dome(kit, Vector3(0, HIGH + 0.5, -DEEP * 0.55), 2.5, GREEN)
	for side: float in [-1.0, 1.0]:
		_dome(kit, Vector3(side * 4.7, HIGH + 0.45, -DEEP * 0.5), 1.05, PALE_GREEN)
		_minaret(kit, Vector3(side * TOWER, 0, -0.5))
	var part := kit.commit(self)
	part.set_instance_shader_parameter("wall_top", HIGH + 0.4)
	_block(Vector3(WIDE, HIGH, DEEP - 2.6), Vector3(0, HIGH / 2, -DEEP / 2 - 1.3))
	for i in 6:  # the pillars of the arches, and the step in front
		_block(Vector3(0.5, 3.0, 0.5), Vector3((i - 2.5) * WIDE / 5.0 * 0.985, 1.5, -0.25))
	_block(Vector3(WIDE + 0.6, 0.18, 3.2), Vector3(0, 0.09, -1.1))
	_ramp(WIDE + 0.6, Vector2(1.0, 0.0), Vector2(0.5, 0.18))


func _hall(kit: MeshKit) -> void:
	var lime := Materials.fresh_plaster()
	var bay := WIDE / 5.0
	kit.box(lime, Vector3(WIDE, HIGH, DEEP - 2.6), _at(0, HIGH / 2, -DEEP / 2 - 1.3), WHITE, 0.04, 0.8, 0.012)
	kit.box(Materials.polished(), Vector3(WIDE + 0.6, 0.18, 3.2), _at(0, 0.09, -1.1), Color(0.60, 0.56, 0.50), 0.03, 0.8, 0.004)
	for i in 5:
		var x := (i - 2) * bay
		var middle := i == 2
		kit.arch(lime, _at(x, 0.18, -0.25), Vector3(bay, HIGH - 0.18, 0.50), 2.15, 2.15, 1.55 if middle else 1.35, 0.55, WHITE)
		# a second, thinner arch in green, and a panel around it
		kit.arch(lime, _at(x, 0.18, 0.02), Vector3(2.42, 4.25 if middle else 4.0, 0.10), 2.15, 2.15, 1.55 if middle else 1.35, 0.55, PALE_GREEN)
		for side: float in [-1.0, 1.0]:
			kit.lathe(Materials.polished(), PackedVector2Array([Vector2(0.17, 0), Vector2(0.17, 0.12), Vector2(0.11, 0.18), Vector2(0.095, 1.80), Vector2(0.15, 1.92), Vector2(0.15, 2.0)]), _at(x + side * 1.16, 0.18, 0.06), Color(0.80, 0.76, 0.68), 14)
		# doors and latticed windows in the back wall of the veranda
		var back := -2.62
		if i % 2 == 0:
			kit.arch(lime, _at(x, 0.18, back + 0.06), Vector3(1.9, 3.5, 0.16), 1.35, 1.75, 0.95, 0.55, GREEN)
			kit.box(Materials.wood(), Vector3(1.35, 2.7, 0.05), _at(x, 1.5, back + 0.02), Color(0.40, 0.27, 0.18), 0.02)
			for leaf: float in [-1.0, 1.0]:
				for row in 3:
					kit.box(Materials.wood(), Vector3(0.48, 0.60, 0.05), _at(x + leaf * 0.33, 0.62 + row * 0.72, back + 0.05), Color(0.48, 0.33, 0.21), 0.02)
		else:
			kit.arch(lime, _at(x, 0.95, back + 0.05), Vector3(1.6, 2.45, 0.14), 1.15, 1.1, 0.8, 0.55, GREEN)
			kit.box(Materials.window(), Vector3(1.12, 1.85, 0.02), _at(x, 1.88, back + 0.012), Color(0.95, 0.80, 0.50), 0.004)
			for k in 5:
				kit.box(Materials.fresh_plaster(), Vector3(0.045, 1.9, 0.04), _at(x + (k - 2) * 0.23, 1.88, back + 0.04), WHITE, 0.01)
			for k in 7:
				kit.box(Materials.fresh_plaster(), Vector3(1.12, 0.045, 0.04), _at(x, 1.08 + k * 0.26, back + 0.04), WHITE, 0.01)
		var lamp := Vector3(x, 3.35, -1.4)  # a brass lamp in every arch
		kit.tube(Materials.iron(), PackedVector3Array([lamp + Vector3.UP * 1.5, lamp + Vector3.UP * 0.35]), PackedFloat32Array([0.008]), Color(0.2, 0.18, 0.15), 4)
		kit.lathe(Materials.brass(), PackedVector2Array([Vector2(0.02, 0.36), Vector2(0.10, 0.30), Vector2(0.03, 0.26)]), Transform3D(Basis(), lamp), GOLD, 10)
		kit.lathe(Materials.lamp(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.07, 0.05), Vector2(0.09, 0.14), Vector2(0.05, 0.25), Vector2(0.0, 0.26)]), Transform3D(Basis(), lamp), Color(1.0, 0.82, 0.50), 10)
	# side walls: blind arches, so that the street does not see a bare wall
	for side: float in [-1.0, 1.0]:
		for i in 3:
			var turn := Basis(Vector3.UP, side * PI / 2)
			kit.arch(lime, Transform3D(turn, Vector3(side * (WIDE / 2 + 0.02), 0.6, -3.7 - i * 2.3)), Vector3(1.75, 3.6, 0.12), 1.2, 1.7, 1.0, 0.55, PALE_GREEN)
			kit.box(Materials.window(), Vector3(0.02, 2.0, 1.16), Transform3D(Basis(), Vector3(side * (WIDE / 2 + 0.01), 2.0, -3.7 - i * 2.3)), Color(0.95, 0.80, 0.50), 0.004)
			for k in 4:
				kit.box(lime, Vector3(0.05, 2.6, 0.05), _at(side * (WIDE / 2 + 0.03), 1.95, -3.7 - i * 2.3 + (k - 1.5) * 0.28), WHITE, 0.01)
			for k in 6:
				kit.box(lime, Vector3(0.05, 0.05, 1.16), _at(side * (WIDE / 2 + 0.03), 1.0 + k * 0.36, -3.7 - i * 2.3), WHITE, 0.01)
	# mouldings and pointed battlements
	kit.box(lime, Vector3(WIDE + 0.3, 0.14, DEEP + 0.3), _at(0, HIGH - 0.35, -DEEP / 2), PALE_GREEN, 0.04)
	kit.box(lime, Vector3(WIDE + 0.5, 0.16, DEEP + 0.5), _at(0, HIGH + 0.02, -DEEP / 2), WHITE, 0.05)
	var teeth := 30
	for i in teeth:
		_tooth(kit, _at((i + 0.5 - teeth / 2.0) * WIDE / teeth, HIGH + 0.10, 0.12))
	for side: float in [-1.0, 1.0]:
		for i in 20:
			_tooth(kit, Transform3D(Basis(Vector3.UP, side * PI / 2), Vector3(side * (WIDE / 2 + 0.12), HIGH + 0.10, -0.5 - i * 0.5)))
	light_lines.append(PackedVector3Array([Vector3(-WIDE / 2, HIGH - 0.45, 0.30), Vector3(WIDE / 2, HIGH - 0.45, 0.30)]))
	light_lines.append(PackedVector3Array([Vector3(WIDE / 2 + 0.3, HIGH - 0.45, 0), Vector3(WIDE / 2 + 0.3, HIGH - 0.45, -DEEP)]))
	for i in 5:
		var line := PackedVector3Array()
		for point in MeshKit.arch_line(2.5, 2.35, 1.75 if i == 2 else 1.5, 0.55, 14):
			line.append(Vector3((i - 2) * bay + point.x, point.y, 0.12))
		light_lines.append(line)


func _tooth(kit: MeshKit, at: Transform3D) -> void:
	kit.box(Materials.fresh_plaster(), Vector3(0.34, 0.30, 0.14), at * _at(0, 0.15, 0), WHITE, 0.02)
	kit.lathe(Materials.fresh_plaster(), PackedVector2Array([Vector2(0.15, 0), Vector2(0.17, 0.08), Vector2(0.09, 0.22), Vector2(0.0, 0.36)]), at * Transform3D(Basis().scaled(Vector3(1, 1, 0.45)), Vector3(0, 0.29, 0)), WHITE, 8)


func _dome(kit: MeshKit, at: Vector3, radius: float, color: Color) -> void:
	var lime := Materials.fresh_plaster()
	var place := Transform3D(Basis(), at)
	kit.lathe(lime, PackedVector2Array([Vector2(radius * 1.06, -0.4), Vector2(radius * 1.06, 0.0), Vector2(radius * 0.92, 0.06), Vector2(radius * 0.92, radius * 0.38), Vector2(radius * 1.02, radius * 0.42), Vector2(radius * 1.02, radius * 0.50)]), place, WHITE, 32)
	var profile := PackedVector2Array()
	var outline: Array[Vector2] = [Vector2(0.90, 0.50), Vector2(1.03, 0.70), Vector2(1.06, 0.92), Vector2(1.0, 1.16), Vector2(0.84, 1.42), Vector2(0.60, 1.64), Vector2(0.34, 1.80), Vector2(0.14, 1.93), Vector2(0.06, 2.06), Vector2(0.0, 2.08)]
	for point in outline:
		profile.append(point * radius)
	kit.lathe(lime, profile, place, color, 36)
	for i in 16:  # ribs
		var a := TAU * i / 16
		var rib := PackedVector3Array()
		for point in outline.slice(0, 9):
			rib.append(at + Vector3(cos(a) * point.x, point.y, sin(a) * point.x) * radius * 1.004)
		kit.tube(lime, rib, PackedFloat32Array([0.035 * radius / 2]), color.lightened(0.22), 5)
	_finial(kit, at + Vector3.UP * radius * 2.02, radius * 0.24)
	var ring := PackedVector3Array()
	for i in 25:
		ring.append(at + Vector3(cos(TAU * i / 24) * radius * 1.10, radius * 0.48, sin(TAU * i / 24) * radius * 1.10))
	light_lines.append(ring)


func _minaret(kit: MeshKit, foot: Vector3) -> void:
	var lime := Materials.fresh_plaster()
	var place := Transform3D(Basis(), foot)
	kit.lathe(lime, PackedVector2Array([Vector2(0.95, 0), Vector2(0.95, 0.5), Vector2(0.80, 0.6), Vector2(0.78, 5.3), Vector2(0.92, 5.4), Vector2(0.92, 5.6), Vector2(0.70, 5.7), Vector2(0.62, 9.2), Vector2(0.70, 9.3)]), place, WHITE, 8)
	for level in 7:  # painted bands
		var y := 1.4 + level * 1.15
		var wide := lerpf(0.80, 0.63, y / 9.2)
		kit.lathe(lime, PackedVector2Array([Vector2(wide, y), Vector2(wide + 0.035, y + 0.03), Vector2(wide + 0.035, y + 0.14), Vector2(wide - 0.01, y + 0.17)]), place, GREEN if level % 2 else PALE_GREEN, 8)
	for level in 2:  # balconies on small brackets
		var y := [5.55, 9.25][level] as float
		var wide := [1.25, 1.10][level] as float
		kit.lathe(lime, PackedVector2Array([Vector2(wide * 0.62, y - 0.42), Vector2(wide * 0.80, y - 0.18), Vector2(wide, y - 0.05), Vector2(wide, y + 0.08), Vector2(0.4, y + 0.08)]), place, PALE_GREEN, 16)
		for i in 16:
			var a := TAU * i / 16
			kit.lathe(lime, PackedVector2Array([Vector2(0.035, 0), Vector2(0.05, 0.2), Vector2(0.03, 0.42)]), Transform3D(Basis(), foot + Vector3(cos(a) * (wide - 0.09), y + 0.08, sin(a) * (wide - 0.09))), WHITE, 6)
		kit.lathe(lime, PackedVector2Array([Vector2(wide - 0.14, y + 0.48), Vector2(wide - 0.03, y + 0.50), Vector2(wide - 0.03, y + 0.57), Vector2(wide - 0.14, y + 0.59), Vector2(wide - 0.14, y + 0.48)]), place, WHITE, 16)
		var ring := PackedVector3Array()
		for i in 17:
			ring.append(foot + Vector3(cos(TAU * i / 16) * wide, y - 0.10, sin(TAU * i / 16) * wide))
		light_lines.append(ring)
	for i in 8:  # the open top room
		var a := TAU * (i + 0.5) / 8
		kit.lathe(lime, PackedVector2Array([Vector2(0.075, 0), Vector2(0.055, 0.1), Vector2(0.055, 1.35), Vector2(0.09, 1.5)]), Transform3D(Basis(), foot + Vector3(cos(a) * 0.55, 9.33, sin(a) * 0.55)), WHITE, 8)
	kit.lathe(lime, PackedVector2Array([Vector2(0.5, 10.75), Vector2(0.86, 10.85), Vector2(0.86, 10.95), Vector2(0.60, 11.02), Vector2(0.70, 11.25), Vector2(0.66, 11.55), Vector2(0.42, 11.95), Vector2(0.14, 12.2), Vector2(0.0, 12.3)]), place, GREEN, 20)
	_finial(kit, foot + Vector3.UP * 12.25, 0.40)
	_block(Vector3(1.7, 5.0, 1.7), foot + Vector3.UP * 2.5)
	for turn in 2:  # a line of lamps up the tower
		var a := PI / 2 + (turn * 2 - 1) * PI / 4
		light_lines.append(PackedVector3Array([foot + Vector3(cos(a) * 0.86, 1.0, sin(a) * 0.86), foot + Vector3(cos(a) * 0.68, 9.0, sin(a) * 0.68)]))


## Brass balls and a crescent.
func _finial(kit: MeshKit, at: Vector3, size: float) -> void:
	kit.lathe(Materials.brass(), PackedVector2Array([Vector2(0.10, 0), Vector2(0.06, 0.2), Vector2(0.22, 0.42), Vector2(0.06, 0.64), Vector2(0.15, 0.82), Vector2(0.04, 0.98), Vector2(0.03, 1.3)]), Transform3D(Basis().scaled(Vector3.ONE * size), at), GOLD, 12)
	crescent(kit, Materials.brass(), Transform3D(Basis().scaled(Vector3.ONE * size), at + Vector3.UP * size * 1.75), GOLD)


## A crescent of radius 0.5 that opens to the upper right, in the plane that faces +Z.
static func crescent(kit: MeshKit, material: Material, at: Transform3D, color: Color) -> void:
	var path := PackedVector3Array()
	var radii := PackedFloat32Array()
	for i in 21:
		var t := i / 20.0
		var a := deg_to_rad(75.0 + 300.0 * t)
		path.append(at * Vector3(cos(a) * 0.42, sin(a) * 0.42, 0))
		radii.append(at.basis.get_scale().x * (0.015 + 0.105 * sin(PI * t)))
	kit.tube(material, path, radii, color, 7)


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
