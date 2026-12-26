@tool
class_name StreetDetails
extends Node3D
## The small things that make a lane look lived in: water pots, bicycles, tulsi plants, a hand pump,
## a rope bed, a grinding stone, a heap of sand, wires, washing lines, grass, stones, fallen leaves and dust in the light.
## Places are in metres from the wall at the start of the lane (x) and sideways from its middle (y); right is positive.

## The route begins this far from the wall.
const ROUTE_START := 1.5
## Grass, stones and dust come in pieces of this length, so that the far ones need no drawing.
const PIECE := 13.0
const PUMP := 63.7

@export var route: Path3D
## Off for a street that places its own large things. Then only grass, stones, leaves and dust are made here.
@export var home := true
## Metres from the middle to the foot of the porches.
@export var edge := 2.66
@export var from := 3.0
@export var to := 16.0
## A piece on the left side, from and to in metres, where nothing grows: the floor of a shop.
@export var bare := Vector2.ZERO

var _random := RandomNumberGenerator.new()


func _ready() -> void:
	if not route:
		return
	_random.seed = 2002
	if home:
		_home_lane()
	for piece in ceili((to - from) / PIECE):
		var start := from + piece * PIECE
		var end := minf(start + PIECE, to)
		_grass(start, end)
		_petals(start, end)
		_stones(start, end)
		_dust(start, end)


func _home_lane() -> void:
	_corner()
	_middle()
	_temple_end()
	_wires()
	hedges(get_node("../Houses").get_children())
	for tree: Vector2 in [Vector2(12.6, 5.4), Vector2(15.0, -5.6), Vector2(28.6, 5.3), Vector2(41.2, -5.5), Vector2(44.4, 5.4), Vector2(62.0, -5.4)]:
		Greenery.banana(self, _spot(tree.x, tree.y), _random, _random.randf_range(2.2, 3.0))
	for tree: Array in [[15.2, -4.9, StreetTree.Kind.GULMOHAR, 61], [28.8, 4.9, StreetTree.Kind.COPPERPOD, 62], [44.6, 5.0, StreetTree.Kind.PINK_TRUMPET, 63], [61.8, -4.9, StreetTree.Kind.GULMOHAR, 64]]:
		var made := StreetTree.new()
		made.tree_seed = tree[3]
		made.seat = false
		made.kind = tree[2]
		made.transform = _spot(tree[0], tree[1])
		add_child(made)
	fallen(_spot(13.0, 3.0).origin, StreetTree.KINDS[StreetTree.Kind.GULMOHAR].color, 1100)
	fallen(_spot(42.6, -3.0).origin, Color(0.62, 0.50, 0.16), 420)


## 3 to 16 m: the first houses and the big neem.
func _corner() -> void:
	var kit := MeshKit.new()
	_water_pots(kit, 6.93, -1.0)
	_pot(kit, Materials.brass(), _spot(11.3, -2.95).translated(Vector3.UP * 0.45), Color(0.82, 0.60, 0.28))
	_tulsi(kit, _spot(12.75, -2.55))
	_bicycle(kit, _spot(8.2, 2.32, 0.10), Color(0.06, 0.09, 0.08))
	_washing_line(kit, 7.35, 11.2, 1.0, 0)
	_show(kit)


## 16 to 44 m.
func _middle() -> void:
	var kit := MeshKit.new()
	_rope_bed(kit, _spot(20.1, -2.12, 0.05))
	_grinding_stone(kit, _spot(22.4, 2.38))
	_tulsi(kit, _spot(26.1, 2.45))
	_washing_line(kit, 22.4, 26.5, -1.0, 2)
	_bicycle(kit, _spot(33.9, -2.32, PI + 0.08), Color(0.10, 0.16, 0.09))
	_water_pots(kit, 37.2, 1.0)
	_pot(kit, Materials.brass(), _spot(29.3, 2.95).translated(Vector3.UP * 0.45), Color(0.78, 0.50, 0.32))
	_show(kit)


## 44 to 72 m, up to the temple wall.
func _temple_end() -> void:
	var kit := MeshKit.new()
	_tulsi(kit, _spot(48.4, -2.50))
	_sand_and_bricks(kit, _spot(49.6, 2.75))
	_washing_line(kit, 51.0, 55.0, 1.0, 1)
	_bicycle(kit, _spot(57.7, 2.32, 0.09), Color(0.24, 0.07, 0.06))
	_washing_line(kit, 57.0, 61.0, -1.0, 3)
	_hand_pump(kit, _spot(PUMP, 2.90))
	_water_pots(kit, 62.4, 1.0)
	_grinding_stone(kit, _spot(64.4, -2.42, 0.6))
	_pot(kit, Materials.clay(), _spot(68.9, -2.95).translated(Vector3.UP * 0.45), Color(0.62, 0.32, 0.21))
	_show(kit)


## Far away these are too small to see.
func _show(kit: MeshKit) -> void:
	var part := kit.commit(self)
	part.visibility_range_end = 60.0
	part.visibility_range_end_margin = 5.0


## Position on the lane. "turn" rotates around the vertical; at 0, -Z points along the lane.
func _spot(along: float, aside: float, turn := 0.0) -> Transform3D:
	along -= ROUTE_START
	var here := route.curve.sample_baked(along)
	var way := (route.curve.sample_baked(along + 0.1) - route.curve.sample_baked(along - 0.1)).normalized()
	var side := way.cross(Vector3.UP)
	return Transform3D(Basis(side, Vector3.UP, -way) * Basis(Vector3.UP, turn), here + side * aside)


## Keeps the boy out of an object. The camera ignores this layer. Low, so that nobody can climb over the walls from it.
func _block(size: Vector3, at: Transform3D) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	var body := StaticBody3D.new()
	body.collision_layer = 4
	body.collision_mask = 0
	body.transform = at.translated(Vector3.UP * size.y / 2)
	body.add_child(collision)
	add_child(body)


func _pot(kit: MeshKit, material: Material, at: Transform3D, color: Color) -> void:
	kit.lathe(material, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.09, 0.005), Vector2(0.155, 0.07), Vector2(0.18, 0.15), Vector2(0.16, 0.24), Vector2(0.09, 0.29),
		Vector2(0.065, 0.32), Vector2(0.07, 0.345), Vector2(0.105, 0.37), Vector2(0.10, 0.375), Vector2(0.06, 0.35), Vector2(0.05, 0.30)]), at, color, 22)


## Three plastic pots that wait for water.
func _water_pots(kit: MeshKit, along: float, side: float) -> void:
	var places: Array[Vector2] = [Vector2(-0.18, 2.42), Vector2(0.19, 2.30), Vector2(-0.01, 2.02)]
	var colors: Array[Color] = [Color(0.72, 0.20, 0.16), Color(0.16, 0.36, 0.58), Color(0.78, 0.58, 0.14), Color(0.22, 0.46, 0.28)]
	var first := _random.randi() % 4
	for i in places.size():
		_pot(kit, Materials.plastic(), _spot(along + places[i].x, side * places[i].y).translated(Vector3.UP * 0.02), colors[(first + i) % 4])
	_block(Vector3(0.50, 0.36, 0.62), _spot(along, side * 2.25))


## A bed of wood and coconut rope, for the afternoon sleep.
func _rope_bed(kit: MeshKit, at: Transform3D) -> void:
	var rope := Color(0.72, 0.58, 0.38)
	for x: float in [-0.36, 0.36]:
		kit.tube(Materials.wood(), PackedVector3Array([at * Vector3(x, 0.40, -0.92), at * Vector3(x, 0.40, 0.92)]), PackedFloat32Array([0.032]), Color(0.44, 0.29, 0.19), 8)
		for z: float in [-0.88, 0.88]:
			kit.lathe(Materials.wood(), PackedVector2Array([Vector2(0.025, 0), Vector2(0.035, 0.12), Vector2(0.028, 0.20), Vector2(0.045, 0.34), Vector2(0.045, 0.45), Vector2(0, 0.47)]), at * Transform3D(Basis(), Vector3(x, 0, z)), Color(0.40, 0.25, 0.16), 10)
	for z: float in [-0.88, 0.88]:
		kit.tube(Materials.wood(), PackedVector3Array([at * Vector3(-0.38, 0.40, z), at * Vector3(0.38, 0.40, z)]), PackedFloat32Array([0.030]), Color(0.44, 0.29, 0.19), 8)
	for i in 44:
		var z := lerpf(-0.84, 0.84, i / 43.0)
		var sag := 0.05 * cos(z * 1.7)
		kit.tube(Materials.clay(), PackedVector3Array([at * Vector3(-0.36, 0.425, z), at * Vector3(0, 0.425 - sag, z + 0.02), at * Vector3(0.36, 0.425, z)]), PackedFloat32Array([0.009]), rope.darkened(0.12 * (i % 2)), 4)
	for i in 14:
		var x := lerpf(-0.31, 0.31, i / 13.0)
		var sag := 0.05 * cos(x * 4.0)
		kit.tube(Materials.clay(), PackedVector3Array([at * Vector3(x, 0.432, -0.86), at * Vector3(x, 0.434 - sag, 0), at * Vector3(x, 0.432, 0.86)]), PackedFloat32Array([0.009]), rope.lightened(0.08), 4)
	_block(Vector3(0.80, 0.45, 1.90), at)


## Aattukal: a round stone in a stone bowl, for the dosai batter.
func _grinding_stone(kit: MeshKit, at: Transform3D) -> void:
	var granite := Color(0.45, 0.43, 0.41)
	kit.lathe(Materials.plaster(), PackedVector2Array([Vector2(0, 0), Vector2(0.23, 0.0), Vector2(0.27, 0.08), Vector2(0.27, 0.27), Vector2(0.24, 0.31), Vector2(0.14, 0.31), Vector2(0.11, 0.20), Vector2(0, 0.17)]), at, granite, 24)
	kit.lathe(Materials.plaster(), PackedVector2Array([Vector2(0, 0.0), Vector2(0.08, 0.02), Vector2(0.115, 0.12), Vector2(0.10, 0.26), Vector2(0.055, 0.34), Vector2(0.03, 0.36), Vector2(0.028, 0.44), Vector2(0, 0.45)]),
		at * Transform3D(Basis(Vector3.RIGHT, 0.16), Vector3(0, 0.17, 0)), granite.lightened(0.1), 18)
	_block(Vector3(0.54, 0.55, 0.54), at)


## Iron hand pump on a cement floor. Its handle points down the lane.
func _hand_pump(kit: MeshKit, at: Transform3D) -> void:
	var paint := Color(0.22, 0.42, 0.52)
	kit.box(Materials.polished(), Vector3(1.15, 0.10, 1.15), at.translated_local(Vector3(0, 0.05, 0)), Color(0.46, 0.43, 0.39), 0.03)
	kit.tube(Materials.iron(), PackedVector3Array([at * Vector3(0.15, 0.08, 0), at * Vector3(0.15, 0.95, 0)]), PackedFloat32Array([0.062]), paint, 14)
	kit.box(Materials.iron(), Vector3(0.24, 0.035, 0.24), at.translated_local(Vector3(0.15, 0.12, 0)), paint, 0.008)
	kit.lathe(Materials.iron(), PackedVector2Array([Vector2(0.062, 0), Vector2(0.10, 0.03), Vector2(0.105, 0.05), Vector2(0.085, 0.06), Vector2(0.085, 0.22), Vector2(0.10, 0.23), Vector2(0.10, 0.26), Vector2(0.05, 0.29), Vector2(0, 0.30)]),
		at.translated_local(Vector3(0.15, 0.93, 0)), paint, 16)
	kit.tube(Materials.iron(), PackedVector3Array([at * Vector3(0.12, 0.76, 0), at * Vector3(-0.10, 0.76, 0), at * Vector3(-0.20, 0.68, 0)]), PackedFloat32Array([0.034]), paint, 10)
	kit.tube(Materials.iron(), PackedVector3Array([at * Vector3(0.15, 1.12, -0.10), at * Vector3(0.15, 1.16, 0.25), at * Vector3(0.15, 0.88, 0.95)]), PackedFloat32Array([0.022, 0.020, 0.017]), Color(0.50, 0.48, 0.45), 9)
	_block(Vector3(0.5, 1.2, 1.15), at.translated_local(Vector3(0.15, 0, 0)))


## Left over from a wall that somebody builds.
func _sand_and_bricks(kit: MeshKit, at: Transform3D) -> void:
	kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.78, 0.0), Vector2(0.60, 0.07), Vector2(0.38, 0.22), Vector2(0.18, 0.36), Vector2(0.07, 0.42), Vector2(0, 0.43)]), at * Transform3D(Basis().scaled(Vector3(0.8, 1, 1)), Vector3.ZERO), Color(0.80, 0.66, 0.47), 26)
	for layer in 5:
		for row in 4 - layer / 2:
			for side in 2:
				var turn := Basis(Vector3.UP, _random.randf_range(-0.06, 0.06))
				kit.box(Materials.clay(), Vector3(0.21, 0.065, 0.10), at * Transform3D(turn, Vector3(0.05 + side * 0.23, 0.035 + layer * 0.068, 0.95 + row * 0.115)),
					Color(0.66, 0.30, 0.20).lerp(Color(0.74, 0.42, 0.29), _random.randf()), 0.008)
	_block(Vector3(0.9, 0.36, 1.1), at)
	_block(Vector3(0.5, 0.36, 0.5), at.translated_local(Vector3(0.16, 0, 1.1)))


func _tulsi(kit: MeshKit, at: Transform3D) -> void:
	_block(Vector3(0.46, 0.5, 0.46), at)
	kit.box(Materials.plaster(), Vector3(0.46, 0.10, 0.46), at.translated_local(Vector3(0, 0.05, 0)), Color(0.86, 0.80, 0.70), 0.025)
	kit.box(Materials.plaster(), Vector3(0.34, 0.50, 0.34), at.translated_local(Vector3(0, 0.33, 0)), Color(0.70, 0.30, 0.22), 0.025)
	kit.box(Materials.plaster(), Vector3(0.46, 0.09, 0.46), at.translated_local(Vector3(0, 0.62, 0)), Color(0.90, 0.86, 0.76), 0.03)
	for i in 260:
		var a := _random.randf() * TAU
		var up := _random.randf_range(0.68, 1.16)
		var out := _random.randf_range(0.03, 0.20) * (1.25 - absf(up - 0.92) * 2.6)
		var center := at * Vector3(cos(a) * out, up, sin(a) * out)
		var side := Vector3(-sin(a), _random.randf_range(-0.3, 0.3), cos(a)).normalized() * 0.022
		var tip := Vector3(cos(a), _random.randf_range(-0.1, 0.7), sin(a)).normalized() * 0.06
		kit.quad(Materials.cloth(), [center - side * 0.4, center + tip * 0.5 - side, center + tip, center + tip * 0.5 + side],
			Color(0.20, 0.32, 0.13).lerp(Color(0.38, 0.46, 0.20), _random.randf()))
	kit.tube(Materials.wood(), PackedVector3Array([at * Vector3(0, 0.62, 0), at * Vector3(0.01, 1.05, 0)]), PackedFloat32Array([0.012, 0.005]), Color(0.36, 0.26, 0.18), 6)


func _bicycle(kit: MeshKit, at: Transform3D, paint: Color) -> void:
	_block(Vector3(0.42, 0.6, 1.75), at.translated_local(Vector3(0.08, 0, 0)))
	# Stands along the lane and leans against the porch on its right.
	at = at * Transform3D(Basis(Vector3.BACK, deg_to_rad(-9.0)), Vector3.ZERO)
	var steel := Color(0.55, 0.54, 0.52)
	var rear := Vector3(0, 0.34, 0.52)
	var front := Vector3(0, 0.34, -0.54)
	var pedals := Vector3(0, 0.30, 0.06)
	var saddle := Vector3(0, 0.84, 0.20)
	var head := Vector3(0, 0.86, -0.36)
	for wheel: Vector3 in [rear, front]:
		_ring(kit, at, wheel, 0.325, 0.017, Color(0.07, 0.065, 0.06))
		_ring(kit, at, wheel, 0.300, 0.009, steel)
		for i in 16:
			var a := TAU * i / 16
			kit.tube(Materials.iron(), PackedVector3Array([at * (wheel + Vector3(0.02 if i % 2 else -0.02, 0, 0)), at * (wheel + Vector3(0, sin(a), cos(a)) * 0.30)]),
				PackedFloat32Array([0.0016]), steel, 4)
		var guard := PackedVector3Array()
		for i in 13:
			var a := lerpf(-0.1, PI * 0.95, i / 12.0) if wheel == rear else lerpf(0.35, PI * 0.98, i / 12.0)
			guard.append(at * (wheel + Vector3(0, sin(a), cos(a)) * 0.365))
		kit.tube(Materials.iron(), guard, PackedFloat32Array([0.017]), paint, 6)
	var bars: Array = [[pedals, saddle, 0.016], [pedals, head - Vector3(0, 0.10, -0.03), 0.018], [saddle - Vector3(0, 0.06, 0), head, 0.016],
		[rear, pedals, 0.010], [rear, saddle - Vector3(0, 0.08, 0), 0.010], [front, head + Vector3(0, 0.08, 0.03), 0.014], [saddle, saddle + Vector3(0, 0.10, 0.03), 0.012]]
	for bar: Array in bars:
		kit.tube(Materials.iron(), PackedVector3Array([at * (bar[0] as Vector3), at * (bar[1] as Vector3)]), PackedFloat32Array([bar[2]]), paint, 8)
	var top := head + Vector3(0, 0.12, 0.04)
	kit.tube(Materials.iron(), PackedVector3Array([at * (top + Vector3(-0.27, 0.03, 0.22)), at * (top + Vector3(-0.25, 0.04, 0.02)), at * (top + Vector3(-0.05, 0.0, -0.03)),
		at * (top + Vector3(0.05, 0.0, -0.03)), at * (top + Vector3(0.25, 0.04, 0.02)), at * (top + Vector3(0.27, 0.03, 0.22))]), PackedFloat32Array([0.011]), steel, 8)
	for side: float in [-1.0, 1.0]:
		kit.tube(Materials.plastic(), PackedVector3Array([at * (top + Vector3(side * 0.258, 0.036, 0.11)), at * (top + Vector3(side * 0.271, 0.03, 0.23))]), PackedFloat32Array([0.017]), Color(0.09, 0.08, 0.08), 8)
		kit.box(Materials.iron(), Vector3(0.09, 0.02, 0.06), at * Transform3D(Basis(), pedals + Vector3(side * 0.13, side * 0.14, side * 0.05)), Color(0.12, 0.11, 0.11), 0.006)
		kit.tube(Materials.iron(), PackedVector3Array([at * (rear + Vector3(side * 0.05, 0, 0)), at * (rear + Vector3(side * 0.07, 0.40, 0.02))]), PackedFloat32Array([0.006]), steel, 5)
	kit.box(Materials.plastic(), Vector3(0.17, 0.06, 0.25), at * Transform3D(Basis(), saddle + Vector3(0, 0.12, 0.05)), Color(0.22, 0.12, 0.07), 0.028)
	kit.box(Materials.iron(), Vector3(0.15, 0.012, 0.36), at * Transform3D(Basis(), rear + Vector3(0, 0.41, 0.06)), steel, 0.005)  # carrier
	kit.box(Materials.iron(), Vector3(0.025, 0.09, 0.40), at * Transform3D(Basis(Vector3.RIGHT, 0.06), (pedals + rear) / 2 + Vector3(0.045, 0.01, 0)), paint, 0.012)  # chain case


func _ring(kit: MeshKit, at: Transform3D, middle: Vector3, radius: float, thickness: float, color: Color) -> void:
	var circle := PackedVector3Array()
	for i in 33:
		var a := TAU * i / 32
		circle.append(at * (middle + Vector3(0, sin(a), cos(a)) * radius))
	kit.tube(Materials.iron(), circle, PackedFloat32Array([thickness]), color, 7)


func _hang(kit: MeshKit, a: Vector3, b: Vector3, slack: float, thickness: float, color: Color) -> void:
	var path := PackedVector3Array()
	for i in 15:
		var t := i / 14.0
		path.append(a.lerp(b, t) + Vector3.DOWN * slack * 4.0 * t * (1.0 - t))
	kit.tube(Materials.iron(), path, PackedFloat32Array([thickness]), color, 5)


## From lamp to lamp, and from there to some of the houses.
func _wires() -> void:
	var kit := MeshKit.new()
	var black := Color(0.07, 0.07, 0.07)
	var poles: Array[Vector2] = [Vector2(6.8, 3.34), Vector2(21.4, -3.36), Vector2(35.2, 3.34), Vector2(55.7, -3.32), Vector2(70.3, 3.36)]
	for i in poles.size() - 1:
		var a := _spot(poles[i].x, poles[i].y).origin + Vector3.UP * 4.88
		var b := _spot(poles[i + 1].x, poles[i + 1].y).origin + Vector3.UP * 4.88
		for k in 3:
			_hang(kit, a + Vector3.UP * k * 0.13, b + Vector3.UP * k * 0.13, 0.45 + 0.08 * k, 0.008, black)
			_hang(kit, a + Vector3.DOWN * (0.22 + k * 0.05), b + Vector3.DOWN * (0.22 + k * 0.05), 0.55 + 0.13 * k, 0.017, black)  # thick cables below them
	# number of the pole, then metres, sideways and height at the house
	var houses: Array[Vector4] = [Vector4(0, 9.0, -3.55, 3.75), Vector4(0, 8.2, 3.45, 5.6), Vector4(1, 18.8, -3.55, 3.75), Vector4(1, 24.2, 3.50, 5.6), Vector4(2, 32.6, 3.5, 3.75),
		Vector4(2, 37.4, 3.5, 5.6), Vector4(3, 58.0, -3.5, 5.6), Vector4(3, 52.6, 3.5, 5.6), Vector4(4, 68.4, 3.5, 5.6),
		Vector4(0, 11.0, -3.55, 5.4), Vector4(1, 26.0, -3.55, 5.4), Vector4(2, 30.4, -3.55, 5.4), Vector4(3, 49.0, -3.5, 5.4), Vector4(4, 65.0, -3.5, 5.4)]
	for house in houses:
		var pole := poles[int(house.x)]
		_hang(kit, _spot(pole.x, pole.y).origin + Vector3.UP * 4.88, _spot(house.y, house.z).origin + Vector3.UP * house.w, 0.2, 0.007, black)
	kit.commit(self).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## From window to window on the upper floor, above the porch roof. "first" picks other cloths.
func _washing_line(kit: MeshKit, start_at: float, end_at: float, side: float, first: int) -> void:
	var a := _spot(start_at, side * 3.05).origin + Vector3.UP * 5.25
	var b := _spot(end_at, side * 3.05).origin + Vector3.UP * 5.25
	_hang(kit, a, b, 0.10, 0.005, Color(0.75, 0.70, 0.60))
	var across := (b - a).normalized()
	var out := across.cross(Vector3.UP)
	var cloths: Array = [[0.10, 0.75, 1.05], [0.36, 0.42, 0.55], [0.52, 0.50, 0.62], [0.70, 0.85, 0.92]]
	var colors: Array[Color] = [Color(0.80, 0.42, 0.14), Color(0.90, 0.87, 0.80), Color(0.32, 0.46, 0.55), Color(0.62, 0.16, 0.26), Color(0.24, 0.42, 0.28), Color(0.86, 0.64, 0.22), Color(0.48, 0.24, 0.42)]
	for number in cloths.size():
		var cloth: Array = cloths[number]
		var start: float = cloth[0]
		var wide: float = cloth[1]
		var long: float = cloth[2]
		var grid := func(u: float, v: float) -> Vector3:
			var t := start + u * wide / a.distance_to(b)
			var fold := sin(u * 17.0 + start * 30.0) * 0.035 * (0.3 + v) + 0.05 * v * v
			return a.lerp(b, t) + Vector3.DOWN * (0.4 * t * (1 - t) + v * long) + out * fold
		for i in 14:
			for j in 6:
				var points: Array[Vector3] = [grid.call(i / 14.0, (j + 1) / 6.0), grid.call((i + 1) / 14.0, (j + 1) / 6.0),
					grid.call((i + 1) / 14.0, j / 6.0), grid.call(i / 14.0, j / 6.0)]
				var color := colors[(number + first) % colors.size()]
				if long > 0.9 and j == 5:
					color = Color(0.85, 0.66, 0.24)  # golden border of a sari
				kit.quad(Materials.cloth(), points, color)


func _scatter(mesh: Mesh, spots: Array[Transform3D], colors: Array[Color], shadow := true) -> void:
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_colors = true
	many.mesh = mesh
	many.instance_count = spots.size()
	for i in spots.size():
		many.set_instance_transform(i, spots[i])
		many.set_instance_color(i, colors[i])
	var part := MultiMeshInstance3D.new()
	part.multimesh = many
	part.visibility_range_end = 38.0
	part.visibility_range_end_margin = 4.0
	if not shadow:
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part)


func _grass(start: float, end: float) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for blade in 9:
		var a := blade * 2.4
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-sin(a), 0, cos(a)) * 0.006
		var foot := out * 0.025 * (blade % 3)
		var high := 0.11 + 0.05 * (blade % 4)
		var middle := foot + out * 0.02 + Vector3.UP * high * 0.6
		var tip := foot + out * 0.075 + Vector3.UP * high
		for corner: Array in [[foot - side, 0.0], [foot + side, 0.0], [middle + side * 0.8, 0.5], [foot - side, 0.0], [middle + side * 0.8, 0.5], [middle - side * 0.8, 0.5],
				[middle - side * 0.8, 0.5], [middle + side * 0.8, 0.5], [tip, 1.0]]:
			tool.set_uv(Vector2(0, corner[1]))
			tool.set_normal((Vector3.UP + out * 0.4).normalized())
			tool.set_color(Color.WHITE)
			tool.add_vertex(corner[0])
	var tuft := tool.commit()
	var material: ShaderMaterial = Materials.plants().duplicate()
	material.set_shader_parameter("roundness", 0.0)
	material.set_shader_parameter("sway", 0.02)
	tuft.surface_set_material(0, material)
	var spots: Array[Transform3D] = []
	var colors: Array[Color] = []
	for i in roundi(95 * (end - start)):
		var along := _random.randf_range(start, end)
		var side := 1.0 if _random.randf() < 0.5 else -1.0
		if home and side > 0 and absf(along - PUMP) < 0.75:
			continue  # the cement floor
		if side < 0 and along > bare.x and along < bare.y:
			continue
		var clump := sin(along * 2.7 + side * 2.0) + sin(along * 1.1)
		if clump < -0.7 and _random.randf() < 0.7:
			continue
		var aside := side * (edge + 0.03 - absf(_random.randfn(0.0, 0.13)))
		spots.append(_spot(along, aside, _random.randf() * TAU).scaled_local(Vector3.ONE * _random.randf_range(0.35, 1.0) * (1.6 if _random.randf() < 0.12 else 1.0)).translated(Vector3.UP * 0.01))
		colors.append(Color(0.26, 0.42, 0.13).lerp(Color(0.56, 0.56, 0.22), _random.randf()))
	_scatter(tuft, spots, colors, false)


## Bushes at the corners of the houses and low plants along the porches. The way to the doors stays free.
func hedges(houses: Array[Node]) -> void:
	var pieces := {}
	for house: TownHouse in houses:
		if house.global_position.distance_to(route.curve.get_closest_point(house.global_position)) > 7.0:
			continue
		var hedge: Greenery.Hedge = pieces.get_or_add(roundi(house.global_position.z / PIECE), Greenery.Hedge.new())
		var plant := func(x: float, z: float, high: float, kind: int) -> void:
			var at := house.global_transform * Transform3D(Basis(Vector3.UP, _random.randf() * TAU), Vector3(x, 0, z))
			Greenery.bush(hedge, global_transform.affine_inverse() * at, high, kind, _random)
		for side: float in [-1.0, 1.0]:
			var corner := side * (house.width / 2 + _random.randf_range(0.0, 0.25))
			if _random.randf() < 0.85:
				plant.call(corner, House.THINNAI_DEPTH - _random.randf_range(0.0, 0.25), _random.randf_range(0.45, 0.85), [0, 1, 2, 3, 2][_random.randi() % 5])
				plant.call(corner - side * _random.randf_range(0.35, 0.6), House.THINNAI_DEPTH + 0.12, _random.randf_range(0.18, 0.32), _random.randi() % 3)
			if _random.randf() < 0.6:
				plant.call(corner + side * 0.25, -0.35, _random.randf_range(0.9, 1.35), 3 * (_random.randi() % 2))
			for i in 3:
				if _random.randf() < 0.55:
					plant.call(side * _random.randf_range(0.95, house.width / 2 - 0.4), House.THINNAI_DEPTH + 0.06, _random.randf_range(0.10, 0.20), [0, 2, 2][_random.randi() % 3])
	for hedge: Greenery.Hedge in pieces.values():
		hedge.commit(self)


## Dry leaves and flower petals that the wind has blown to the sides.
func _petals(start: float, end: float) -> void:
	var kit := MeshKit.new()
	kit.quad(Materials.cloth(), [Vector3(-0.004, 0, 0.03), Vector3(0.010, 0.004, 0.0), Vector3(0.002, 0.002, -0.035), Vector3(-0.010, 0.006, -0.004)])
	var spots: Array[Transform3D] = []
	var colors: Array[Color] = []
	for i in roundi(16 * (end - start)):
		var aside := (edge - absf(_random.randfn(0.0, 0.7))) * (1.0 if _random.randf() < 0.5 else -1.0)
		spots.append(_spot(_random.randf_range(start, end), aside, _random.randf() * TAU).scaled_local(Vector3.ONE * _random.randf_range(0.8, 1.7)).translated(Vector3.UP * 0.036))
		colors.append([Color(0.62, 0.50, 0.16), Color(0.44, 0.30, 0.13), Color(0.40, 0.46, 0.18), Color(0.80, 0.22, 0.12)][_random.randi() % 4])
	_scatter(kit.mesh(), spots, colors, false)


func _stones(start: float, end: float) -> void:
	var stone := SphereMesh.new()
	stone.radius = 0.5
	stone.height = 0.7
	stone.radial_segments = 6
	stone.rings = 3
	stone.material = Materials.clay()
	var spots: Array[Transform3D] = []
	var colors: Array[Color] = []
	for i in roundi(40 * (end - start)):
		var at_side := _random.randf() < 0.75
		var aside := (edge + 0.09 - absf(_random.randfn(0.0, 0.38))) * (1.0 if _random.randf() < 0.5 else -1.0) if at_side else _random.randf_range(-1.0, 1.0) * (edge - 0.26)
		var size := _random.randf_range(0.010, 0.030) * (1.7 if at_side and _random.randf() < 0.12 else 1.0)
		spots.append(_spot(_random.randf_range(start, end), aside, _random.randf() * TAU).scaled_local(Vector3(size, size * 0.7, size * _random.randf_range(0.7, 1.4))).translated(Vector3.UP * 0.018))
		colors.append(Color(0.52, 0.42, 0.33).lerp(Color(0.72, 0.62, 0.50), _random.randf()))
	_scatter(stone, spots, colors, false)


## Leaves or petals on the road around a tree.
func fallen(around: Vector3, color: Color, count: int) -> void:
	var kit := MeshKit.new()
	kit.quad(Materials.cloth(), [Vector3(-0.004, 0, 0.03), Vector3(0.010, 0.004, 0.0), Vector3(0.002, 0.002, -0.035), Vector3(-0.010, 0.006, -0.004)])
	var spots: Array[Transform3D] = []
	var colors: Array[Color] = []
	for i in count:
		var a := _random.randf() * TAU
		var far := absf(_random.randfn(0.0, 1.9)) + 0.9
		var at := around + Vector3(cos(a) * far, 0.032, sin(a) * far)
		var near := route.curve.get_closest_point(at)
		if Vector2(at.x - near.x, at.z - near.z).length() > 2.7:
			continue
		spots.append(Transform3D(Basis(Vector3.UP, _random.randf() * TAU) * Basis(Vector3.RIGHT, _random.randf_range(-0.3, 0.3)) * _random.randf_range(0.8, 1.6), at))
		colors.append(color.lerp(color.darkened(0.4), _random.randf()))
	_scatter(kit.mesh(), spots, colors, false)


func _dust(start: float, end: float) -> void:
	var move := ParticleProcessMaterial.new()
	move.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	move.emission_box_extents = Vector3(3.2, 1.7, 7.0)
	move.gravity = Vector3(0, -0.004, 0)
	move.direction = Vector3(1, 0.2, 0)
	move.spread = 180.0
	move.initial_velocity_min = 0.02
	move.initial_velocity_max = 0.09
	var speck := QuadMesh.new()
	speck.size = Vector2(0.008, 0.008)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(1.0, 0.86, 0.62, 0.5)
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	var fade := Gradient.new()
	fade.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	var disc := GradientTexture2D.new()
	disc.gradient = fade
	disc.fill = GradientTexture2D.FILL_RADIAL
	disc.fill_from = Vector2(0.5, 0.5)
	disc.fill_to = Vector2(0.5, 0.0)
	disc.width = 32
	disc.height = 32
	material.albedo_texture = disc
	material.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	material.distance_fade_min_distance = 0.8
	material.distance_fade_max_distance = 2.0
	speck.material = material
	var dust := GPUParticles3D.new()
	dust.amount = 160
	dust.lifetime = 9.0
	dust.preprocess = 9.0
	dust.process_material = move
	dust.draw_pass_1 = speck
	dust.transform = _spot((start + end) / 2, 0.0).translated(Vector3.UP * 1.8)
	dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(dust)
