class_name FestivalDecor
extends Node3D
## Puts up what belongs to a festival, in both streets: lamps, powder flowers and fireworks for Deepavali, lights, lanterns
## and the kanji pot at the mosque for Ramadan, and stars, a crib and a tree at the church for Christmas.
## A festival is built when it is first chosen, and hidden when another one comes.

const FLAME := Color(1.0, 0.72, 0.30)
const WARM := Color(1.0, 0.80, 0.48)
const MARIGOLD: Array[Color] = [Color(0.96, 0.58, 0.10), Color(0.98, 0.76, 0.16), Color(0.90, 0.42, 0.08)]

@export var home_lane: Node3D
@export var street: FestivalStreet

var _built: Dictionary = {}
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	Festivals.changed.connect(show_festival)
	show_festival(Festivals.current)


func show_festival(festival: Festivals.Festival) -> void:
	for other: Festivals.Festival in _built:
		(_built[other] as Node3D).visible = other == festival
		(_built[other] as Node3D).process_mode = PROCESS_MODE_INHERIT if other == festival else PROCESS_MODE_DISABLED
	if festival == Festivals.Festival.EVERYDAY or _built.has(festival):
		return
	var place := Node3D.new()
	place.name = Festivals.Festival.find_key(festival).capitalize()
	add_child(place)
	_built[festival] = place
	_random.seed = 2002 + festival
	match festival:
		Festivals.Festival.DEEPAVALI:
			_deepavali(place)
		Festivals.Festival.RAMADAN:
			_ramadan(place)
		Festivals.Festival.CHRISTMAS:
			_christmas(place)


func _houses() -> Array[Node]:
	var all := street.houses()
	for i in range(1, 21):
		all.append(home_lane.get_node("Houses/House%d" % i))
	return all


# --- Deepavali ---

func _deepavali(place: Node3D) -> void:
	var lamps: Array[Transform3D] = []
	var blossoms: Array[Transform3D] = []
	var paints: Array[Color] = []
	var number := 0
	for house: TownHouse in _houses():
		var at := house.global_transform
		for side: float in [-1.0, 1.0]:  # oil lamps on the edge of the porch, and beside the door on the ground
			var from := House.DOOR_WIDTH / 2 + 0.28
			var count := roundi((house.width / 2 - from) / 0.36)
			for i in count:
				lamps.append(at * Transform3D(Basis(Vector3.UP, _random.randf() * TAU), Vector3(side * (from + i * 0.36), House.THINNAI_HEIGHT + 0.002, House.THINNAI_DEPTH - 0.07)))
			lamps.append(at * _at(side * 0.50, 0.03, 1.20))
		_garland(blossoms, paints, at, house.width)
		var powder := MeshInstance3D.new()
		var plane := PlaneMesh.new()
		plane.size = Vector2(1.25, 1.25)
		var material: ShaderMaterial = Materials.shader("rangoli")
		plane.material = material
		powder.mesh = plane
		powder.transform = at * _at(0, 0.052, House.THINNAI_DEPTH + 0.55)
		powder.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		powder.set_instance_shader_parameter("own", float(number % 7))
		powder.visibility_range_end = 45.0
		place.add_child(powder)
		_light(place, at * Vector3(0, 0.85, 1.0), FLAME, 4.2, 1.5)
		number += 1
	_copies(place, _lamp_mesh(), lamps)
	_copies(place, _flame_mesh(), lamps, [], 60.0, false)
	_copies(place, _blossom_mesh(), blossoms, paints)
	_strings_on_houses(place, [Color(1.0, 0.25, 0.18), Color(0.25, 0.9, 0.35), Color(1.0, 0.75, 0.2), Color(0.3, 0.5, 1.0)], 3)
	var fire := Fireworks.new()
	fire.street = street
	fire.lane = home_lane.get_node("Route")
	place.add_child(fire)


## Marigolds between the pillars of the porch.
func _garland(blossoms: Array[Transform3D], paints: Array[Color], at: Transform3D, width: float) -> void:
	var stops: Array[float] = [-width / 2 + 0.2, -House.DOOR_WIDTH / 2 - 0.25, House.DOOR_WIDTH / 2 + 0.25, width / 2 - 0.2]
	for i in 3:
		var from := Vector3(stops[i], 2.28, House.THINNAI_DEPTH - 0.02)
		var to := Vector3(stops[i + 1], 2.28, House.THINNAI_DEPTH - 0.02)
		var count := roundi(from.distance_to(to) / 0.052)
		var color := MARIGOLD[i % 2]
		for k in count + 1:
			var t := float(k) / count
			blossoms.append(at * Transform3D(Basis(Vector3.UP, _random.randf() * TAU) * _random.randf_range(0.85, 1.15), from.lerp(to, t) + Vector3.DOWN * 0.30 * 4.0 * t * (1.0 - t)))
			paints.append(color.lerp(MARIGOLD[2], _random.randf() * 0.5))
	for x in stops:
		for k in 9:
			blossoms.append(at * Transform3D(Basis(Vector3.UP, _random.randf() * TAU), Vector3(x, 2.26 - k * 0.055, House.THINNAI_DEPTH)))
			paints.append(MARIGOLD[1 if k % 3 else 2])


# --- Ramadan ---

func _ramadan(place: Node3D) -> void:
	var mosque := street.mosque.global_transform
	for line in street.mosque.light_lines:
		_bulbs(place, _moved(line, mosque), 0.22, [Color(0.25, 0.95, 0.42), Color(1.0, 0.70, 0.30)], 0.0)
	# over the street: small flags and lanterns
	for i in 7:
		var along := 6.0 + i * 9.0
		_flags(place, along, [Color(0.16, 0.46, 0.30), Color(0.93, 0.92, 0.86), Color(0.84, 0.66, 0.24)])
		var spot := street.spot(along + 4.0, 0)
		_lanterns(place, spot, 4.9)
	# a bright crescent and star on the gate
	var gate := street.get_node("Gate") as Node3D
	var kit := MeshKit.new()
	var sign_at := gate.global_transform * Transform3D(Basis().scaled(Vector3.ONE * 1.5), Vector3(0, 5.35, 0.1))
	Mosque.crescent(kit, Materials.light("green sign", 1.8, 0.25), sign_at, Color(0.45, 1.0, 0.60))
	_star(kit, Materials.light("green sign", 1.8, 0.25), sign_at * _at(0.20, 0.14, 0), 0.16, 0.05, Color(1.0, 0.92, 0.60), Color(1.0, 0.92, 0.60))
	var arch := PackedVector3Array()
	for point in MeshKit.arch_line(2.75, 2.1, 1.6, 0.55, 14):
		arch.append(gate.global_transform * Vector3(point.x, point.y, 0.42))
	_bulbs(place, arch, 0.16, [Color(0.25, 0.95, 0.42), Color(1.0, 0.70, 0.30)], 0.4)
	_kanji(kit, place)
	_mats(kit)
	kit.commit(place)
	_light(place, mosque * Vector3(0, 3.4, 2.5), Color(0.80, 1.0, 0.76), 11.0, 2.6)
	_light(place, mosque * Vector3(-5.0, 3.0, -1.2), WARM, 7.0, 1.8)
	_light(place, mosque * Vector3(5.0, 3.0, -1.2), WARM, 7.0, 1.8)
	_light(place, mosque * Vector3(0, 3.0, -1.2), WARM, 7.0, 1.8)
	_light(place, gate.global_transform * Vector3(0, 4.6, 1.4), Color(0.6, 1.0, 0.7), 7.0, 1.8)


## The rice porridge that the mosque gives to everybody at sunset, of any faith.
func _kanji(kit: MeshKit, place: Node3D) -> void:
	var at := Transform3D(Basis(), Vector3(-5.4, 0.05, 49.6))
	for i in 3:
		var a := TAU * i / 3
		kit.box(Materials.clay(), Vector3(0.24, 0.26, 0.16), at * Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * 0.34, 0.13, sin(a) * 0.34)), Color(0.55, 0.28, 0.20), 0.02)
		kit.tube(Materials.bark(), PackedVector3Array([at * Vector3(cos(a + 1.0) * 0.75, 0.06, sin(a + 1.0) * 0.75), at * Vector3(cos(a + 1.0) * 0.10, 0.12, sin(a + 1.0) * 0.10)]), PackedFloat32Array([0.045]), Color(0.42, 0.32, 0.25), 7)
	kit.lathe(Materials.brass(), PackedVector2Array([Vector2(0.20, 0.27), Vector2(0.44, 0.34), Vector2(0.54, 0.52), Vector2(0.52, 0.74), Vector2(0.44, 0.84), Vector2(0.58, 0.90), Vector2(0.57, 0.92), Vector2(0.42, 0.86), Vector2(0.48, 0.74)]), at, Color(0.72, 0.60, 0.44), 28)
	kit.lathe(Materials.polished(), PackedVector2Array([Vector2(0.49, 0.75), Vector2(0.0, 0.76)]), at, Color(0.86, 0.72, 0.42), 24)
	kit.tube(Materials.iron(), PackedVector3Array([at * Vector3(0.1, 0.70, 0.0), at * Vector3(0.62, 1.32, 0.1)]), PackedFloat32Array([0.014]), Color(0.7, 0.68, 0.62), 6)
	kit.lathe(Materials.glow(), PackedVector2Array([Vector2(0.18, 0.03), Vector2(0.14, 0.12), Vector2(0.05, 0.22), Vector2(0.0, 0.27)]), at, Color(1.0, 0.45, 0.12), 9)
	# a table with cups
	var table := at.translated_local(Vector3(-1.9, 0, 0.2))
	kit.box(Materials.wood(), Vector3(1.7, 0.05, 0.75), table * _at(0, 0.72, 0), Color(0.50, 0.35, 0.23), 0.012)
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		kit.box(Materials.wood(), Vector3(0.06, 0.70, 0.06), table * _at(corner.x * 0.78, 0.35, corner.y * 0.32), Color(0.42, 0.28, 0.18), 0.01)
	for i in 24:
		kit.lathe(Materials.plastic(), PackedVector2Array([Vector2(0.0, 0), Vector2(0.035, 0.0), Vector2(0.050, 0.075), Vector2(0.044, 0.075), Vector2(0.03, 0.05), Vector2(0, 0.05)]), table * _at(-0.70 + (i % 8) * 0.13, 0.745, -0.18 + (i / 8) * 0.16), Color(0.93, 0.91, 0.86), 10)
	kit.lathe(Materials.brass(), PackedVector2Array([Vector2(0.0, 0), Vector2(0.20, 0.01), Vector2(0.23, 0.05), Vector2(0.21, 0.03), Vector2(0, 0.02)]), table * _at(0.52, 0.745, 0), Color(0.80, 0.70, 0.50), 20)
	for i in 34:  # dates
		var a := i * 2.4
		var far := 0.031 * sqrt(float(i))
		kit.box(Materials.polished(), Vector3(0.022, 0.018, 0.045), table * Transform3D(Basis(Vector3.UP, a), Vector3(0.52 + cos(a) * far, 0.79 + 0.05 * (1 - far / 0.18), sin(a) * far)), Color(0.32, 0.14, 0.07), 0.008)
	_steam(place, at * Vector3(0, 1.0, 0))
	_light(place, at * Vector3(0, 0.5, 0.7), Color(1.0, 0.5, 0.18), 3.5, 1.4)
	var body := StaticBody3D.new()
	body.collision_layer = 4
	body.collision_mask = 0
	for box: Array in [[Vector3(1.1, 0.9, 1.1), at * Vector3(0, 0.45, 0)], [Vector3(1.7, 0.78, 0.75), table * Vector3(0, 0.39, 0)]]:
		var shape := BoxShape3D.new()
		shape.size = box[0]
		var collision := CollisionShape3D.new()
		collision.shape = shape
		collision.position = box[1]
		body.add_child(collision)
	place.add_child(body)


## Long mats in the veranda and beside the pool, with plates, ready for the evening meal.
func _mats(kit: MeshKit) -> void:
	for row in 2:
		var start := Vector3(-18.9 + row * 0.9, 0.10, 40.2)
		var color := [Color(0.55, 0.20, 0.18), Color(0.20, 0.38, 0.30)][row] as Color
		for i in 11:
			var at := start + Vector3(0, 0, i * 0.92)
			kit.box(Materials.clay(), Vector3(0.62, 0.012, 0.90), Transform3D(Basis(), at), color if i % 2 else color.lightened(0.12), 0.004)
			for edge: float in [-1.0, 1.0]:
				kit.box(Materials.clay(), Vector3(0.05, 0.014, 0.90), Transform3D(Basis(), at + Vector3(edge * 0.24, 0.001, 0)), Color(0.86, 0.74, 0.44), 0.004)
			if row == 0:
				kit.lathe(Materials.iron(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.10, 0.0), Vector2(0.125, 0.025), Vector2(0.115, 0.02), Vector2(0.0, 0.008)]), Transform3D(Basis(), at + Vector3(0.45, 0.0, 0)), Color(0.78, 0.76, 0.72), 16)
				for k in 5:
					kit.lathe(Materials.polished(), PackedVector2Array([Vector2(0, -0.013), Vector2(0.013, 0), Vector2(0, 0.013)]), Transform3D(Basis(), at + Vector3(0.45 + cos(k * 1.3) * 0.045, 0.02, sin(k * 1.3) * 0.045)), Color(0.34, 0.15, 0.08), 6)


## Three glass lanterns on a wire across the street.
func _lanterns(place: Node3D, at: Transform3D, high: float) -> void:
	var kit := MeshKit.new()
	var from := at * Vector3(-FestivalStreet.WALL, high, 0)
	var to := at * Vector3(FestivalStreet.WALL, high, 0)
	var line := PackedVector3Array()
	for i in 17:
		var t := i / 16.0
		line.append(from.lerp(to, t) + Vector3.DOWN * 0.7 * 4.0 * t * (1.0 - t))
	kit.tube(Materials.iron(), line, PackedFloat32Array([0.007]), Color(0.12, 0.11, 0.10), 4)
	var colors: Array[Color] = [Color(0.30, 0.95, 0.55), Color(1.0, 0.74, 0.32), Color(0.35, 0.62, 1.0)]
	for i in 3:
		var hang := Transform3D(Basis(Vector3.UP, 0.4), line[4 + i * 4] + Vector3.DOWN * 0.62)
		kit.tube(Materials.iron(), PackedVector3Array([hang * Vector3(0, 0.62, 0), hang * Vector3(0, 0.38, 0)]), PackedFloat32Array([0.006]), Color(0.3, 0.26, 0.2), 4)
		kit.lathe(Materials.brass(), PackedVector2Array([Vector2(0.02, 0.40), Vector2(0.04, 0.34), Vector2(0.13, 0.26), Vector2(0.15, 0.235)]), hang, Color(0.80, 0.60, 0.28), 6)
		kit.lathe(Materials.light("lantern", 1.5, 0.22), PackedVector2Array([Vector2(0.12, 0.235), Vector2(0.14, 0.12), Vector2(0.10, 0.0)]), hang, colors[(i + int(at.origin.z)) % 3], 6)
		kit.lathe(Materials.brass(), PackedVector2Array([Vector2(0.0, -0.10), Vector2(0.03, -0.06), Vector2(0.11, -0.01), Vector2(0.115, 0.01)]), hang, Color(0.80, 0.60, 0.28), 6)
		for k in 6:
			var a := TAU * k / 6
			kit.tube(Materials.brass(), PackedVector3Array([hang * Vector3(cos(a) * 0.103, 0.0, sin(a) * 0.103), hang * Vector3(cos(a) * 0.145, 0.12, sin(a) * 0.145), hang * Vector3(cos(a) * 0.125, 0.235, sin(a) * 0.125)]), PackedFloat32Array([0.008]), Color(0.74, 0.54, 0.25), 4)
	_light(place, line[8] + Vector3.DOWN * 0.7, WARM, 6.5, 1.3)
	kit.commit(place).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


# --- Christmas ---

func _christmas(place: Node3D) -> void:
	var church := street.church.global_transform
	for line in street.church.light_lines:
		_bulbs(place, _moved(line, church), 0.24, [WARM, Color(1.0, 0.92, 0.76)], 0.25)
	var kit := MeshKit.new()
	var paper := Materials.light("paper star", 1.15, 0.30)
	var colors: Array[Color] = [Color(1.0, 0.28, 0.16), Color(1.0, 0.78, 0.26), Color(0.98, 0.94, 0.86), Color(0.30, 0.62, 1.0)]
	var number := 0
	for house: TownHouse in _houses():  # every house hangs out a paper star
		var at := house.global_transform * Transform3D(Basis(), Vector3(house.width * 0.27 * (1 if number % 2 else -1), 2.02, House.THINNAI_DEPTH + 0.30))
		_star(kit, paper, at, 0.30, 0.10, colors[number % 4], colors[(number + 1) % 4])
		kit.tube(Materials.iron(), PackedVector3Array([at * Vector3(0, 0.30, 0), at * Vector3(0, 0.50, -0.05)]), PackedFloat32Array([0.004]), Color(0.2, 0.18, 0.16), 3)
		_light(place, at * Vector3(0, -0.1, 0.4), colors[number % 4].lerp(WARM, 0.5), 3.6, 1.2)
		number += 1
	_star(kit, paper, church * _at(0, 8.75, 0.45), 0.95, 0.28, Color(1.0, 0.84, 0.36), Color(1.0, 0.36, 0.20))
	for i in 7:
		_flags(place, 5.0 + i * 9.0, [Color(0.74, 0.16, 0.14), Color(0.94, 0.91, 0.84), Color(0.20, 0.42, 0.26)])
		var over := street.spot(9.5 + i * 9.0, 0)
		var wire := PackedVector3Array()
		for k in 17:
			var t := k / 16.0
			wire.append(over * Vector3(lerpf(-1.0, 1.0, t) * FestivalStreet.WALL, 5.0 - 0.7 * 4.0 * t * (1.0 - t), 0))
		_bulbs(place, wire, 0.35, [Color(1.0, 0.3, 0.2), WARM, Color(0.3, 0.9, 0.4), Color(0.35, 0.55, 1.0)], 0.5)
		_star(kit, paper, Transform3D(over.basis, wire[8] + Vector3.DOWN * 0.42), 0.38, 0.12, colors[i % 4], colors[(i + 2) % 4])
	_crib(kit, place, Transform3D(Basis(Vector3.UP, PI - 0.5), Vector3(4.6, 0.05, 77.2)))
	_tree(kit, place, Vector3(15.0, 0.05, 76.6))
	kit.commit(place).visibility_range_end = 130.0
	_light(place, church * Vector3(0, 3.0, 3.2), WARM, 11.0, 2.6)
	for side: float in [-1.0, 1.0]:
		_light(place, church * Vector3(side * 5.0, 6.5, 2.6), WARM, 9.0, 1.8)


## The stable of Bethlehem as schoolchildren build it: straw roof, hay, and small clay figures.
func _crib(kit: MeshKit, place: Node3D, at: Transform3D) -> void:
	var straw := Color(0.78, 0.62, 0.34)
	kit.box(Materials.clay(), Vector3(2.5, 0.14, 1.7), at * _at(0, 0.07, 0), straw.darkened(0.3), 0.04)
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		kit.tube(Materials.bark(), PackedVector3Array([at * Vector3(corner.x * 1.1, 0.1, corner.y * 0.7), at * Vector3(corner.x * 1.08, 1.5, corner.y * 0.7)]), PackedFloat32Array([0.045]), Color(0.52, 0.42, 0.32), 7)
	for side: float in [-1.0, 1.0]:
		var slope := Basis(Vector3.BACK, -side * 0.55)
		for i in 46:
			var z := lerpf(-0.95, 0.95, i / 45.0)
			kit.box(Materials.clay(), Vector3(1.55, 0.05, 0.05), at * Transform3D(slope * Basis(Vector3.UP, _random.randf_range(-0.05, 0.05)), Vector3(side * 0.62, 1.78 + _random.randf() * 0.04, z)), straw.lerp(straw.darkened(0.4), _random.randf()), 0.01)
	for i in 90:  # loose hay
		var a := _random.randf() * TAU
		var spot := Vector3(_random.randf_range(-1.1, 1.1), 0.15 + _random.randf() * 0.05, _random.randf_range(-0.7, 0.7))
		kit.tube(Materials.clay(), PackedVector3Array([at * spot, at * (spot + Vector3(cos(a) * 0.16, 0.03, sin(a) * 0.16))]), PackedFloat32Array([0.006]), straw.lerp(Color(0.90, 0.78, 0.48), _random.randf()), 3)
	kit.box(Materials.wood(), Vector3(0.50, 0.16, 0.30), at * _at(0, 0.28, 0.18), Color(0.45, 0.30, 0.19), 0.02)
	kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0, -0.13), Vector2(0.06, -0.08), Vector2(0.06, 0.05), Vector2(0, 0.10)]), at * Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(0, 0.38, 0.18)), Color(0.94, 0.90, 0.80), 12)
	kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0, -0.045), Vector2(0.045, 0), Vector2(0, 0.045)]), at * _at(-0.13, 0.41, 0.18), Color(0.70, 0.48, 0.34), 12)
	var robes: Array[Color] = [Color(0.30, 0.46, 0.72), Color(0.55, 0.36, 0.22), Color(0.66, 0.20, 0.18), Color(0.30, 0.46, 0.30), Color(0.76, 0.58, 0.22)]
	for i in 5:  # Mary, Joseph and three visitors
		var spot := [Vector3(-0.45, 0.14, -0.05), Vector3(0.45, 0.14, -0.10), Vector3(-0.95, 0.14, 0.45), Vector3(0.85, 0.14, 0.50), Vector3(1.05, 0.14, 0.10)][i] as Vector3
		var high := [0.78, 0.92, 0.80, 0.84, 0.88][i] as float
		var body := at * Transform3D(Basis(Vector3.UP, atan2(-spot.x, 0.18 - spot.z)) * Basis().scaled(Vector3.ONE * high), spot)
		kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.17, 0), Vector2(0.16, 0.1), Vector2(0.12, 0.45), Vector2(0.14, 0.66), Vector2(0.11, 0.76), Vector2(0.045, 0.80)]), body, robes[i], 14)
		kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0, 0.78), Vector2(0.055, 0.81), Vector2(0.072, 0.88), Vector2(0.05, 0.96), Vector2(0, 0.98)]), body, Color(0.62, 0.42, 0.29), 14)
		kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.10, 0.74), Vector2(0.092, 0.88), Vector2(0.06, 0.98), Vector2(0, 1.005)]), body * _at(0, 0.0, -0.022), robes[i].lightened(0.25), 14)
		for side: float in [-1.0, 1.0]:
			kit.tube(Materials.clay(), PackedVector3Array([body * Vector3(side * 0.13, 0.68, 0), body * Vector3(side * 0.14, 0.50, 0.09), body * Vector3(side * 0.03, 0.54, 0.17)]), PackedFloat32Array([0.04, 0.036, 0.026]), robes[i].darkened(0.08), 8)
	_light(place, at * Vector3(0, 1.3, 0.5), WARM, 3.5, 1.8)
	_star(kit, Materials.light("paper star", 1.15, 0.30), at * _at(0, 2.45, 0.75), 0.26, 0.08, Color(1.0, 0.86, 0.40), Color(1.0, 0.70, 0.25))
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.5, 2.0, 1.7)
	_solid(place, shape, at * _at(0, 1.0, 0))


## A casuarina, the Christmas tree of the Tamil coast, in a painted drum.
func _tree(kit: MeshKit, place: Node3D, foot: Vector3) -> void:
	kit.lathe(Materials.iron(), PackedVector2Array([Vector2(0.0, 0), Vector2(0.30, 0.0), Vector2(0.30, 0.55), Vector2(0.32, 0.57), Vector2(0.28, 0.57), Vector2(0, 0.50)]), Transform3D(Basis(), foot), Color(0.70, 0.18, 0.15), 20)
	kit.tube(Materials.bark(), PackedVector3Array([foot + Vector3.UP * 0.4, foot + Vector3(0.04, 2.2, 0), foot + Vector3(0, 4.3, 0.02)]), PackedFloat32Array([0.06, 0.04, 0.012]), Color(0.42, 0.33, 0.26), 8)
	var needles := MeshKit.new()
	var material: ShaderMaterial = Materials.leaves().duplicate()
	material.set_shader_parameter("use_leaf", false)
	material.set_shader_parameter("middle", foot + Vector3.UP * 1.6)
	material.set_shader_parameter("roundness", 0.6)
	material.set_shader_parameter("sway", 0.02)
	var bulbs := PackedVector3Array()
	for i in 620:
		var t := pow(_random.randf(), 0.8)
		var y := lerpf(0.85, 4.35, t)
		var a := i * 2.39996
		var wide := lerpf(1.15, 0.05, t)
		var out := Vector3(cos(a), 0, sin(a))
		var tip := foot + Vector3.UP * (y - 0.20 * wide) + out * wide * _random.randf_range(0.75, 1.05)
		var root := foot + Vector3.UP * (y + 0.05) + out * wide * 0.25
		var side := Vector3(-sin(a), 0, cos(a)) * 0.05
		needles.quad(material, [root - side * 0.4, root + side * 0.4, tip + side + Vector3.DOWN * 0.08, tip - side], Color(0.16, 0.32, 0.17).lerp(Color(0.30, 0.44, 0.22), _random.randf()))
		needles.quad(material, [root + Vector3.UP * 0.05, root - Vector3.UP * 0.05, tip + Vector3.DOWN * 0.14, tip + Vector3.UP * 0.02], Color(0.18, 0.35, 0.18))
	needles.commit(place).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	for i in 90:
		var t := i / 89.0
		var a := t * TAU * 7.0
		var wide := lerpf(1.16, 0.06, t)
		bulbs.append(foot + Vector3(cos(a) * wide, lerpf(0.75, 4.25, t), sin(a) * wide))
	_bulbs(place, bulbs, 0.20, [Color(1.0, 0.25, 0.18), WARM, Color(0.3, 0.95, 0.4), Color(0.35, 0.55, 1.0)], 0.7)
	_star(kit, Materials.light("paper star", 1.15, 0.30), Transform3D(Basis(Vector3.UP, PI), foot + Vector3.UP * 4.55), 0.30, 0.09, Color(1.0, 0.86, 0.40), Color(1.0, 0.70, 0.25))
	_light(place, foot + Vector3(0, 1.8, -1.6), WARM, 4.5, 1.3)
	var shape := CylinderShape3D.new()
	shape.radius = 0.75
	shape.height = 2.0
	_solid(place, shape, Transform3D(Basis(), foot + Vector3.UP))


# --- used by more than one festival ---

## Wire with small lamps every "every" metres. Neighbours have different colours.
func _bulbs(place: Node3D, line: PackedVector3Array, every: float, colors: Array[Color], twinkle: float) -> void:
	var spots: Array[Transform3D] = []
	var paints: Array[Color] = []
	var left := 0.0
	for i in line.size() - 1:
		var long := line[i].distance_to(line[i + 1])
		var at := left
		while at < long:
			spots.append(Transform3D(Basis(), line[i].lerp(line[i + 1], at / long)))
			paints.append(colors[spots.size() % colors.size()])
			at += every
		left = at - long
	var bulb := SphereMesh.new()
	bulb.radius = 0.034
	bulb.height = 0.075
	bulb.radial_segments = 6
	bulb.rings = 3
	bulb.material = Materials.light("bulbs %.1f" % twinkle, 2.3, 0.12, twinkle)
	_copies(place, bulb, spots, paints, 120.0, false)


## Paper flags across the street.
func _flags(place: Node3D, along: float, colors: Array[Color]) -> void:
	var kit := MeshKit.new()
	var from := street.spot(along, -FestivalStreet.WALL).origin + Vector3.UP * 5.2
	var to := street.spot(along + 2.0, FestivalStreet.WALL).origin + Vector3.UP * 5.2
	var line := PackedVector3Array()
	for i in 25:
		var t := i / 24.0
		line.append(from.lerp(to, t) + Vector3.DOWN * 0.8 * 4.0 * t * (1.0 - t))
	kit.tube(Materials.clay(), line, PackedFloat32Array([0.005]), Color(0.85, 0.80, 0.70), 3)
	for i in 24:
		var a := line[i].lerp(line[i + 1], 0.12)
		var b := line[i].lerp(line[i + 1], 0.88)
		var low := (a + b) / 2 + Vector3.DOWN * 0.34
		kit.quad(Materials.cloth(), [low, low + (b - a) * 0.02, b, a], colors[i % colors.size()])
	kit.commit(place).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## A folded five-pointed star, seen from both sides, in two colours.
func _star(kit: MeshKit, material: Material, at: Transform3D, radius: float, thick: float, color: Color, second: Color) -> void:
	for side: float in [-1.0, 1.0]:
		for i in 10:
			var a := PI / 2 + TAU * i / 10
			var b := PI / 2 + TAU * (i + 1) / 10
			var p := Vector3(cos(a), sin(a), 0) * radius * (1.0 if i % 2 == 0 else 0.42)
			var q := Vector3(cos(b), sin(b), 0) * radius * (1.0 if i % 2 == 1 else 0.42)
			var middle := Vector3(0, 0, side * thick)
			var corners: Array[Vector3] = [at * middle, at * p, at * q, at * middle]
			if side < 0:
				corners = [at * middle, at * q, at * p, at * middle]
			kit.quad(material, corners, color if i % 2 else second)


func _strings_on_houses(place: Node3D, colors: Array[Color], every: int) -> void:
	var number := 0
	for house: TownHouse in _houses():
		number += 1
		if number % every:
			continue
		var top := house.height() - 0.25
		var line := PackedVector3Array()
		for i in 9:
			line.append(house.global_transform * Vector3(lerpf(-house.width / 2, house.width / 2, i / 8.0), top - (0.22 if i % 2 else 0.0), 0.32))
		_bulbs(place, line, 0.16, colors, 0.7)


func _lamp_mesh() -> ArrayMesh:
	var kit := MeshKit.new()
	kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.028, 0.0), Vector2(0.050, 0.022), Vector2(0.046, 0.024), Vector2(0.0, 0.014)]), Transform3D(), Color(0.62, 0.30, 0.18), 12)
	return kit.mesh()


func _flame_mesh() -> ArrayMesh:
	var kit := MeshKit.new()
	kit.lathe(Materials.glow(), PackedVector2Array([Vector2(0.004, 0.018), Vector2(0.013, 0.034), Vector2(0.0, 0.088)]), Transform3D(Basis(), Vector3(0.034, 0, 0)), Color(1.0, 0.60, 0.18), 7)
	return kit.mesh()


func _blossom_mesh() -> ArrayMesh:
	var kit := MeshKit.new()
	kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.0, -0.022), Vector2(0.026, -0.010), Vector2(0.030, 0.006), Vector2(0.016, 0.022), Vector2(0.0, 0.020)]), Transform3D(), Color.WHITE, 7)
	return kit.mesh()


func _copies(place: Node3D, mesh: Mesh, spots: Array[Transform3D], colors: Array[Color] = [], seen_until := 60.0, shadow := true) -> void:
	# in pieces of the map, so that the ones behind the camera or far away need no drawing
	var pieces: Dictionary = {}
	for i in spots.size():
		var key := Vector2i((spots[i].origin / 16.0).x, floori(spots[i].origin.z / 16.0))
		if not pieces.has(key):
			pieces[key] = []
		pieces[key].append(i)
	for key: Vector2i in pieces:
		var numbers: Array = pieces[key]
		var many := MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		many.use_colors = not colors.is_empty()
		many.mesh = mesh
		many.instance_count = numbers.size()
		for i in numbers.size():
			many.set_instance_transform(i, spots[numbers[i]])
			if colors:
				many.set_instance_color(i, colors[numbers[i]])
		var part := MultiMeshInstance3D.new()
		part.multimesh = many
		part.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		part.visibility_range_end = seen_until
		if not shadow:
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		place.add_child(part)


func _light(place: Node3D, at: Vector3, color: Color, reach: float, power: float) -> void:
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = color
	light.omni_range = reach
	light.set_script(preload("res://scenes/world/evening_light.gd"))
	light.power = power
	place.add_child(light)


func _steam(place: Node3D, at: Vector3) -> void:
	var rise := ParticleProcessMaterial.new()
	rise.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	rise.emission_sphere_radius = 0.30
	rise.direction = Vector3.UP
	rise.spread = 12.0
	rise.initial_velocity_min = 0.25
	rise.initial_velocity_max = 0.5
	rise.gravity = Vector3(0.06, 0.05, 0)
	rise.scale_min = 0.6
	rise.scale_max = 1.6
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.25, 1.0])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.16), Color(1, 1, 1, 0)])
	var ramp := GradientTexture1D.new()
	ramp.gradient = fade
	rise.color_ramp = ramp
	var steam := GPUParticles3D.new()
	steam.amount = 26
	steam.lifetime = 3.2
	steam.process_material = rise
	steam.draw_pass_1 = Fireworks.soft_dot(0.45, false)
	steam.position = at
	place.add_child(steam)


func _solid(place: Node3D, shape: Shape3D, at: Transform3D) -> void:
	var collision := CollisionShape3D.new()
	collision.shape = shape
	var body := StaticBody3D.new()
	body.collision_layer = 4
	body.collision_mask = 0
	body.transform = at
	body.add_child(collision)
	place.add_child(body)


static func _moved(line: PackedVector3Array, by: Transform3D) -> PackedVector3Array:
	return by * line


static func _at(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(x, y, z))
