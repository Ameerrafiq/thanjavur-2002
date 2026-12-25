@tool
class_name StreetDetails
extends Node3D
## The small things that make a corner look lived in: water pots, a bicycle, a tulsi plant, wires,
## a washing line, grass, stones, fallen leaves and dust in the light.
## Places are in metres from the wall at the start of the lane (x) and sideways from its middle (y); right is positive.

## The route begins this far from the wall.
const ROUTE_START := 1.5

@export var route: Path3D
@export var from := 3.0
@export var to := 16.0

var _random := RandomNumberGenerator.new()


func _ready() -> void:
	if not route:
		return
	_random.seed = 2002
	var kit := MeshKit.new()
	_water_pots(kit)
	_tulsi(kit, _spot(12.75, -2.55))
	_bicycle(kit, _spot(8.2, 2.32, 0.10))
	_wires(kit)
	_washing_line(kit)
	kit.commit(self)
	_block(Vector3(0.42, 0.6, 1.75), _spot(8.2, 2.40, 0.10))
	_block(Vector3(0.46, 0.5, 0.46), _spot(12.75, -2.55))
	_block(Vector3(0.50, 0.36, 0.62), _spot(6.93, -2.25))
	_grass()
	_stones()
	_fallen_leaves(_spot(13.0, 3.0).origin)
	_dust()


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


func _water_pots(kit: MeshKit) -> void:
	var pot := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.09, 0.005), Vector2(0.155, 0.07), Vector2(0.18, 0.15), Vector2(0.16, 0.24), Vector2(0.09, 0.29),
		Vector2(0.065, 0.32), Vector2(0.07, 0.345), Vector2(0.105, 0.37), Vector2(0.10, 0.375), Vector2(0.06, 0.35), Vector2(0.05, 0.30)])
	var places: Array[Vector2] = [Vector2(6.75, -2.42), Vector2(7.12, -2.30), Vector2(6.92, -2.02)]
	var colors: Array[Color] = [Color(0.72, 0.20, 0.16), Color(0.16, 0.36, 0.58), Color(0.78, 0.58, 0.14)]
	for i in places.size():
		kit.lathe(Materials.plastic(), pot, _spot(places[i].x, places[i].y).translated(Vector3.UP * 0.02), colors[i], 22)
	kit.lathe(Materials.brass(), pot, _spot(11.3, -2.95).translated(Vector3.UP * 0.45), Color(0.82, 0.60, 0.28), 22)


func _tulsi(kit: MeshKit, at: Transform3D) -> void:
	kit.box(Materials.plaster(), Vector3(0.46, 0.10, 0.46), at.translated_local(Vector3(0, 0.05, 0)), Color(0.86, 0.80, 0.70), 0.025)
	kit.box(Materials.plaster(), Vector3(0.34, 0.50, 0.34), at.translated_local(Vector3(0, 0.33, 0)), Color(0.70, 0.30, 0.22), 0.025)
	kit.box(Materials.plaster(), Vector3(0.46, 0.09, 0.46), at.translated_local(Vector3(0, 0.62, 0)), Color(0.90, 0.86, 0.76), 0.03)
	for i in 70:
		var a := _random.randf() * TAU
		var up := _random.randf_range(0.68, 1.16)
		var out := _random.randf_range(0.02, 0.17) * (1.2 - absf(up - 0.92) * 1.6)
		var center := at * Vector3(cos(a) * out, up, sin(a) * out)
		var side := Vector3(-sin(a), _random.randf_range(-0.3, 0.3), cos(a)).normalized() * 0.022
		var tip := Vector3(cos(a), _random.randf_range(-0.1, 0.7), sin(a)).normalized() * 0.06
		kit.quad(Materials.clay(), [center - side * 0.4, center + tip * 0.5 - side, center + tip, center + tip * 0.5 + side],
			Color(0.20, 0.32, 0.13).lerp(Color(0.38, 0.46, 0.20), _random.randf()))
	kit.tube(Materials.wood(), PackedVector3Array([at * Vector3(0, 0.62, 0), at * Vector3(0.01, 1.05, 0)]), PackedFloat32Array([0.012, 0.005]), Color(0.36, 0.26, 0.18), 6)


func _bicycle(kit: MeshKit, at: Transform3D) -> void:
	# Stands along the lane and leans against the porch on its right.
	at = at * Transform3D(Basis(Vector3.BACK, deg_to_rad(-9.0)), Vector3.ZERO)
	var paint := Color(0.06, 0.09, 0.08)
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


func _wires(kit: MeshKit) -> void:
	var black := Color(0.07, 0.07, 0.07)
	var pole := _spot(6.70, 3.35).origin + Vector3.UP * 4.85  # Lamp1
	for k in 3:
		_hang(kit, pole + Vector3.UP * k * 0.13, _spot(22.0, -3.35).origin + Vector3.UP * (4.85 + k * 0.13), 0.45 + 0.08 * k, 0.008, black)
	_hang(kit, pole, _spot(9.0, -3.55).origin + Vector3.UP * 3.75, 0.35, 0.007, black)
	_hang(kit, pole, _spot(8.2, 3.45).origin + Vector3.UP * 5.6, 0.18, 0.007, black)


func _washing_line(kit: MeshKit) -> void:
	# From window to window on the upper floor of the blue house, above the porch roof.
	var a := _spot(7.35, 3.05).origin + Vector3.UP * 5.25
	var b := _spot(11.2, 3.05).origin + Vector3.UP * 5.25
	_hang(kit, a, b, 0.10, 0.005, Color(0.75, 0.70, 0.60))
	var across := (b - a).normalized()
	var out := across.cross(Vector3.UP)
	var cloths: Array = [[0.10, 0.75, 1.05, Color(0.80, 0.42, 0.14)], [0.36, 0.42, 0.55, Color(0.90, 0.87, 0.80)], [0.52, 0.50, 0.62, Color(0.32, 0.46, 0.55)], [0.70, 0.85, 0.92, Color(0.62, 0.16, 0.26)]]
	for cloth: Array in cloths:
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
				var color: Color = cloth[3]
				if long > 0.9 and j == 5:
					color = Color(0.85, 0.66, 0.24)  # golden border of a sari
				kit.quad(_cloth(), points, color)


func _cloth() -> StandardMaterial3D:
	var cloth := Materials._standard("cloth", 0.9)
	cloth.cull_mode = BaseMaterial3D.CULL_DISABLED
	cloth.backlight_enabled = true
	cloth.backlight = Color(0.25, 0.2, 0.15)
	return cloth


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
	if not shadow:
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part)


func _grass() -> void:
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
	var material: ShaderMaterial = Materials.leaves().duplicate()
	material.set_shader_parameter("use_leaf", false)
	material.set_shader_parameter("roundness", 0.0)
	material.set_shader_parameter("sway", 0.02)
	tuft.surface_set_material(0, material)
	var spots: Array[Transform3D] = []
	var colors: Array[Color] = []
	for i in 420:
		var along := _random.randf_range(from, to)
		var side := 1.0 if _random.randf() < 0.5 else -1.0
		var clump := sin(along * 2.7 + side * 2.0) + sin(along * 1.1)
		if clump < -0.2 and _random.randf() < 0.85:
			continue
		var aside := side * (2.66 - absf(_random.randfn(0.0, 0.10)))
		spots.append(_spot(along, aside, _random.randf() * TAU).scaled_local(Vector3.ONE * _random.randf_range(0.35, 1.0)).translated(Vector3.UP * 0.01))
		colors.append(Color(0.34, 0.42, 0.16).lerp(Color(0.62, 0.54, 0.28), _random.randf()))
	_scatter(tuft, spots, colors)


func _stones() -> void:
	var stone := SphereMesh.new()
	stone.radius = 0.5
	stone.height = 0.7
	stone.radial_segments = 8
	stone.rings = 4
	stone.material = Materials.clay()
	var spots: Array[Transform3D] = []
	var colors: Array[Color] = []
	for i in 520:
		var edge := _random.randf() < 0.75
		var aside := (2.75 - absf(_random.randfn(0.0, 0.38))) * (1.0 if _random.randf() < 0.5 else -1.0) if edge else _random.randf_range(-2.4, 2.4)
		var size := _random.randf_range(0.010, 0.030) * (1.7 if edge and _random.randf() < 0.12 else 1.0)
		spots.append(_spot(_random.randf_range(from, to), aside, _random.randf() * TAU).scaled_local(Vector3(size, size * 0.7, size * _random.randf_range(0.7, 1.4))).translated(Vector3.UP * 0.018))
		colors.append(Color(0.52, 0.42, 0.33).lerp(Color(0.72, 0.62, 0.50), _random.randf()))
	_scatter(stone, spots, colors)


func _fallen_leaves(around: Vector3) -> void:
	var kit := MeshKit.new()
	kit.quad(_cloth(), [Vector3(-0.004, 0, 0.03), Vector3(0.010, 0.004, 0.0), Vector3(0.002, 0.002, -0.035), Vector3(-0.010, 0.006, -0.004)])
	var spots: Array[Transform3D] = []
	var colors: Array[Color] = []
	for i in 420:
		var a := _random.randf() * TAU
		var far := absf(_random.randfn(0.0, 1.9)) + 0.9
		var at := around + Vector3(cos(a) * far, 0.032, sin(a) * far)
		var near := route.curve.get_closest_point(at)
		if Vector2(at.x - near.x, at.z - near.z).length() > 2.7:
			continue
		spots.append(Transform3D(Basis(Vector3.UP, _random.randf() * TAU) * Basis(Vector3.RIGHT, _random.randf_range(-0.3, 0.3)) * _random.randf_range(0.8, 1.6), at))
		colors.append(Color(0.62, 0.50, 0.16).lerp(Color(0.40, 0.26, 0.12), _random.randf()))
	_scatter(kit.mesh(), spots, colors, false)


func _dust() -> void:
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
	dust.transform = _spot((from + to) / 2, 0.0).translated(Vector3.UP * 1.8)
	dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(dust)
