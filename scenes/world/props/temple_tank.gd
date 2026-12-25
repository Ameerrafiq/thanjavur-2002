@tool
class_name TempleTank
extends StaticBody3D
## The holy tank of the temple: granite steps go down to the water on all four sides, a small hall stands in the middle,
## lotus grows, and koi swim in it. The origin is the middle, at the height of the street.

const TREAD := 0.42
const RISE := 0.27
const STEPS := 6
const WATER := -0.80
const FLOOR := -2.0
const DRY := 3  ## steps above the water
const STONE := Color(0.86, 0.80, 0.72)

var size := Vector2(20, 15)
var water := Water.new()
var koi := Koi.new()

var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_random.seed = 7
	var kit := MeshKit.new()
	var stone := Materials.wet_stone(WATER)
	for step in STEPS:
		var outer := size - Vector2.ONE * TREAD * 2.0 * step
		var top := -RISE * step
		var high := RISE + 0.10 if step < STEPS - 1 else top - FLOOR
		for side: float in [-1.0, 1.0]:
			kit.box(stone, Vector3(outer.x, high, TREAD + 0.02), _at(0, top - high / 2, side * (outer.y - TREAD) / 2), STONE, 0.025)
			kit.box(stone, Vector3(TREAD + 0.02, high, outer.y - TREAD * 2), _at(side * (outer.x - TREAD) / 2, top - high / 2, 0), STONE.darkened(0.05), 0.025)
	kit.box(stone, Vector3(size.x - 4.6, 0.1, size.y - 4.6), _at(0, FLOOR - 0.05, 0), Color(0.55, 0.56, 0.48), 0.0)
	# a rim of long stones around it
	for side: float in [-1.0, 1.0]:
		kit.box(stone, Vector3(size.x + 1.4, 0.16, 0.72), _at(0, 0.02, side * (size.y / 2 + 0.34)), STONE.lightened(0.1), 0.03)
		kit.box(stone, Vector3(0.72, 0.16, size.y), _at(side * (size.x / 2 + 0.34), 0.02, 0), STONE.lightened(0.1), 0.03)
	kit.commit(self)
	_hall()
	_solid()
	water.size = size - Vector2.ONE * TREAD * 2.0 * DRY
	water.deep = WATER - FLOOR
	water.clear = 3.2
	water.tint = Color(0.50, 0.76, 0.66)
	water.position.y = WATER
	add_child(water)
	koi.area = size - Vector2.ONE * (TREAD * 2.0 * STEPS + 0.5)
	koi.position.y = WATER
	koi.stay_out = 2.3
	add_child(koi)
	water.splashed.connect(koi.flee)
	_lotus()


## Four stone pillars and a small tower, in the middle of the water.
func _hall() -> void:
	var grammar := ShapeGrammar.new()
	var kit := grammar.kit
	var stone := Materials.wet_stone(WATER)
	kit.box(stone, Vector3(3.4, 2.4, 3.4), _at(0, FLOOR + 1.2, 0), STONE, 0.04)
	kit.box(stone, Vector3(3.8, 0.16, 3.8), _at(0, 0.42, 0), STONE.lightened(0.1), 0.04)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			grammar.copy(TempleParts.hall_pillar(), Transform3D(Basis().scaled(Vector3(1.5, 2.1, 1.5)), Vector3(x * 1.25, 0.5, z * 1.25)), STONE)
			grammar.copy(TempleParts.shrine(false), Transform3D(Basis().scaled(Vector3.ONE * 0.8), Vector3(x * 1.25, 3.0, z * 1.25)), Color(0.95, 0.80, 0.46))
	kit.box(Materials.stone(), Vector3(3.2, 0.24, 3.2), _at(0, 2.70, 0), STONE, 0.03)
	kit.box(Materials.stone(), Vector3(3.9, 0.18, 3.9), _at(0, 2.90, 0), STONE.lightened(0.05), 0.06)
	var lime := Materials.fresh_plaster()
	for tier in 2:
		var wide := 1.9 - tier * 0.6
		kit.box(lime, Vector3(wide, 0.62, wide), _at(0, 3.3 + tier * 0.75, 0), Color(0.94, 0.82, 0.62), 0.03)
		kit.box(lime, Vector3(wide + 0.36, 0.14, wide + 0.36), _at(0, 3.66 + tier * 0.75, 0), Gopuram.EDGE[tier], 0.05)
		for i in 4:
			var turn := Basis(Vector3.UP, i * PI / 2)
			grammar.copy(TempleParts.figure([2, 0, 5, 4][i]), Transform3D(turn.scaled(Vector3.ONE * 0.62), turn * Vector3(0, 3.02 + tier * 0.75, wide / 2 + 0.10)), Gopuram.SKIN[i])
	kit.lathe(lime, PackedVector2Array([Vector2(0.55, 4.45), Vector2(0.75, 4.60), Vector2(0.78, 4.85), Vector2(0.55, 5.20), Vector2(0.12, 5.38), Vector2(0, 5.4)]), Transform3D(), Gopuram.EDGE[1], 12)
	grammar.copy(TempleParts.kalasam(), Transform3D(Basis().scaled(Vector3.ONE * 0.75), Vector3(0, 5.35, 0)))
	grammar.commit(self).set_instance_shader_parameter("wall_top", 30.0)


## Slopes over the steps, so that the boy walks down to the water and no further.
func _solid() -> void:
	var run := TREAD * DRY
	var drop := RISE * DRY
	for i in 4:
		var turn := Basis(Vector3.UP, i * PI / 2)
		var wide := size.x if i % 2 == 0 else size.y
		var out := size.y if i % 2 == 0 else size.x
		var slope := _shape(Vector3(wide, 0.2, Vector2(run, drop).length() + 0.1), Transform3D())
		slope.transform = Transform3D(turn, turn * Vector3(0, -drop / 2, out / 2 - run / 2)) * Transform3D(Basis(Vector3.RIGHT, -atan2(drop, run)), Vector3.ZERO).translated_local(Vector3(0, -0.1, 0))
		_shape(Vector3(wide - run * 2, 0.3, 1.4), Transform3D(turn, turn * Vector3(0, WATER - 0.28, out / 2 - run - 0.6)))  # the step under water
		var fence := StaticBody3D.new()  # stops people, not things that are thrown
		fence.collision_layer = 4
		fence.collision_mask = 0
		var shape := BoxShape3D.new()
		shape.size = Vector3(wide - run * 2, 3.0, 0.2)
		var collision := CollisionShape3D.new()
		collision.shape = shape
		fence.transform = Transform3D(turn, turn * Vector3(0, WATER + 1.2, out / 2 - run - 0.25))
		fence.add_child(collision)
		add_child(fence)
	_shape(Vector3(size.x, 0.4, size.y), _at(0, FLOOR - 0.2, 0))
	_shape(Vector3(3.4, 7.0, 3.4), _at(0, FLOOR + 3.5, 0))


func _lotus() -> void:
	var grammar := ShapeGrammar.new()
	for i in 90:
		var corner := i % 3
		var middle := Vector2([-0.30, 0.31, 0.25][corner], [0.24, 0.27, -0.29][corner]) * size
		var away := Vector2.from_angle(i * 2.4) * sqrt(float(i)) * 0.23
		var at := middle + away
		var big := _random.randf_range(0.20, 0.36)
		grammar.copy(_leaf(), Transform3D(Basis(Vector3.UP, _random.randf() * TAU).scaled(Vector3(big, 1.0, big)), Vector3(at.x, WATER + 0.012 + _random.randf() * 0.012, at.y)), Color(0.22, 0.44, 0.18).lerp(Color(0.44, 0.56, 0.22), _random.randf()))
		if i % 8 == 1:
			var up := _random.randf_range(0.10, 0.26)
			grammar.copy(_flower(), Transform3D(Basis(Vector3.UP, _random.randf() * TAU).scaled(Vector3.ONE * _random.randf_range(0.8, 1.15)), Vector3(at.x + 0.16, WATER + up, at.y)), Color(0.98, 0.62, 0.74).lerp(Color(1.0, 0.90, 0.90), _random.randf()))
	grammar.commit(self, 70.0)


static func _leaf() -> ArrayMesh:
	return TempleParts._once("lotus_leaf", func(kit: MeshKit) -> void:
		var edge: Array[Vector3] = []
		for i in 17:
			var a := lerpf(0.12, TAU - 0.12, i / 16.0)
			edge.append(Vector3(cos(a), 0.012 + 0.014 * sin(a * 5.0), sin(a)))
		for i in 16:
			kit.quad(Greenery.leaf_material(), [Vector3.ZERO, edge[i + 1], edge[i], Vector3.ZERO], Color(0.9, 0.9, 0.9) if i % 2 else Color.WHITE))


static func _flower() -> ArrayMesh:
	return TempleParts._once("lotus", func(kit: MeshKit) -> void:
		for ring in 3:
			for i in 8:
				var turn := Basis(Vector3.UP, TAU * (i + ring * 0.5) / 8)
				var open: float = [1.15, 0.75, 0.35][ring]
				var tip := turn * Vector3(0, cos(open), sin(open)) * 0.17
				var belly := turn * Vector3(0, cos(open + 0.35), sin(open + 0.35)) * 0.10
				var side := turn * Vector3(0.045, 0, 0)
				kit.quad(Greenery.leaf_material(), [Vector3.ZERO, belly - side, tip, belly + side], Color.WHITE.darkened(0.12 * (2 - ring)))
		kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.03, 0.03), Vector2(0.035, 0.06), Vector2(0, 0.065)]), Transform3D(), Color(0.95, 0.80, 0.25), 8)
		kit.tube(Greenery.leaf_material(), PackedVector3Array([Vector3.ZERO, Vector3(0.01, -0.6, 0)]), PackedFloat32Array([0.008]), Color(0.36, 0.48, 0.22), 5))


func _shape(size_now: Vector3, at: Transform3D) -> CollisionShape3D:
	var shape := BoxShape3D.new()
	shape.size = size_now
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.transform = at
	add_child(collision)
	return collision


static func _at(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(x, y, z))
