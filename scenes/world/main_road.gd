@tool
class_name MainRoad
extends Street
## The edge of the town: an asphalt road with orange lamps, the bakery, the sweet shop and the bus stop. Behind it only rice
## fields, coconut palms and the sky. A narrow alley leads back to Home Lane.

const HALF := 4.6
## The alley, from the festival street to here.
const ALLEY: Array[Vector3] = [Vector3(3.2, 0, 3.0), Vector3(11, 0, 3.6), Vector3(20, 0, 2.9), Vector3(28, 0, 3.6), Vector3(33.6, 0, 5.4)]
const FIELDS: Array[Rect2] = [Rect2(40.5, 9, 46, 46), Rect2(40.5, 55, 46, 23)]

var bakery: Shop
var sweets: Shop
var police: Shop
var _rice: Array[MultiMeshInstance3D] = []
var shelter := Vector3(61.0, 0, 7.0)


func _ready() -> void:
	random.seed = 67
	lay(PackedVector3Array([Vector3(34, 0, 44), Vector3(33, 0, 30), Vector3(34.6, 0, 17), Vector3(40.5, 0, 6.6), Vector3(49.5, 0, 1.4), Vector3(61, 0, 0.6), Vector3(76, 0, 3)]), HALF, Vector2(1, 1), true)
	bakery = Shop.make(Shop.Kind.CAKES, "திவ்யா கேக்ஸ்", "DHIVYA CAKES", 6.4, 2, Color(0.95, 0.80, 0.76), Color(0.60, 0.20, 0.32))
	bakery.transform = Transform3D(Basis(Vector3.UP, -0.62), Vector3(39.6, 0, -0.6))
	sweets = Shop.make(Shop.Kind.SWEETS, "மும்பை ஸ்வீட்ஸ்", "MUMBAI SWEETS", 7.0, 2, Color(0.95, 0.84, 0.56), Color(0.80, 0.34, 0.10))
	sweets.transform = Transform3D(Basis(Vector3.UP, 0.04), Vector3(58.8, 0, -5.4))
	for shop: Shop in [bakery, sweets]:
		shop.name = shop.english.to_pascal_case()
		add_child(shop)
	police = Shop.make(Shop.Kind.POLICE, "காவல் நிலையம்", "POLICE STATION", 5.4, 1, Color(0.80, 0.52, 0.42), Color(0.16, 0.22, 0.44))
	police.name = "PoliceStation"
	police.transform = Transform3D(Basis(Vector3.UP, -0.12), Vector3(66.4, 0, -4.9))
	add_child(police)
	_walls()
	_alley()
	_shelter()
	_things()
	_fields()
	for place: Array in [[8.0, -5.0], [27.0, 5.2], [43.0, -5.6], [58.0, 5.3], [72.0, -5.3]]:
		_tall_lamp(front(place[0], place[1], absf(place[1])))
	grow_details(1.0, length() - 1.0, HALF - 0.1)


func _walls() -> void:
	# the town side: garden walls up to the alley, then up to the bakery
	wall(PackedVector3Array([Vector3(28.6, 0, 45.4), Vector3(28.4, 0, 36), Vector3(27.9, 0, 28), Vector3(28.6, 0, 19), Vector3(31.0, 0, 11.6), Vector3(32.4, 0, 7.4)]), 1.8)
	wall(PackedVector3Array([Vector3(34.6, 0, 3.6), Vector3(35.6, 0, 0.4), Vector3(37.0, 0, -2.5)]), 1.8)
	wall(PackedVector3Array([Vector3(42.3, 0, 1.0), Vector3(44.0, 0, -4.0)]), 2.0)
	wall(PackedVector3Array([Vector3(54.8, 0, -4.4), Vector3(55.3, 0, -5.4)]), 2.0)
	wall(PackedVector3Array([Vector3(62.3, 0, -5.6), Vector3(63.7, 0, -5.4)]), 2.0)
	wall(PackedVector3Array([Vector3(69.1, 0, -4.6), Vector3(77.6, 0, -2.6)]), 1.8)
	# both ends: the road goes on, but not for anybody in the evening
	for end: Array in [[2.2, 1.0], [length() - 2.2, -1.0]]:
		_barrier(spot(end[0], 0))
	# the field side: a low white kerb wall, and nobody walks into the rice
	var side: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
	var bus_bay := Vector2(shelter.x - 7.5, shelter.x + 4.5)
	for i in 34:
		var at := spot(1.0 + i * (length() - 2.0) / 33.0, HALF + 1.1).origin
		if at.x > bus_bay.x and at.x < bus_bay.y:
			continue
		side[0 if at.x < shelter.x else 1].append(at)
	side[0].append(Vector3(bus_bay.x, 0, 8.6))
	side[0].append(Vector3(bus_bay.y, 0, 8.6))
	for line in side:
		wall(line, 0.62)
		for i in line.size() - 1:  # too high to jump over, but the view stays free
			var way := line[i + 1] - line[i]
			block(Vector3(0.2, 4.0, way.length() + 0.2), Transform3D(Basis(Vector3.UP.cross(way.normalized()), Vector3.UP, way.normalized()), line[i] + way / 2 + Vector3.UP * 2.0), 4)
	block(Vector3(0.2, 4.0, 5.0), Transform3D(Basis(), Vector3(bus_bay.y, 2.0, 7.2)), 4)


## Red and white posts with a board: the road is being repaired.
func _barrier(here: Transform3D) -> void:
	var kit := MeshKit.new()
	for i in 5:
		var x := (i - 2) * 2.1
		kit.lathe(Materials.fresh_plaster(), PackedVector2Array([Vector2(0.30, 0.0), Vector2(0.27, 0.5), Vector2(0.27, 0.86), Vector2(0.0, 0.88)]), here * at(x, 0, 0), Color(0.92, 0.90, 0.84), 14)
		kit.lathe(Materials.fresh_plaster(), PackedVector2Array([Vector2(0.285, 0.34), Vector2(0.28, 0.60)]), here * at(x, 0, 0), Color(0.76, 0.14, 0.12), 14)
	for i in 14:
		kit.box(Materials.wood(), Vector3(0.62, 0.20, 0.05), here * at((i - 6.5) * 0.62, 1.02, 0), Color(0.94, 0.92, 0.86) if i % 2 else Color(0.78, 0.16, 0.12), 0.0)
	kit.commit(self)
	block(Vector3(12.5, 4.0, 0.5), here * at(0, 2.0, 0), 4)


## A narrow way between garden walls, with doors, pots and washing.
func _alley() -> void:
	var line := Curve3D.new()
	for i in ALLEY.size():
		var way := (ALLEY[mini(i + 1, ALLEY.size() - 1)] - ALLEY[maxi(i - 1, 0)]) / 6.0
		line.add_point(ALLEY[i], -way, way)
	var path := Path3D.new()
	path.name = "Alley"
	path.curve = line
	add_child(path)
	var road := Road.new()
	road.route = path
	road.half_width = 1.9
	road.beyond = Vector2(0.4, 0.6)
	road.position.y = 0.010
	add_child(road)
	var long := line.get_baked_length()
	var place := func(along: float, aside: float) -> Vector3:
		var way := (line.sample_baked(along + 0.2) - line.sample_baked(along - 0.2)).normalized()
		return line.sample_baked(along) + way.cross(Vector3.UP) * aside
	for side: float in [-1.0, 1.0]:
		var points := PackedVector3Array()
		for i in 12:
			points.append(place.call(lerpf(0.9 if side < 0 else 2.6, long - (0.6 if side < 0 else 0.2), i / 11.0), side * 1.95))
		if side < 0:
			points[11] = Vector3(34.6, 0, 3.6)
		else:
			points[11] = Vector3(32.4, 0, 7.4)
		wall(points, 2.1)
	var kit := MeshKit.new()
	for i in 4:  # back doors
		var along := 5.5 + i * 7.2
		var side := -1.0 if i % 2 else 1.0
		var foot: Vector3 = place.call(along, side * 1.83)
		var out: Vector3 = ((place.call(along, 0.0) as Vector3) - foot).normalized()
		var here := Transform3D(Basis(Vector3.UP.cross(out), Vector3.UP, out), foot)
		var color: Color = [Color(0.18, 0.40, 0.44), Color(0.52, 0.24, 0.16), Color(0.24, 0.42, 0.26), Color(0.40, 0.30, 0.52)][i]
		kit.box(Materials.wood(), Vector3(0.96, 1.86, 0.07), here * at(0, 0.95, 0.02), color, 0.015)
		for k in 6:
			kit.box(Materials.wood(), Vector3(0.14, 1.70, 0.03), here * at(-0.375 + k * 0.15, 0.95, 0.06), color.lightened(0.08 * (k % 2)), 0.006)
		kit.box(Materials.stone(), Vector3(1.2, 0.12, 0.40), here * at(0, 0.04, 0.12), Color(0.8, 0.76, 0.7), 0.02)
		for p in 3:
			kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.10, 0.0), Vector2(0.15, 0.22), Vector2(0.17, 0.22), Vector2(0.15, 0.26), Vector2(0.0, 0.20)]), here * at(0.85 + p * 0.36, 0.02, 0.16), Color(0.62, 0.32, 0.20), 12)
	for i in 2:  # washing over the way
		var along := 9.5 + i * 12.0
		var from: Vector3 = (place.call(along, -1.9) as Vector3) + Vector3.UP * 2.9
		var to: Vector3 = (place.call(along + 1.0, 1.9) as Vector3) + Vector3.UP * 2.9
		kit.tube(Materials.clay(), PackedVector3Array([from, from.lerp(to, 0.5) + Vector3.DOWN * 0.12, to]), PackedFloat32Array([0.007]), Color(0.8, 0.76, 0.66), 4)
		for k in 4:
			var a := from.lerp(to, 0.10 + k * 0.21) + Vector3.DOWN * 0.10
			var b := from.lerp(to, 0.27 + k * 0.21) + Vector3.DOWN * 0.10
			kit.quad(Materials.cloth(), [a + Vector3.DOWN * (0.6 + 0.12 * (k % 2)), b + Vector3.DOWN * (0.6 + 0.12 * (k % 2)), b, a], Shop.BRIGHT[(k + i * 3) % 8])
	kit.commit(self)
	var hedge := Greenery.Hedge.new()
	for i in 12:
		var foot: Vector3 = place.call(3.4 + i * 2.35, 1.62 if i % 2 else -1.62)
		Greenery.bush(hedge, Transform3D(Basis(Vector3.UP, i * 2.0), foot), random.randf_range(0.25, 0.5), i % 4, random)
	hedge.commit(self, 40.0)
	glow(ALLEY[2] + Vector3.UP * 2.6, Color(1.0, 0.76, 0.44), 7.0, 1.8)


## The bus stop: a tin roof on pillars, a bench, the times of the buses; and the bus to Kumbakonam.
func _shelter() -> void:
	var kit := MeshKit.new()
	var here := Transform3D(Basis(Vector3.UP, PI), shelter)
	pave(Rect2(53.6, 5.9, 11.8, 2.6), Color(0.62, 0.66, 0.68))
	for x: float in [-2.2, 2.2]:
		for z: float in [-0.75, 0.75]:
			kit.tube(Materials.iron(), PackedVector3Array([here * Vector3(x, 0, z), here * Vector3(x, 2.5 + z * 0.2, z)]), PackedFloat32Array([0.045]), Color(0.20, 0.42, 0.52), 9)
	kit.box(Materials.plaster(), Vector3(4.7, 1.1, 0.12), here * at(0, 0.55, -0.85), Color(0.92, 0.82, 0.56), 0.03)
	for i in 44:
		kit.box(Materials.iron(), Vector3(0.13, 0.014, 2.3), here * Transform3D(Basis(Vector3.RIGHT, -0.19) * Basis(Vector3.BACK, 0.5 if i % 2 else -0.5), Vector3(-2.5 + i * 0.116, 2.60, 0)), Color(0.50, 0.58, 0.60), 0.0)
	kit.box(Materials.stone(), Vector3(4.0, 0.08, 0.46), here * at(0, 0.46, -0.52), Color(0.9, 0.86, 0.8), 0.02)
	for x: float in [-1.7, 0.0, 1.7]:
		kit.box(Materials.stone(), Vector3(0.24, 0.46, 0.40), here * at(x, 0.23, -0.52), Color(0.8, 0.76, 0.7), 0.02)
	kit.box(Materials.polished(), Vector3(3.6, 0.46, 0.05), here * at(0, 2.78, 1.06), Color(0.12, 0.32, 0.56), 0.012)
	kit.box(Materials.lamp(), Vector3(1.2, 0.04, 0.05), here * at(0, 2.38, 0), Color(0.92, 0.97, 1.0), 0.01)
	kit.commit(self)
	var stop := MaligaiKadai.painted("பேருந்து நிறுத்தம்  BUS STOP", here * Vector3(0, 2.78, 1.095), 0.21, Color(0.98, 0.96, 0.88), Paper.tamil())
	stop.rotation.y = PI
	add_child(stop)
	block(Vector3(4.6, 1.1, 0.62), here * at(0, 0.55, -0.7), 4)
	for x: float in [-2.2, 2.2]:
		block(Vector3(0.12, 2.4, 0.12), here * at(x, 1.2, 0.75), 4)
	glow(shelter + Vector3(0, 2.2, -0.4), Color(0.90, 0.95, 1.0), 6.0, 1.8)
	var turn := Transform3D(Basis(Vector3.UP, PI / 2 + 0.02), Vector3(64.6, 0.03, 3.2))
	var bus := Vehicles.park(self, Vehicles.bus(), Vector3(2.5, 3.0, 8.7), turn, 90.0)
	bus.name = "Bus"
	for sign: Array in [["கும்பகோணம்  KUMBAKONAM", Vector3(0, 2.42, 4.345), 0.0, 0.17], ["காவேரி", Vector3(1.23, 0.98, 0.0), PI / 2, 0.42], ["காவேரி", Vector3(-1.23, 0.98, 0.0), -PI / 2, 0.42]]:
		var label := MaligaiKadai.painted(sign[0], sign[1], sign[3], Color(0.12, 0.10, 0.16) if sign[2] == 0.0 else Color(0.98, 0.86, 0.50), Paper.tamil())
		label.rotation.y = sign[2]
		label.visibility_range_end = 60.0
		bus.add_child(label)


func _things() -> void:
	for row: Array in [[Vector3(36.2, 0, 3.5), 0.9], [Vector3(37.0, 0, 2.8), 0.8], [Vector3(55.8, 0, -3.6), 0.2], [Vector3(63.4, 0, -4.0), -0.3], [Vector3(64.1, 0, -4.0), -0.2]]:
		Vehicles.park(self, Vehicles.bicycle(), Vector3(0.4, 1.0, 1.7), Transform3D(Basis(Vector3.UP, row[1]) * Basis(Vector3.BACK, 0.12), row[0]), 45.0)
	Vehicles.park(self, Vehicles.scooter(Color(0.30, 0.44, 0.62)), Vector3(0.6, 1.1, 1.8), Transform3D(Basis(Vector3.UP, 0.3), Vector3(62.6, 0, -4.1)))
	Vehicles.park(self, Vehicles.auto(), Vector3(1.4, 1.75, 2.7), Transform3D(Basis(Vector3.UP, 1.75), Vector3(72.4, 0, -2.2)))
	Vehicles.park(self, Vehicles.auto(), Vector3(1.4, 1.75, 2.7), Transform3D(Basis(Vector3.UP, 0.1), Vector3(29.9, 0, 25.0)))
	# a milestone, yellow and white, as along every road of the state
	var kit := MeshKit.new()
	var stone := spot(20.0, HALF + 0.7)
	stone.basis = Basis(Vector3.UP, 0.9)
	kit.box(Materials.fresh_plaster(), Vector3(0.44, 0.50, 0.16), stone * at(0, 0.25, 0), Color(0.94, 0.92, 0.86), 0.03)
	kit.lathe(Materials.fresh_plaster(), PackedVector2Array([Vector2(0.22, -0.08), Vector2(0.22, 0.08), Vector2(0.0, 0.08)]), stone * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0.50, 0)), Color(0.95, 0.74, 0.14), 20)
	kit.commit(self)
	for face: float in [0.0, PI]:
		var label := MaligaiKadai.painted("தஞ்சாவூர்\n0 km", stone * (Basis(Vector3.UP, face) * Vector3(0, 0.30, 0.09)), 0.10, Color(0.08, 0.08, 0.10), Paper.tamil())
		label.basis = stone.basis * Basis(Vector3.UP, face)
		add_child(label)
	for row: Array in [[Vector3(33.4, 0, 0.6), StreetTree.Kind.GULMOHAR, 201], [Vector3(72.4, 0, -5.6), StreetTree.Kind.NEEM, 202], [Vector3(26.4, 0, 33.0), StreetTree.Kind.COPPERPOD, 203]]:
		var tree := StreetTree.new()
		tree.kind = row[1]
		tree.tree_seed = row[2]
		tree.position = row[0]
		add_child(tree)


## A high concrete pole with an arm and the orange light of a sodium lamp.
func _tall_lamp(here: Transform3D) -> void:
	var kit := MeshKit.new()
	kit.tube(Materials.clay(), PackedVector3Array([here * Vector3(0, 0, 0), here * Vector3(0, 6.4, 0), here * Vector3(0, 7.0, 0.35), here * Vector3(0, 7.2, 1.5)]), PackedFloat32Array([0.13, 0.08, 0.05, 0.035]), Color(0.66, 0.64, 0.60), 9)
	kit.box(Materials.iron(), Vector3(0.24, 0.10, 0.60), here * at(0, 7.18, 1.72), Color(0.40, 0.42, 0.42), 0.03)
	kit.box(Materials.lamp(), Vector3(0.18, 0.05, 0.46), here * at(0, 7.12, 1.74), Color(1.0, 0.58, 0.18), 0.01)
	kit.commit(self)
	block(Vector3(0.3, 3.0, 0.3), here * at(0, 1.5, 0), 4)
	if Engine.is_editor_hint():
		return
	var light := SpotLight3D.new()
	light.transform = here * Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3(0, 7.0, 1.8))
	light.light_color = Color(1.0, 0.56, 0.20)
	light.spot_range = 13.0
	light.spot_angle = 58.0
	light.spot_attenuation = 0.7
	light.light_volumetric_fog_energy = 1.6
	light.set_script(preload("res://scenes/world/evening_spot.gd"))
	light.set("power", 9.0)
	add_child(light)


## The star has burnt the rice around this place.
func burn(at_place: Vector3, radius: float) -> void:
	for part: MultiMeshInstance3D in _rice:
		if part.position.distance_to(at_place) > radius + 11.0:
			continue
		for n in part.multimesh.instance_count:
			var here := part.multimesh.get_instance_transform(n)
			var far := (part.position + here.origin).distance_to(at_place)
			if far < radius and here.basis.x.length() > 0.01:
				part.multimesh.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), here.origin))
			elif far < radius * 1.5:
				part.multimesh.set_instance_color(n, Color(0.20, 0.14, 0.08))


## Rice, nearly ripe, in squares with small earth dams between them.
func _fields() -> void:
	var kit := MeshKit.new()
	var tuft := TempleParts._once("rice", func(k: MeshKit) -> void:
		for i in 9:
			var a := i * 2.4
			var out := Vector3(cos(a), 0, sin(a))
			var side := out.cross(Vector3.UP) * 0.020
			var foot := out * 0.05
			var middle := foot + out * 0.10 + Vector3.UP * (0.42 + 0.02 * (i % 4))
			var tip := middle + out * 0.20 + Vector3.UP * (0.16 - 0.10 * (i % 3))
			k.quad(Greenery.leaf_material(), [foot - side, foot + side, middle + side * 0.8, middle - side * 0.8], Color(0.72, 0.78, 0.50))
			k.quad(Greenery.leaf_material(), [middle - side * 0.8, middle + side * 0.8, tip, tip], Color(1.0, 0.94, 0.62) if i % 2 else Color(0.86, 0.90, 0.56)))
	const SQUARE := 11.5
	for area in FIELDS:
		for i in int(area.size.x / SQUARE):
			for j in int(area.size.y / SQUARE):
				var corner := area.position + Vector2(i, j) * SQUARE
				var middle := corner + Vector2.ONE * SQUARE / 2
				if route.curve.get_closest_point(Vector3(middle.x, 0, middle.y)).distance_to(Vector3(middle.x, 0, middle.y)) < 10.6:
					continue
				kit.box(Materials.clay(), Vector3(SQUARE, 0.26, 0.5), at(middle.x, 0.06, corner.y), Color(0.42, 0.40, 0.22), 0.10, 0.9, 0.05)
				kit.box(Materials.clay(), Vector3(0.5, 0.26, SQUARE), at(corner.x, 0.06, middle.y), Color(0.42, 0.40, 0.22), 0.10, 0.9, 0.05)
				var green := Color(0.62, 0.66, 0.22).lerp(Color(0.86, 0.70, 0.28), random.randf())
				var many := MultiMesh.new()
				many.transform_format = MultiMesh.TRANSFORM_3D
				many.use_colors = true
				many.mesh = tuft
				const ROW := 30
				many.instance_count = ROW * ROW
				for n in ROW * ROW:
					var at_place := corner + Vector2(n % ROW + 0.5 + random.randf_range(-0.25, 0.25), n / ROW + 0.5 + random.randf_range(-0.25, 0.25)) * (SQUARE - 0.8) / ROW + Vector2.ONE * 0.4
					var size := random.randf_range(1.15, 1.6)
					many.set_instance_transform(n, Transform3D(Basis(Vector3.UP, random.randf() * TAU).scaled(Vector3(size, size * random.randf_range(0.9, 1.15), size)), Vector3(at_place.x, 0, at_place.y) - Vector3(middle.x, 0, middle.y)))
					many.set_instance_color(n, green.darkened(random.randf() * 0.2))
				var part := MultiMeshInstance3D.new()
				part.multimesh = many
				part.position = Vector3(middle.x, 0, middle.y)
				part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				part.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
				part.visibility_range_end = 62.0
				add_child(part)
				_rice.append(part)
	kit.commit(self)
	for place: Vector3 in [Vector3(55, 0, 21), Vector3(57, 0, 32), Vector3(72, 0, 15), Vector3(44.5, 0, 31), Vector3(66, 0, 46), Vector3(50, 0, 46), Vector3(80, 0, 26)]:
		var palm := CoconutPalm.new()
		palm.tree_seed = int(place.x + place.z)
		palm.high = random.randf_range(9.0, 12.5)
		palm.position = place
		add_child(palm)
