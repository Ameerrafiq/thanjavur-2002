class_name Goods
extends RefCounted
## Small things people buy, carry and eat. Each function returns a new node that stands on its own foot.


static func by_name(item: String) -> Node3D:
	match item:
		"Milk packet":
			return milk()
		"Coriander":
			return coriander()
	return sweet_box()


## Cloth pillow of a shape: width, height and depth, thinner at its edges.
static func _pillow(kit: MeshKit, material: Material, size: Vector3, at: Transform3D, color: Callable) -> void:
	var steps := 10
	var place := func(u: float, v: float, side: float) -> Vector3:
		var thick := pow(maxf(sin(PI * u) * sin(PI * v), 0.0), 0.45)
		return at * Vector3((u - 0.5) * size.x, v * size.y, side * thick * size.z / 2)
	for side: float in [-1.0, 1.0]:
		for i in steps:
			for j in steps:
				var a := i / float(steps)
				var b := (i + 1) / float(steps)
				var c := j / float(steps)
				var d := (j + 1) / float(steps)
				var corners: Array[Vector3] = [place.call(a, c, side), place.call(b, c, side), place.call(b, d, side), place.call(a, d, side)]
				if side < 0:
					corners.reverse()
				kit.quad(material, corners, color.call((a + b) / 2, (c + d) / 2))


static func milk() -> Node3D:
	var kit := MeshKit.new()
	_pillow(kit, Materials.moving(Materials.plastic()), Vector3(0.13, 0.17, 0.055), Transform3D(), func(_u: float, v: float) -> Color:
		return Color(0.16, 0.36, 0.68) if v < 0.24 or v > 0.80 else Color(0.93, 0.94, 0.95))
	return _done(kit)


static func coriander() -> Node3D:
	var kit := MeshKit.new()
	var random := RandomNumberGenerator.new()
	random.seed = 5
	for i in 34:
		var a := random.randf() * TAU
		var lean := random.randf_range(0.02, 0.10)
		var top := Vector3(cos(a) * lean, random.randf_range(0.15, 0.24), sin(a) * lean)
		kit.tube(Materials.moving(Materials.clay()), PackedVector3Array([Vector3(cos(a) * 0.008, 0, sin(a) * 0.008), top * 0.6, top]), PackedFloat32Array([0.0022, 0.0018, 0.001]), Color(0.42, 0.58, 0.24), 4)
		for k in 4:
			var out := Vector3(random.randfn(), 0.5 + random.randf(), random.randfn()).normalized() * 0.022
			var side := out.cross(Vector3(random.randfn(), 0.3, random.randfn())).normalized() * 0.014
			var at := top + out * 0.4 * k * random.randf()
			kit.quad(Materials.moving(Materials.clay()), [at - side * 0.4, at + side * 0.4, at + out + side, at + out - side], Color(0.20, 0.46, 0.13).lerp(Color(0.36, 0.60, 0.20), random.randf()))
			kit.quad(Materials.moving(Materials.clay()), [at + out - side, at + out + side, at + side * 0.4, at - side * 0.4], Color(0.22, 0.44, 0.15))
	kit.lathe(Materials.moving(Materials.clay()), PackedVector2Array([Vector2(0.015, 0.05), Vector2(0.017, 0.06), Vector2(0.015, 0.07)]), Transform3D(), Color(0.80, 0.70, 0.45), 8)
	return _done(kit)


## A cardboard box with Mysore pak: golden, crumbly pieces.
static func sweet_box() -> Node3D:
	var kit := MeshKit.new()
	var card := Materials.moving(Materials.clay())
	kit.box(card, Vector3(0.20, 0.012, 0.14), _at(0, 0.006, 0), Color(0.88, 0.80, 0.66), 0.003)
	for side: float in [-1.0, 1.0]:
		kit.box(card, Vector3(0.006, 0.045, 0.14), _at(side * 0.098, 0.026, 0), Color(0.80, 0.24, 0.22), 0.002)
		kit.box(card, Vector3(0.20, 0.045, 0.006), _at(0, 0.026, side * 0.068), Color(0.80, 0.24, 0.22), 0.002)
	for i in 4:
		for j in 3:
			kit.box(card, Vector3(0.040, 0.034, 0.036), _at(-0.069 + i * 0.046, 0.032, -0.043 + j * 0.043), Color(0.90, 0.64, 0.22).lerp(Color(0.78, 0.46, 0.14), ((i * 7 + j * 3) % 5) / 6.0), 0.006, 0.01, 0.002)
	return _done(kit)


## The yellow cloth bag that every shop gave: it hangs from the hand.
static func bag() -> Node3D:
	var kit := MeshKit.new()
	var cloth := Materials.moving(Materials.clay())
	_pillow(kit, cloth, Vector3(0.27, 0.30, 0.13), _at(0, -0.42, 0), func(u: float, v: float) -> Color:
		return Color(0.72, 0.16, 0.12) if absf(v - 0.5) < 0.22 and absf(u - 0.5) < 0.18 and not (absf(v - 0.5) < 0.14 and absf(u - 0.5) < 0.10) else Color(0.96, 0.74, 0.20))
	for side: float in [-1.0, 1.0]:
		kit.tube(cloth, PackedVector3Array([Vector3(-0.07, -0.13, side * 0.02), Vector3(-0.045, -0.04, side * 0.012), Vector3(0, 0.0, 0), Vector3(0.045, -0.04, side * 0.012), Vector3(0.07, -0.13, side * 0.02)]), PackedFloat32Array([0.009]), Color(0.92, 0.70, 0.18), 6)
	var root := Node3D.new()
	var hanger := _done(kit)
	hanger.position = Vector3(0, -0.07, 0.02)
	root.add_child(hanger)
	return root


## Parotta in a banana leaf and newspaper, tied with a white thread.
static func parcel() -> Node3D:
	var kit := MeshKit.new()
	var paper := Materials.moving(Materials.clay())
	kit.box(paper, Vector3(0.24, 0.085, 0.18), _at(0, 0.043, 0), Color(0.80, 0.77, 0.68), 0.025, 0.05, 0.006)
	for i in 5:  # lines of print
		kit.box(paper, Vector3(0.19 - (i % 2) * 0.05, 0.002, 0.008), _at(-0.005, 0.087, -0.055 + i * 0.026), Color(0.42, 0.41, 0.38), 0.0)
	kit.box(paper, Vector3(0.10, 0.05, 0.012), _at(0.08, 0.05, 0.092), Color(0.24, 0.44, 0.14), 0.005)
	for turn: float in [0.0, PI / 2]:
		var reach := 0.123 if turn == 0.0 else 0.093
		var way := Vector3(cos(turn), 0, sin(turn)) * reach
		kit.tube(paper, PackedVector3Array([-way, -way + Vector3.UP * 0.088, way + Vector3.UP * 0.088, way]), PackedFloat32Array([0.0022]), Color(0.95, 0.94, 0.90), 4)
	return _done(kit)


## Steel tumbler, plate or jug.
static func steel(profile: PackedVector2Array) -> Node3D:
	var kit := MeshKit.new()
	kit.lathe(Materials.moving(Materials.iron()), profile, Transform3D(), Color(0.80, 0.80, 0.78), 22)
	return _done(kit)


static func tumbler() -> Node3D:
	return steel(PackedVector2Array([Vector2(0.0, 0.004), Vector2(0.028, 0.0), Vector2(0.031, 0.075), Vector2(0.036, 0.082), Vector2(0.029, 0.078), Vector2(0.026, 0.01), Vector2(0.0, 0.01)]))


## A plate with parotta torn into layers, and a pool of salna.
static func plate() -> Node3D:
	var root := steel(PackedVector2Array([Vector2(0.0, 0.004), Vector2(0.12, 0.0), Vector2(0.145, 0.018), Vector2(0.15, 0.018), Vector2(0.122, 0.006), Vector2(0.0, 0.008)]))
	var kit := MeshKit.new()
	for i in 3:
		kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.062, 0.002), Vector2(0.066, 0.008), Vector2(0.050, 0.013), Vector2(0.045, 0.010), Vector2(0.030, 0.015), Vector2(0.024, 0.012), Vector2(0.0, 0.016)]),
			_at(-0.03 + i * 0.012, 0.008 + i * 0.012, -0.02 + i * 0.01), Color(0.88, 0.68, 0.40).lerp(Color(0.66, 0.42, 0.20), i * 0.25), 16)
	kit.lathe(Materials.polished(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.034, 0.0), Vector2(0.030, 0.006), Vector2(0.0, 0.007)]), _at(0.07, 0.008, 0.05), Color(0.70, 0.26, 0.08), 14)
	kit.commit(root)
	return root


## The pambaram: a wooden top with lacquer rings and an iron nail.
static func top() -> Node3D:
	var kit := MeshKit.new()
	var wood := Materials.moving(Materials.polished())
	var line := [[0.0, 0.0, 0], [0.004, 0.018, 0], [0.012, 0.022, 1], [0.030, 0.045, 1], [0.040, 0.062, 2], [0.043, 0.072, 3], [0.040, 0.084, 2], [0.026, 0.094, 1], [0.012, 0.098, 1], [0.011, 0.110, 1], [0.0, 0.112, 1]]
	var colors: Array[Color] = [Color(0.55, 0.55, 0.55), Color(0.80, 0.18, 0.12), Color(0.95, 0.76, 0.20), Color(0.14, 0.44, 0.26)]
	for i in line.size() - 1:
		kit.lathe(wood, PackedVector2Array([Vector2(line[i][0], line[i][1]), Vector2(line[i + 1][0], line[i + 1][1])]), Transform3D(), colors[line[i + 1][2]], 20)
	return _done(kit)


static func _done(kit: MeshKit) -> Node3D:
	var root := Node3D.new()
	kit.commit(root).gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC
	return root


static func _at(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(x, y, z))
