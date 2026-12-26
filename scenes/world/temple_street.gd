@tool
class_name TempleStreet
extends Street
## The street in front of the temple: the gate at the end of Home Lane, red and white walls, the painted tower, the stone bull,
## the holy tank with its koi, flower stalls and the temple car. Behind the wall stands the great stone tower.

const HALF := 4.4
const GATE := Vector3(4.6865, 0, -74.569)  ## the end of Home Lane
const TOWER := Vector3(4.0, 0, -98.0)
const VIMANA := Vector3(34, 0, -156)  ## beside the gate when you come from Home Lane, and at the end of the bazaar
const WALL := -95.0
const STONE := Color(0.88, 0.78, 0.66)
const FIRST := Vector3(44, 0, -75)  ## here the bazaar begins

var tank := TempleTank.new()
var haunted := HauntedHouse.new()


func _ready() -> void:
	random.seed = 850
	lay(PackedVector3Array([Vector3(-34, 0, -82), Vector3(-20, 0, -82.4), Vector3(-4, 0, -82), Vector3(12, 0, -82.4), Vector3(27, 0, -82), Vector3(38, 0, -80), FIRST]), HALF, Vector2(1.0, 1.0))
	_lane_gate()
	_houses()  # before the walls, that take their colours from them
	_walls()
	pave(Rect2(-9.2, -93.6, 48.0, 7.0), Color(0.66, 0.70, 0.72))
	pave(Rect2(-9.2, -94.8, 5.6, 1.2), Color(0.66, 0.70, 0.72))
	pave(Rect2(11.6, -94.8, 29.0, 1.2), Color(0.66, 0.70, 0.72))
	pave(Rect2(-10.25, -107.4, 0.6, 17.1), Color(0.62, 0.66, 0.68))
	pave(Rect2(3.2, -77.7, 3.0, 2.9), Color(0.62, 0.66, 0.68))
	pave(Rect2(-33.0, -90.25, 23.8, 3.65), Color(0.62, 0.66, 0.68))
	tank.name = "Tank"
	tank.size = Ground.HOLE.size
	tank.position = Vector3(Ground.HOLE.get_center().x, 0, Ground.HOLE.get_center().y)
	add_child(tank)
	var vimana := Vimana.new()
	vimana.name = "Vimana"
	vimana.position = VIMANA
	add_child(vimana)
	_bull()
	_lamp_pillar(Vector3(4.0, 0, -86.9))
	for row: Array in [[-5.4, Stall.Kind.FLOWERS, Color(0.72, 0.20, 0.16)], [13.4, Stall.Kind.FLOWERS, Color(0.20, 0.44, 0.36)], [16.8, Stall.Kind.POTS, Color(0.80, 0.50, 0.14)], [20.2, Stall.Kind.BANGLES, Color(0.56, 0.18, 0.40)]]:
		var stall := Stall.make(row[1], at(row[0], 0.05, -91.6), row[2], Color(0.95, 0.88, 0.68))
		add_child(stall)
	_temple_car(Transform3D(Basis(Vector3.UP, -0.35), Vector3(30.5, 0.05, -90.4)))
	_plants()
	for place: Vector2 in [Vector2(6, 5.0), Vector2(27, 5.0), Vector2(46.5, 5.0), Vector2(65, 5.0)]:
		lamp(place.x, place.y)
	power_line(self, [spot(9.9, 4.7), spot(33.2, 4.9), spot(52.0, 4.9), spot(70.0, 4.9)])
	grow_details(1.0, length() - 2.0, HALF - 0.3)


## A gate with a small painted roof between the lane and the temple street.
func _lane_gate() -> void:
	var turn := Basis(Vector3(0.9806, 0, -0.1959), Vector3.UP, Vector3(0.1959, 0, 0.9806))
	var here := Transform3D(turn, GATE)
	var walls := CompoundWalls.new()
	for side: float in [-1.0, 1.0]:
		var shape := BoxShape3D.new()
		shape.size = Vector3(2.75, 2.2, 0.34)
		var collision := CollisionShape3D.new()
		collision.name = "TempleStumps" if side < 0 else "TempleGate"
		collision.shape = shape
		collision.transform = here * at(side * 3.125, 1.1, 0)
		walls.add_child(collision)
	add_child(walls)
	var grammar := ShapeGrammar.new()
	var stone := Materials.stone()
	for side: float in [-1.0, 1.0]:
		grammar.kit.box(stone, Vector3(0.52, 3.3, 0.62), here * at(side * 1.52, 1.65, 0), STONE, 0.05)
		grammar.kit.box(stone, Vector3(0.80, 0.24, 0.90), here * at(side * 1.52, 0.12, 0), STONE.darkened(0.1), 0.05)
		for face: float in [-1.0, 1.0]:
			grammar.copy(TempleParts.figure(4 if side < 0 else 0), here * Transform3D(Basis(Vector3.UP, 0.0 if face > 0 else PI).scaled(Vector3.ONE * 1.25), Vector3(side * 1.52, 0.9, face * 0.40)), Gopuram.SKIN[1 if side < 0 else 0])
	grammar.kit.box(stone, Vector3(3.9, 0.36, 0.80), here * at(0, 3.45, 0), STONE.darkened(0.05), 0.06)
	grammar.kit.box(Materials.fresh_plaster(), Vector3(4.3, 0.18, 1.10), here * at(0, 3.72, 0), Gopuram.EDGE[1], 0.07)
	for i in 5:
		var big := 1.15 if i == 2 else 0.85
		grammar.copy(TempleParts.shrine(i == 2), here * Transform3D(Basis().scaled(Vector3.ONE * big), Vector3((i - 2) * 0.88, 3.80, 0)), Gopuram.EDGE[(i + 2) % 4].lightened(0.1))
	grammar.commit(self).set_instance_shader_parameter("wall_top", 40.0)
	for side: float in [-1.0, 1.0]:
		block(Vector3(0.6, 3.3, 0.7), here * at(side * 1.52, 1.65, 0))


func _walls() -> void:
	wall(PackedVector3Array([Vector3(-3.4, 0, WALL), Vector3(-9.6, 0, WALL)]), 4.0, true)
	wall(PackedVector3Array([Vector3(41.0, 0, WALL), Vector3(31.0, 0, WALL), Vector3(21.0, 0, WALL), Vector3(11.4, 0, WALL)]), 4.0, true)
	wall(PackedVector3Array([Vector3(-9.8, 0, WALL), Vector3(-9.8, 0, -107.6)]), 4.0, true)
	wall(PackedVector3Array([Vector3(-9.6, 0, -107.8), Vector3(-21.5, 0, -107.8), Vector3(-33.6, 0, -107.8)]), 2.0, true)
	wall(PackedVector3Array([Vector3(-33.8, 0, -107.8), Vector3(-33.8, 0, -96.5), Vector3(-33.8, 0, -86.8)]), 2.0, true)
	# at the end of the street stands the haunted house
	wall(PackedVector3Array([Vector3(-33.8, 0, -86.8), Vector3(-36.6, 0, -86.8)]), 2.4)
	wall(PackedVector3Array([Vector3(-36.6, 0, -76.9), Vector3(-29.6, 0, -76.9)]), 2.4)
	haunted.name = "HauntedHouse"
	haunted.transform = Transform3D(Basis(Vector3.UP, PI / 2), Vector3(-36.4, 0, -81.85))
	add_child(haunted)
	# to the lane, and on to the bazaar
	wall(PackedVector3Array([Vector3(-6.6, 0, -76.9), Vector3(-0.4, 0, -76.6), Vector3(0.27, 0, -73.75)]))
	wall(PackedVector3Array([Vector3(9.12, 0, -75.5), Vector3(10.2, 0, -77.0), Vector3(17.0, 0, -77.3), Vector3(24.0, 0, -77.0), Vector3(31.0, 0, -76.2), Vector3(37.0, 0, -74.4), Vector3(39.4, 0, -71.4)]))
	wall(PackedVector3Array([Vector3(41.0, 0, WALL), Vector3(47.0, 0, -91.0), Vector3(51.5, 0, -84.0), Vector3(51.8, 0, -72.8)]), 2.0, true)


## Nandi: a resting bull of black stone on a pedestal. He always looks at the temple.
func _bull() -> void:
	var kit := MeshKit.new()
	var here := Transform3D(Basis(Vector3.UP, PI), Vector3(4.0, 0.0, -88.9))
	var stone := Materials.polished()
	var black := Color(0.20, 0.185, 0.18)
	kit.box(Materials.stone(), Vector3(1.8, 0.26, 2.9), here * at(0, 0.17, 0), STONE, 0.05)
	kit.box(Materials.stone(), Vector3(1.5, 0.42, 2.6), here * at(0, 0.48, 0), STONE.darkened(0.1), 0.04)
	kit.box(Materials.stone(), Vector3(1.75, 0.14, 2.85), here * at(0, 0.75, 0), STONE, 0.05)
	var lying := func(y: float, z: float, tilt: float) -> Transform3D: return here * Transform3D(Basis(Vector3.RIGHT, PI / 2 + tilt), Vector3(0, y, z))
	kit.lathe(stone, PackedVector2Array([Vector2(0.0, -1.02), Vector2(0.34, -0.95), Vector2(0.52, -0.62), Vector2(0.50, -0.1), Vector2(0.46, 0.35), Vector2(0.36, 0.70), Vector2(0.0, 0.86)]), lying.call(1.24, -0.05, -0.10), black, 18)
	kit.lathe(stone, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.30, 0.02), Vector2(0.25, 0.20), Vector2(0.0, 0.36)]), here * at(0, 1.60, 0.36), black, 14)  # hump
	kit.lathe(stone, PackedVector2Array([Vector2(0.0, -0.1), Vector2(0.34, 0.0), Vector2(0.27, 0.45), Vector2(0.20, 0.72), Vector2(0.0, 0.80)]), here * Transform3D(Basis(Vector3.RIGHT, 0.75), Vector3(0, 1.30, 0.55)), black, 14)  # neck
	kit.lathe(stone, PackedVector2Array([Vector2(0.0, -0.20), Vector2(0.20, -0.12), Vector2(0.21, 0.08), Vector2(0.14, 0.36), Vector2(0.13, 0.46), Vector2(0.0, 0.52)]), here * Transform3D(Basis(Vector3.RIGHT, PI / 2 + 0.35), Vector3(0, 1.98, 1.08)), black, 14)  # head
	for side: float in [-1.0, 1.0]:
		kit.tube(stone, PackedVector3Array([here * Vector3(side * 0.12, 2.10, 1.02), here * Vector3(side * 0.24, 2.24, 1.00), here * Vector3(side * 0.20, 2.40, 1.04)]), PackedFloat32Array([0.05, 0.04, 0.012]), black.lightened(0.1), 8)
		kit.tube(stone, PackedVector3Array([here * Vector3(side * 0.16, 2.02, 0.98), here * Vector3(side * 0.36, 1.98, 0.94)]), PackedFloat32Array([0.05, 0.02]), black, 7)
		kit.tube(stone, PackedVector3Array([here * Vector3(side * 0.36, 1.10, 0.55), here * Vector3(side * 0.46, 0.92, 0.95), here * Vector3(side * 0.34, 0.90, 0.40)]), PackedFloat32Array([0.13, 0.10, 0.07]), black, 9)
		kit.tube(stone, PackedVector3Array([here * Vector3(side * 0.38, 1.10, -0.60), here * Vector3(side * 0.60, 0.94, -0.10), here * Vector3(side * 0.50, 0.90, -0.70)]), PackedFloat32Array([0.20, 0.13, 0.08]), black, 9)
	kit.commit(self)
	var garland := ShapeGrammar.new()
	for i in 44:
		var a := TAU * i / 44
		garland.copy(Stall.blossom(), here * Transform3D(Basis(Vector3.UP, i), Vector3(cos(a) * 0.36, 1.62 + sin(a) * 0.30 - 0.12 * absf(cos(a)), 0.86 + 0.16 * sin(a + PI))), Stall.BRIGHT[i % 3])
	garland.commit(self, 40.0)
	block(Vector3(1.8, 2.2, 2.9), here * at(0, 1.1, 0))


## A stone pillar with a ring of oil lamps on every step, lit in the evening.
func _lamp_pillar(foot: Vector3) -> void:
	var kit := MeshKit.new()
	var here := Transform3D(Basis(), foot)
	kit.box(Materials.stone(), Vector3(1.1, 0.3, 1.1), here * at(0, 0.17, 0), STONE, 0.04)
	kit.lathe(Materials.stone(), PackedVector2Array([Vector2(0.36, 0.3), Vector2(0.36, 0.55), Vector2(0.20, 0.70), Vector2(0.17, 4.9), Vector2(0.24, 5.0), Vector2(0.10, 5.2)]), here, STONE, 10)
	var flames := ShapeGrammar.new()
	for ring in 7:
		var y := 1.15 + ring * 0.60
		var wide := 0.46 - ring * 0.025
		kit.lathe(Materials.brass(), PackedVector2Array([Vector2(0.16, y - 0.04), Vector2(wide, y), Vector2(wide + 0.02, y + 0.03), Vector2(0.16, y + 0.02)]), here, Color(0.80, 0.60, 0.28), 18)
		for i in 8:
			var a := TAU * (i + ring * 0.5) / 8
			flames.copy(_flame(), here * at(cos(a) * wide * 0.92, y + 0.035, sin(a) * wide * 0.92), Color(1.0, 0.72, 0.30))
	kit.commit(self)
	flames.copy(TempleParts.kalasam(), here * Transform3D(Basis().scaled(Vector3.ONE * 0.6), Vector3(0, 5.15, 0)))
	flames.commit(self, 60.0)
	glow(foot + Vector3(0, 2.6, 0), Color(1.0, 0.68, 0.32), 9.0, 2.6)
	block(Vector3(0.9, 3.0, 0.9), here * at(0, 1.5, 0))


static func _flame() -> ArrayMesh:
	return TempleParts._once("flame", func(kit: MeshKit) -> void:
		kit.lathe(Materials.glow(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.014, 0.018), Vector2(0.010, 0.040), Vector2(0.0, 0.075)]), Transform3D(), Color.WHITE, 6))


## The temple car: a carved wooden tower on four great wheels, pulled through the streets once a year.
func _temple_car(here: Transform3D) -> void:
	var grammar := ShapeGrammar.new()
	var kit := grammar.kit
	var wood := Materials.wood()
	var teak := Color(0.66, 0.42, 0.27)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			var axle := here * Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(x * 1.55, 0.85, z * 1.05))
			kit.lathe(wood, PackedVector2Array([Vector2(0.0, -0.17), Vector2(0.85, -0.15), Vector2(0.85, 0.15), Vector2(0.0, 0.17)]), axle, teak.darkened(0.25), 26)
			kit.lathe(Materials.iron(), PackedVector2Array([Vector2(0.86, -0.15), Vector2(0.89, -0.15), Vector2(0.89, 0.15), Vector2(0.86, 0.15)]), axle, Color(0.22, 0.20, 0.19), 26)
			kit.lathe(Materials.brass(), PackedVector2Array([Vector2(0.0, -0.26), Vector2(0.16, -0.22), Vector2(0.22, 0.0), Vector2(0.16, 0.22), Vector2(0.0, 0.26)]), axle, Color(0.80, 0.58, 0.26), 12)
	for tier in 5:  # it gets wider towards the platform
		var wide := 2.3 + tier * 0.34
		kit.box(wood, Vector3(wide, 0.34, wide), here * at(0, 1.05 + tier * 0.36, 0), teak.lightened(0.06 * (tier % 2)), 0.05)
		for i in 4:
			var turn := Basis(Vector3.UP, i * PI / 2)
			for k in 7:
				grammar.copy(TempleParts.figure((k + tier) % 5), here * Transform3D(turn.scaled(Vector3(0.32, 0.32, 0.32)), turn * Vector3((k - 3) * wide / 7.2, 0.90 + tier * 0.36, wide / 2 + 0.03)), Color(0.72, 0.44, 0.27))
	kit.box(wood, Vector3(4.2, 0.12, 4.2), here * at(0, 2.86, 0), teak, 0.03)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			kit.lathe(wood, PackedVector2Array([Vector2(0.10, 2.9), Vector2(0.13, 3.1), Vector2(0.07, 3.3), Vector2(0.07, 4.5), Vector2(0.13, 4.7)]), here * at(x * 1.45, 0, z * 1.45), Color(0.72, 0.20, 0.14), 10)
	# rings of coloured cloth with a round crown
	var cloth: Array[Color] = [Color(0.86, 0.18, 0.14), Color(0.96, 0.78, 0.22), Color(0.20, 0.52, 0.36), Color(0.94, 0.92, 0.84), Color(0.86, 0.18, 0.14)]
	for ring in 5:
		var low := 4.55 + ring * 0.52
		var r0 := 2.25 - ring * 0.32
		kit.lathe(Materials.paper(), PackedVector2Array([Vector2(r0 + 0.10, low - 0.10), Vector2(r0, low), Vector2(r0 - 0.24, low + 0.52)]), here, cloth[ring], 20)
		for i in 20:
			var a := TAU * (i + 0.5) / 20
			var side := Vector3(-sin(a), 0, cos(a)) * 0.24 * r0 / 2.0
			var rim := Vector3(cos(a) * (r0 + 0.11), low - 0.10, sin(a) * (r0 + 0.11))
			kit.quad(Materials.paper(), [here * (rim - side), here * (rim + side), here * (rim + side * 0.6 + Vector3.DOWN * 0.26), here * (rim - side * 0.6 + Vector3.DOWN * 0.26)], cloth[(ring + 1 + i % 2) % 5])
	kit.lathe(Materials.paper(), PackedVector2Array([Vector2(0.95, 7.1), Vector2(0.80, 7.5), Vector2(0.35, 7.8), Vector2(0.0, 7.9)]), here, cloth[1], 16)
	grammar.copy(TempleParts.kalasam(), here * Transform3D(Basis().scaled(Vector3.ONE * 1.1), Vector3(0, 7.8, 0)))
	grammar.commit(self, 70.0)
	block(Vector3(4.0, 3.0, 3.6), here * at(0, 1.5, 0))


func _houses() -> void:
	# along, width, depth, floors, tint, shutters, seat, parapet, pillars, tiled porch, on the roof, creeper
	for row: Array in [[6.2, 6.4, 6.6, 1, Color(0.95, 0.70, 0.32), Color(0.42, 0.20, 0.16), Color(0.24, 0.34, 0.30), 3, 0, true, 0, 2],
			[13.8, 6.8, 6.8, 2, Color(0.76, 0.66, 0.89), Color(0.24, 0.30, 0.44), Color(0.46, 0.14, 0.24), 4, 1, true, 1, 1],
			[21.4, 6.4, 6.6, 1, Color(0.40, 0.63, 0.90), Color(0.20, 0.38, 0.34), Color(0.30, 0.30, 0.28), 3, 2, true, 0, 3]]:
		var house := TownHouse.new()
		house.name = "House%d" % (get_child_count() + 1)
		house.transform = front(row[0], 1.0, 4.9)
		house.width = row[1]
		house.depth = row[2]
		house.floors = row[3]
		house.tint = row[4]
		house.shutters = row[5]
		house.seat = row[6]
		house.parapet = row[7]
		house.pillars = row[8]
		house.tiled_porch = row[9]
		house.on_roof = row[10]
		house.creeper = row[11]
		add_child(house)


func _plants() -> void:
	for row: Array in [[Vector3(-7.6, 0, -88.4), StreetTree.Kind.PINK_TRUMPET, 91, true], [Vector3(25.0, 0, -89.2), StreetTree.Kind.NEEM, 92, true], [Vector3(-32.0, 0, -88.4), StreetTree.Kind.GULMOHAR, 93, true], [Vector3(28.0, 0, -73.0), StreetTree.Kind.COPPERPOD, 94, false]]:
		var tree := StreetTree.new()
		tree.kind = row[1]
		tree.tree_seed = row[2]
		tree.seat = row[3]
		tree.position = row[0]
		add_child(tree)
	for place: Vector3 in [Vector3(-37.5, 0, -92), Vector3(-37.0, 0, -103), Vector3(-24, 0, -111), Vector3(-14, 0, -112), Vector3(18, 0, -101), Vector3(27, 0, -99), Vector3(36, 0, -100), Vector3(20.0, 0, -73.6)]:
		var palm := CoconutPalm.new()
		palm.tree_seed = int(place.x) + 60
		palm.high = random.randf_range(8.5, 12.0)
		palm.position = place
		add_child(palm)
	var hedge := Greenery.Hedge.new()
	for i in 30:
		var along := 32.0 + i * 1.35
		var side := spot(along, 5.1 if along < 60 else 5.4).origin
		if absf(spot(along, 0).origin.x - GATE.x) > 4.6 and along < length() - 3.0 and garden_gates().all(func(gate: Vector3) -> bool: return gate.distance_to(side) > 1.5):
			Greenery.bush(hedge, spot(along, 5.1 if along < 60 else 5.4, random.randf() * TAU), random.randf_range(0.4, 1.0), random.randi() % 4, random)
	hedge.commit(self, 60.0)
