class_name Clues
extends RefCounted
## What Arjun finds after the three evenings, and other small things of the story. Nobody ever sees blood.


## Two glasses of tea on the thinnai, and the mirror of the professor with a cloth over it. The origin is where he used to sit.
static func tea() -> Node3D:
	var made := Node3D.new()
	var kit := MeshKit.new()
	for x: float in [0.42, 0.72]:
		kit.lathe(Materials.plastic(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.030, 0.0), Vector2(0.037, 0.10), Vector2(0.034, 0.10), Vector2(0.032, 0.075), Vector2(0.0, 0.074)]), Street.at(x, 0.475, -0.05), Color(0.74, 0.50, 0.30), 14)
	kit.lathe(Materials.polished(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.20, 0.0), Vector2(0.23, 0.02), Vector2(0.22, 0.02), Vector2(0.0, 0.008)]), Street.at(0.57, 0.462, -0.05), Color(0.74, 0.75, 0.75), 24)
	# his book, open and face down
	for side: float in [-1.0, 1.0]:
		kit.box(Materials.paper(), Vector3(0.15, 0.012, 0.22), Transform3D(Basis(Vector3.BACK, side * -0.35), Vector3(-0.10 + side * 0.068, 0.49, 0.02)), Color(0.46, 0.16, 0.14), 0.0)
	kit.commit(made)
	return made


## A mirror for a wall, facing +Z.
static func wall_mirror() -> Node3D:
	var made := Node3D.new()
	var kit := MeshKit.new()
	kit.box(Materials.wood(), Vector3(0.50, 0.68, 0.04), Transform3D(), Color(0.34, 0.20, 0.12), 0.015)
	kit.box(Materials.polished(), Vector3(0.40, 0.58, 0.045), Transform3D(), Color(0.50, 0.58, 0.62), 0.0)
	kit.commit(made)
	return made


## A cloth that hangs from its upper edge, with folds. The origin is the middle.
static func cloth(size: Vector2, color: Color) -> MeshInstance3D:
	var kit := MeshKit.new()
	const ACROSS := 26
	const DOWN := 10
	var place := func(i: int, k: int) -> Vector3:
		var u := i / float(ACROSS)
		var v := k / float(DOWN)
		var fold := sin(u * 31.0 + sin(v * 3.0) * 0.8) * 0.5 + sin(u * 13.0 + 1.0) * 0.5
		return Vector3((u - 0.5) * size.x * (1.0 - 0.05 * v), size.y * (0.5 - v) - 0.03 * size.y * sin(u * 9.0) * v, 0.03 + fold * 0.022 * (0.3 + v) * maxf(1.0, size.x * 0.6))
	for i in ACROSS:
		for k in DOWN:
			var shade := color.darkened(0.10 * absf(sin(i * 1.3)) + (0.35 if k == DOWN - 1 else 0.0))
			kit.quad(Materials.cloth(), [place.call(i, k + 1), place.call(i + 1, k + 1), place.call(i + 1, k), place.call(i, k)], shade)
	var root := Node3D.new()
	var made := kit.commit(root)
	root.remove_child(made)
	root.free()
	return made


## The show case of the jeweller: velvet behind dark glass. It mirrors at night. Stands on the ground, front to +Z.
static func show_case() -> StaticBody3D:
	var made := StaticBody3D.new()
	var kit := MeshKit.new()
	kit.box(Materials.wood(), Vector3(0.86, 1.95, 0.30), Street.at(0, 0.98, 0), Color(0.36, 0.20, 0.12), 0.02)
	kit.box(Materials.polished(), Vector3(0.70, 1.20, 0.02), Street.at(0, 1.24, 0.15), Color(0.10, 0.07, 0.10), 0.0)
	for i in 3:  # empty stands for chains
		kit.lathe(Materials.cloth(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.075, 0.0), Vector2(0.06, 0.12), Vector2(0.03, 0.17), Vector2(0.0, 0.18)]), Street.at((i - 1) * 0.22, 0.70, 0.165) * Transform3D(Basis().scaled(Vector3(1, 1, 0.2)), Vector3.ZERO), Color(0.46, 0.08, 0.14), 14)
	kit.box(Materials.brass(), Vector3(0.74, 0.16, 0.02), Street.at(0, 0.44, 0.15), Color(0.80, 0.62, 0.30), 0.006)
	kit.commit(made)
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.86, 1.95, 0.30)
	var solid := CollisionShape3D.new()
	solid.shape = shape
	solid.position.y = 0.98
	made.add_child(solid)
	return made


static func comb(kit: MeshKit, at: Transform3D) -> void:
	var horn := Color(0.24, 0.13, 0.07)
	kit.box(Materials.polished(), Vector3(0.17, 0.010, 0.016), at * Street.at(0, 0.006, 0), horn, 0.002)
	for i in 24:
		kit.box(Materials.polished(), Vector3(0.0035, 0.006, 0.026), at * Street.at(-0.08 + i * 0.007, 0.006, 0.020), horn.lightened(0.05), 0.0)


## A torch that lies on the ground and still burns, and a comb in its light.
static func torch() -> Node3D:
	var made := Node3D.new()
	var kit := MeshKit.new()
	var lying := Transform3D(Basis(Vector3.UP, 0.4) * Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0.035, 0))
	kit.lathe(Materials.iron(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.024, 0.0), Vector2(0.024, 0.16), Vector2(0.036, 0.20), Vector2(0.036, 0.225)]), lying, Color(0.72, 0.74, 0.74), 16)
	kit.lathe(Materials.light("torch", 3.0, 1.0), PackedVector2Array([Vector2(0.034, 0.222), Vector2(0.0, 0.224)]), lying, Color(1.0, 0.86, 0.56), 16)
	comb(kit, Transform3D(Basis(Vector3.UP, 0.9), Vector3(0.42, 0.005, 0.72)))
	kit.commit(made)
	var beam := SpotLight3D.new()
	beam.look_at_from_position(Vector3(0.08, 0.10, 0.22), Vector3(0.75, 0.0, 1.7))
	beam.light_color = Color(1.0, 0.82, 0.52)
	beam.light_energy = 5.0
	beam.spot_range = 5.0
	beam.spot_angle = 32.0
	made.add_child(beam)
	return made


## The radio that still plays on batteries, and the box where a cassette was.
static func radio() -> Node3D:
	var made := Node3D.new()
	var kit := MeshKit.new()
	kit.box(Materials.plastic(), Vector3(0.44, 0.24, 0.13), Street.at(0, 0.12, 0), Color(0.18, 0.18, 0.20), 0.02)
	for side: float in [-1.0, 1.0]:
		kit.lathe(Materials.iron(), PackedVector2Array([Vector2(0.078, 0.0), Vector2(0.070, 0.012), Vector2(0.0, 0.004)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(side * 0.13, 0.11, 0.065)), Color(0.70, 0.72, 0.74), 20)
	kit.box(Materials.light("dial", 2.0, 1.0), Vector3(0.20, 0.028, 0.01), Street.at(0, 0.21, 0.066), Color(1.0, 0.62, 0.24), 0.0)
	kit.tube(Materials.iron(), PackedVector3Array([Vector3(0.18, 0.24, 0), Vector3(0.34, 0.62, 0)]), PackedFloat32Array([0.004]), Color(0.85, 0.85, 0.85), 5)
	kit.box(Materials.plastic(), Vector3(0.11, 0.012, 0.07), Transform3D(Basis(Vector3.UP, 0.5), Vector3(0.40, 0.006, 0.10)), Color(0.80, 0.84, 0.84), 0.002)
	kit.box(Materials.plastic(), Vector3(0.11, 0.07, 0.006), Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, -0.5), Vector3(0.38, 0.04, 0.055)), Color(0.80, 0.84, 0.84), 0.002)
	kit.commit(made)
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.62, 0.28)
	glow.light_energy = 1.1
	glow.omni_range = 2.4
	glow.position = Vector3(0, 0.3, 0.4)
	made.add_child(glow)
	return made


static func key(kit: MeshKit, at: Transform3D) -> void:
	var rust := Color(0.42, 0.26, 0.16)
	kit.tube(Materials.iron(), PackedVector3Array([at * Vector3(0, 0.01, 0), at * Vector3(0, 0.01, 0.15)]), PackedFloat32Array([0.007]), rust, 8)
	kit.box(Materials.iron(), Vector3(0.045, 0.008, 0.04), at * Street.at(0.022, 0.01, 0.13), rust, 0.0)
	var ring := PackedVector3Array()
	for i in 13:
		ring.append(at * Vector3(cos(TAU * i / 12) * 0.028, 0.01, sin(TAU * i / 12) * 0.028 - 0.028))
	kit.tube(Materials.iron(), ring, PackedFloat32Array([0.006]), rust, 6)


## The cap of a policeman, for a person who is already in the scene.
static func cap(who: PersonModel) -> void:
	var hold := BoneAttachment3D.new()
	who.find_children("*", "Skeleton3D", true, false)[0].add_child(hold)
	hold.bone_name = "Head"
	var kit := MeshKit.new()
	var khaki := Color(0.56, 0.44, 0.27)
	kit.lathe(Materials.cloth(), PackedVector2Array([Vector2(0.105, 0.0), Vector2(0.108, 0.045), Vector2(0.142, 0.085), Vector2(0.130, 0.105), Vector2(0.0, 0.118)]), Transform3D(Basis(Vector3.RIGHT, 0.10).scaled(Vector3(0.92, 1, 1.08)), Vector3(0, 0.145, 0.012)), khaki, 24)
	kit.lathe(Materials.cloth(), PackedVector2Array([Vector2(0.109, 0.004), Vector2(0.111, 0.036)]), Transform3D(Basis(Vector3.RIGHT, 0.10).scaled(Vector3(0.92, 1, 1.08)), Vector3(0, 0.145, 0.012)), Color(0.62, 0.10, 0.10), 24)
	kit.box(Materials.polished(), Vector3(0.15, 0.010, 0.075), Transform3D(Basis(Vector3.RIGHT, 0.36), Vector3(0, 0.140, 0.135)), Color(0.10, 0.08, 0.07), 0.004)
	kit.lathe(Materials.brass(), PackedVector2Array([Vector2(0.018, 0.0), Vector2(0.0, 0.008)]), Transform3D(Basis(Vector3.RIGHT, PI / 2 - 0.2), Vector3(0, 0.205, 0.140)), Color(0.90, 0.74, 0.36), 10)
	kit.commit(hold)
