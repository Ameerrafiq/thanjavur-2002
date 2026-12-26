@tool
class_name MaligaiKadai
extends TownHouse
## The corner shop: open to the street, with a counter, shelves up to the ceiling, sacks, vegetables and a painted signboard.

const OPENING := Rect2(-2.45, 0.0, 4.9, 2.55)
const INSIDE := 2.6
const PAINT := Color(0.13, 0.40, 0.42)
const SPICE: Array[Color] = [Color(0.76, 0.22, 0.10), Color(0.92, 0.68, 0.14), Color(0.54, 0.34, 0.18), Color(0.86, 0.78, 0.58), Color(0.36, 0.44, 0.18), Color(0.60, 0.20, 0.12), Color(0.90, 0.86, 0.76)]

## Where each item of the list lies, seen from the middle of the front.
var shelves := {"Milk packet": Vector3(1.92, 0.93, 0.62), "Coriander": Vector3(-1.95, 0.66, 0.86), "Mysore pak": Vector3(0.62, 1.12, 0.20)}
## Behind the counter, for Annachi.
var keeper := Vector3(-0.45, 0.12, -0.55)
## Where the boy stands to pay.
var counter := Vector3(-0.35, 1.0, 0.45)


func _build() -> void:
	_random.seed = 77
	var kit := MeshKit.new()
	var plaster := Materials.plaster()
	var top := height()
	var holes: Array[Rect2] = [OPENING]
	for side: float in [-1.0, 1.0]:
		holes.append(Rect2(Vector2(side * width * 0.28 - WINDOW.x / 2, FLOOR_HEIGHT + 1.02), WINDOW))
	kit.wall(plaster, Rect2(-width / 2, 0, width, top), 0.0, holes, RECESS, func(y: float) -> Color: return tint.darkened(0.3) if y < 0.8 else tint)
	# the house around the room of the shop
	kit.box(plaster, Vector3(width - 0.02, top, depth - INSIDE - 0.1), _at(0, top / 2, -(depth + INSIDE + 0.1) / 2), tint, 0.04, 0.8, 0.012)
	kit.box(plaster, Vector3(width - 0.02, top - FLOOR_HEIGHT, INSIDE), _at(0, (top + FLOOR_HEIGHT) / 2, -INSIDE / 2 - 0.12), tint, 0.04, 0.8, 0.012)
	for side: float in [-1.0, 1.0]:
		kit.box(plaster, Vector3(0.24, FLOOR_HEIGHT, INSIDE), _at(side * (width / 2 - 0.12), FLOOR_HEIGHT / 2, -INSIDE / 2), tint, 0.03)
		kit.box(plaster, Vector3(0.30, top, 0.34), _at(side * (width / 2 - 0.13), top / 2, -0.11), tint.lightened(0.18), 0.035, 0.6, 0.010)
		_window(kit, Vector2(side * width * 0.28, FLOOR_HEIGHT + 1.02))
		_shade(kit, _at(side * width * 0.28, FLOOR_HEIGHT + 1.02 + WINDOW.y + 0.22, 0), WINDOW.x + 0.5)
	kit.box(plaster, Vector3(width - 0.4, 0.05, INSIDE), _at(0, FLOOR_HEIGHT - 0.03, -INSIDE / 2), LIME, 0.0)
	kit.box(plaster, Vector3(width - 0.4, 2.9, 0.06), _at(0, 1.45, -INSIDE + 0.02), Color(0.60, 0.74, 0.70), 0.0, 0.7)
	kit.box(Materials.polished(), Vector3(width - 0.3, 0.12, INSIDE + 1.2), _at(0, 0.06, -INSIDE / 2 + 0.55), RED_OXIDE, 0.03, 0.6, 0.004)
	_roof_edge(kit)
	_shutter(kit)
	_shelves(kit)
	_counter(kit)
	_vegetables(kit)
	_milk_box(kit)
	_sacks(kit)
	_hanging(kit)
	_sign(kit)
	var part := kit.commit(self)
	part.set_instance_shader_parameter("wall_top", top)
	_solid(Vector3(width, top, depth - 0.9), Vector3(0, top / 2, -(depth + 0.9) / 2))
	_solid(Vector3(width, top - 2.55, 0.9), Vector3(0, (top + 2.55) / 2, -0.45))
	_solid(Vector3(width - 0.3, 0.12, 1.2), Vector3(0, 0.06, 0.55))
	_solid(Vector3(3.5, 1.05, 0.62), Vector3(-0.35, 0.55, 0.10))
	_solid(Vector3(0.95, 1.4, 1.0), Vector3(2.0, 0.6, 0.45))
	_solid(Vector3(1.0, 1.4, 0.9), Vector3(-2.2, 0.5, 0.75))
	for side: float in [-1.0, 1.0]:
		_solid(Vector3(0.6, 2.6, 0.9), Vector3(side * (width / 2 - 0.3), 1.3, -0.45))
	if Engine.is_editor_hint():
		return
	for at: Vector3 in [Vector3(0, 2.62, -0.9), Vector3(0, 2.45, 1.0)]:
		var light := OmniLight3D.new()
		light.position = at
		light.light_color = Color(1.0, 0.80, 0.50)
		light.omni_range = 5.5
		light.set_script(preload("res://scenes/world/evening_light.gd"))
		add_child(light)


## The rolled-up steel shutter, and an awning of striped cloth.
func _shutter(kit: MeshKit) -> void:
	kit.box(Materials.iron(), Vector3(5.1, 0.34, 0.34), _at(0, 2.72, 0.12), PAINT.darkened(0.15), 0.05)
	for side: float in [-1.0, 1.0]:
		kit.box(Materials.iron(), Vector3(0.07, 2.6, 0.09), _at(side * 2.47, 1.3, 0.03), Color(0.45, 0.45, 0.43), 0.01)
	var cloth := Materials.cloth()
	var steps := 7
	for i in 26:
		var paint := Color(0.80, 0.24, 0.16) if i % 2 else Color(0.95, 0.88, 0.70)
		var a := -2.75 + i * 0.2115
		for j in steps:
			var spot := func(x: float, k: int) -> Vector3:
				var t := float(k) / steps
				return Vector3(x, 2.98 - 0.62 * t + 0.09 * sin(PI * t) + 0.012 * sin(x * 5.0), 0.05 + 1.45 * t)
			kit.quad(cloth, [spot.call(a, j + 1), spot.call(a + 0.2115, j + 1), spot.call(a + 0.2115, j), spot.call(a, j)], paint)
		kit.quad(cloth, [Vector3(a + 0.02, 2.17, 1.50), Vector3(a + 0.19, 2.17, 1.50), Vector3(a + 0.2115, 2.36, 1.50), Vector3(a, 2.36, 1.50)], paint)
	for side: float in [-1.0, 1.0]:
		kit.tube(Materials.iron(), PackedVector3Array([Vector3(side * 2.70, 1.9, 0.05), Vector3(side * 2.70, 2.36, 1.48)]), PackedFloat32Array([0.016]), IRON, 6)
	kit.tube(Materials.iron(), PackedVector3Array([Vector3(-2.75, 2.35, 1.49), Vector3(2.75, 2.35, 1.49)]), PackedFloat32Array([0.016]), IRON, 6)


## Jars, tins and packets on five shelves.
func _shelves(kit: MeshKit) -> void:
	var wood := Materials.wood()
	for i in 7:
		kit.box(wood, Vector3(0.05, 2.7, 0.36), _at(-2.55 + i * 0.85, 1.35, -INSIDE + 0.22), TEAK, 0.008)
	for row in 5:
		var y := 0.42 + row * 0.50
		kit.box(wood, Vector3(5.2, 0.035, 0.38), _at(0, y, -INSIDE + 0.22), TEAK.lightened(0.05), 0.006)
		var x := -2.42
		while x < 2.45:
			var kind := _random.randi() % 4
			var color := SPICE[_random.randi() % SPICE.size()]
			var spot := _at(x, y + 0.018, -INSIDE + 0.24)
			match kind:
				0:  # glass jar with a coloured lid
					kit.lathe(Materials.plastic(), PackedVector2Array([Vector2(0.0, 0), Vector2(0.075, 0.0), Vector2(0.082, 0.16), Vector2(0.06, 0.20)]), spot, color, 12)
					kit.lathe(Materials.plastic(), PackedVector2Array([Vector2(0.066, 0.20), Vector2(0.066, 0.24), Vector2(0.0, 0.245)]), spot, [Color(0.76, 0.16, 0.12), Color(0.16, 0.36, 0.60), Color(0.90, 0.72, 0.16)][_random.randi() % 3], 12)
					x += 0.19
				1:  # tin
					kit.lathe(Materials.iron(), PackedVector2Array([Vector2(0.0, 0), Vector2(0.07, 0.0), Vector2(0.07, 0.09)]), spot, color.lightened(0.2), 12)
					kit.lathe(Materials.iron(), PackedVector2Array([Vector2(0.07, 0.09), Vector2(0.07, 0.19), Vector2(0.0, 0.195)]), spot, color.darkened(0.2), 12)
					x += 0.165
				_:  # packets in a row
					var wide := _random.randf_range(0.09, 0.15)
					var tall := _random.randf_range(0.18, 0.32)
					var paint: Color = [Color(0.84, 0.20, 0.16), Color(0.94, 0.76, 0.18), Color(0.18, 0.44, 0.66), Color(0.24, 0.56, 0.30), Color(0.90, 0.88, 0.82), Color(0.82, 0.42, 0.58)][_random.randi() % 6]
					for k in 1 + _random.randi() % 3:
						kit.box(Materials.clay(), Vector3(wide - 0.008, tall, 0.10), spot * Transform3D(Basis(Vector3.UP, _random.randf_range(-0.08, 0.08)), Vector3(0, tall / 2, 0.02)), paint, 0.008)
						kit.box(Materials.clay(), Vector3(wide * 0.7, tall * 0.30, 0.104), spot * _at(0, tall * 0.60, 0.024), Color(0.96, 0.92, 0.80) if paint.get_luminance() < 0.6 else Color(0.70, 0.16, 0.14), 0.004)
						x += wide
						spot = _at(x, y + 0.018, -INSIDE + 0.24)
					x += 0.03


func _counter(kit: MeshKit) -> void:
	var wood := Materials.wood()
	kit.box(wood, Vector3(3.4, 0.86, 0.50), _at(-0.35, 0.55, 0.05), PAINT, 0.02)
	for i in 5:
		kit.box(wood, Vector3(0.56, 0.60, 0.03), _at(-1.69 + i * 0.67, 0.55, 0.31), PAINT.lightened(0.10), 0.015)
	kit.box(wood, Vector3(3.6, 0.05, 0.66), _at(-0.35, 1.0, 0.09), TEAK.lightened(0.08), 0.014)
	# glass case with sweets
	kit.box(wood, Vector3(0.94, 0.03, 0.40), _at(0.86, 1.04, 0.06), DARK_TEAK, 0.006)
	for tray in 3:
		var sweet: Color = [Color(0.92, 0.64, 0.20), Color(0.90, 0.46, 0.12), Color(0.94, 0.90, 0.82)][tray]
		for n in 12:
			kit.box(Materials.clay(), Vector3(0.050, 0.040, 0.050), Transform3D(Basis(Vector3.UP, _random.randf_range(-0.2, 0.2)), Vector3(1.12 - tray * 0.0 + (n % 4) * 0.055 - 0.12, 1.08 + tray * 0.13, -0.02 + (n / 4) * 0.055)), sweet, 0.010)
		kit.box(Materials.iron(), Vector3(0.40, 0.008, 0.28), _at(1.10, 1.056 + tray * 0.13, 0.03), Color(0.78, 0.78, 0.76), 0.002)
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		kit.box(wood, Vector3(0.022, 0.44, 0.022), _at(1.10 + corner.x * 0.215, 1.26, 0.03 + corner.y * 0.15), DARK_TEAK, 0.004)
	kit.box(wood, Vector3(0.47, 0.025, 0.34), _at(1.10, 1.48, 0.03), DARK_TEAK, 0.006)
	# weighing scale with brass pans
	var foot := Vector3(-1.25, 1.025, 0.05)
	kit.box(Materials.iron(), Vector3(0.30, 0.04, 0.14), Transform3D(Basis(), foot + Vector3.UP * 0.02), Color(0.20, 0.32, 0.24), 0.01)
	kit.tube(Materials.iron(), PackedVector3Array([foot, foot + Vector3.UP * 0.34]), PackedFloat32Array([0.014]), Color(0.20, 0.32, 0.24), 8)
	kit.tube(Materials.brass(), PackedVector3Array([foot + Vector3(-0.26, 0.31, 0), foot + Vector3(0, 0.345, 0), foot + Vector3(0.26, 0.33, 0)]), PackedFloat32Array([0.010]), Color(0.80, 0.58, 0.25), 7)
	for side: float in [-1.0, 1.0]:
		var hang := foot + Vector3(side * 0.26, 0.32 + side * 0.01, 0)
		var pan := hang + Vector3.DOWN * 0.20
		for k in 3:
			var a := TAU * k / 3
			kit.tube(Materials.brass(), PackedVector3Array([hang, pan + Vector3(cos(a), 0, sin(a)) * 0.10]), PackedFloat32Array([0.002]), Color(0.80, 0.58, 0.25), 3)
		kit.lathe(Materials.brass(), PackedVector2Array([Vector2(0.0, -0.025), Vector2(0.07, -0.02), Vector2(0.11, 0.0), Vector2(0.105, 0.0), Vector2(0.0, -0.02)]), Transform3D(Basis(), pan), Color(0.86, 0.64, 0.28), 18)
	# toffee jars at the height of a child
	for i in 3:
		var spot := _at(-0.02 - i * 0.24, 1.025, 0.24)
		kit.lathe(Materials.plastic(), PackedVector2Array([Vector2(0.0, 0), Vector2(0.09, 0.0), Vector2(0.10, 0.04), Vector2(0.10, 0.17), Vector2(0.07, 0.21)]), spot, [Color(0.92, 0.52, 0.16), Color(0.86, 0.26, 0.34), Color(0.44, 0.66, 0.26)][i], 16)
		kit.lathe(Materials.iron(), PackedVector2Array([Vector2(0.076, 0.21), Vector2(0.076, 0.24), Vector2(0.0, 0.25)]), spot, Color(0.76, 0.14, 0.12), 16)


## Baskets on a slanted rack: tomatoes, onions, green chillies, limes.
func _vegetables(kit: MeshKit) -> void:
	var wood := Materials.wood()
	for side: float in [-1.0, 1.0]:
		kit.box(wood, Vector3(0.05, 0.62, 0.05), _at(-2.2 + side * 0.45, 0.40, 0.48), TEAK, 0.008)
		kit.box(wood, Vector3(0.05, 0.36, 0.05), _at(-2.2 + side * 0.45, 0.28, 1.05), TEAK, 0.008)
	kit.box(wood, Vector3(1.0, 0.04, 0.78), Transform3D(Basis(Vector3.RIGHT, 0.38), Vector3(-2.2, 0.60, 0.76)), TEAK, 0.008)
	var spots: Array[Vector3] = [Vector3(-2.45, 0.70, 0.58), Vector3(-2.45, 0.56, 0.95), Vector3(-1.95, 0.56, 0.98)]
	for n in 3:
		var at := Transform3D(Basis(Vector3.RIGHT, 0.38), spots[n])
		kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.15, 0.0), Vector2(0.20, 0.09), Vector2(0.21, 0.09), Vector2(0.19, 0.11), Vector2(0.14, 0.03), Vector2(0.0, 0.03)]), at, Color(0.66, 0.48, 0.26), 18)
		var paint: Color = [Color(0.84, 0.18, 0.10), Color(0.66, 0.26, 0.34), Color(0.46, 0.66, 0.16)][n]
		for i in 30:
			var a := i * 2.4
			var far := 0.030 * sqrt(float(i))
			kit.lathe(Materials.polished(), PackedVector2Array([Vector2(0, -0.026), Vector2(0.026, -0.012), Vector2(0.030, 0.006), Vector2(0.016, 0.026), Vector2(0, 0.028)]),
				at * _at(cos(a) * far, 0.10 + 0.05 * (1.0 - far / 0.17), sin(a) * far), paint.lerp(paint.darkened(0.25), _random.randf()), 8)


## A red ice box for the milk.
func _milk_box(kit: MeshKit) -> void:
	kit.box(Materials.plastic(), Vector3(0.80, 0.62, 0.62), _at(2.0, 0.46, 0.60), Color(0.78, 0.14, 0.12), 0.05)
	kit.box(Materials.plastic(), Vector3(0.84, 0.08, 0.66), _at(2.0, 0.80, 0.60), Color(0.94, 0.92, 0.88), 0.03)
	kit.box(Materials.plastic(), Vector3(0.42, 0.20, 0.01), _at(2.0, 0.48, 0.915), Color(0.95, 0.93, 0.88), 0.004)
	var milk := Goods.milk()
	for i in 5:
		var copy := MeshInstance3D.new()
		copy.mesh = (milk.get_child(0) as MeshInstance3D).mesh
		copy.transform = Transform3D(Basis(Vector3.UP, 0.2 * i) * Basis(Vector3.RIGHT, -PI / 2 + 0.05), Vector3(1.74 + i * 0.10, 0.87 + (i % 2) * 0.012, 0.55))
		add_child(copy)
	milk.free()


func _sacks(kit: MeshKit) -> void:
	for i in 4:
		var at := _at(-1.35 + i * 0.52, 0.12, 0.60 + (i % 2) * 0.06)
		kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.17, 0.0), Vector2(0.205, 0.10), Vector2(0.20, 0.27), Vector2(0.215, 0.34), Vector2(0.20, 0.36), Vector2(0.18, 0.33)]), at, Color(0.72, 0.60, 0.42), 16)
		kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.185, 0.32), Vector2(0.12, 0.36), Vector2(0.05, 0.40), Vector2(0.0, 0.41)]), at, [Color(0.92, 0.89, 0.80), Color(0.90, 0.62, 0.18), Color(0.44, 0.52, 0.24), Color(0.60, 0.26, 0.14)][i], 16)


## A bunch of bananas, strings of small packets, and tube light.
func _hanging(kit: MeshKit) -> void:
	kit.tube(Materials.bark(), PackedVector3Array([Vector3(-1.95, 2.5, 0.2), Vector3(-1.95, 1.45, 0.22)]), PackedFloat32Array([0.018, 0.026]), Color(0.60, 0.70, 0.36), 7)
	for i in 54:
		var a := i * 2.4
		var y := 2.25 - i * 0.0135
		var out := Vector3(cos(a), 0, sin(a))
		var from := Vector3(-1.95, y, 0.21) + out * 0.03
		kit.tube(Materials.polished(), PackedVector3Array([from, from + out * 0.07 + Vector3.UP * 0.005, from + out * 0.105 + Vector3.UP * 0.07]), PackedFloat32Array([0.012, 0.018, 0.007]), Color(0.93, 0.76, 0.18).lerp(Color(0.62, 0.70, 0.22), _random.randf() * 0.5), 6)
	for line in 7:
		var x := -1.35 + line * 0.52
		var paint: Color = [Color(0.86, 0.20, 0.18), Color(0.18, 0.52, 0.36), Color(0.94, 0.78, 0.20), Color(0.24, 0.40, 0.74), Color(0.90, 0.44, 0.62), Color(0.95, 0.92, 0.84), Color(0.80, 0.36, 0.12)][line]
		for n in 7:
			kit.box(Materials.plastic(), Vector3(0.075, 0.095, 0.010), Transform3D(Basis(Vector3.UP, _random.randf_range(-0.5, 0.5)), Vector3(x, 2.46 - n * 0.102, 0.34)), paint if n % 2 else paint.lightened(0.12), 0.003)
	kit.box(Materials.lamp(), Vector3(1.25, 0.04, 0.05), _at(0, 2.90, -1.0), Color(0.95, 0.98, 0.92), 0.015)


## A hand-painted board over the shop.
func _sign(kit: MeshKit) -> void:
	kit.box(Materials.wood(), Vector3(5.3, 0.92, 0.08), _at(0, 3.62, 0.20), DARK_TEAK, 0.02)
	kit.box(Materials.polished(), Vector3(5.14, 0.76, 0.03), _at(0, 3.62, 0.25), Color(0.94, 0.76, 0.22), 0.01)
	kit.box(Materials.polished(), Vector3(5.14, 0.10, 0.036), _at(0, 3.30, 0.25), Color(0.70, 0.12, 0.10), 0.006)
	add_child(painted("ஸ்ரீ முருகன் மளிகை", Vector3(0, 3.72, 0.275), 0.40, Color(0.66, 0.08, 0.08), Paper.tamil()))
	add_child(painted("SRI MURUGAN MALIGAI STORE", Vector3(0, 3.45, 0.275), 0.19, Color(0.10, 0.20, 0.42), Paper.serif()))


## Painted letters, "high" metres tall.
static func painted(text: String, at: Vector3, high: float, color: Color, font: Font) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.font = font
	label.font_size = 96
	label.pixel_size = high / 96.0
	label.modulate = color
	label.outline_size = 0
	label.shaded = true
	label.double_sided = false
	label.alpha_cut = Label3D.ALPHA_CUT_DISABLED
	label.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	label.position = at
	return label
