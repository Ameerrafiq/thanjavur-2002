@tool
class_name Gopuram
extends StaticBody3D
## The temple tower: a granite gate, and on it storeys that get smaller, grown by rules (see ShapeGrammar). Every storey is split into
## bays with pilasters and painted figures, a cornice with horseshoe arches and a row of little shrines. On top is a barrel roof with
## brass pots. It faces +Z, and its origin is the middle of its foot.

const SIZE := Vector3(15.0, 6.0, 9.5)  ## the granite gate
const STOREYS := 7
const DOOR := Vector2(3.2, 4.4)
const LIME: Array[Color] = [Color(0.93, 0.80, 0.60), Color(0.86, 0.74, 0.62)]
const EDGE: Array[Color] = [Color(0.94, 0.62, 0.40), Color(0.46, 0.68, 0.66), Color(0.95, 0.80, 0.46), Color(0.84, 0.50, 0.50)]
const SKIN: Array[Color] = [Color(0.36, 0.56, 0.80), Color(0.95, 0.76, 0.56), Color(0.42, 0.68, 0.52), Color(0.96, 0.84, 0.70), Color(0.86, 0.52, 0.44), Color(0.92, 0.86, 0.80)]
const STONE := Color(0.90, 0.82, 0.72)

var _grammar := ShapeGrammar.new()


func _ready() -> void:
	_grammar.random.seed = 1010
	for symbol: StringName in [&"gate", &"gate_side", &"storey", &"face", &"foot", &"bays", &"bay", &"opening", &"cornice", &"arch", &"shrines", &"shrine", &"roof"]:
		_grammar.rule(symbol, Callable(self, "_" + symbol))
	var parts: Array = [[&"gate", SIZE.y]]
	for storey in STOREYS:
		parts.append([&"storey", 2.75 - storey * 0.17, storey])
	parts.append([&"roof", 3.4])
	var high := 0.0
	for part: Array in parts:
		high += part[1]
	_grammar.stack(Transform3D(), Vector3(SIZE.x, high, SIZE.z), parts)
	_grammar.commit(self).set_instance_shader_parameter("wall_top", 60.0)
	for side: float in [-1.0, 1.0]:
		_block(Vector3((SIZE.x - DOOR.x) / 2, SIZE.y, SIZE.z), Vector3(side * (SIZE.x + DOOR.x) / 4, SIZE.y / 2, 0))
	_block(Vector3(DOOR.x, SIZE.y, 1.0), Vector3(0, SIZE.y / 2, SIZE.z / 2 - 3.4))


## How large the tower is at a storey.
static func _inset(size: Vector3, storey: int) -> Vector3:
	return Vector3(size.x * pow(0.865, storey + 1), size.y, size.z * pow(0.855, storey + 1))


func _gate(at: Transform3D, size: Vector3, _data: Variant) -> void:
	var kit := _grammar.kit
	var stone := Materials.stone()
	var beside := (size.x - DOOR.x) / 2
	for side: float in [-1.0, 1.0]:
		kit.box(stone, Vector3(beside, size.y, size.z), at * _at(side * (DOOR.x + beside) / 2, size.y / 2, 0), STONE, 0.05)
	kit.box(stone, Vector3(DOOR.x, size.y - DOOR.y, size.z), at * _at(0, (size.y + DOOR.y) / 2, 0), STONE, 0.02)
	kit.box(Materials.clay(), Vector3(DOOR.x, DOOR.y, 0.1), at * _at(0, DOOR.y / 2, size.z / 2 - 2.9), Color(0.05, 0.035, 0.03), 0.0)
	kit.box(stone, Vector3(DOOR.x, 0.12, 3.4), at * _at(0, 0.02, size.z / 2 - 1.3), STONE.darkened(0.2), 0.02)
	_grammar.sides(at, size, &"gate_side")
	# a stone frame, two high doors with brass studs that stand open, and a lamp in the dark
	for side: float in [-1.0, 1.0]:
		kit.box(stone, Vector3(0.42, DOOR.y + 0.3, 0.5), at * _at(side * (DOOR.x / 2 + 0.16), DOOR.y / 2 + 0.15, size.z / 2 + 0.12), STONE.darkened(0.12), 0.05)
		var leaf := at * Transform3D(Basis(Vector3.UP, side * 1.28), Vector3(side * (DOOR.x / 2 - 0.06), 0, size.z / 2 - 0.15)) * _at(-side * 0.76, DOOR.y / 2, 0)
		kit.box(Materials.wood(), Vector3(1.5, DOOR.y - 0.1, 0.14), leaf, Color(0.34, 0.20, 0.12), 0.02)
		for i in 5:
			for j in 10:
				_grammar.copy(_stud(), leaf * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3((i - 2) * 0.29, (j - 4.5) * 0.41, 0.07)), Color.WHITE)
		_grammar.copy(TempleParts.figure(3), at * Transform3D(Basis().scaled(Vector3(-side, 1, 1) * 2.5), Vector3(side * (DOOR.x / 2 + 1.25), 0.95, size.z / 2 + 0.42)), SKIN[2 if side < 0 else 0])
	kit.box(stone, Vector3(DOOR.x + 1.3, 0.5, 0.7), at * _at(0, DOOR.y + 0.25, size.z / 2 + 0.12), STONE.darkened(0.12), 0.06)
	for i in 7:
		_grammar.copy(TempleParts.shrine(i == 3), at * Transform3D(Basis().scaled(Vector3.ONE * 0.62), Vector3((i - 3) * 0.66, DOOR.y + 0.50, size.z / 2 + 0.18)), EDGE[i % 4])


func _gate_side(at: Transform3D, size: Vector3, side: int) -> void:
	var kit := _grammar.kit
	var stone := Materials.stone()
	for band: Array in [[0.0, 0.50, 0.50], [0.50, 0.16, 0.34], [0.66, 0.22, 0.42], [size.y - 0.75, 0.16, 0.30], [size.y - 0.59, 0.24, 0.62], [size.y - 0.35, 0.35, 0.42]]:
		var gap := DOOR.x + 0.7 if side == 0 and band[0] < 2.0 else 0.0
		for half: float in ([-1.0, 1.0] if gap > 0.0 else [0.0]):
			var wide: float = (size.x + band[2] * 2.0 - gap) / (2.0 if gap > 0.0 else 1.0)
			kit.box(stone, Vector3(wide, band[1], band[2]), at * _at(half * (gap + wide) / 2, band[0] + band[1] / 2, 0), STONE.darkened(0.08 if band[2] > 0.4 else 0.16), minf(band[1], 0.24) * 0.32)
	var count := 9 if side % 2 == 0 else 6
	for i in count + 1:  # flat pillars, and between them niches with a figure
		var x := (i - count / 2.0) * (size.x - 0.5) / count
		if side == 0 and absf(x) < DOOR.x / 2 + 0.5:
			continue
		kit.box(stone, Vector3(0.34, size.y - 1.6, 0.24), at * _at(x, 0.88 + (size.y - 1.6) / 2, 0.04), STONE.lightened(0.05), 0.04)
		kit.box(stone, Vector3(0.62, 0.22, 0.40), at * _at(x, size.y - 0.88, 0.06), STONE, 0.05)
		var middle := x + (size.x - 0.5) / count / 2
		if i < count and i % 2 == 1 and not (side == 0 and absf(middle) < DOOR.x / 2 + 1.7):
			kit.box(Materials.clay(), Vector3(0.78, 1.9, 0.03), at * _at(middle, 2.45, 0.02), Color(0.22, 0.16, 0.13), 0.0)
			_grammar.copy(TempleParts.figure(i / 2 % 6), at * Transform3D(Basis().scaled(Vector3.ONE * 1.65), Vector3(middle, 1.52, 0.18)), STONE.darkened(0.1))
			_grammar.copy(TempleParts.horseshoe(), at * Transform3D(Basis().scaled(Vector3(0.95, 0.8, 0.9)), Vector3(middle, 3.42, 0.08)), STONE)


func _storey(at: Transform3D, size: Vector3, storey: int) -> void:
	var here := _inset(size, storey)
	_grammar.kit.box(Materials.fresh_plaster(), here, at * _at(0, here.y / 2, 0), LIME[storey % 2], 0.02)
	for i in 4:
		var turn := Basis(Vector3.UP, i * PI / 2)
		var wide := here.x if i % 2 == 0 else here.z
		var out := here.z if i % 2 == 0 else here.x
		_grammar.grow(&"face", at * Transform3D(turn, turn * Vector3(0, 0, out / 2)), Vector3(wide, here.y, 0.3), [storey, i])


func _face(at: Transform3D, size: Vector3, data: Array) -> void:
	var storey: int = data[0]
	_grammar.stack(at, size, [[&"foot", size.y * 0.09, data], [&"bays", -1.0, data], [&"cornice", size.y * 0.17, data]])
	if storey < STOREYS - 1:  # they stand on the ledge in front of the next storey
		_grammar.grow(&"shrines", at * _at(0, size.y, -0.16), Vector3(size.x + 0.1, size.y * 0.46, 0.5), data)


func _foot(at: Transform3D, size: Vector3, data: Array) -> void:
	_grammar.kit.box(Materials.fresh_plaster(), Vector3(size.x + 0.34, size.y, 0.36), at * _at(0, size.y / 2, 0), EDGE[(data[0] + 1) % 4], 0.03)


## An odd number of bays; the one in the middle is a dark opening.
func _bays(at: Transform3D, size: Vector3, data: Array) -> void:
	var count := maxi(3, roundi(size.x / 1.12))
	count += 1 - count % 2
	var parts: Array = []
	for i in count:
		parts.append([&"opening", -1.55, data] if i == count / 2 else [&"bay", -1.0, [data[0], data[1], i]])
	_grammar.row(at, size, parts)


func _bay(at: Transform3D, size: Vector3, data: Array) -> void:
	var number: int = data[0] * 3 + data[1] * 5 + data[2]
	var paint := EDGE[number % 4]
	_grammar.kit.box(Materials.clay(), Vector3(size.x * 0.60, size.y * 0.86, 0.04), at * _at(0, size.y * 0.43, 0.01), paint.darkened(0.45), 0.0)
	for side: float in [-1.0, 1.0]:
		_grammar.copy(TempleParts.pilaster(), at * Transform3D(Basis().scaled(Vector3(0.95, size.y, 0.95)), Vector3(side * size.x * 0.40, 0, 0.09)), LIME[1].lightened(0.25))
	var tall := size.y * _grammar.random.randf_range(0.80, 0.92)
	_grammar.copy(TempleParts.figure([0, 1, 4, 5, 2][number % 5]), at * Transform3D(Basis(Vector3.UP, _grammar.random.randf_range(-0.25, 0.25)).scaled(Vector3.ONE * tall), Vector3(0, 0.01, 0.17)), SKIN[number % SKIN.size()])


func _opening(at: Transform3D, size: Vector3, data: Array) -> void:
	_grammar.kit.box(Materials.window() if data[1] % 2 == 0 else Materials.clay(), Vector3(size.x * 0.50, size.y * 0.92, 0.06), at * _at(0, size.y * 0.46, 0.02), Color(1.0, 0.70, 0.36) if data[1] % 2 == 0 else Color(0.12, 0.07, 0.06), 0.0)
	for side: float in [-1.0, 1.0]:
		_grammar.copy(TempleParts.figure(3), at * Transform3D(Basis().scaled(Vector3(-side, 1, 1) * size.y * 0.95), Vector3(side * size.x * 0.38, 0, 0.20)), SKIN[(data[0] + 2) % SKIN.size()])


func _cornice(at: Transform3D, size: Vector3, data: Array) -> void:
	var lime := Materials.fresh_plaster()
	var paint := EDGE[data[0] % 4]
	_grammar.kit.box(lime, Vector3(size.x + 0.30, size.y * 0.30, 0.34), at * _at(0, size.y * 0.15, 0), LIME[1].lightened(0.2), 0.02)
	_grammar.kit.box(lime, Vector3(size.x + 0.84, size.y * 0.42, 0.86), at * _at(0, size.y * 0.50, 0), paint, size.y * 0.18)
	_grammar.kit.box(lime, Vector3(size.x + 0.50, size.y * 0.24, 0.52), at * _at(0, size.y * 0.84, 0), LIME[0].lightened(0.2), 0.02)
	_grammar.repeat(at * _at(0, size.y * 0.24, 0.42), Vector3(size.x + 0.4, size.y * 0.85, 0), &"arch", 0.95)


func _arch(at: Transform3D, size: Vector3, data: Array) -> void:
	_grammar.copy(TempleParts.horseshoe(), at * Transform3D(Basis().scaled(Vector3(size.y, size.y, size.y * 0.7)), Vector3.ZERO), EDGE[(data[0] + 2) % 4].lightened(0.15))


func _shrines(at: Transform3D, size: Vector3, _data: Variant) -> void:
	_grammar.repeat(at, size, &"shrine", size.y * 0.98)


func _shrine(at: Transform3D, size: Vector3, data: Array) -> void:
	var long: bool = data[0] != 0 and data[0] != data[1] - 1 and (data[0] - data[1] / 2) % 2 == 0
	var big := size.y * (1.0 if long else 0.92)
	_grammar.copy(TempleParts.shrine(long), at * Transform3D(Basis().scaled(Vector3(minf(big, size.x * 0.92), big, big * 0.9)), Vector3.ZERO), EDGE[(data[0] + 1) % 4].lightened(0.1))


## The barrel roof, with a great horseshoe at each end.
func _roof(at: Transform3D, size: Vector3, _data: Variant) -> void:
	var top := _inset(size, STOREYS)
	var kit := _grammar.kit
	var lime := Materials.fresh_plaster()
	kit.box(lime, Vector3(top.x, 0.8, top.z), at * _at(0, 0.4, 0), LIME[1], 0.03)
	kit.box(lime, Vector3(top.x + 0.7, 0.22, top.z + 0.7), at * _at(0, 0.86, 0), EDGE[0], 0.08)
	var radius := top.z * 0.60
	var long := top.x + 0.4
	var lying := at * Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(long / 2, 0.95 + radius * 0.42, 0))
	kit.lathe(lime, PackedVector2Array([Vector2(0, 0), Vector2(radius * 1.12, 0.0), Vector2(radius * 1.12, 0.22), Vector2(radius, 0.26), Vector2(radius, long - 0.26), Vector2(radius * 1.12, long - 0.22), Vector2(radius * 1.12, long), Vector2(0, long)]), lying, EDGE[2], 26)
	for side: float in [-1.0, 1.0]:
		_grammar.copy(TempleParts.horseshoe(), at * Transform3D(Basis(Vector3.UP, side * PI / 2).scaled(Vector3.ONE * radius * 2.2), Vector3(side * (long / 2 + 0.05), 0.45, 0)), EDGE[3])
	for i in 9:  # ribs of painted flowers along the barrel
		var x := (i - 4) * long / 9.4
		var rib := PackedVector3Array()
		for k in 11:
			var a := lerpf(-0.35, PI + 0.35, k / 10.0)
			rib.append(at * Vector3(x, 0.95 + radius * 0.42 + sin(a) * radius * 1.02, cos(a) * radius * 1.02))
		kit.tube(lime, rib, PackedFloat32Array([0.07]), EDGE[i % 4].lightened(0.2), 6)
	for i in 7:
		_grammar.copy(TempleParts.kalasam(), at * Transform3D(Basis().scaled(Vector3(1.1, 1.35, 1.1)), Vector3((i - 3) * long / 7.6, 0.95 + radius * 1.40, 0)))


func _stud() -> ArrayMesh:
	return TempleParts._once("stud", func(kit: MeshKit) -> void:
		kit.lathe(Materials.brass(), PackedVector2Array([Vector2(0.055, 0), Vector2(0.045, 0.03), Vector2(0, 0.06)]), Transform3D(), Color(0.9, 0.68, 0.3), 6))


func _block(size: Vector3, at: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = at
	add_child(collision)


static func _at(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(x, y, z))
