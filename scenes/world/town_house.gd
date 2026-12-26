@tool
class_name TownHouse
extends House
## A detailed house with the same size and settings as House: old plaster, clay tiles, turned pillars,
## carved door, barred windows and a pierced parapet. To change a grey-box house, give it this script.

const DOOR_HEIGHT := 2.1
const WINDOW := Vector2(0.95, 1.15)
const RECESS := 0.2
const TEAK := Color(0.43, 0.30, 0.20)
const DARK_TEAK := Color(0.28, 0.19, 0.13)
const RED_OXIDE := Color(0.47, 0.20, 0.15)
const LIME := Color(0.90, 0.86, 0.76)
const GRANITE := Color(0.50, 0.47, 0.43)
const IRON := Color(0.16, 0.15, 0.15)
const CEMENT := Color(0.66, 0.62, 0.56)
const TILE_COLORS: Array[Color] = [Color(0.62, 0.30, 0.19), Color(0.55, 0.25, 0.16), Color(0.68, 0.37, 0.24), Color(0.46, 0.24, 0.18)]
const SLOPE := 20.0
const ROOF_SLOPE := 27.0

## TILED is a big tiled roof with a ridge, in place of a terrace. BANDED is a wall with painted lines and raised diamonds.
enum Parapet { BALUSTERS, GRILLE, PLAIN, TILED, BANDED }
enum Pillars { TURNED_WOOD, ROUND_LIME, SQUARE }
enum OnRoof { NOTHING, ANTENNA, WATER_TANK }
enum Creeper { NONE, MAGENTA, ORANGE, WHITE }

@export var shutters := Color(0.20, 0.36, 0.34):
	set(value):
		shutters = value
		_rebuild()
@export var door := TEAK:
	set(value):
		door = value
		_rebuild()
@export var seat := RED_OXIDE:
	set(value):
		seat = value
		_rebuild()
@export var parapet := Parapet.BALUSTERS:
	set(value):
		parapet = value
		_rebuild()
@export var pillars := Pillars.TURNED_WOOD:
	set(value):
		pillars = value
		_rebuild()
@export var on_roof := OnRoof.NOTHING:
	set(value):
		on_roof = value
		_rebuild()

@export var creeper := Creeper.NONE:
	set(value):
		creeper = value
		_rebuild()

## How far the walls and roof lines are out of straight. 0 for a house whose terrace is used.
@export var crooked := 1.0

var _random := RandomNumberGenerator.new()
var _phase := Vector3.ZERO


func _build() -> void:
	_random.seed = hash(Vector3(position.x, width, position.z))
	_phase = Vector3(_random.randf(), _random.randf(), _random.randf()) * TAU
	var kit := MeshKit.new()
	kit.bend = _handmade
	kit.soft = 1.5
	_walls(kit)
	_roof_edge(kit)
	_sides_and_back(kit)
	_thinnai(kit)
	_door(kit)
	for level in floors:
		for side: float in [-1.0, 1.0]:
			_window(kit, Vector2(side * width * 0.32, level * FLOOR_HEIGHT + 1.02))
	if floors == 2:
		var shade := FLOOR_HEIGHT + 1.02 + WINDOW.y + 0.22
		if _random.randf() < 0.7:
			_balcony(kit)
			for side: float in [-1.0, 1.0]:
				_shade(kit, _at(side * width * 0.32, shade, 0), WINDOW.x + 0.5)
		else:
			_shade(kit, _at(0, shade, 0), width - 0.5)  # one over both windows
	_window_hoods(kit)
	if tiled_porch:
		_porch(kit)
	else:
		_concrete_porch(kit)
	match on_roof:
		OnRoof.ANTENNA:
			_antenna(kit)
		OnRoof.WATER_TANK:
			_water_tank(kit)
	var part := kit.commit(self)
	part.set_instance_shader_parameter("wall_top", height())
	_solid_walls()
	_kolam()
	_plants()


## Nothing in an old house is quite straight: walls lean and swell a few centimetres, roof lines sag in the middle.
func _handmade(point: Vector3) -> Vector3:
	var up := smoothstep(0.4, 2.8, point.y) * crooked
	if up <= 0.0:
		return point
	var share := clampf(2.0 * point.x / width, -1.0, 1.0)
	var high := point.y / FLOOR_HEIGHT
	return point + up * Vector3(
		0.045 * high * sin(_phase.x) + 0.022 * sin(point.y * 1.3 + _phase.y),
		-0.060 * (1.0 - share * share) * high + 0.035 * share * sin(_phase.z) + 0.018 * sin(point.x * 1.7 + _phase.y),
		0.040 * sin(point.x * 0.9 + _phase.z) + 0.022 * sin(point.y * 1.1 + point.x * 0.5 + _phase.x))


## The roof can be stood on; its edges keep people from falling off.
func _solid_walls() -> void:
	_solid(Vector3(width, height(), depth), Vector3(0, height() / 2, -depth / 2))
	var y := height() + PARAPET / 2
	for side: float in [0.0, 1.0]:
		_solid(Vector3(width, PARAPET, 0.18), Vector3(0, y, -0.09 - side * (depth - 0.18)))
		_solid(Vector3(0.18, PARAPET, depth), Vector3((side * 2.0 - 1.0) * (width / 2 - 0.09), y, -depth / 2))


func _walls(kit: MeshKit) -> void:
	var plaster := Materials.plaster()
	var top := height()
	var holes: Array[Rect2] = [Rect2(-DOOR_WIDTH / 2, 0.0, DOOR_WIDTH, DOOR_HEIGHT)]
	for level in floors:
		for side: float in [-1.0, 1.0]:
			holes.append(Rect2(Vector2(side * width * 0.32 - WINDOW.x / 2, level * FLOOR_HEIGHT + 1.02), WINDOW))
	var lower := tint.darkened(0.32)
	var colors := func(y: float) -> Color: return lower if y < 0.9 else tint
	# a thin cut at 0.9 m, so that the painted band has a straight edge
	var cuts := holes.duplicate()
	kit.wall(plaster, Rect2(-width / 2, 0, width, 0.9), 0.0, cuts, RECESS, colors)
	kit.wall(plaster, Rect2(-width / 2, 0.9, width, top - 0.9), 0.0, cuts, RECESS, colors)
	kit.box(plaster, Vector3(width - 0.02, top, depth - 0.3), _at(0, top / 2, -depth / 2 - 0.14), tint, 0.04, 0.8, 0.012)
	for side: float in [-1.0, 1.0]:  # corner pilasters, and a line above the darker band
		var line := (width - DOOR_WIDTH) / 2 - 0.10
		kit.box(plaster, Vector3(line, 0.06, 0.03), _at(side * (width - line) / 2, 0.9, 0.012), LIME, 0.012)
		kit.box(plaster, Vector3(0.30, top, 0.34), _at(side * (width / 2 - 0.13), top / 2, -0.11), tint.lightened(0.18), 0.035, 0.6, 0.010)


## The sides and the back grow from rules: a wall splits into storeys, a storey into bays between two pilasters, and a bay
## gets a window, a vent or nothing. The middle of the back gets a door to the yard.
func _sides_and_back(kit: MeshKit) -> void:
	var plaster := Materials.plaster()
	var rules := ShapeGrammar.new()
	rules.kit = kit
	rules.random.seed = _random.seed + 1  # its own dice, so that the front stays as it is
	rules.rule("wall", func(at: Transform3D, size: Vector3, side: int) -> void:
		if side > 0:
			for level in floors:
				rules.grow("storey", at.translated_local(Vector3.UP * level * FLOOR_HEIGHT), Vector3(size.x, FLOOR_HEIGHT, 0), [side, level]))
	rules.rule("storey", func(at: Transform3D, size: Vector3, data: Array) -> void:
		if data[1] == 0:
			kit.box(plaster, Vector3(size.x, 0.9, 0.03), at * _at(0, 0.45, 0), tint.darkened(0.32), 0.01, 0.8)
			kit.box(plaster, Vector3(size.x, 0.06, 0.07), at * _at(0, 0.9, 0), LIME, 0.012, 0.8)
		else:
			kit.box(plaster, Vector3(size.x + 0.06, 0.11, 0.12), at * _at(0, -0.05, 0), LIME, 0.03, 0.8)
		rules.row(at, size, [["pilaster", 0.30], ["bays", -1.0], ["pilaster", 0.30]], data))
	rules.rule("pilaster", func(at: Transform3D, size: Vector3, _data: Array) -> void:
		kit.box(plaster, Vector3(size.x, size.y, 0.09), at * _at(0, size.y / 2, 0), tint.lightened(0.18), 0.03, 0.8))
	rules.rule("bays", func(at: Transform3D, size: Vector3, data: Array) -> void:
		var count := maxi(1, roundi(size.x / 2.3))
		for i in count:
			var here := at.translated_local(Vector3((i + 0.5 - count / 2.0) * size.x / count, 0, 0))
			if _next_door(here):
				continue
			if data[0] == 2 and data[1] == 0 and i == count / 2:
				rules.grow("back_door", here, Vector3(size.x / count, size.y, 0))
			else:
				var chance := rules.random.randf()
				rules.grow("window" if chance < 0.55 else "vent" if chance < 0.80 else "bare", here, Vector3(size.x / count, size.y, 0)))
	rules.rule("bare", func(_at: Transform3D, _size: Vector3, _data: Variant) -> void: pass)
	rules.rule("vent", func(at: Transform3D, _size: Vector3, _data: Variant) -> void:
		kit.box(plaster, Vector3(0.74, 0.54, 0.09), at * _at(0, 2.35, 0), LIME, 0.02)
		kit.box(Materials.iron(), Vector3(0.56, 0.36, 0.10), at * _at(0, 2.35, 0), Color(0.09, 0.065, 0.05), 0.004)
		for i in 3:
			kit.box(plaster, Vector3(0.05, 0.36, 0.12), at * _at((i - 1) * 0.16, 2.35, 0), LIME, 0.01))
	rules.rule("window", func(at: Transform3D, _size: Vector3, _data: Variant) -> void:
		_plain_window(kit, at * _at(0, 1.62, 0), rules.random))
	rules.rule("back_door", func(at: Transform3D, _size: Vector3, _data: Variant) -> void:
		kit.box(plaster, Vector3(1.16, 2.12, 0.09), at * _at(0, 1.06, 0), LIME, 0.02)
		for i in 5:
			kit.box(Materials.wood(), Vector3(0.175, 1.96, 0.05), at * _at((i - 2) * 0.18, 1.0, 0.045), shutters.darkened(0.15), 0.008)
		for y: float in [0.45, 1.55]:
			kit.box(Materials.wood(), Vector3(0.88, 0.10, 0.03), at * _at(0, y, 0.08), shutters.darkened(0.3), 0.008)
		kit.box(plaster, Vector3(1.4, 0.10, 0.5), at * _at(0, 0.05, 0.22), GRANITE, 0.03))
	rules.sides(_at(0, 0, -depth / 2), Vector3(width, height(), depth), "wall")
	rules.forget()


## Whether another house stands right in front of this piece of wall, so that nobody can see it.
func _next_door(at: Transform3D) -> bool:
	if not is_inside_tree():
		return false
	var spot := global_transform * at * Vector3(0, 1.5, 0.45)
	for house: House in get_tree().get_nodes_in_group("houses"):
		var there := house.global_transform.affine_inverse() * spot
		if house != self and absf(there.x) < house.width / 2 and there.z < 0.0 and there.z > -house.depth and there.y < house.height():
			return true
	return false


## A window without a hole in the wall, "at" its middle: a frame, bars, and shutters that are open or closed.
func _plain_window(kit: MeshKit, at: Transform3D, dice: RandomNumberGenerator) -> void:
	var wood := Materials.wood()
	var home := dice.randf() < 0.5
	var closed := dice.randf() < 0.35
	kit.box(Materials.plaster(), Vector3(1.10, 1.26, 0.09), at, LIME, 0.02)
	kit.box(Materials.plaster(), Vector3(1.24, 0.07, 0.24), at * _at(0, -0.65, 0.03), LIME, 0.02)
	_shade(kit, at * _at(0, 0.80, 0), 1.40)
	kit.box(Materials.window() if home else Materials.iron(), Vector3(0.84, 1.02, 0.105), at, Color(0.80, 0.50, 0.24) if home else Color(0.09, 0.065, 0.05), 0.004)
	if not closed:
		for i in 5:
			kit.box(Materials.iron(), Vector3(0.018, 1.02, 0.018), at * _at((i - 2) * 0.17, 0, 0.066), IRON, 0.004)
	for side: float in [-1.0, 1.0]:
		var leaf := at * Transform3D(Basis(Vector3.UP, side * (0.0 if closed else dice.randf_range(1.9, 2.6))), Vector3(side * 0.43, 0, 0.07))
		kit.box(wood, Vector3(0.42, 1.04, 0.03), leaf * _at(-side * 0.21, 0, 0), shutters, 0.008)
		for y: float in [-0.26, 0.26]:
			kit.box(wood, Vector3(0.30, 0.38, 0.045), leaf * _at(-side * 0.21, y, 0), shutters.lightened(0.10), 0.012)


## A thick concrete slab that keeps sun and rain out of a window. "at" is where it leaves the wall.
func _shade(kit: MeshKit, at: Transform3D, wide: float) -> void:
	kit.box(Materials.plaster(), Vector3(wide, 0.10, 0.62), at * Transform3D(Basis(Vector3.RIGHT, 0.10), Vector3(0, 0, 0.28)), LIME.darkened(0.10), 0.02, 0.6, 0.006)
	kit.box(Materials.plaster(), Vector3(wide + 0.03, 0.035, 0.03), at * _at(0, -0.055, 0.585), seat, 0.006)
	for side: float in [-1.0, 1.0]:
		kit.box(Materials.plaster(), Vector3(0.07, 0.14, 0.40), at * _at(side * (wide / 2 - 0.10), -0.09, 0.18), LIME.darkened(0.10), 0.015)


func _roof_edge(kit: MeshKit) -> void:
	var plaster := Materials.plaster()
	var top := height()
	for level in range(1, floors + (0 if parapet == Parapet.TILED else 1)):  # mouldings
		var y := level * FLOOR_HEIGHT
		kit.box(plaster, Vector3(width + 0.16, 0.09, 0.30), _at(0, y - 0.16, -0.04), LIME, 0.03)
		kit.box(plaster, Vector3(width + 0.30, 0.12, 0.40), _at(0, y - 0.05, -0.04), LIME.darkened(0.06), 0.035, 0.7, 0.008)
	if parapet == Parapet.TILED:
		_big_roof(kit, top)
		_rain_pipe(kit, top - 0.25)
		return
	kit.box(plaster, Vector3(width - 0.2, 0.03, depth - 0.2), _at(0, top - 0.003, -depth / 2), CEMENT, 0.0, 0.8)
	for side: float in [-1.0, 1.0]:
		kit.box(plaster, Vector3(0.16, PARAPET, depth), _at(side * (width / 2 - 0.08), top + PARAPET / 2, -depth / 2), tint, 0.03, 0.8, 0.012)
	kit.box(plaster, Vector3(width, PARAPET, 0.16), _at(0, top + PARAPET / 2, -depth + 0.08), tint, 0.03, 0.8, 0.012)
	match parapet:
		Parapet.BALUSTERS:
			_balusters(kit, top)
		Parapet.GRILLE:
			_grille(kit, top)
		Parapet.PLAIN:
			kit.box(plaster, Vector3(width, PARAPET, 0.18), _at(0, top + PARAPET / 2, -0.09), tint, 0.03, 0.6, 0.01)
			kit.box(plaster, Vector3(width + 0.10, 0.09, 0.28), _at(0, top + PARAPET, -0.09), LIME, 0.035, 0.6, 0.01)
			for side: float in [-1.0, 1.0]:  # stone spouts for the rain
				kit.tube(plaster, PackedVector3Array([Vector3(side * width * 0.26, top + 0.12, 0.0), Vector3(side * width * 0.26, top + 0.08, 0.34)]), PackedFloat32Array([0.05]), GRANITE, 8)
		Parapet.BANDED:
			_banded(kit, top)
	_rain_pipe(kit, top)


func _rain_pipe(kit: MeshKit, top: float) -> void:
	var pipe_x := width / 2 - 0.36
	kit.tube(Materials.iron(), PackedVector3Array([Vector3(pipe_x, top + 0.05, 0.02), Vector3(pipe_x, top - 0.25, 0.12), Vector3(pipe_x, 2.62, 0.09)]),
		PackedFloat32Array([0.04]), Color(0.45, 0.42, 0.38), 10)


## Country tiles from both sides up to a ridge, on rafters that stick out, with a plastered gable at each end.
func _big_roof(kit: MeshKit, top: float) -> void:
	var wood := Materials.wood()
	var out := 0.50
	var angle := deg_to_rad(ROOF_SLOPE)
	var slope := Basis(Vector3.RIGHT, angle)
	var reach := (depth / 2 + out) / cos(angle)
	var ridge := top - 0.14 + (depth / 2 + out) * tan(angle)
	for side: float in [0.0, 1.0]:
		var turn := Transform3D() if side == 0.0 else Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -depth))
		var eave := Vector3(0, top - 0.14, out)
		var rafters := roundi(width / 0.62)
		for i in rafters + 1:
			var x := lerpf(-width / 2 + 0.05, width / 2 - 0.05, float(i) / rafters)
			kit.box(wood, Vector3(0.07, 0.10, 1.1), turn * Transform3D(slope, eave + slope * Vector3(x, -0.02, -0.50)), DARK_TEAK, 0.012)
		kit.box(wood, Vector3(width + 0.42, 0.03, reach), turn * Transform3D(slope, eave + slope * Vector3(0, 0.04, -reach / 2)), TEAK.darkened(0.45), 0.004)
		kit.box(wood, Vector3(width + 0.46, 0.14, 0.035), turn * Transform3D(slope, eave + slope * Vector3(0, 0.03, 0.0)), TEAK.darkened(0.15), 0.013)
		_tiles(slope, eave, reach, 1.45, width + 0.40, turn)
	for side: float in [-1.0, 1.0]:  # gables, with a board along the roof edge and a round air hole
		var x := side * (width / 2 - 0.01)
		var peak := Vector3(x, ridge - 0.10, -depth / 2)
		var front := Vector3(x, top - 0.02, -0.02)
		var back := Vector3(x, top - 0.02, -depth + 0.02)
		var middle := (front + back) / 2
		for half: Array in [[middle, front, peak], [back, middle, peak]]:
			var face: Array[Vector3] = [half[0], half[1], (half[1] as Vector3).lerp(half[2], 0.5) if half[1] == front else half[2], half[2] if half[1] == front else (half[0] as Vector3).lerp(half[2], 0.5)]
			kit.quad(Materials.plaster(), face, tint)
			face.reverse()
			kit.quad(Materials.plaster(), face, tint)
	var cap := PackedVector3Array()
	for i in 13:
		cap.append(Vector3(lerpf(-width / 2 - 0.24, width / 2 + 0.24, i / 12.0), ridge + 0.09, -depth / 2))
	kit.tube(Materials.clay(), cap, PackedFloat32Array([0.13, 0.115]), Color(0.60, 0.30, 0.20), 10)
	for side: float in [-1.0, 1.0]:
		kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.10, 0.0), Vector2(0.12, 0.08), Vector2(0.05, 0.18), Vector2(0.07, 0.24), Vector2(0.0, 0.38)]), _at(side * (width / 2 + 0.14), ridge + 0.14, -depth / 2), Color(0.58, 0.28, 0.19), 12)


## A small balcony upstairs, with a double door, turned wooden bars and something hung out to air.
func _balcony(kit: MeshKit) -> void:
	var wood := Materials.wood()
	var y := FLOOR_HEIGHT + 0.06
	var wide := 2.30
	kit.box(Materials.plaster(), Vector3(wide + 0.10, 0.13, 0.98), _at(0, y, 0.48), LIME, 0.04)
	for x: float in [-0.85, 0.0, 0.85]:
		kit.box(wood, Vector3(0.10, 0.12, 0.75), _at(x, y - 0.12, 0.38), LIME, 0.03)
		kit.tube(wood, PackedVector3Array([Vector3(x, y - 0.30, 0.02), Vector3(x, y - 0.24, 0.26), Vector3(x, y - 0.16, 0.66)]), PackedFloat32Array([0.045, 0.05, 0.035]), LIME, 8)
	# door
	for side: float in [-1.0, 1.0]:
		kit.box(wood, Vector3(0.09, 2.0, 0.11), _at(side * 0.46, y + 1.05, 0.02), DARK_TEAK, 0.02)
		kit.box(wood, Vector3(0.41, 1.95, 0.05), _at(side * 0.21, y + 1.03, 0.015), shutters, 0.012)
		for row in 2:
			kit.box(wood, Vector3(0.28, 0.72, 0.04), _at(side * 0.21, y + 0.52 + row * 0.92, 0.035), shutters.lightened(0.08), 0.018)
	kit.box(wood, Vector3(1.12, 0.12, 0.16), _at(0, y + 2.08, 0.03), DARK_TEAK, 0.025)
	# railing
	var bar := PackedVector2Array([Vector2(0.022, 0.0), Vector2(0.030, 0.06), Vector2(0.018, 0.16), Vector2(0.034, 0.34), Vector2(0.018, 0.52), Vector2(0.030, 0.62), Vector2(0.022, 0.68)])
	for i in 15:
		kit.lathe(wood, bar, _at(lerpf(-wide / 2 + 0.06, wide / 2 - 0.06, i / 14.0), y + 0.07, 0.90), shutters.lightened(0.05), 8)
	for side: float in [-1.0, 1.0]:
		for i in 4:
			kit.lathe(wood, bar, _at(side * (wide / 2 - 0.04), y + 0.07, 0.12 + i * 0.20), shutters.lightened(0.05), 8)
		kit.box(wood, Vector3(0.08, 0.06, 0.90), _at(side * (wide / 2 - 0.04), y + 0.79, 0.46), DARK_TEAK, 0.022)
	kit.box(wood, Vector3(wide + 0.06, 0.07, 0.10), _at(0, y + 0.79, 0.90), DARK_TEAK, 0.025)
	var paint: Color = [Color(0.80, 0.30, 0.36), Color(0.94, 0.72, 0.28), Color(0.28, 0.52, 0.56), Color(0.88, 0.84, 0.74)][_random.randi() % 4]
	var from := _random.randf_range(-0.9, 0.2)
	for i in 6:  # cloth over the rail, in soft folds
		for j in 4:
			var spot := func(a: int, b: int) -> Vector3: return Vector3(from + a * 0.11, y + 0.835 - b * 0.15, 0.965 + 0.022 * sin(a * 1.9) * b * 0.5)
			kit.quad(Materials.cloth(), [spot.call(i, j + 1), spot.call(i + 1, j + 1), spot.call(i + 1, j), spot.call(i, j)], paint if j < 3 else Color(0.86, 0.68, 0.28))


## Plaster arches over the windows of about half of the houses.
func _window_hoods(kit: MeshKit) -> void:
	if _random.randf() < 0.45:
		return
	for level in floors:
		if level > 0:
			continue  # these have a sun shade
		for side: float in [-1.0, 1.0]:
			var foot := Vector2(side * width * 0.32, level * FLOOR_HEIGHT + 1.02 + WINDOW.y + 0.03)
			var line := PackedVector3Array()
			for i in 13:
				var a := PI * (1.0 - i / 12.0)
				line.append(Vector3(foot.x + cos(a) * (WINDOW.x / 2 + 0.10), foot.y + sin(a) * 0.24, 0.02))
			kit.tube(Materials.plaster(), line, PackedFloat32Array([0.05]), LIME, 8)
			kit.box(Materials.plaster(), Vector3(0.13, 0.20, 0.12), _at(foot.x, foot.y + 0.26, 0.03), LIME, 0.03)
			for end: float in [-1.0, 1.0]:
				kit.box(Materials.plaster(), Vector3(0.16, 0.12, 0.13), _at(foot.x + end * (WINDOW.x / 2 + 0.10), foot.y - 0.03, 0.03), LIME, 0.03)


## A low wall, turned balusters, a rail and a middle piece.
func _balusters(kit: MeshKit, top: float) -> void:
	var plaster := Materials.plaster()
	kit.box(plaster, Vector3(width, 0.20, 0.18), _at(0, top + 0.10, -0.09), tint, 0.03)
	kit.box(plaster, Vector3(width + 0.06, 0.10, 0.24), _at(0, top + PARAPET - 0.05, -0.09), LIME, 0.03, 0.7, 0.008)
	var posts := roundi(width / 1.5)
	for i in posts + 1:
		var x := lerpf(-width / 2 + 0.14, width / 2 - 0.14, float(i) / posts)
		kit.box(plaster, Vector3(0.24, PARAPET + 0.08, 0.24), _at(x, top + PARAPET / 2 + 0.04, -0.09), LIME, 0.03)
		kit.lathe(plaster, PackedVector2Array([Vector2(0.09, 0), Vector2(0.11, 0.05), Vector2(0.06, 0.13), Vector2(0.0, 0.19)]),
			_at(x, top + PARAPET + 0.08, -0.09), LIME, 12)
	var vase := PackedVector2Array([Vector2(0.045, 0), Vector2(0.045, 0.04), Vector2(0.065, 0.12), Vector2(0.03, 0.24),
		Vector2(0.03, 0.29), Vector2(0.05, 0.36), Vector2(0.05, 0.42)])
	var count := roundi(width / 0.21)
	for i in count:
		kit.lathe(plaster, vase, _at(lerpf(-width / 2 + 0.3, width / 2 - 0.3, float(i) / (count - 1)), top + 0.19, -0.09), LIME, 9)
	# the middle piece that carries the year or a god's name on old houses
	kit.box(plaster, Vector3(1.5, 0.62, 0.22), _at(0, top + 0.48, -0.08), tint.lightened(0.1), 0.05)
	kit.box(plaster, Vector3(1.0, 0.30, 0.20), _at(0, top + 0.88, -0.08), LIME, 0.09)
	kit.box(plaster, Vector3(1.1, 0.34, 0.06), _at(0, top + 0.47, 0.04), LIME, 0.02)


## Cast cement blocks with a diamond in each, as on houses of the seventies.
func _grille(kit: MeshKit, top: float) -> void:
	var plaster := Materials.plaster()
	kit.box(plaster, Vector3(width, 0.14, 0.18), _at(0, top + 0.07, -0.09), tint, 0.03)
	kit.box(plaster, Vector3(width + 0.06, 0.10, 0.24), _at(0, top + PARAPET - 0.05, -0.09), LIME, 0.03)
	var blocks := roundi(width / 0.46)
	var wide := width / blocks
	for i in blocks + 1:
		var thick := 0.20 if i % 4 == 0 or i == blocks else 0.05
		kit.box(plaster, Vector3(thick, PARAPET, thick * 0.6 + 0.08), _at(clampf(-width / 2 + i * wide, -width / 2 + thick / 2, width / 2 - thick / 2), top + PARAPET / 2, -0.09), LIME, 0.012)
	for i in blocks:
		var x := -width / 2 + (i + 0.5) * wide
		for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			var turn := Basis(Vector3.BACK, -corner.x * corner.y * PI / 4)
			kit.box(plaster, Vector3(0.30, 0.04, 0.09), Transform3D(turn, Vector3(x + corner.x * wide * 0.24, top + 0.37 + corner.y * 0.115, -0.09)), LIME.darkened(0.05), 0.01)


## A terrace wall of the eighties: painted lines, raised diamonds, and on some houses a stepped middle with a sun.
func _banded(kit: MeshKit, top: float) -> void:
	var plaster := Materials.plaster()
	var pale := tint.lightened(0.45)
	kit.box(plaster, Vector3(width, PARAPET, 0.18), _at(0, top + PARAPET / 2, -0.09), pale, 0.03, 0.6, 0.01)
	kit.box(plaster, Vector3(width + 0.10, 0.08, 0.28), _at(0, top + PARAPET, -0.09), seat, 0.03, 0.6, 0.01)
	for y: float in [0.13, 0.35, 0.57]:
		kit.box(plaster, Vector3(width, 0.035, 0.03), _at(0, top + y, 0.006), seat if y == 0.35 else tint, 0.008)
	var crest := _random.randf() < 0.5
	var count := roundi(width / 1.3)
	for i in count:
		var x := (i + 0.5 - count / 2.0) * width / count
		if not crest or absf(x) > 0.95:
			diamond(kit, _at(x, top + 0.35, 0.02), 0.19, seat)
	if not crest:
		return
	for part: Vector3 in [Vector3(1.9, 0.30, 0.0), Vector3(1.2, 0.26, 0.30)]:
		kit.box(plaster, Vector3(part.x, part.y, 0.20), _at(0, top + PARAPET + part.y / 2 + part.z, -0.08), pale, 0.02)
		kit.box(plaster, Vector3(part.x + 0.10, 0.06, 0.26), _at(0, top + PARAPET + part.y + part.z, -0.08), seat, 0.02)
	kit.lathe(plaster, PackedVector2Array([Vector2(0.24, 0.0), Vector2(0.23, 0.05), Vector2(0.18, 0.06), Vector2(0.14, 0.03), Vector2(0.0, 0.07)]),
		Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, top + PARAPET + 0.14, 0.01)), seat, 20)


## A raised diamond with four slopes, as on many walls of the town. +Z points out of the wall; "size" is half its height.
static func diamond(kit: MeshKit, at: Transform3D, size: float, color: Color) -> void:
	var corners: Array[Vector3] = [Vector3(size, 0, 0), Vector3(0, size, 0), Vector3(-size, 0, 0), Vector3(0, -size, 0)]
	var peak := at * Vector3(0, 0, size * 0.30)
	for i in 4:
		var a := at * corners[i]
		var b := at * corners[(i + 1) % 4]
		kit.quad(Materials.plaster(), [a, b, b.lerp(peak, 0.5), peak], color.lightened(0.10) if i < 2 else color.darkened(0.12))


func _antenna(kit: MeshKit) -> void:
	var foot := Vector3(_random.randf_range(-0.3, 0.3) * width, height() + (0.9 if parapet == Parapet.TILED else 0.0), -1.6)
	var steel := Color(0.62, 0.61, 0.58)
	kit.tube(Materials.iron(), PackedVector3Array([foot, foot + Vector3(0.03, 2.9, 0)]), PackedFloat32Array([0.018]), Color(0.42, 0.38, 0.34), 6)
	var turn := Basis(Vector3.UP, _random.randf_range(-0.7, 0.7))
	var boom := Transform3D(turn, foot + Vector3(0.03, 2.75, 0))
	kit.tube(Materials.iron(), PackedVector3Array([boom * Vector3(-0.75, 0, 0), boom * Vector3(0.75, 0, 0)]), PackedFloat32Array([0.011]), steel, 5)
	for i in 8:
		var x := -0.7 + i * 0.2
		var reach := 0.52 - i * 0.035
		kit.tube(Materials.iron(), PackedVector3Array([boom * Vector3(x, 0, -reach), boom * Vector3(x, 0, reach)]), PackedFloat32Array([0.006]), steel, 4)
	kit.tube(Materials.iron(), PackedVector3Array([foot + Vector3(0.03, 2.6, 0), foot + Vector3(0.15, 1.2, 0.5), Vector3(foot.x, height() + PARAPET, 0.05), Vector3(foot.x, height() - 0.5, 0.06)]), PackedFloat32Array([0.006]), IRON, 4)


func _water_tank(kit: MeshKit) -> void:
	var foot := Vector3(_random.randf_range(-0.28, 0.28) * width, height(), -2.0)
	kit.box(Materials.plaster(), Vector3(1.35, 0.5, 1.35), Transform3D(Basis(), foot + Vector3(0, 0.25, 0)), GRANITE, 0.03)
	var profile := PackedVector2Array([Vector2(0.52, 0.0)])
	for ring in 5:
		var y := 0.06 + ring * 0.2
		profile.append_array([Vector2(0.55, y), Vector2(0.55, y + 0.11), Vector2(0.52, y + 0.15)])
	profile.append_array([Vector2(0.50, 1.08), Vector2(0.26, 1.26), Vector2(0.24, 1.32), Vector2(0.0, 1.35)])
	kit.lathe(Materials.plastic(), profile, Transform3D(Basis(), foot + Vector3(0, 0.5, 0)), Color(0.07, 0.07, 0.075), 26)


func _thinnai(kit: MeshKit) -> void:
	var bench := (width - DOOR_WIDTH - 0.3) / 2
	for side: float in [-1.0, 1.0]:
		var x := side * (width - bench) / 2
		kit.box(Materials.plaster(), Vector3(bench, THINNAI_HEIGHT - 0.05, THINNAI_DEPTH - 0.04),
			_at(x, (THINNAI_HEIGHT - 0.05) / 2, THINNAI_DEPTH / 2 - 0.02), LIME.darkened(0.12), 0.04, 0.6, 0.01)
		kit.box(Materials.polished(), Vector3(bench + 0.05, 0.07, THINNAI_DEPTH + 0.03),
			_at(x, THINNAI_HEIGHT - 0.035, THINNAI_DEPTH / 2), seat, 0.03, 0.5, 0.004)
		_solid(Vector3(bench, THINNAI_HEIGHT, THINNAI_DEPTH), Vector3(x, THINNAI_HEIGHT / 2, THINNAI_DEPTH / 2))
	# worn doorstep
	kit.box(Materials.polished(), Vector3(DOOR_WIDTH + 0.24, 0.09, 0.62), _at(0, 0.045, 0.30), GRANITE, 0.035, 0.3, 0.005)


func _door(kit: MeshKit) -> void:
	var wood := Materials.wood()
	var back := -RECESS
	for ring in 3:  # carved frame in three steps
		var out := 0.10 - ring * 0.055
		var z := 0.035 - ring * 0.03
		var color := [door, DARK_TEAK, door][ring] as Color
		for side: float in [-1.0, 1.0]:
			kit.box(wood, Vector3(0.075, DOOR_HEIGHT + out, 0.10), _at(side * (DOOR_WIDTH / 2 + out - 0.04), (DOOR_HEIGHT + out) / 2, z), color, 0.014)
		kit.box(wood, Vector3(DOOR_WIDTH + out * 2, 0.085, 0.10), _at(0, DOOR_HEIGHT + out - 0.04, z), color, 0.014)
	kit.box(wood, Vector3(DOOR_WIDTH + 0.44, 0.10, 0.17), _at(0, DOOR_HEIGHT + 0.16, 0.05), DARK_TEAK, 0.025)
	for side: float in [-1.0, 1.0]:  # two leaves with raised panels and brass studs
		var x := side * DOOR_WIDTH / 4
		kit.box(wood, Vector3(DOOR_WIDTH / 2 - 0.01, DOOR_HEIGHT, 0.05), _at(x, DOOR_HEIGHT / 2, back + 0.03), door.darkened(0.12), 0.008)
		for row in 3:
			var y := 0.40 + row * 0.62
			kit.box(wood, Vector3(DOOR_WIDTH / 2 - 0.15, 0.48, 0.04), _at(x, y, back + 0.055), door, 0.018)
			kit.box(wood, Vector3(DOOR_WIDTH / 2 - 0.27, 0.34, 0.03), _at(x, y, back + 0.08), door.lightened(0.08), 0.014)
		kit.lathe(Materials.brass(), PackedVector2Array([Vector2(0.035, 0), Vector2(0.035, 0.012), Vector2(0.012, 0.02), Vector2(0.018, 0.045), Vector2(0, 0.06)]),
			Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(side * 0.07, 1.02, back + 0.055)), Color(0.80, 0.58, 0.25), 12)
	# turmeric and kumkum on the threshold
	kit.box(wood, Vector3(DOOR_WIDTH, 0.10, 0.16), _at(0, 0.09, -0.02), Color(0.92, 0.66, 0.12), 0.02)
	for i in 5:
		kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.022, 0), Vector2(0.018, 0.005), Vector2(0, 0.007)]),
			Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(-0.4 + i * 0.2, 0.09, 0.06)), Color(0.70, 0.06, 0.07), 10)
	# thoranam: mango leaves on a string
	var leaves := 15
	for i in leaves:
		var t := (i + 0.5) / leaves
		var x := lerpf(-DOOR_WIDTH / 2 - 0.05, DOOR_WIDTH / 2 + 0.05, t)
		var y := DOOR_HEIGHT + 0.07 - 0.16 * sin(PI * fmod(t * 3.0, 1.0)) * 0.35
		var turn := _random.randf_range(-0.25, 0.25)
		var down := Vector3(sin(turn), -cos(turn), 0.12).normalized() * _random.randf_range(0.15, 0.20)
		var wide := Vector3(cos(turn), sin(turn), _random.randf_range(-0.4, 0.4)) * 0.024
		var from := Vector3(x, y, 0.125 + _random.randf_range(0.0, 0.02))
		var green := Color(0.24, 0.36, 0.12).lerp(Color(0.46, 0.44, 0.16), _random.randf() * 0.6)
		kit.quad(Materials.clay(), [from - wide * 0.3, from + down * 0.45 - wide, from + down * 0.45 + wide, from + wide * 0.3], green)
		kit.quad(Materials.clay(), [from + down * 0.45 - wide, from + down - wide * 0.05, from + down + wide * 0.05, from + down * 0.45 + wide], green)
	# lamp niche beside the door, with a burning oil lamp
	var niche := Vector3(-DOOR_WIDTH / 2 - 0.36, 1.32, 0.0)
	kit.box(Materials.plaster(), Vector3(0.30, 0.38, 0.05), _at(niche.x, niche.y, 0.015), LIME, 0.02)
	kit.box(Materials.iron(), Vector3(0.20, 0.27, 0.02), _at(niche.x, niche.y, 0.036), Color(0.10, 0.07, 0.06), 0.008)
	kit.lathe(Materials.brass(), PackedVector2Array([Vector2(0.02, 0), Vector2(0.05, 0.015), Vector2(0.055, 0.03), Vector2(0.04, 0.028)]),
		_at(niche.x, niche.y - 0.13, 0.075), Color(0.80, 0.58, 0.25), 12)
	kit.lathe(Materials.glow(), PackedVector2Array([Vector2(0.004, 0), Vector2(0.011, 0.018), Vector2(0.0, 0.055)]),
		_at(niche.x, niche.y - 0.105, 0.095), Color(1.0, 0.8, 0.45), 8)


func _window(kit: MeshKit, corner: Vector2) -> void:
	var wood := Materials.wood()
	var middle := corner + Vector2(0, WINDOW.y / 2)
	# somebody is at home behind most windows, so they light up in the evening
	var home := _random.randf() < 0.7
	var inside := Color(1.0, 0.66, 0.30).lerp(Color(0.86, 0.95, 0.90), 1.0 if _random.randf() < 0.25 else 0.0)
	kit.box(Materials.window() if home else Materials.iron(), Vector3(WINDOW.x, WINDOW.y, 0.02), _at(middle.x, middle.y, -RECESS), inside.darkened(0.25) if home else Color(0.09, 0.065, 0.05), 0.004)
	for side: float in [-1.0, 1.0]:
		kit.box(wood, Vector3(0.07, WINDOW.y + 0.10, 0.09), _at(middle.x + side * WINDOW.x / 2, middle.y, -0.02), DARK_TEAK, 0.012)
		kit.box(wood, Vector3(WINDOW.x + 0.12, 0.07, 0.09), _at(middle.x, middle.y + side * WINDOW.y / 2, -0.02), DARK_TEAK, 0.012)
	kit.box(Materials.plaster(), Vector3(WINDOW.x + 0.30, 0.07, 0.16), _at(middle.x, corner.y - 0.07, 0.04), LIME, 0.02)
	for i in 6:
		var x := middle.x + lerpf(-0.36, 0.36, i / 5.0)
		kit.tube(Materials.iron(), PackedVector3Array([Vector3(x, corner.y, -0.06), Vector3(x, corner.y + WINDOW.y, -0.06)]), PackedFloat32Array([0.009]), IRON, 6)
	kit.box(Materials.iron(), Vector3(WINDOW.x, 0.025, 0.012), _at(middle.x, middle.y, -0.06), IRON, 0.004)
	for side: float in [-1.0, 1.0]:  # open shutters with slats
		var open := side * _random.randf_range(1.75, 2.45)
		var hinge := Transform3D(Basis(Vector3.UP, open), Vector3(middle.x + side * (WINDOW.x / 2 + 0.03), middle.y, 0.03))
		var leaf := WINDOW.x / 2 - 0.02
		var from_hinge := -side * leaf / 2
		for edge: float in [-1.0, 1.0]:
			kit.box(wood, Vector3(0.055, WINDOW.y, 0.035), hinge * _at(from_hinge + edge * (leaf / 2 - 0.028), 0, 0), shutters, 0.008)
			kit.box(wood, Vector3(leaf, 0.06, 0.035), hinge * _at(from_hinge, edge * (WINDOW.y / 2 - 0.03), 0), shutters, 0.008)
		kit.box(wood, Vector3(leaf, 0.05, 0.035), hinge * _at(from_hinge, 0, 0), shutters, 0.008)
		for i in 16:
			var y := lerpf(-WINDOW.y / 2 + 0.09, WINDOW.y / 2 - 0.09, i / 15.0)
			kit.box(wood, Vector3(leaf - 0.09, 0.055, 0.010), hinge * Transform3D(Basis(Vector3.RIGHT, 0.6), Vector3(from_hinge, y, 0)), shutters.lightened(0.05), 0.004)


func _porch(kit: MeshKit) -> void:
	var wood := Materials.wood()
	_pillars(kit)
	kit.box(wood, Vector3(width + 0.1, 0.13, 0.12), _at(0, 2.40, THINNAI_DEPTH - 0.14), DARK_TEAK, 0.018)
	var slope := Basis(Vector3.RIGHT, deg_to_rad(SLOPE))
	var eave := Vector3(0, 2.38, THINNAI_DEPTH + 0.32)
	var reach := (THINNAI_DEPTH + 0.34) / cos(deg_to_rad(SLOPE))
	var rafters := roundi(width / 0.55)
	for i in rafters + 1:
		var x := lerpf(-width / 2 + 0.06, width / 2 - 0.06, float(i) / rafters)
		kit.box(wood, Vector3(0.055, 0.075, reach), Transform3D(slope, eave + slope * Vector3(x, 0, -reach / 2)), DARK_TEAK, 0.008)
	kit.box(wood, Vector3(width + 0.12, 0.02, reach), Transform3D(slope, eave + slope * Vector3(0, 0.045, -reach / 2)), TEAK.darkened(0.4), 0.004)
	kit.box(wood, Vector3(width + 0.14, 0.11, 0.03), Transform3D(slope, eave + slope * Vector3(0, 0.03, 0.0)), TEAK, 0.008)
	_tiles(slope, eave, reach)


## Four pillars that carry the porch.
func _pillars(kit: MeshKit) -> void:
	var wood := Materials.wood()
	var turned := PackedVector2Array([Vector2(0.075, 0.0), Vector2(0.085, 0.05), Vector2(0.06, 0.10), Vector2(0.072, 0.16), Vector2(0.078, 0.55),
		Vector2(0.066, 1.25), Vector2(0.058, 1.45), Vector2(0.085, 1.50), Vector2(0.055, 1.56), Vector2(0.095, 1.64), Vector2(0.095, 1.68)])
	var round_lime := PackedVector2Array([Vector2(0.15, 0.0), Vector2(0.15, 0.05), Vector2(0.12, 0.10), Vector2(0.115, 0.7), Vector2(0.10, 1.42),
		Vector2(0.13, 1.47), Vector2(0.11, 1.53), Vector2(0.16, 1.62), Vector2(0.16, 1.68)])
	for x: float in [-width / 2 + 0.2, -DOOR_WIDTH / 2 - 0.25, DOOR_WIDTH / 2 + 0.25, width / 2 - 0.2]:
		var foot := Transform3D(Basis(), Vector3(x, THINNAI_HEIGHT, THINNAI_DEPTH - 0.14))
		match pillars:
			Pillars.TURNED_WOOD:
				kit.box(Materials.polished(), Vector3(0.23, 0.14, 0.23), foot * _at(0, 0.07, 0), GRANITE, 0.03)
				kit.lathe(wood, turned, foot * _at(0, 0.13, 0), TEAK, 18)
				kit.box(wood, Vector3(0.44, 0.10, 0.13), foot * _at(0, 1.85, 0), DARK_TEAK, 0.03)
			Pillars.ROUND_LIME:
				kit.box(Materials.plaster(), Vector3(0.30, 0.12, 0.27), foot * _at(0, 0.06, 0), GRANITE, 0.03)
				kit.lathe(Materials.plaster(), round_lime, foot * _at(0, 0.11, 0), LIME, 20)
				kit.box(Materials.plaster(), Vector3(0.32, 0.12, 0.26), foot * _at(0, 1.84, 0), LIME, 0.025)
			Pillars.SQUARE:
				kit.box(Materials.plaster(), Vector3(0.27, 0.42, 0.25), foot * _at(0, 0.21, 0), tint.darkened(0.3), 0.025)
				kit.box(Materials.plaster(), Vector3(0.21, 1.45, 0.20), foot * _at(0, 1.12, 0), LIME, 0.025)
				kit.box(Materials.plaster(), Vector3(0.30, 0.10, 0.27), foot * _at(0, 1.80, 0), LIME, 0.025)


## A flat cement roof with three grooves in its edge.
func _concrete_porch(kit: MeshKit) -> void:
	var plaster := Materials.plaster()
	_pillars(kit)
	kit.box(plaster, Vector3(width - 0.06, 0.16, 0.20), _at(0, 2.40, THINNAI_DEPTH - 0.14), LIME, 0.025)
	kit.box(plaster, Vector3(width + 0.10, 0.12, THINNAI_DEPTH + 0.42), _at(0, 2.54, THINNAI_DEPTH / 2 + 0.16), LIME, 0.03, 0.6, 0.008)
	for line in 3:
		kit.box(plaster, Vector3(width + 0.12, 0.022, 0.05), _at(0, 2.50 + line * 0.042, THINNAI_DEPTH + 0.365), tint.darkened(0.25 if line == 1 else 0.05), 0.008)


## Rows of half-round country tiles: hollow ones below, and covering ones over the seams.
func _tiles(slope: Basis, eave: Vector3, reach: float, big := 1.0, wide := 0.0, turn := Transform3D()) -> void:
	var spots: Array[Transform3D] = []
	wide = wide if wide > 0.0 else width
	var columns := roundi((wide + 0.12) / (0.15 * big))
	var rows := ceili(reach / (0.21 * big))
	for column in columns:
		var x := lerpf(-wide / 2, wide / 2, float(column) / (columns - 1))
		for row in rows:
			var jitter := Vector3(_random.randf_range(-0.008, 0.008), row * 0.004 + _random.randf_range(0, 0.008), _random.randf_range(-0.02, 0.012))
			var twist := Basis(Vector3.UP, _random.randf_range(-0.05, 0.05))
			var place := turn * Transform3D(slope * twist, eave + slope * (Vector3(x, 0.075, 0.03 - row * 0.21 * big) + jitter))
			spots.append(Transform3D(place.basis * big, _handmade(place.origin)))
	var tiles := MultiMesh.new()
	tiles.transform_format = MultiMesh.TRANSFORM_3D
	tiles.use_colors = true
	tiles.mesh = _tile_mesh()
	tiles.instance_count = spots.size()
	for i in spots.size():
		tiles.set_instance_transform(i, spots[i])
		var color := TILE_COLORS[_random.randi() % TILE_COLORS.size()]
		if _random.randf() < 0.12:
			color = color.darkened(0.35)
		tiles.set_instance_color(i, color)
	var part := MultiMeshInstance3D.new()
	part.multimesh = tiles
	add_child(part)


func _tile_mesh() -> ArrayMesh:
	var kit := MeshKit.new()
	const SIDES := 6
	for i in SIDES:
		var a := PI * i / SIDES
		var b := PI * (i + 1) / SIDES
		var ends: Array[Vector3] = []
		for corner: Vector3 in [Vector3(b, 0.066, -0.25), Vector3(a, 0.066, -0.25), Vector3(a, 0.082, 0.0), Vector3(b, 0.082, 0.0)]:
			ends.append(Vector3(cos(corner.x) * corner.y, sin(corner.x) * corner.y * 0.75, corner.z))
		ends.reverse()
		kit.quad(Materials.tile(), ends)
		# the thick front edge
		var inner := 0.066
		kit.quad(Materials.tile(), [Vector3(cos(a) * inner, sin(a) * inner * 0.75, 0.0), Vector3(cos(a) * 0.082, sin(a) * 0.0615, 0.0),
			Vector3(cos(b) * 0.082, sin(b) * 0.0615, 0.0), Vector3(cos(b) * inner, sin(b) * inner * 0.75, 0.0)], Color(0.8, 0.8, 0.8))
	return kit.mesh()


## Pots on the thinnai and the roof, and a creeper from the ground, up a pillar and along the roof edge.
func _plants() -> void:
	var kit := MeshKit.new()
	for side: float in [-1.0, 1.0]:
		if _random.randf() < 0.6:
			Greenery.pot_plant(kit, self, _at(side * (width / 2 - 0.42), THINNAI_HEIGHT, 0.22), _random.randi() % 3, _random)
	var on_wall := parapet == Parapet.PLAIN or parapet == Parapet.BANDED
	for i in 2 if parapet != Parapet.TILED else 0:
		if _random.randf() < 0.55 or parapet == Parapet.BANDED:
			var along := (i * 2 - 1) * _random.randf_range(0.24, 0.44) if parapet == Parapet.BANDED else _random.randf_range(-0.42, 0.42)
			Greenery.pot_plant(kit, self, _at(along * width, height() + PARAPET + 0.03 if on_wall else height() + 0.02, -0.10 if on_wall else -0.45), _random.randi() % 3, _random)
	kit.commit(self)
	if creeper == Creeper.NONE:
		return
	var side := -1.0 if _random.randf() < 0.5 else 1.0
	var x := side * (width / 2 - 0.10)
	var top := height() + PARAPET + 0.05 if parapet != Parapet.TILED else height() + 0.30
	var path := PackedVector3Array([Vector3(x, 0.05, THINNAI_DEPTH + 0.10), Vector3(x + 0.05, 1.3, THINNAI_DEPTH + 0.06), Vector3(x, 2.45, THINNAI_DEPTH + 0.14), Vector3(x - side * 0.1, 2.95, 0.45), Vector3(x, top - 0.6, 0.12)])
	for i in 5:
		path.append(Vector3(x - side * width * 0.17 * i, top + 0.06 * (i % 2), 0.0 if parapet != Parapet.TILED else 0.30))
	Greenery.creeper(self, path.slice(0, 3), [Greenery.MAGENTA, Greenery.ORANGE, Greenery.WHITE][creeper - 1], _random, 70, 0.13)
	Greenery.creeper(self, path.slice(2), [Greenery.MAGENTA, Greenery.ORANGE, Greenery.WHITE][creeper - 1], _random, 95, 0.30)


func _kolam() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_texture = load("res://assets/textures/kolam.png")
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(0.92, 0.9, 0.86, 0.85)
	material.roughness = 0.95
	var plane := PlaneMesh.new()
	plane.size = Vector2(1.05, 1.05)
	plane.material = material
	var part := MeshInstance3D.new()
	part.mesh = plane
	part.position = Vector3(0, 0.045, THINNAI_DEPTH + 0.52)
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part)


static func _at(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(x, y, z))
