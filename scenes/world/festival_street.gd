@tool
class_name FestivalStreet
extends Node3D
## The street behind Home Lane: a mosque with its pool on one side, houses on the other, and a church at the end.
## Places are in metres along the route and sideways from its middle. Positive sideways is the side of the mosque.

const EDGE := 4.5   ## the front of the houses
const WALL := 4.85
const GATE := 41.0  ## the gate of the mosque, along the route
const MOSQUE := Vector3(-13.0, 0, 36.0)
const POOL := Vector3(-13.0, 0, 44.5)
const YARD := Rect2(-21.5, 36.0, 17.0, 18.0)  ## the courtyard, without the strip along the street
const CHURCH := Vector3(9.8, 0, 81.0)
const LIME := Color(0.86, 0.82, 0.72)

## along, side, width, depth, floors, tint, shutters, seat, parapet, pillars, tiled porch, on the roof, creeper
const HOUSES: Array[Array] = [
	[6.6, 1, 6.4, 7.0, 1, Color(0.95, 0.70, 0.32), Color(0.20, 0.34, 0.40), Color(0.24, 0.34, 0.30), 3, 0, true, 0, 1],
	[14.2, 1, 6.6, 7.0, 2, Color(0.66, 0.76, 0.62), Color(0.40, 0.22, 0.15), Color(0.47, 0.20, 0.15), 1, 2, false, 1, 0],
	[13.4, -1, 6.8, 7.4, 1, Color(0.40, 0.63, 0.90), Color(0.26, 0.24, 0.42), Color(0.47, 0.20, 0.15), 0, 0, true, 0, 2],
	[21.0, -1, 6.2, 7.0, 2, Color(0.93, 0.64, 0.77), Color(0.22, 0.36, 0.34), Color(0.30, 0.30, 0.28), 3, 1, true, 1, 1],
	[36.6, -1, 6.6, 7.2, 1, Color(0.76, 0.66, 0.89), Color(0.34, 0.24, 0.18), Color(0.46, 0.14, 0.24), 4, 2, false, 2, 3],
	[44.2, -1, 6.4, 7.0, 2, Color(0.92, 0.84, 0.66), Color(0.18, 0.34, 0.44), Color(0.20, 0.36, 0.34), 0, 0, true, 1, 1],
	[52.0, -1, 6.8, 7.0, 1, Color(0.45, 0.74, 0.70), Color(0.42, 0.20, 0.16), Color(0.47, 0.20, 0.15), 3, 1, true, 0, 2],
	[59.8, -1, 6.4, 7.0, 2, Color(0.95, 0.70, 0.32), Color(0.24, 0.36, 0.26), Color(0.50, 0.18, 0.13), 4, 2, false, 2, 0],
	[56.4, 1, 6.4, 6.4, 2, Color(0.40, 0.63, 0.90), Color(0.36, 0.20, 0.16), Color(0.14, 0.24, 0.46), 4, 1, true, 1, 1],
]

@onready var route: Path3D = $Route

var mosque := Mosque.new()
var church := Church.new()
var pool := Pool.new()
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_random.seed = 1423
	_build_houses()
	_build_walls()
	mosque.name = "Mosque"
	mosque.position = MOSQUE
	add_child(mosque)
	pool.name = "Pool"
	pool.position = POOL
	add_child(pool)
	church.name = "Church"
	church.transform = Transform3D(Basis(Vector3.UP, PI), CHURCH)
	add_child(church)
	_pave(Rect2(YARD.position.x + 0.2, YARD.position.y + 0.6, YARD.size.x + 2.2, YARD.size.y - 0.7), Rect2(POOL.x - 3.9, POOL.z - 2.7, 7.8, 5.4), Color(0.62, 0.58, 0.50))
	_pave(Rect2(2.4, 71.4, 15.0, 8.0), Rect2(), Color(0.60, 0.52, 0.45))
	_gate()
	_plants()
	($StreetDetails as StreetDetails).hedges(houses())
	_carts()
	for at: Vector2 in [Vector2(10.3, 4.2), Vector2(25.0, -4.2), Vector2(48.4, 4.3), Vector2(64.6, -4.1)]:
		var lamp: StreetLamp = (load("res://scenes/world/props/street_lamp.tscn") as PackedScene).instantiate()
		lamp.transform = spot(at.x, at.y, PI / 2 * signf(at.y))
		lamp.transform.basis = _facing(at.x, signf(at.y))
		add_child(lamp)
	if not Engine.is_editor_hint():
		_loose_things()


## Place on the street. -Z points along it, X to the right hand of somebody who walks there.
func spot(along: float, aside: float, turn := 0.0) -> Transform3D:
	var here := route.curve.sample_baked(along)
	var way := (route.curve.sample_baked(along + 0.2) - route.curve.sample_baked(along - 0.2)).normalized()
	var side := way.cross(Vector3.UP)
	return Transform3D(Basis(side, Vector3.UP, -way) * Basis(Vector3.UP, turn), here + side * aside)


## +Z points to the middle of the street.
func _facing(along: float, side: float) -> Basis:
	var out := spot(along, 0).basis.x * -side
	return Basis(Vector3.UP.cross(out), Vector3.UP, out)


## The corner with Home Lane is kept free for the maligai kadai.
func shop_place() -> Transform3D:
	return Transform3D(_facing(5.8, -1.0), spot(5.8, -EDGE).origin)


func houses() -> Array[Node]:
	return find_children("*", "TownHouse", false, false)


func _build_houses() -> void:
	for row in HOUSES:
		var house := TownHouse.new()
		house.name = "House%d" % (get_child_count() + 1)
		house.transform = Transform3D(_facing(row[0], row[1]), spot(row[0], row[1] * EDGE).origin)
		house.width = row[2]
		house.depth = row[3]
		house.floors = row[4]
		house.tint = row[5]
		house.shutters = row[6]
		house.seat = row[7]
		house.parapet = row[8]
		house.pillars = row[9]
		house.tiled_porch = row[10]
		house.on_roof = row[11]
		house.creeper = row[12]
		add_child(house)


func _build_walls() -> void:
	var walls := CompoundWalls.new()
	walls.name = "Walls"
	var points := {1.0: PackedVector3Array(), -1.0: PackedVector3Array()}
	for side: float in points:
		if side > 0:  # on the other side the alley to the main road begins
			_wall(walls, Vector3(-side * 3.95, 0, 3.2), spot(0.6, side * WALL).origin)
		var along := 0.6
		while along < 69.5:
			var next := minf(along + 2.9, 69.5)
			if side < 0 and next > 3.1 and along < 8.7:
				pass  # the maligai kadai stands here
			elif side < 0 or next < GATE - 1.6 or along > GATE + 1.6:
				_wall(walls, spot(along, side * WALL).origin, spot(next, side * WALL).origin, side > 0 and next > YARD.position.y - 1.0 and along < YARD.end.y)
			elif along < GATE - 1.7:
				next = GATE - 1.7
				_wall(walls, spot(along, side * WALL).origin, spot(next, side * WALL).origin, true)
			elif next > GATE + 1.7:
				_wall(walls, spot(maxf(along, GATE + 1.7), side * WALL).origin, spot(next, side * WALL).origin, true)
			along = next
	# around the courtyard of the mosque
	var strip := func(z: float) -> float:  # where the wall of the street is at this height of the map
		var along := z - 3.0
		while spot(along, WALL).origin.z < z:
			along += 0.1
		return spot(along, WALL).origin.x
	var yard := YARD
	_wall(walls, Vector3(MOSQUE.x + Mosque.WIDE / 2 + 0.6, 0, yard.position.y - 0.5), Vector3(strip.call(yard.position.y - 0.5), 0, yard.position.y - 0.5), true)
	_wall(walls, Vector3(yard.position.x, 0, yard.position.y - 0.5), Vector3(MOSQUE.x - Mosque.WIDE / 2 - 0.6, 0, yard.position.y - 0.5), true)
	_wall(walls, Vector3(yard.position.x, 0, yard.position.y - 0.5), Vector3(yard.position.x, 0, yard.end.y), true)
	_wall(walls, Vector3(yard.position.x, 0, yard.end.y), Vector3(strip.call(yard.end.y), 0, yard.end.y), true)
	# around the churchyard
	var left := spot(69.5, WALL).origin
	var right := spot(69.5, -WALL).origin
	_wall(walls, left, Vector3(2.0, 0, 71.0), true)
	_wall(walls, right, Vector3(17.8, 0, 71.0), true)
	_wall(walls, Vector3(2.0, 0, 71.0), Vector3(2.0, 0, 80.2), true)
	_wall(walls, Vector3(17.8, 0, 71.0), Vector3(17.8, 0, 80.2), true)
	_wall(walls, Vector3(2.0, 0, 80.2), Vector3(CHURCH.x - 6.5, 0, 80.2), true)
	_wall(walls, Vector3(CHURCH.x + 6.5, 0, 80.2), Vector3(17.8, 0, 80.2), true)
	add_child(walls)


func _wall(walls: CompoundWalls, from: Vector3, to: Vector3, yard := false) -> void:
	var high := 1.5
	if from.distance_to(to) < 0.05:
		return
	var way := (to - from).normalized()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.22, high, from.distance_to(to) + 0.16)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.name = ("Yard%d" if yard else "Wall%d") % walls.get_child_count()
	collision.transform = Transform3D(Basis(Vector3.UP.cross(way), Vector3.UP, way), (from + to) / 2 + Vector3.UP * high / 2)
	walls.add_child(collision)


## Stone slabs, each with its own colour. "hole" stays free.
func _pave(area: Rect2, hole: Rect2, color: Color) -> void:
	var kit := MeshKit.new()
	var slab := 1.25
	var columns := roundi(area.size.x / slab)
	var rows := roundi(area.size.y / slab)
	var size := Vector2(area.size.x / columns, area.size.y / rows)
	for i in columns:
		for j in rows:
			var middle := area.position + Vector2((i + 0.5) * size.x, (j + 0.5) * size.y)
			if hole.has_area() and hole.grow(-0.4).has_point(middle):
				continue
			var shade := color.lerp(Color(0.50, 0.48, 0.45), _random.randf() * 0.5).darkened(_random.randf() * 0.12)
			kit.box(Materials.polished(), Vector3(size.x - 0.012, 0.08, size.y - 0.012), Transform3D(Basis(Vector3.UP, _random.randf_range(-0.004, 0.004)), Vector3(middle.x, 0.004 + _random.randf() * 0.006, middle.y)), shade, 0.012)
	kit.commit(self).layers = 2


## A gate with a pointed arch between two green towers, for the mosque.
func _gate() -> void:
	var kit := MeshKit.new()
	var body := StaticBody3D.new()
	body.name = "Gate"
	body.transform = Transform3D(_facing(GATE, 1.0), spot(GATE, WALL).origin)
	var lime := Materials.plaster()
	kit.arch(lime, Transform3D(), Vector3(3.3, 4.3, 0.6), 2.3, 2.1, 1.35, 0.55, Mosque.WHITE)
	kit.arch(lime, Transform3D(Basis(), Vector3(0, 0, 0.32)), Vector3(2.7, 3.75, 0.10), 2.3, 2.1, 1.35, 0.55, Mosque.PALE_GREEN)
	kit.box(lime, Vector3(3.6, 0.16, 0.9), Transform3D(Basis(), Vector3(0, 4.36, 0)), Mosque.GREEN, 0.04)
	for side: float in [-1.0, 1.0]:
		kit.lathe(lime, PackedVector2Array([Vector2(0.42, 0), Vector2(0.42, 0.4), Vector2(0.33, 0.5), Vector2(0.30, 4.6), Vector2(0.42, 4.72), Vector2(0.42, 4.85), Vector2(0.30, 4.92), Vector2(0.36, 5.1), Vector2(0.30, 5.4), Vector2(0.10, 5.7), Vector2(0.0, 5.95)]),
			Transform3D(Basis(), Vector3(side * 1.72, 0, 0)), Mosque.PALE_GREEN, 14)
		var shape := BoxShape3D.new()
		shape.size = Vector3(0.95, 4.3, 0.7)
		var collision := CollisionShape3D.new()
		collision.shape = shape
		collision.position = Vector3(side * 1.62, 2.15, 0)
		body.add_child(collision)
	Mosque.crescent(kit, Materials.brass(), Transform3D(Basis().scaled(Vector3.ONE * 0.8), Vector3(0, 4.85, 0)), Mosque.GOLD)
	kit.commit(body).set_instance_shader_parameter("wall_top", 4.4)
	add_child(body)


func _plants() -> void:
	Street.power_line(self, [spot(9.4, -4.35), spot(32.2, -4.35), spot(48.1, -4.35), spot(66.6, -4.35)])
	for tree: Vector2 in [Vector2(10.4, 6.6), Vector2(17.4, -6.6), Vector2(30.0, -9.5), Vector2(40.4, -6.8), Vector2(48.2, -6.8), Vector2(56.0, -6.6), Vector2(61.0, 7.2), Vector2(20.4, 7.0)]:
		Greenery.banana(self, spot(tree.x, tree.y), _random, _random.randf_range(2.2, 3.2))
	var trees: Array[Vector3] = [Vector3(spot(28.8, -4.4).origin.x, 1, spot(28.8, -4.4).origin.z), Vector3(-19.0, 0, 57.5), Vector3(-2.0, 0, 22.0)]
	for i in trees.size():
		var neem := StreetTree.new()
		neem.kind = [StreetTree.Kind.COPPERPOD, StreetTree.Kind.GULMOHAR, StreetTree.Kind.PINK_TRUMPET][i]
		neem.tree_seed = 31 + i
		neem.seat = trees[i].y > 0.5
		neem.position = Vector3(trees[i].x, 0, trees[i].z)
		add_child(neem)
		if i != 1:
			($StreetDetails as StreetDetails).fallen(neem.position, StreetTree.KINDS[neem.kind].color, 900)
	for place: Vector3 in [Vector3(-23.5, 0, 40), Vector3(-10.0, 0, 20), Vector3(-23.0, 0, 28), Vector3(20.5, 0, 74), Vector3(-1.0, 0, 77), Vector3(21.0, 0, 48), Vector3(-6.5, 0, 60)]:
		var palm := CoconutPalm.new()
		palm.tree_seed = int(place.z) + 3
		palm.high = _random.randf_range(8.0, 11.5)
		palm.position = place
		add_child(palm)
	_hedges()
	# flowers over the walls of the two yards, and pots along them
	var kit := MeshKit.new()
	for line: PackedVector3Array in [
			PackedVector3Array([Vector3(-21.3, 1.5, 38), Vector3(-21.3, 1.62, 42), Vector3(-21.3, 1.55, 47)]),
			PackedVector3Array([Vector3(-19, 1.5, 53.9), Vector3(-15, 1.62, 53.9), Vector3(-11, 1.55, 53.9)]),
			PackedVector3Array([Vector3(2.1, 1.5, 72.0), Vector3(2.1, 1.62, 75), Vector3(2.1, 1.55, 78.5)]),
			PackedVector3Array([Vector3(17.7, 1.5, 72.5), Vector3(17.7, 1.62, 75.5), Vector3(17.7, 1.55, 79)])]:
		Greenery.creeper(self, line, [Greenery.WHITE, Greenery.MAGENTA, Greenery.WHITE, Greenery.ORANGE][_random.randi() % 4], _random, 80, 0.30)
	for i in 6:
		Greenery.pot_plant(kit, self, Transform3D(Basis(), Vector3(-20.9, 0.04, 38.5 + i * 2.7)), i % 3, _random)
		Greenery.pot_plant(kit, self, Transform3D(Basis(), Vector3([2.5, 17.3][i % 2], 0.04, 72.4 + i * 1.25)), (i + 1) % 3, _random)
	kit.commit(self)


## Bushes along the bare walls of the street and the two yards. The gate, the shop and the houses stay free.
func _hedges() -> void:
	var street := {}
	var along := 9.6
	while along < 69.0:
		along += _random.randf_range(0.7, 2.6)
		var side := 1.0 if _random.randf() < 0.5 else -1.0
		var busy := HOUSES.any(func(row: Array) -> bool: return row[1] == side and absf(row[0] - along) < row[2] / 2 + 0.5)
		var gates := (get_node("Walls") as CompoundWalls).gates
		var here := spot(along, side * WALL).origin
		if busy or side > 0 and absf(along - GATE) < 2.6 or gates.any(func(gate: Vector3) -> bool: return gate.distance_to(here) < 1.3):
			continue
		var hedge: Greenery.Hedge = street.get_or_add(int(along / 14.0), Greenery.Hedge.new())
		Greenery.bush(hedge, spot(along, side * (WALL - 0.28), _random.randf() * TAU), _random.randf_range(0.35, 1.05), _random.randi() % 4, _random)
	for part: Greenery.Hedge in street.values():
		part.commit(self)
	var yards := Greenery.Hedge.new()
	for i in 13:
		Greenery.bush(yards, Transform3D(Basis(), Vector3(-20.6 + i * 1.22, 0.04, 53.4)), _random.randf_range(0.4, 1.0), _random.randi() % 4, _random)
		if i < 7:
			Greenery.bush(yards, Transform3D(Basis(), Vector3([2.6, 17.2][i % 2], 0.04, 72.0 + i * 1.1)), _random.randf_range(0.4, 0.9), 2, _random)
	yards.commit(self, 60.0)
	if Engine.is_editor_hint():
		return
	for place: Vector3 in [Vector3(CHURCH.x, 3.4, CHURCH.z - 3.0), Vector3(MOSQUE.x, 3.2, YARD.position.y + 2.0)]:  # lamps over both doors
		var light := OmniLight3D.new()
		light.position = place
		light.light_color = Color(1.0, 0.80, 0.52)
		light.omni_range = 9.0
		light.set_script(preload("res://scenes/world/evening_light.gd"))
		add_child(light)


## Handcarts with a canopy: snacks near the tree, and paper stars near the church.
func _carts() -> void:
	_cart(spot(33.2, -3.4), Color(0.72, 0.22, 0.16), Color(0.92, 0.84, 0.62))
	_cart(spot(65.8, 3.3), Color(0.18, 0.36, 0.52), Color(0.90, 0.72, 0.30))
	_cart(spot(35.4, 3.5), Color(0.20, 0.44, 0.32), Color(0.90, 0.88, 0.78))


func _cart(at: Transform3D, paint: Color, cloth: Color) -> void:
	var kit := MeshKit.new()
	var body := StaticBody3D.new()
	body.collision_layer = 4
	body.collision_mask = 0
	body.transform = at
	var wood := Materials.wood()
	kit.box(wood, Vector3(0.95, 0.07, 1.75), _at(0, 0.82, 0), Color(0.56, 0.40, 0.26), 0.015)
	for side: float in [-1.0, 1.0]:
		kit.box(wood, Vector3(0.05, 0.26, 1.75), _at(side * 0.47, 0.72, 0), paint, 0.014)
		kit.box(wood, Vector3(0.95, 0.26, 0.05), _at(0, 0.72, side * 0.87), paint, 0.014)
		for z: float in [-0.55, 0.55]:
			var rim := PackedVector3Array()
			for k in 25:
				rim.append(Vector3(side * 0.40, 0.30 + cos(TAU * k / 24) * 0.27, z + sin(TAU * k / 24) * 0.27))
			kit.tube(Materials.iron(), rim, PackedFloat32Array([0.022]), Color(0.10, 0.10, 0.10), 7)
			for k in 4:
				var a := PI * k / 4
				kit.tube(Materials.iron(), PackedVector3Array([Vector3(side * 0.40, 0.30 - cos(a) * 0.26, z - sin(a) * 0.26), Vector3(side * 0.40, 0.30 + cos(a) * 0.26, z + sin(a) * 0.26)]), PackedFloat32Array([0.008]), Color(0.55, 0.54, 0.52), 5)
			kit.tube(wood, PackedVector3Array([Vector3(side * 0.42, 0.85, z * 1.45), Vector3(side * 0.42, 2.02, z * 1.45)]), PackedFloat32Array([0.022]), Color(0.42, 0.28, 0.18), 7)
	# a canopy that hangs through a little, with a scalloped edge
	var grid := func(u: float, v: float) -> Vector3:
		var x := lerpf(-0.62, 0.62, u)
		var z := lerpf(-1.05, 1.05, v)
		return Vector3(x, 2.05 + 0.20 * (1.0 - pow(absf(x) / 0.62, 1.6)) - 0.05 * sin(PI * u) * sin(PI * v * 2.0) * sin(PI * v * 2.0), z)
	for i in 10:
		for j in 14:
			kit.quad(Materials.cloth(), [grid.call(i / 10.0, (j + 1) / 14.0), grid.call((i + 1) / 10.0, (j + 1) / 14.0), grid.call((i + 1) / 10.0, j / 14.0), grid.call(i / 10.0, j / 14.0)], cloth if j % 2 else paint.lightened(0.1))
	for side: float in [0.0, 1.0]:
		for j in 14:
			var a: Vector3 = grid.call(side, j / 14.0)
			var b: Vector3 = grid.call(side, (j + 1) / 14.0)
			kit.quad(Materials.cloth(), [a.lerp(b, 0.15) + Vector3.DOWN * 0.17, a.lerp(b, 0.85) + Vector3.DOWN * 0.17, b, a], cloth if j % 2 else paint.lightened(0.1))
	# jars, a scale and heaps of fruit and snacks
	for i in 4:
		var jar := _at(-0.30, 0.86, -0.66 + i * 0.24)
		kit.lathe(Materials.plastic(), PackedVector2Array([Vector2(0.0, 0), Vector2(0.08, 0.0), Vector2(0.085, 0.16), Vector2(0.06, 0.20), Vector2(0.06, 0.21)]), jar, [Color(0.80, 0.52, 0.16), Color(0.74, 0.24, 0.16), Color(0.82, 0.74, 0.50), Color(0.44, 0.52, 0.20)][i], 14)
		kit.lathe(Materials.iron(), PackedVector2Array([Vector2(0.065, 0.20), Vector2(0.07, 0.24), Vector2(0.0, 0.25)]), jar, paint.darkened(0.2), 14)
	for i in 26:
		var a := i * 2.4
		var far := 0.035 * sqrt(float(i)) * 0.9
		var fruit := _at(0.18 + cos(a) * far, 0.93 + 0.10 * (1.0 - far / 0.19), 0.42 + sin(a) * far)
		kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0, -0.04), Vector2(0.035, -0.02), Vector2(0.04, 0.01), Vector2(0.02, 0.038), Vector2(0, 0.04)]), fruit, Color(0.93, 0.52, 0.12).lerp(Color(0.86, 0.66, 0.16), _random.randf()), 8)
	kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.25, 0), Vector2(0.27, 0.05), Vector2(0.24, 0.05), Vector2(0.23, 0.02), Vector2(0, 0.02)]), _at(0.18, 0.86, 0.42), Color(0.66, 0.50, 0.28), 18)
	kit.lathe(Materials.lamp(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.04, 0.03), Vector2(0.035, 0.08), Vector2(0, 0.09)]), _at(0, 1.80, 0), Color(1.0, 0.80, 0.45), 9)
	kit.commit(body)
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.0, 1.1, 1.8)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = 0.55
	body.add_child(collision)
	add_child(body)
	if Engine.is_editor_hint():
		return
	var light := OmniLight3D.new()
	light.position = at * Vector3(0, 1.7, 0)
	light.light_color = Color(1.0, 0.72, 0.38)
	light.omni_range = 4.5
	light.set_script(preload("res://scenes/world/evening_light.gd"))
	add_child(light)


## Things to push and kick, in both yards and along the street.
func _loose_things() -> void:
	const K := LooseThing.Kind
	var things: Array[Array] = [
		[K.FOOTBALL, spot(9.6, 0.5, 0)], [K.RUBBER_BALL, spot(4.0, -0.8, 0)], [K.TYRE, spot(11.0, -2.7, 0.3)],
		[K.CRATE, spot(31.0, -2.7, 0.2)], [K.CRATE, spot(35.6, -2.5, 1.2)], [K.BASKET, spot(31.4, -3.5, 0)], [K.TIN, spot(36.3, -3.0, 0)],
		[K.COCONUT, spot(26.6, -2.9, 0)], [K.COCONUT, spot(26.9, -2.6, 1)], [K.COCONUT, spot(26.75, -2.75, 2).translated(Vector3.UP * 0.16)],
		[K.CLAY_POT, spot(18.0, 2.9, 0)], [K.CLAY_POT, spot(18.5, 3.1, 1)], [K.CLAY_POT, spot(18.1, 3.4, 2)],
		[K.FOOTBALL, Transform3D(Basis(), Vector3(12.5, 0, 74.5))], [K.TIN, spot(47.0, -2.9, 0)], [K.TIN, spot(47.3, -3.0, 0)], [K.TIN, spot(47.15, -2.95, 0).translated(Vector3.UP * 0.24)],
		[K.RUBBER_BALL, Transform3D(Basis(), Vector3(-8.0, 0, 50.5))], [K.BASKET, spot(66.9, 2.6, 0)], [K.CRATE, spot(63.4, 3.5, 0.4)],
	]
	for thing in things:
		var made := LooseThing.make(thing[0], (thing[1] as Transform3D).translated(Vector3.UP * 0.35 if thing[0] == K.TYRE else Vector3.UP * 0.22))
		add_child(made)


static func _at(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(x, y, z))
