@tool
class_name Vehicles
extends RefCounted
## Everything with wheels that stands around: bicycle, scooter, auto rickshaw and the bus. +Z is forward, the wheels stand on 0.

const BLACK := Color(0.08, 0.08, 0.085)
const CHROME := Color(0.82, 0.82, 0.80)


## A parked one, that people cannot walk through.
static func park(parent: Node3D, mesh: ArrayMesh, size: Vector3, at: Transform3D, seen_until := 60.0) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = 4 if size.y < 2.0 else 1
	body.collision_mask = 0
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = size.y / 2
	body.add_child(collision)
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.visibility_range_end = seen_until
	body.add_child(part)
	body.transform = at
	parent.add_child(body)
	return body


## The tall black kind, with a carrier.
static func bicycle(color := BLACK) -> ArrayMesh:
	return TempleParts._once("bicycle" + color.to_html(), func(kit: MeshKit) -> void:
		var iron := Materials.iron()
		for z: float in [0.56, -0.54]:
			_wheel(kit, Vector3(0, 0.34, z), 0.34, 0.017, 18)
			for i in 9:  # mudguard
				var a := lerpf(-1.0, 1.4, i / 9.0) * -signf(z)
				var b := lerpf(-1.0, 1.4, (i + 1) / 9.0) * -signf(z)
				kit.tube(iron, PackedVector3Array([Vector3(0, 0.34 + cos(a) * 0.375, z + sin(a) * 0.375), Vector3(0, 0.34 + cos(b) * 0.375, z + sin(b) * 0.375)]), PackedFloat32Array([0.022]), color, 5)
		var head := Vector3(0, 0.88, 0.38)
		var pedal := Vector3(0, 0.29, -0.02)
		var saddle := Vector3(0, 0.80, -0.20)
		for line: Array in [[head, saddle], [head + Vector3.DOWN * 0.13, pedal], [saddle + Vector3.UP * 0.12, pedal], [pedal, Vector3(0, 0.34, -0.54)], [saddle, Vector3(0, 0.34, -0.54)], [head + Vector3(0, 0.12, -0.03), Vector3(0, 0.34, 0.56)]]:
			kit.tube(iron, PackedVector3Array([line[0], line[1]]), PackedFloat32Array([0.015]), color, 7)
		kit.tube(iron, PackedVector3Array([Vector3(-0.26, 0.98, 0.18), Vector3(-0.25, 1.01, 0.30), Vector3(0, 1.0, 0.36), Vector3(0.25, 1.01, 0.30), Vector3(0.26, 0.98, 0.18)]), PackedFloat32Array([0.011]), CHROME, 6)
		for side: float in [-1.0, 1.0]:
			kit.tube(Materials.clay(), PackedVector3Array([Vector3(side * 0.26, 0.98, 0.18), Vector3(side * 0.253, 0.995, 0.26)]), PackedFloat32Array([0.017]), BLACK, 6)
			kit.box(Materials.clay(), Vector3(0.09, 0.02, 0.07), Transform3D(Basis(), pedal + Vector3(side * 0.12, side * 0.15, side * 0.05)), BLACK, 0.006)
			kit.tube(iron, PackedVector3Array([Vector3(side * 0.055, 0.70, -0.40), Vector3(side * 0.055, 0.72, -0.86)]), PackedFloat32Array([0.007]), color, 5)
			kit.tube(iron, PackedVector3Array([Vector3(side * 0.055, 0.72, -0.80), Vector3(side * 0.03, 0.34, -0.54)]), PackedFloat32Array([0.006]), color, 5)
		kit.box(Materials.clay(), Vector3(0.15, 0.05, 0.24), Transform3D(Basis(), saddle + Vector3(0, 0.15, -0.02)), Color(0.30, 0.18, 0.12), 0.022)
		kit.lathe(iron, PackedVector2Array([Vector2(0.0, -0.05), Vector2(0.05, -0.03), Vector2(0.055, 0.03), Vector2(0.0, 0.035)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0.88, 0.48)), CHROME, 10)
		kit.lathe(iron, PackedVector2Array([Vector2(0.09, -0.006), Vector2(0.09, 0.006), Vector2(0.0, 0.006)]), Transform3D(Basis(Vector3.BACK, PI / 2), pedal + Vector3(0.03, 0, 0)), CHROME, 14)
		kit.tube(iron, PackedVector3Array([Vector3(0.02, 0.32, -0.48), Vector3(0.20, 0.0, -0.44)]), PackedFloat32Array([0.009]), CHROME, 5))


## A small round scooter.
static func scooter(color: Color) -> ArrayMesh:
	return TempleParts._once("scooter" + color.to_html(), func(kit: MeshKit) -> void:
		var paint := Materials.polished()
		for z: float in [0.62, -0.56]:
			_wheel(kit, Vector3(0, 0.23, z), 0.23, 0.05, 0)
		_blob(kit, paint, Vector3(0, 0.47, -0.52), Vector3(0.23, 0.25, 0.44), color)
		_blob(kit, paint, Vector3(0, 0.36, 0.62), Vector3(0.11, 0.17, 0.28), color)
		kit.box(paint, Vector3(0.36, 0.06, 0.62), _at(0, 0.24, 0.12), color.darkened(0.1), 0.028)
		for i in 6:  # the shield in front of the legs
			var y := 0.28 + i * 0.11
			var wide := 0.40 - 0.02 * absf(i - 2.0) * 1.4
			kit.box(paint, Vector3(wide, 0.13, 0.045), Transform3D(Basis(Vector3.RIGHT, -0.24), Vector3(0, y, 0.50 - i * 0.027)), color, 0.022)
		kit.box(Materials.clay(), Vector3(0.27, 0.10, 0.66), _at(0, 0.76, -0.40), BLACK, 0.045)
		kit.tube(Materials.iron(), PackedVector3Array([Vector3(0, 0.80, 0.40), Vector3(0, 0.98, 0.34)]), PackedFloat32Array([0.05]), color, 9)
		kit.tube(Materials.iron(), PackedVector3Array([Vector3(-0.33, 1.02, 0.24), Vector3(0, 1.0, 0.34), Vector3(0.33, 1.02, 0.24)]), PackedFloat32Array([0.018, 0.04, 0.018]), CHROME, 8)
		kit.lathe(Materials.iron(), PackedVector2Array([Vector2(0.0, -0.07), Vector2(0.075, -0.03), Vector2(0.08, 0.02), Vector2(0.0, 0.035)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0.98, 0.42)), Color(0.92, 0.92, 0.88), 14)
		kit.box(paint, Vector3(0.12, 0.05, 0.02), _at(0, 0.56, -0.96), Color(0.76, 0.06, 0.05), 0.008)
		kit.box(Materials.iron(), Vector3(0.20, 0.11, 0.012), _at(0, 0.42, -0.97), Color(0.94, 0.93, 0.88), 0.0))


## Three wheels, a yellow roof and a black body.
static func auto() -> ArrayMesh:
	return TempleParts._once("auto", func(kit: MeshKit) -> void:
		var yellow := Color(0.96, 0.74, 0.08)
		var paint := Materials.polished()
		_wheel(kit, Vector3(0, 0.22, 0.98), 0.22, 0.05, 0)
		for side: float in [-1.0, 1.0]:
			_wheel(kit, Vector3(side * 0.52, 0.22, -0.72), 0.22, 0.05, 0)
			kit.box(paint, Vector3(0.05, 0.42, 1.20), _at(side * 0.62, 0.62, -0.66), BLACK, 0.02)
			for post: Vector3 in [Vector3(side * 0.60, 0.8, 0.62), Vector3(side * 0.62, 0.8, -0.10), Vector3(side * 0.60, 0.8, -1.22)]:
				kit.tube(Materials.iron(), PackedVector3Array([post, Vector3(post.x * 0.94, 1.66, post.z * 0.96)]), PackedFloat32Array([0.022]), BLACK, 6)
			kit.box(paint, Vector3(0.07, 0.06, 0.02), _at(side * 0.50, 0.56, -1.30), Color(0.76, 0.06, 0.05), 0.0)
			kit.lathe(Materials.iron(), PackedVector2Array([Vector2(0.0, -0.05), Vector2(0.06, 0.0), Vector2(0.0, 0.02)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(side * 0.30, 0.66, 1.02)), Color(0.94, 0.93, 0.88), 12)
		kit.box(paint, Vector3(1.22, 0.10, 2.05), _at(0, 0.36, -0.28), BLACK, 0.03)
		kit.box(paint, Vector3(1.26, 0.46, 0.06), _at(0, 0.62, -1.28), BLACK, 0.025)
		_blob(kit, paint, Vector3(0, 0.58, 0.86), Vector3(0.50, 0.32, 0.30), yellow)
		kit.box(paint, Vector3(1.10, 0.10, 0.05), _at(0, 0.86, 0.74), BLACK, 0.02)
		kit.box(Materials.window(), Vector3(1.06, 0.62, 0.02), Transform3D(Basis(Vector3.RIGHT, -0.16), Vector3(0, 1.22, 0.68)), Color(0.42, 0.48, 0.52), 0.0)
		kit.box(Materials.clay(), Vector3(1.10, 0.14, 0.46), _at(0, 0.58, -0.82), Color(0.44, 0.12, 0.12), 0.05)
		kit.box(Materials.clay(), Vector3(1.10, 0.50, 0.12), _at(0, 0.88, -1.10), Color(0.44, 0.12, 0.12), 0.05)
		kit.box(Materials.clay(), Vector3(0.40, 0.12, 0.34), _at(0, 0.62, 0.22), BLACK, 0.05)
		for i in 9:  # bent roof
			var a := lerpf(-0.5, 0.5, i / 8.0)
			kit.box(Materials.plastic(), Vector3(0.155, 0.035, 2.05), Transform3D(Basis(Vector3.BACK, -a * 0.8), Vector3(sin(a) * 1.26, 1.52 + cos(a) * 0.18, -0.28)), yellow, 0.0)
		kit.box(Materials.plastic(), Vector3(1.18, 0.62, 0.03), _at(0, 1.32, -1.26), yellow, 0.02))


## The town bus: red and cream, open windows with bars, wooden seats, and luggage on its roof.
static func bus() -> ArrayMesh:
	return TempleParts._once("bus", func(kit: MeshKit) -> void:
		var paint := Materials.polished()
		var iron := Materials.iron()
		var red := Color(0.66, 0.13, 0.11)
		var cream := Color(0.94, 0.88, 0.72)
		const LONG := 8.6
		for side: float in [-1.0, 1.0]:
			kit.box(paint, Vector3(0.07, 0.82, LONG - 0.3), _at(side * 1.18, 0.98, 0), red, 0.03, 0.9)
			kit.box(paint, Vector3(0.085, 0.11, LONG - 0.3), _at(side * 1.18, 1.16, 0), cream, 0.02, 0.9)
			kit.box(paint, Vector3(0.07, 0.24, LONG - 0.3), _at(side * 1.18, 2.42, 0), cream, 0.02, 0.9)
			for i in 9:
				kit.box(paint, Vector3(0.07, 1.0, 0.10), _at(side * 1.18, 1.85, -LONG / 2 + 0.35 + i * 0.985), cream, 0.015)
				if i < 8:
					for bar in 4:
						kit.tube(iron, PackedVector3Array([Vector3(side * 1.18, 1.50 + bar * 0.2, -LONG / 2 + 0.38 + i * 0.985), Vector3(side * 1.18, 1.50 + bar * 0.2, -LONG / 2 + 1.30 + i * 0.985)]), PackedFloat32Array([0.009]), Color(0.7, 0.7, 0.68), 4)
			for z: float in [2.55, -2.35]:
				_wheel(kit, Vector3(side * 1.02, 0.47, z), 0.47, 0.13, 0)
				kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.60, -0.01), Vector2(0.60, 0.09), Vector2(0.0, 0.09)]), Transform3D(Basis(Vector3.BACK, -side * PI / 2), Vector3(side * 1.13, 0.50, z)), BLACK, 20)
			kit.lathe(iron, PackedVector2Array([Vector2(0.0, -0.05), Vector2(0.12, 0.0), Vector2(0.13, 0.03), Vector2(0.0, 0.05)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(side * 0.86, 0.92, LONG / 2 + 0.03)), Color(0.95, 0.94, 0.86), 16)
			kit.box(paint, Vector3(0.16, 0.24, 0.03), _at(side * 0.98, 0.98, -LONG / 2 - 0.01), Color(0.80, 0.10, 0.06), 0.01)
			kit.tube(iron, PackedVector3Array([Vector3(side * 1.18, 2.30, LONG / 2 - 0.1), Vector3(side * 1.42, 2.25, LONG / 2 + 0.22), Vector3(side * 1.42, 1.95, LONG / 2 + 0.22)]), PackedFloat32Array([0.014]), BLACK, 5)
			kit.box(iron, Vector3(0.16, 0.30, 0.04), _at(side * 1.42, 1.95, LONG / 2 + 0.23), BLACK, 0.02)
		# front and back
		for end: float in [-1.0, 1.0]:
			kit.box(paint, Vector3(2.42, 0.86, 0.12), _at(0, 0.98, end * (LONG / 2 - 0.08)), red, 0.05)
			kit.box(paint, Vector3(2.42, 0.36, 0.12), _at(0, 2.40, end * (LONG / 2 - 0.08)), cream, 0.05)
			kit.box(iron, Vector3(2.44, 0.16, 0.10), _at(0, 0.56, end * (LONG / 2 + 0.05)), Color(0.72, 0.72, 0.70), 0.03)
			for x: float in [-1.14, 0.0, 1.14]:
				kit.box(paint, Vector3(0.10, 0.86, 0.10), _at(x, 1.80, end * (LONG / 2 - 0.08)), cream, 0.02)
			kit.box(Materials.window(), Vector3(2.2, 0.80, 0.015), _at(0, 1.80, end * (LONG / 2 - 0.09)), Color(0.40, 0.46, 0.50), 0.0)
		for i in 7:
			kit.box(iron, Vector3(0.95, 0.03, 0.03), _at(0, 0.76 + i * 0.065, LONG / 2 + 0.0), Color(0.80, 0.80, 0.78), 0.0)
		kit.box(Materials.lamp(), Vector3(1.75, 0.30, 0.04), _at(0, 2.42, LONG / 2 + 0.01), Color(0.98, 0.92, 0.70), 0.0)
		# inside
		kit.box(Materials.wood(), Vector3(2.3, 0.08, LONG - 0.3), _at(0, 0.66, 0), Color(0.46, 0.36, 0.28), 0.0)
		for row in 7:
			for side: float in [-1.0, 1.0]:
				kit.box(Materials.clay(), Vector3(0.84, 0.10, 0.40), _at(side * 0.70, 1.10, 2.4 - row * 0.98), Color(0.24, 0.36, 0.52), 0.03)
				kit.box(Materials.clay(), Vector3(0.84, 0.56, 0.08), _at(side * 0.70, 1.42, 2.18 - row * 0.98), Color(0.24, 0.36, 0.52), 0.03)
		kit.box(Materials.lamp(), Vector3(0.10, 0.03, 5.5), _at(0, 2.50, 0), Color(1.0, 0.90, 0.68), 0.0)
		kit.box(paint, Vector3(2.44, 0.20, LONG - 0.06), _at(0, 2.64, 0), cream, 0.09, 0.9)
		# a rack with trunks and sacks
		for side: float in [-1.0, 1.0]:
			kit.tube(iron, PackedVector3Array([Vector3(side * 1.0, 2.95, -3.6), Vector3(side * 1.0, 2.95, 1.2)]), PackedFloat32Array([0.018]), Color(0.6, 0.6, 0.58), 5)
			for i in 6:
				kit.tube(iron, PackedVector3Array([Vector3(side * 1.0, 2.72, -3.6 + i * 0.96), Vector3(side * 1.0, 2.95, -3.6 + i * 0.96)]), PackedFloat32Array([0.014]), Color(0.6, 0.6, 0.58), 5)
		for i in 7:
			var size := Vector3(0.7 + 0.1 * (i % 3), 0.26 + 0.06 * (i % 4), 0.5)
			kit.box(Materials.clay(), size, Transform3D(Basis(Vector3.UP, i * 1.3), Vector3(-0.5 + (i % 2), 2.76 + size.y / 2, -3.1 + i * 0.6)), [Color(0.24, 0.34, 0.50), Color(0.66, 0.52, 0.34), Color(0.50, 0.20, 0.16), Color(0.36, 0.42, 0.28)][i % 4], 0.05 if i % 2 else 0.12))


static func _wheel(kit: MeshKit, at: Vector3, radius: float, thick: float, spokes: int) -> void:
	var tyre := PackedVector3Array()
	var rim := PackedVector3Array()
	for k in 25:
		var way := Vector3(0, cos(TAU * k / 24), sin(TAU * k / 24))
		tyre.append(at + way * (radius - thick))
		rim.append(at + way * (radius - thick * 2.3))
	kit.tube(Materials.clay(), tyre, PackedFloat32Array([thick]), Color(0.07, 0.07, 0.07), 7)
	if spokes:
		kit.tube(Materials.iron(), rim, PackedFloat32Array([0.007]), CHROME, 5)
		for k in spokes:
			var a := TAU * k / spokes
			kit.tube(Materials.iron(), PackedVector3Array([at + Vector3((k % 2) * 0.05 - 0.025, 0, 0), at + Vector3(0, cos(a), sin(a)) * (radius - thick * 2.0)]), PackedFloat32Array([0.0022]), CHROME, 3)
	else:
		var disc := radius - thick * 1.4
		kit.lathe(Materials.iron(), PackedVector2Array([Vector2(0.0, -thick * 0.8), Vector2(disc * 0.5, -thick * 0.8), Vector2(disc, -thick * 0.4), Vector2(disc, thick * 0.4), Vector2(disc * 0.5, thick * 0.8), Vector2(0.0, thick * 0.8)]), Transform3D(Basis(Vector3.BACK, PI / 2), at), Color(0.70, 0.70, 0.68), 18)


static func _blob(kit: MeshKit, material: Material, at: Vector3, size: Vector3, color: Color) -> void:
	var line := PackedVector2Array()
	for k in 11:
		var a := PI * k / 10 - PI / 2
		line.append(Vector2(pow(cos(a), 0.65), sin(a)))
	kit.lathe(material, line, Transform3D(Basis(Vector3(size.x, 0, 0), Vector3(0, 0, size.z), Vector3(0, -size.y, 0)), at), color, 18)


static func _at(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(x, y, z))
