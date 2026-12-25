@tool
class_name Stall
extends StaticBody3D
## A stall under a cloth canopy on four poles: flowers and garlands, vegetables, bangles, or lamps and pots. Its front is +Z.

enum Kind { FLOWERS, VEGETABLES, BANGLES, POTS }

const SIZE := Vector2(2.4, 1.5)
const BRIGHT: Array[Color] = [Color(0.96, 0.58, 0.10), Color(0.98, 0.78, 0.18), Color(0.96, 0.94, 0.86), Color(0.86, 0.20, 0.32), Color(0.96, 0.56, 0.68)]

var kind := Kind.FLOWERS
var cloth: Array[Color] = [Color(0.72, 0.20, 0.16), Color(0.95, 0.86, 0.62)]

var _random := RandomNumberGenerator.new()
var _grammar := ShapeGrammar.new()


static func make(what: Kind, at: Transform3D, first: Color, second: Color) -> Stall:
	var made := Stall.new()
	made.kind = what
	made.transform = at
	made.cloth = [first, second]
	return made


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	_random.seed = hash(position)
	var kit := _grammar.kit
	var wood := Materials.wood()
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			kit.tube(wood, PackedVector3Array([Vector3(x * SIZE.x / 2, 0, z * SIZE.y / 2), Vector3(x * SIZE.x / 2, 2.25 + z * -0.14, z * SIZE.y / 2)]), PackedFloat32Array([0.028]), Color(0.76, 0.58, 0.38), 7)
	canopy(kit, Vector2(SIZE.x + 0.5, SIZE.y + 0.7), 2.26, cloth)
	for step in 3:  # a table in steps, so that everything can be seen
		kit.box(wood, Vector3(SIZE.x - 0.1, 0.05, 0.46), _at(0, 0.46 + step * 0.22, 0.42 - step * 0.42), Color(0.74, 0.55, 0.36), 0.01)
		kit.box(Materials.cloth(), Vector3(SIZE.x - 0.12, 0.40 + step * 0.22, 0.01), _at(0, 0.24 + step * 0.11, 0.645 - step * 0.42), cloth[0].darkened(0.15), 0.0)
	match kind:
		Kind.FLOWERS:
			_flowers()
		Kind.VEGETABLES:
			_vegetables()
		Kind.BANGLES:
			_bangles()
		Kind.POTS:
			_pots()
	kit.lathe(Materials.lamp(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.045, 0.03), Vector2(0.04, 0.09), Vector2(0, 0.10)]), _at(0, 2.02, 0.2), Color(1.0, 0.80, 0.45), 9)
	_grammar.commit(self, 55.0).visibility_range_end = 75.0
	var shape := BoxShape3D.new()
	shape.size = Vector3(SIZE.x, 1.1, SIZE.y)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = 0.55
	add_child(collision)
	if Engine.is_editor_hint():
		return
	var light := OmniLight3D.new()
	light.position = Vector3(0, 1.95, 0.35)
	light.light_color = Color(1.0, 0.74, 0.40)
	light.omni_range = 4.6
	light.set_script(preload("res://scenes/world/evening_light.gd"))
	add_child(light)


## Striped cloth that hangs through between the poles, with a scalloped edge.
static func canopy(kit: MeshKit, size: Vector2, high: float, colors: Array[Color]) -> void:
	var grid := func(u: float, v: float) -> Vector3:
		var bow := (1.0 - pow(absf(u - 0.5) * 2.0, 1.7)) * 0.07 - 0.12 * sin(PI * u) * sin(PI * v)
		return Vector3((u - 0.5) * size.x, high + 0.10 - 0.24 * v + bow, (v - 0.5) * size.y)
	var stripes := roundi(size.x / 0.24)
	for i in stripes:
		for j in 6:
			kit.quad(Materials.paper(), [grid.call(float(i) / stripes, (j + 1) / 6.0), grid.call((i + 1.0) / stripes, (j + 1) / 6.0), grid.call((i + 1.0) / stripes, j / 6.0), grid.call(float(i) / stripes, j / 6.0)], colors[i % 2])
		var a: Vector3 = grid.call(float(i) / stripes, 1.0)
		var b: Vector3 = grid.call((i + 1.0) / stripes, 1.0)
		kit.quad(Materials.paper(), [a.lerp(b, 0.12) + Vector3.DOWN * 0.15, a.lerp(b, 0.88) + Vector3.DOWN * 0.15, b, a], colors[i % 2])


func _heap(mesh: Mesh, at: Vector3, count: int, spread: float, size: float, color: Color) -> void:
	for i in count:
		var a := i * 2.39996
		var far := spread * sqrt(float(i) / count)
		var turn := Basis.from_euler(Vector3(_random.randfn() * 0.5, _random.randf() * TAU, _random.randfn() * 0.5)).scaled(Vector3.ONE * size * _random.randf_range(0.85, 1.15))
		_grammar.copy(mesh, Transform3D(turn, at + Vector3(cos(a) * far, (1.0 - far / spread) * spread * 0.55, sin(a) * far)), color.darkened(_random.randf() * 0.16))


func _flowers() -> void:
	var kit := _grammar.kit
	for i in 5:
		for row in 2:
			var at := Vector3((i - 2) * 0.46, 0.50 + row * 0.22, 0.42 - row * 0.42)
			_basket(kit, at, 0.20)
			_heap(blossom(), at + Vector3.UP * 0.05, 46, 0.17, 1.0, BRIGHT[(i + row * 2) % 5])
	for i in 9:  # garlands
		var x := (i - 4) * 0.27
		var long := 0.62 + 0.20 * (i % 3)
		for k in 34:
			var t := k / 33.0
			var side := sin(t * PI) * 0.055 * (1.0 if i % 2 else -1.0)
			_grammar.copy(blossom(), Transform3D(Basis(Vector3.UP, k * 1.7).scaled(Vector3.ONE * 0.9), Vector3(x + (side if k % 2 else -side), 2.10 - t * long, 0.62)), BRIGHT[i % 5] if k % 9 else Color(0.26, 0.44, 0.16))


func _vegetables() -> void:
	var kit := _grammar.kit
	# colour, length, thickness
	var kinds: Array[Array] = [[Color(0.86, 0.16, 0.08), 0.06, 0.036], [Color(0.70, 0.30, 0.36), 0.06, 0.038], [Color(0.36, 0.14, 0.38), 0.12, 0.034], [Color(0.92, 0.44, 0.10), 0.18, 0.022],
		[Color(0.34, 0.56, 0.16), 0.16, 0.013], [Color(0.74, 0.60, 0.38), 0.08, 0.042], [Color(0.42, 0.60, 0.22), 0.20, 0.030], [Color(0.94, 0.80, 0.20), 0.07, 0.032], [Color(0.62, 0.78, 0.40), 0.11, 0.075]]
	for i in 9:
		var row := i / 5
		var at := Vector3((i % 5 - (2.0 if row == 0 else 1.5)) * 0.47, 0.50 + row * 0.22, 0.42 - row * 0.42)
		_basket(kit, at, 0.21)
		_heap(crop(kinds[i][1], kinds[i][2]), at + Vector3.UP * 0.06, 9 if kinds[i][2] > 0.07 else 34, 0.17, 1.0, kinds[i][0])
	for i in 7:  # bunches of leaves on the last step
		for k in 14:
			_grammar.copy(blossom(), Transform3D(Basis(Vector3.UP, k * 2.4).scaled(Vector3(1.6, 1.0, 1.6)), Vector3((i - 3) * 0.32 + _random.randfn() * 0.05, 1.00 + _random.randf() * 0.14, -0.42 + _random.randfn() * 0.06)), Color(0.24, 0.46, 0.14).lerp(Color(0.40, 0.58, 0.20), _random.randf()))


func _bangles() -> void:
	var kit := _grammar.kit
	var colors: Array[Color] = [Color(0.84, 0.10, 0.18), Color(0.12, 0.54, 0.30), Color(0.95, 0.72, 0.20), Color(0.16, 0.32, 0.76), Color(0.90, 0.36, 0.60), Color(0.60, 0.20, 0.62)]
	for i in 8:
		var x := (i - 3.5) * 0.28
		kit.tube(Materials.wood(), PackedVector3Array([Vector3(x, 0.74, 0.0), Vector3(x, 1.20, -0.05)]), PackedFloat32Array([0.022]), Color(0.42, 0.28, 0.18), 6)
		for k in 15:
			_grammar.copy(bangle(), _at(x, 0.76 + k * 0.028, -0.002 * k), colors[(i + k / 5) % 6])
	for i in 60:
		_grammar.copy(bangle(), Transform3D(Basis(Vector3.UP, i).scaled(Vector3(1, 1, 1)), Vector3(_random.randf_range(-1.05, 1.05), 0.51 + (i % 3) * 0.012, _random.randf_range(0.28, 0.58))), colors[i % 6])


func _pots() -> void:
	for i in 14:
		var row := i / 6
		var brass := i % 3 == 0
		_grammar.kit.lathe(Materials.brass() if brass else Materials.clay(), PackedVector2Array([Vector2(0.0, 0), Vector2(0.07, 0.0), Vector2(0.13, 0.08), Vector2(0.12, 0.16), Vector2(0.06, 0.21), Vector2(0.085, 0.24), Vector2(0.0, 0.235)]),
			_at((i % 6 - 2.5) * 0.37 + _random.randf_range(-0.02, 0.02), 0.49 + row * 0.22, 0.42 - row * 0.42), Color(0.88, 0.66, 0.30) if brass else Color(0.66, 0.34, 0.22), 14)


static func _basket(kit: MeshKit, at: Vector3, wide: float) -> void:
	kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(wide * 0.75, 0.0), Vector2(wide, 0.09), Vector2(wide * 1.05, 0.09), Vector2(wide * 0.94, 0.11), Vector2(wide * 0.72, 0.03), Vector2(0.0, 0.03)]), Transform3D(Basis(), at), Color(0.64, 0.47, 0.26), 14)


static func blossom() -> ArrayMesh:
	return TempleParts._once("blossom", func(kit: MeshKit) -> void:
		kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0, -0.016), Vector2(0.018, -0.008), Vector2(0.034, 0.004), Vector2(0.022, 0.014), Vector2(0.026, 0.020), Vector2(0.0, 0.026)]), Transform3D(), Color.WHITE, 7))


static func crop(long: float, thick: float) -> ArrayMesh:
	return TempleParts._once("crop%.3f%.3f" % [long, thick], func(kit: MeshKit) -> void:
		kit.lathe(Materials.polished(), PackedVector2Array([Vector2(0, -long / 2), Vector2(thick * 0.7, -long * 0.38), Vector2(thick, 0), Vector2(thick * 0.75, long * 0.38), Vector2(0, long / 2)]), Transform3D(Basis(Vector3.RIGHT, PI / 2 if long > thick * 3.0 else 0.0), Vector3.ZERO), Color.WHITE, 7)
		kit.lathe(Materials.clay(), PackedVector2Array([Vector2(thick * 0.4, 0), Vector2(0, 0.012)]), Transform3D(Basis(Vector3.RIGHT, PI / 2 if long > thick * 3.0 else 0.0), Vector3.ZERO).translated_local(Vector3(0, long * 0.46, 0)), Color(0.4, 0.6, 0.3), 5))


static func bangle() -> ArrayMesh:
	return TempleParts._once("bangle", func(kit: MeshKit) -> void:
		var ring := PackedVector3Array()
		for i in 13:
			ring.append(Vector3(cos(TAU * i / 12) * 0.036, 0.004, sin(TAU * i / 12) * 0.036))
		kit.tube(Materials.plastic(), ring, PackedFloat32Array([0.005]), Color.WHITE, 4))


static func _at(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(x, y, z))
