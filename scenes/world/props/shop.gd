@tool
class_name Shop
extends StaticBody3D
## A shop of the bazaar, grown by rules: a bay that is open to the street, a painted board, upper floors with windows or a
## balcony, and a parapet. "sells" says what lies inside. +Z is the front, the origin is the middle of the doorstep.

enum Kind { CLOSED, CLOTH, TAILOR, CYCLES, RADIOS, TEA, VESSELS, BOOKS, MEDICINE, FANCY, STUDIO, PHONE, CAKES, SWEETS, SALON, BANK, POLICE }

const BAY := 2.55       ## height of the opening
const GROUND := 3.05    ## to the top of the beam
const UPPER := 3.0
const DEEP := 2.3       ## of the room behind the opening
const DEPTH := 6.0
const STEP := 0.16
const BRIGHT: Array[Color] = [Color(0.86, 0.20, 0.18), Color(0.16, 0.50, 0.40), Color(0.95, 0.76, 0.20), Color(0.22, 0.40, 0.72), Color(0.90, 0.42, 0.62), Color(0.95, 0.92, 0.84), Color(0.82, 0.40, 0.14), Color(0.48, 0.24, 0.56)]

var sells := Kind.CLOSED
var tamil := ""
var english := ""
var width := 5.0
var floors := 1
var tint := Color(0.86, 0.74, 0.56)
var paint := Color(0.16, 0.36, 0.52)
## Where the shopkeeper stands or sits, seen from the doorstep.
var keeper := Vector3(-0.6, STEP, -0.9)

var _grammar := ShapeGrammar.new()
var _kit: MeshKit = _grammar.kit
var _random := RandomNumberGenerator.new()


static func make(what: Kind, name_tamil: String, name_english: String, wide: float, stories: int, wall: Color, wood: Color) -> Shop:
	var made := Shop.new()
	made.sells = what
	made.tamil = name_tamil
	made.english = name_english
	made.width = wide
	made.floors = stories
	made.tint = wall
	made.paint = wood
	return made


func _ready() -> void:
	_random.seed = hash(english + str(width))
	_grammar.random = _random
	_rules()
	var parts: Array = [[&"bay", GROUND], [&"board", 0.95]]
	for i in floors - 1:
		parts.append([&"balcony" if i == 0 and _random.randf() < 0.5 and width > 4.6 else &"storey", UPPER])
	parts.append([&"parapet", 0.85])
	_grammar.stack(Transform3D(), Vector3(width, height() + 0.85, 0), parts)
	if sells != Kind.CLOSED:
		_room()
		match sells:
			Kind.CLOTH: _cloth()
			Kind.TAILOR: _tailor()
			Kind.CYCLES: _cycles()
			Kind.RADIOS: _radios()
			Kind.TEA: _tea()
			Kind.VESSELS: _vessels()
			Kind.BOOKS: _books()
			Kind.MEDICINE: _medicine()
			Kind.FANCY: _fancy()
			Kind.STUDIO: _studio()
			Kind.PHONE: _phone()
			Kind.CAKES: _cakes()
			Kind.SWEETS: _sweets()
			Kind.SALON: _salon()
			Kind.BANK: _bank()
			Kind.POLICE: _police()
	_grammar.commit(self, 34.0).set_instance_shader_parameter("wall_top", height())
	var solid := height() - GROUND + 0.5
	if sells == Kind.CLOSED:
		_solid(Vector3(width, height(), DEPTH), Vector3(0, height() / 2, -DEPTH / 2))
	else:
		_solid(Vector3(width, solid, DEPTH), Vector3(0, BAY + solid / 2, -DEPTH / 2))
		_solid(Vector3(width, BAY, DEPTH - DEEP), Vector3(0, BAY / 2, -(DEPTH + DEEP) / 2))
		for side: float in [-1.0, 1.0]:
			_solid(Vector3(0.36, BAY, DEEP), Vector3(side * (width / 2 - 0.18), BAY / 2, -DEEP / 2))
	_solid(Vector3(width - 0.2, STEP, 0.7), Vector3(0, STEP / 2, 0.25))


func height() -> float:
	return GROUND + 0.95 + (floors - 1) * UPPER


func _rules() -> void:
	var wall := Materials.plaster()
	var iron := Materials.iron()
	var pale := tint.lightened(0.22)
	_grammar.rule(&"bay", func(at: Transform3D, size: Vector3, _data: Variant) -> void:
		for side: float in [-1.0, 1.0]:
			_kit.box(wall, Vector3(0.36, size.y, 0.40), at * _at(side * (size.x / 2 - 0.18), size.y / 2, -0.06), pale, 0.03, 0.7, 0.008)
			_kit.box(wall, Vector3(0.44, 0.30, 0.48), at * _at(side * (size.x / 2 - 0.18), 0.15, -0.06), paint.darkened(0.2), 0.03)
		_kit.box(wall, Vector3(size.x, size.y - BAY, 0.44), at * _at(0, (size.y + BAY) / 2, -0.06), pale, 0.03, 0.8, 0.008)
		_kit.box(Materials.polished(), Vector3(size.x - 0.2, STEP, DEEP + 0.7), at * _at(0, STEP / 2, -DEEP / 2 + 0.30), TownHouse.RED_OXIDE if _random.randf() < 0.5 else Color(0.46, 0.50, 0.48), 0.03, 0.8, 0.004)
		var opening := size.x - 0.72
		for side: float in [-1.0, 1.0]:
			_kit.box(iron, Vector3(0.06, BAY, 0.09), at * _at(side * opening / 2, BAY / 2, 0.06), Color(0.42, 0.42, 0.40), 0.008)
		_kit.lathe(iron, PackedVector2Array([Vector2(0.17, -opening / 2), Vector2(0.17, opening / 2)]), at * Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(0, BAY + 0.10, 0.10)), paint.darkened(0.1), 14)
		if sells == Kind.CLOSED:  # the steel shutter is down
			var bars := roundi((BAY - STEP) / 0.085)
			for i in bars:
				_kit.box(iron, Vector3(opening, 0.080, 0.035), at * Transform3D(Basis(Vector3.RIGHT, 0.32), Vector3(0, STEP + (i + 0.5) * 0.085, 0.02)), paint.lerp(Color(0.52, 0.50, 0.47), 0.22 + 0.14 * sin(i * 2.7)), 0.0)
			_kit.box(iron, Vector3(opening, 0.09, 0.06), at * _at(0, STEP + 0.05, 0.05), paint.darkened(0.3), 0.012)
			for side: float in [-1.0, 1.0]:
				_kit.box(Materials.brass(), Vector3(0.07, 0.09, 0.04), at * _at(side * opening * 0.36, STEP + 0.12, 0.10), Color(0.80, 0.62, 0.30), 0.012))
	_grammar.rule(&"board", func(at: Transform3D, size: Vector3, _data: Variant) -> void:
		_mass(at, size)
		_awning(at)
		_board(at * _at(0, 0.44, 0.20), Vector2(size.x - 0.30, 0.86)))
	_grammar.rule(&"storey", func(at: Transform3D, size: Vector3, _data: Variant) -> void:
		_mass(at, size)
		_grammar.repeat(at, size, &"window", 1.9)
		_kit.box(wall, Vector3(size.x + 0.10, 0.14, 0.16), at * _at(0, 0.05, 0.02), pale, 0.03))
	_grammar.rule(&"balcony", func(at: Transform3D, size: Vector3, _data: Variant) -> void:
		_mass(at, size)
		_grammar.repeat(at, size, &"window", 1.9)
		_kit.box(wall, Vector3(size.x, 0.13, 1.05), at * _at(0, 0.0, 0.50), pale, 0.03, 0.8, 0.006)
		var rail := size.x - 0.16
		for i in roundi(rail / 0.13) + 1:
			_kit.box(iron, Vector3(0.018, 0.86, 0.018), at * _at(-rail / 2 + i * rail / roundi(rail / 0.13), 0.48, 0.98), paint, 0.0)
		for y: float in [0.12, 0.92]:
			_kit.box(iron, Vector3(rail, 0.045, 0.045), at * _at(0, y, 0.98), paint, 0.008)
			for side: float in [-1.0, 1.0]:
				_kit.box(iron, Vector3(0.045, 0.045, 1.0), at * _at(side * rail / 2, y, 0.50), paint, 0.008)
		if _random.randf() < 0.7:  # washing over the rail
			for i in 3:
				var x := (i - 1) * rail * 0.3
				_grammar.kit.quad(Materials.cloth(), [at * Vector3(x - 0.36, 0.18, 1.03), at * Vector3(x + 0.36, 0.22, 1.03), at * Vector3(x + 0.36, 0.95, 1.01), at * Vector3(x - 0.36, 0.95, 1.01)], BRIGHT[_random.randi() % BRIGHT.size()]))
	_grammar.rule(&"window", func(at: Transform3D, size: Vector3, _data: Array) -> void:
		var wide := minf(size.x * 0.62, 1.05)
		_kit.box(Materials.window(), Vector3(wide, 1.25, 0.02), at * _at(0, 1.60, 0.012), Color(1.0, 0.78, 0.46) if _random.randf() < 0.6 else Color(0.5, 0.5, 0.55), 0.0)
		for side: float in [-1.0, 1.0]:
			_kit.box(wall, Vector3(0.10, 1.45, 0.10), at * _at(side * (wide / 2 + 0.05), 1.60, 0.04), pale, 0.015)
			var open := _random.randf_range(0.2, 1.7)
			var leaf := at * _at(side * wide / 2, 1.60, 0.06) * Transform3D(Basis(Vector3.UP, side * open), Vector3.ZERO) * _at(-side * wide / 4, 0, 0)
			_kit.box(Materials.wood(), Vector3(wide / 2, 1.24, 0.035), leaf, paint.lightened(0.15), 0.008)
			for i in 5:
				_kit.box(Materials.wood(), Vector3(wide / 2 - 0.12, 0.10, 0.05), leaf * _at(0, -0.46 + i * 0.22, 0), paint.darkened(0.12), 0.0)
		_kit.box(wall, Vector3(wide + 0.36, 0.09, 0.44), at * _at(0, 2.42, 0.20), pale, 0.02)
		_kit.box(wall, Vector3(wide + 0.26, 0.08, 0.20), at * _at(0, 0.90, 0.08), pale, 0.02)
		for i in 5:
			_kit.box(iron, Vector3(0.014, 1.24, 0.014), at * _at(-wide / 2 + (i + 0.5) * wide / 5, 1.60, 0.045), Color(0.15, 0.15, 0.15), 0.0))
	var style := _random.randi() % 3
	_grammar.rule(&"parapet", func(at: Transform3D, size: Vector3, _data: Variant) -> void:
		_kit.box(wall, Vector3(size.x + 0.24, 0.16, DEPTH + 0.2), at * _at(0, 0.06, -DEPTH / 2 + 0.10), pale, 0.05, 0.8, 0.008)
		for side: float in [-1.0, 1.0]:
			_kit.box(wall, Vector3(0.14, 0.72, DEPTH), at * _at(side * (size.x / 2 - 0.07), 0.45, -DEPTH / 2), tint, 0.03, 0.8, 0.008)
		if style == 0:
			_kit.box(wall, Vector3(size.x, 0.74, 0.14), at * _at(0, 0.45, -0.07), tint, 0.03, 0.8, 0.008)
			_kit.box(wall, Vector3(size.x + 0.08, 0.10, 0.24), at * _at(0, 0.84, -0.07), pale, 0.03)
		elif style == 1:  # a stepped gable with the year
			for i in 3:
				_kit.box(wall, Vector3(size.x * (1.0 - i * 0.28), 0.42, 0.16), at * _at(0, 0.30 + i * 0.40, -0.07), tint if i % 2 == 0 else pale, 0.03)
			_grammar.kit.lathe(wall, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.24, 0.0), Vector2(0.24, 0.05), Vector2(0.0, 0.06)]), at * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0.76, 0.0)), paint.lightened(0.3), 16)
		else:
			_kit.box(wall, Vector3(size.x, 0.10, 0.18), at * _at(0, 0.84, -0.07), pale, 0.03)
			for i in roundi(size.x / 0.24):
				_grammar.copy(_baluster(), at * _at(-size.x / 2 + (i + 0.5) * size.x / roundi(size.x / 0.24), 0.14, -0.07), pale))


## The body of the house behind a floor.
func _mass(at: Transform3D, size: Vector3) -> void:
	_kit.box(Materials.plaster(), Vector3(size.x, size.y, DEPTH), at * _at(0, size.y / 2, -DEPTH / 2), tint, 0.03, 0.9, 0.012)


func _room() -> void:
	var wall := Materials.plaster()
	var back: Color = [Color(0.62, 0.76, 0.70), Color(0.80, 0.78, 0.66), Color(0.64, 0.72, 0.82), Color(0.86, 0.70, 0.62)][_random.randi() % 4]
	# a little smaller than the walls outside: two walls in one place would flicker through each other
	var clean := Materials.room()
	back = back.lightened(0.25)
	_kit.box(clean, Vector3(width - 0.1, GROUND - 0.02, DEPTH - DEEP - 0.1), _at(0, GROUND / 2, -(DEPTH + DEEP) / 2 + 0.05), back, 0.0, 0.9)
	_kit.box(wall, Vector3(width - 0.04, GROUND, 0.1), _at(0, GROUND / 2, -DEPTH + 0.05), tint, 0.0, 0.9)
	for side: float in [-1.0, 1.0]:
		_kit.box(wall, Vector3(0.24, GROUND, DEPTH), _at(side * (width / 2 - 0.12), GROUND / 2, -DEPTH / 2), tint, 0.0, 0.9)
		_kit.box(clean, Vector3(0.02, BAY + 0.1, DEEP - 0.3), _at(side * (width / 2 - 0.245), BAY / 2, -DEEP / 2 - 0.13), back, 0.0)
	_kit.box(clean, Vector3(width - 0.4, 0.05, DEEP), _at(0, BAY + 0.12, -DEEP / 2), Color(0.90, 0.88, 0.80), 0.0)
	_kit.box(Materials.lamp(), Vector3(1.2, 0.04, 0.05), _at(0, BAY + 0.02, -DEEP + 0.5), Color(0.92, 0.97, 1.0), 0.012)
	if Engine.is_editor_hint():
		return
	var light := OmniLight3D.new()
	light.position = Vector3(0, BAY - 0.25, -0.5)
	light.light_color = Color(1.0, 0.88, 0.68) if hash(english) % 2 else Color(0.90, 0.95, 1.0)
	light.omni_range = 5.5
	light.set_script(preload("res://scenes/world/evening_light.gd"))
	add_child(light)


## Striped cloth, or a sheet of ribbed iron on two rods.
func _awning(at: Transform3D) -> void:
	var wide := width - 0.3
	if sells == Kind.CLOSED:
		return
	if hash(english) % 3 == 0:
		var ribs := roundi(wide / 0.11)
		for i in ribs:
			var tilt := Basis(Vector3.RIGHT, 0.26) * Basis(Vector3.BACK, 0.5 if i % 2 else -0.5)
			_kit.box(Materials.iron(), Vector3(0.125, 0.012, 1.55), at * Transform3D(tilt, Vector3(-wide / 2 + (i + 0.5) * wide / ribs, -0.24, 0.92)), Color(0.56, 0.44, 0.36).lerp(Color(0.62, 0.62, 0.60), _random.randf()), 0.0)
	else:
		var stripes := roundi(wide / 0.22)
		var second := Color(0.95, 0.89, 0.72)
		for i in stripes:
			var a := -wide / 2 + i * wide / stripes
			var b := a + wide / stripes
			for j in 5:
				var row := func(x: float, k: int) -> Vector3:
					var t := k / 5.0
					return at * Vector3(x, -0.02 - 0.56 * t + 0.08 * sin(PI * t), 0.12 + 1.45 * t)
				_kit.quad(Materials.paper(), [row.call(a, j + 1), row.call(b, j + 1), row.call(b, j), row.call(a, j)], paint if i % 2 else second)
			_kit.quad(Materials.paper(), [at * Vector3(a + 0.02, -0.76, 1.57), at * Vector3(b - 0.02, -0.76, 1.57), at * Vector3(b, -0.58, 1.57), at * Vector3(a, -0.58, 1.57)], paint if i % 2 else second)
	for side: float in [-1.0, 1.0]:
		_kit.tube(Materials.iron(), PackedVector3Array([at * Vector3(side * (wide / 2 - 0.05), -1.0, 0.10), at * Vector3(side * (wide / 2 - 0.05), -0.60, 1.52)]), PackedFloat32Array([0.014]), TownHouse.IRON, 5)


## The painted board: Tamil on top, English below, with a tube light over it.
func _board(at: Transform3D, size: Vector2) -> void:
	if not tamil:
		return
	var ground: Color = [Color(0.95, 0.80, 0.26), Color(0.95, 0.93, 0.86), Color(0.70, 0.12, 0.12), Color(0.12, 0.30, 0.56), Color(0.10, 0.40, 0.30)][hash(english) % 5]
	var dark := ground.get_luminance() > 0.5
	_kit.box(Materials.wood(), Vector3(size.x, size.y, 0.06), at, TownHouse.DARK_TEAK, 0.015)
	_kit.box(Materials.board(), Vector3(size.x - 0.10, size.y - 0.10, 0.03), at * _at(0, 0, 0.03), ground, 0.008)
	_kit.box(Materials.board(), Vector3(size.x - 0.10, 0.07, 0.034), at * _at(0, -size.y / 2 + 0.09, 0.03), Color(0.75, 0.14, 0.12) if dark else Color(0.95, 0.76, 0.24), 0.0)
	_kit.box(Materials.lamp(), Vector3(minf(size.x * 0.5, 1.3), 0.035, 0.04), at * _at(0, size.y / 2 + 0.06, 0.16), Color(0.92, 0.97, 1.0), 0.010)
	var big := minf(0.40, size.x * 1.35 / maxf(tamil.length(), 1))
	var small := minf(0.19, size.x * 1.30 / maxf(english.length(), 1))
	for row: Array in [[tamil, 0.12, big, Color(0.62, 0.08, 0.08) if dark else Color(0.98, 0.90, 0.56), Paper.tamil()], [english, -0.20, small, Color(0.10, 0.16, 0.36) if dark else Color(0.98, 0.96, 0.90), Paper.serif()]]:
		var label := MaligaiKadai.painted(row[0], (at * _at(0, row[1], 0.058)).origin, row[2], row[3], row[4])
		label.shaded = false
		label.visibility_range_end = 60.0
		add_child(label)


# --- what lies inside ---

## Boards along the back wall. "fill" gets the left end, the height and the width of each board.
func _shelves(rows: int, first: float, gap: float, fill: Callable) -> void:
	var wide := width - 0.7
	for i in rows:
		var y := first + i * gap
		_kit.box(Materials.wood(), Vector3(wide, 0.03, 0.40), _at(0, y, -DEEP + 0.24), TownHouse.TEAK.lightened(0.15), 0.005)
		fill.call(-wide / 2 + 0.05, y + 0.016, wide - 0.1)
	for side in 4:
		_kit.box(Materials.wood(), Vector3(0.04, first + gap * rows - 0.1, 0.38), _at(-wide / 2 + side * wide / 3, (first + gap * rows - 0.1) / 2, -DEEP + 0.23), TownHouse.TEAK, 0.005)


## A counter with panels. "glass" makes its front a window with boards behind it.
func _counter(wide: float, x: float, z := 0.0, glass := false) -> void:
	if glass:
		_kit.box(Materials.wood(), Vector3(wide, 0.34, 0.60), _at(x, STEP + 0.17, z), paint, 0.02)
		for level in 3:
			_kit.box(Materials.plastic(), Vector3(wide - 0.06, 0.016, 0.52), _at(x, STEP + 0.36 + level * 0.26, z), Color(0.86, 0.90, 0.90), 0.0)
		_kit.box(Materials.plastic(), Vector3(wide, 0.03, 0.62), _at(x, STEP + 1.12, z), Color(0.90, 0.93, 0.92), 0.01)
		for side: float in [-1.0, 0.0, 1.0]:
			_kit.box(Materials.iron(), Vector3(0.03, 0.80, 0.03), _at(x + side * (wide / 2 - 0.015), STEP + 0.74, z + 0.29), Color(0.80, 0.80, 0.78), 0.004)
		_kit.box(Materials.lamp(), Vector3(wide * 0.8, 0.02, 0.02), _at(x, STEP + 1.09, z + 0.25), Color(1.0, 0.94, 0.80), 0.0)
	else:
		_kit.box(Materials.wood(), Vector3(wide, 0.88, 0.50), _at(x, STEP + 0.44, z), paint, 0.02)
		_kit.box(Materials.wood(), Vector3(wide + 0.12, 0.05, 0.62), _at(x, STEP + 0.90, z + 0.02), TownHouse.TEAK.lightened(0.1), 0.012)
		for i in roundi(wide / 0.6):
			_kit.box(Materials.wood(), Vector3(wide / roundi(wide / 0.6) - 0.10, 0.62, 0.03), _at(x - wide / 2 + (i + 0.5) * wide / roundi(wide / 0.6), STEP + 0.45, z + 0.255), paint.lightened(0.12), 0.012)
	_solid(Vector3(wide, 1.05, 0.60), Vector3(x, STEP + 0.52, z))


func _pick() -> Color:
	return BRIGHT[_random.randi() % BRIGHT.size()].lerp(Color(0.9, 0.86, 0.78), _random.randf() * 0.3)


func _cloth() -> void:
	_shelves(5, 0.45, 0.46, func(x: float, y: float, wide: float) -> void:
		for i in int(wide / 0.155):  # bolts of cloth, ends to the front
			for k in 2:
				var turn := Basis(Vector3.RIGHT, PI / 2).scaled(Vector3(1.0, 1.0, 1.0))
				_grammar.copy(_part("bolt"), Transform3D(turn, Vector3(x + 0.075 + i * 0.155, y + 0.07 + k * 0.145, -DEEP + 0.24)), _pick()))
	_counter(width * 0.62, -width * 0.10, 0.02)
	for i in 5:  # opened on the counter
		_kit.box(Materials.cloth(), Vector3(0.44, 0.05, 0.50), Transform3D(Basis(Vector3.UP, _random.randf_range(-0.2, 0.2)), Vector3(-width * 0.34 + i * 0.13, STEP + 0.96 + i * 0.05, 0.03)), _pick(), 0.02)
	for i in 6:  # saris hang at the front
		var x := width / 2 - 0.55 - i * 0.20 if i < 3 else -width / 2 + 0.55 + (i - 3) * 0.20
		var color := _pick()
		_kit.box(Materials.cloth(), Vector3(0.18, 1.55, 0.02), _at(x, 1.70, 0.10 + (i % 3) * 0.04), color, 0.0)
		_kit.box(Materials.cloth(), Vector3(0.18, 0.14, 0.026), _at(x, 0.98, 0.10 + (i % 3) * 0.04), Color(0.92, 0.74, 0.30), 0.0)
	keeper = Vector3(-width * 0.12, STEP, -0.75)


func _tailor() -> void:
	var iron := Materials.iron()
	var black := Color(0.08, 0.08, 0.09)
	var z := -0.15
	_kit.box(Materials.wood(), Vector3(1.05, 0.05, 0.48), _at(0.3, STEP + 0.76, z), TownHouse.TEAK.lightened(0.15), 0.012)
	for side: float in [-1.0, 1.0]:  # iron stand with a wheel
		for back: float in [-1.0, 1.0]:
			_kit.tube(iron, PackedVector3Array([Vector3(0.3 + side * 0.44, STEP + 0.74, z + back * 0.08), Vector3(0.3 + side * 0.40, STEP + 0.35, z), Vector3(0.3 + side * 0.44, STEP, z + back * 0.20)]), PackedFloat32Array([0.016]), black, 6)
	_ring(Vector3(0.70, STEP + 0.40, z), 0.17, 0.012, black)
	_kit.box(iron, Vector3(0.40, 0.02, 0.26), Transform3D(Basis(Vector3.RIGHT, 0.2), Vector3(0.3, STEP + 0.10, z)), black, 0.0)
	# the machine
	_kit.box(iron, Vector3(0.40, 0.035, 0.17), _at(0.3, STEP + 0.80, z), black, 0.012)
	_kit.tube(iron, PackedVector3Array([Vector3(0.44, STEP + 0.80, z), Vector3(0.44, STEP + 1.02, z), Vector3(0.38, STEP + 1.07, z), Vector3(0.18, STEP + 1.07, z), Vector3(0.15, STEP + 0.98, z), Vector3(0.15, STEP + 0.84, z)]), PackedFloat32Array([0.045, 0.040, 0.038, 0.034, 0.030, 0.012]), black, 9)
	_ring(Vector3(0.50, STEP + 1.02, z), 0.065, 0.012, Color(0.8, 0.8, 0.78))
	_kit.box(Materials.cloth(), Vector3(0.46, 0.012, 0.40), _at(0.12, STEP + 0.83, z + 0.03), Color(0.34, 0.50, 0.76), 0.0)
	_solid(Vector3(1.1, 0.9, 0.6), Vector3(0.3, STEP + 0.45, z))
	for i in 11:  # shirts on a rail
		var x := -width / 2 + 0.62 + i * 0.28
		var color := _pick()
		var turn := Basis(Vector3.UP, _random.randf_range(0.9, 1.3))
		var at := Transform3D(turn, Vector3(x, 2.02, -DEEP + 0.45))
		_kit.box(Materials.cloth(), Vector3(0.42, 0.62, 0.05), at * _at(0, -0.36, 0), color, 0.03)
		for side: float in [-1.0, 1.0]:
			_kit.box(Materials.cloth(), Vector3(0.13, 0.30, 0.05), at * Transform3D(Basis(Vector3.BACK, side * 0.45), Vector3(side * 0.26, -0.20, 0)), color.darkened(0.06), 0.02)
	_kit.tube(iron, PackedVector3Array([Vector3(-width / 2 + 0.4, 2.06, -DEEP + 0.45), Vector3(width / 2 - 0.4, 2.06, -DEEP + 0.45)]), PackedFloat32Array([0.014]), Color(0.6, 0.6, 0.58), 6)
	for i in 14:  # cloth and paper patterns
		_kit.box(Materials.cloth(), Vector3(0.34, 0.05, 0.26), _at(-width / 2 + 0.7 + (i % 2) * 0.38, STEP + 0.03 + (i / 2) * 0.052, -0.9), _pick(), 0.015)
	keeper = Vector3(0.3, STEP, -0.72)


func _cycles() -> void:
	for i in 3:
		var bike := MeshInstance3D.new()
		bike.mesh = Vehicles.bicycle(BRIGHT[[3, 0, 1][i]].darkened(0.35))
		bike.transform = Transform3D(Basis(Vector3.UP, PI / 2 + 0.05) * Basis(Vector3.BACK, 0.10), Vector3(-0.3 + i * 0.5, STEP, -1.75 + i * 0.52))
		bike.visibility_range_end = 40.0
		add_child(bike)
	for i in 9:  # tyres on the wall
		var x := -width / 2 + 0.65 + (i % 3) * 0.24
		_ring(Vector3(x, 2.05 - (i / 3) * 0.32, 0.12), 0.31, 0.020, Color(0.09, 0.09, 0.09), true)
	_shelves(2, 1.75, 0.42, func(x: float, y: float, wide: float) -> void:
		for i in int(wide / 0.24):
			_grammar.copy(_part("box"), Transform3D(Basis().scaled(Vector3(0.20, _random.randf_range(0.10, 0.22), 0.22)), Vector3(x + 0.12 + i * 0.24, y, -DEEP + 0.24)), _pick()))
	# the pump and a bowl of water for finding holes
	_kit.lathe(Materials.iron(), PackedVector2Array([Vector2(0.13, 0.0), Vector2(0.13, 0.02), Vector2(0.035, 0.03), Vector2(0.035, 0.55), Vector2(0.0, 0.56)]), _at(width / 2 - 0.95, STEP, 0.30), Color(0.70, 0.16, 0.12), 12)
	_kit.tube(Materials.iron(), PackedVector3Array([Vector3(width / 2 - 1.10, STEP + 0.80, 0.30), Vector3(width / 2 - 0.80, STEP + 0.80, 0.30)]), PackedFloat32Array([0.014]), Color(0.3, 0.3, 0.3), 6)
	_kit.tube(Materials.iron(), PackedVector3Array([Vector3(width / 2 - 0.95, STEP + 0.80, 0.30), Vector3(width / 2 - 0.95, STEP + 0.5, 0.30)]), PackedFloat32Array([0.008]), Color(0.8, 0.8, 0.8), 6)
	_kit.lathe(Materials.iron(), PackedVector2Array([Vector2(0.0, 0.01), Vector2(0.16, 0.0), Vector2(0.24, 0.11), Vector2(0.25, 0.11), Vector2(0.0, 0.05)]), _at(width / 2 - 0.95, STEP, 0.0), Color(0.62, 0.64, 0.64), 18)
	_solid(Vector3(2.2, 1.0, 1.5), Vector3(0.1, STEP + 0.5, -1.3))
	keeper = Vector3(width / 2 - 1.5, STEP, 0.02)


func _radios() -> void:
	_shelves(4, 0.62, 0.50, func(x: float, y: float, wide: float) -> void:
		var at := x + 0.05
		while at < x + wide - 0.35:
			var big := _random.randf_range(0.26, 0.46)
			_radio(Transform3D(Basis(), Vector3(at + big / 2, y, -DEEP + 0.24)), big)
			at += big + 0.05)
	_counter(width * 0.55, width * 0.12, 0.0)
	_television(_at(width * 0.26, STEP + 0.93, 0.02))
	_radio(_at(-width * 0.02, STEP + 0.93, 0.02), 0.44)
	for i in 8:  # valves and small parts on the counter
		_kit.lathe(Materials.plastic(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.014, 0.0), Vector2(0.017, 0.03), Vector2(0.012, 0.055), Vector2(0.0, 0.065)]), _at(-0.35 + i * 0.045, STEP + 0.93, 0.16 + 0.02 * (i % 3)), Color(0.86, 0.80, 0.66), 7)
	for side: float in [-1.0, 1.0]:  # loudspeakers at the front
		_kit.box(Materials.wood(), Vector3(0.36, 0.62, 0.30), _at(side * (width / 2 - 0.62), STEP + 0.31, 0.18), TownHouse.DARK_TEAK, 0.02)
		for y: float in [0.20, 0.45]:
			_kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.0, 0.01), Vector2(0.05, 0.0), Vector2(0.11, 0.03), Vector2(0.125, 0.03)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(side * (width / 2 - 0.62), STEP + y, 0.335)), Color(0.10, 0.10, 0.11), 16)
	keeper = Vector3(0.1, STEP, -0.72)


func _radio(at: Transform3D, big: float) -> void:
	var tall := big * 0.62
	_kit.box(Materials.wood(), Vector3(big, tall, 0.20), at * _at(0, tall / 2, 0), [Color(0.52, 0.30, 0.17), Color(0.36, 0.20, 0.12), Color(0.80, 0.74, 0.62), Color(0.30, 0.36, 0.34)][_random.randi() % 4], 0.03)
	_kit.box(Materials.cloth(), Vector3(big * 0.84, tall * 0.46, 0.008), at * _at(0, tall * 0.62, 0.101), Color(0.82, 0.72, 0.50), 0.0)
	_kit.box(Materials.lamp(), Vector3(big * 0.60, tall * 0.13, 0.008), at * _at(0, tall * 0.27, 0.102), Color(1.0, 0.82, 0.46), 0.0)
	for side: float in [-1.0, 1.0]:
		_kit.lathe(Materials.plastic(), PackedVector2Array([Vector2(0.026, 0.0), Vector2(0.022, 0.03), Vector2(0.0, 0.032)]), at * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(side * big * 0.39, tall * 0.22, 0.10)), Color(0.90, 0.86, 0.74), 10)


func _television(at: Transform3D) -> void:
	_kit.box(Materials.wood(), Vector3(0.62, 0.48, 0.42), at * _at(0, 0.25, -0.06), Color(0.30, 0.20, 0.14), 0.03)
	_kit.box(Materials.lamp(), Vector3(0.40, 0.33, 0.02), at * _at(-0.07, 0.26, 0.15), Color(0.42, 0.56, 0.72), 0.03)
	for i in 3:
		_kit.lathe(Materials.plastic(), PackedVector2Array([Vector2(0.024, 0.0), Vector2(0.0, 0.03)]), at * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0.23, 0.38 - i * 0.09, 0.15)), Color(0.86, 0.84, 0.78), 9)
	for side: float in [-1.0, 1.0]:
		_kit.tube(Materials.iron(), PackedVector3Array([at * Vector3(0, 0.49, -0.05), at * Vector3(side * 0.24, 0.92, -0.05)]), PackedFloat32Array([0.005]), Color(0.8, 0.8, 0.8), 4)


func _tea() -> void:
	_counter(2.0, -width / 2 + 1.55, 0.10)
	var top := STEP + 0.93
	var x := -width / 2 + 1.0
	var steel := Color(0.84, 0.85, 0.84)
	# brass boiler with a tap, on a stove
	_kit.lathe(Materials.brass(), PackedVector2Array([Vector2(0.17, 0.0), Vector2(0.17, 0.12), Vector2(0.20, 0.16), Vector2(0.20, 0.52), Vector2(0.14, 0.60), Vector2(0.05, 0.62), Vector2(0.05, 0.72), Vector2(0.09, 0.74), Vector2(0.0, 0.78)]), _at(x, top, 0.06), Color(0.86, 0.62, 0.28), 22)
	_kit.tube(Materials.brass(), PackedVector3Array([Vector3(x, top + 0.22, 0.25), Vector3(x, top + 0.22, 0.34), Vector3(x, top + 0.17, 0.35)]), PackedFloat32Array([0.018, 0.016, 0.012]), Color(0.86, 0.62, 0.28), 8)
	_kit.box(Materials.glow(), Vector3(0.20, 0.03, 0.20), _at(x, top + 0.015, 0.06), Color(1.0, 0.46, 0.14), 0.0)
	_kit.lathe(Materials.iron(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.15, 0.0), Vector2(0.17, 0.16), Vector2(0.175, 0.16), Vector2(0.155, 0.02), Vector2(0.0, 0.02)]), _at(x + 0.48, top + 0.08, 0.05), steel, 18)
	_kit.lathe(Materials.polished(), PackedVector2Array([Vector2(0.165, 0.0), Vector2(0.0, 0.004)]), _at(x + 0.48, top + 0.20, 0.05), Color(0.92, 0.82, 0.68), 18)
	for i in 18:  # glasses
		_grammar.copy(_part("glass"), _at(x + 0.78 + (i % 6) * 0.085, top, -0.06 + (i / 6) * 0.10), Color(0.86, 0.60, 0.36) if i % 3 == 0 else Color(0.80, 0.86, 0.86))
	for i in 5:  # jars of biscuits and buns
		var spot := _at(-width / 2 + 2.7 + i * 0.26, STEP + 0.93, 0.04)
		if i < 1:
			_kit.lathe(Materials.plastic(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.10, 0.0), Vector2(0.11, 0.04), Vector2(0.11, 0.24), Vector2(0.08, 0.28), Vector2(0.08, 0.32), Vector2(0.0, 0.33)]), spot, Color(0.86, 0.66, 0.40), 16)
	_shelves(3, 1.05, 0.44, func(from: float, y: float, wide: float) -> void:
		for i in int(wide / 0.22):
			_grammar.copy(_part("jar"), _at(from + 0.11 + i * 0.22, y, -DEEP + 0.24), _pick()))
	# benches for the uncles
	for bench: Array in [[Vector3(width / 2 - 1.0, STEP, -0.6), 0.0], [Vector3(width / 2 - 1.2, STEP, -1.55), 0.0]]:
		_kit.box(Materials.wood(), Vector3(1.5, 0.05, 0.32), _at(bench[0].x, STEP + 0.44, bench[0].z), TownHouse.TEAK.lightened(0.2), 0.012)
		for side: float in [-1.0, 1.0]:
			_kit.box(Materials.wood(), Vector3(0.06, 0.44, 0.28), _at(bench[0].x + side * 0.62, STEP + 0.22, bench[0].z), TownHouse.TEAK, 0.01)
		_solid(Vector3(1.5, 0.47, 0.32), Vector3(bench[0].x, STEP + 0.235, bench[0].z))
	keeper = Vector3(-width / 2 + 1.35, STEP, -0.62)


func _vessels() -> void:
	var metals: Array[Color] = [Color(0.86, 0.62, 0.28), Color(0.86, 0.87, 0.86), Color(0.80, 0.46, 0.28)]
	_shelves(5, 0.40, 0.46, func(x: float, y: float, wide: float) -> void:
		for i in int(wide / 0.30):
			_grammar.copy(_part("pot%d" % (_random.randi() % 3)), Transform3D(Basis().scaled(Vector3.ONE * _random.randf_range(0.85, 1.2)), Vector3(x + 0.15 + i * 0.30, y, -DEEP + 0.24)), metals[_random.randi() % 3]))
	for i in 16:  # stacks on the step
		var x := -width / 2 + 0.70 + (i % 4) * 0.36 if i < 8 else width / 2 - 0.70 - (i % 4) * 0.36
		_grammar.copy(_part("pot%d" % (i % 3)), Transform3D(Basis().scaled(Vector3.ONE * lerpf(1.7, 1.0, (i % 8) / 8.0)), Vector3(x, STEP + (0.0 if i % 8 < 4 else 0.33), 0.12 + 0.06 * (i % 2))), metals[(i / 2) % 3])
	for i in 7:  # hanging from the beam
		_grammar.copy(_part("pot1"), Transform3D(Basis(Vector3.RIGHT, 1.3).scaled(Vector3.ONE * 0.9), Vector3(-width / 2 + 0.8 + i * (width - 1.6) / 6, 2.15, 0.02)), metals[i % 3])
	_solid(Vector3(1.6, 0.9, 0.6), Vector3(-width / 2 + 1.2, STEP + 0.45, 0.1))
	_solid(Vector3(1.6, 0.9, 0.6), Vector3(width / 2 - 1.2, STEP + 0.45, 0.1))
	keeper = Vector3(0, STEP, -0.5)


func _books() -> void:
	_shelves(6, 0.30, 0.38, func(x: float, y: float, wide: float) -> void:
		var at := x
		while at < x + wide - 0.05:
			var thick := _random.randf_range(0.020, 0.055)
			var lean := 0.12 if _random.randf() < 0.06 else 0.0
			_grammar.copy(_part("book"), Transform3D(Basis(Vector3.BACK, lean) * Basis().scaled(Vector3(thick, _random.randf_range(0.20, 0.29), 0.18)), Vector3(at + thick / 2, y, -DEEP + 0.27)), _pick())
			at += thick + 0.003)
	_counter(width * 0.6, 0.0, 0.05)
	for i in 34:  # piles
		var pile := i / 7
		_grammar.copy(_part("book"), Transform3D(Basis(Vector3.UP, _random.randf_range(-0.2, 0.2)) * Basis().scaled(Vector3(0.20, 0.036, 0.27)), Vector3(-width * 0.26 + pile * 0.34, STEP + 0.93 + (i % 7) * 0.037, 0.05)), _pick())
	for i in 10:  # magazines on a string
		_kit.box(Materials.clay(), Vector3(0.20, 0.27, 0.006), Transform3D(Basis(Vector3.UP, _random.randf_range(-0.2, 0.2)), Vector3(-width / 2 + 0.62 + i * (width - 1.24) / 9, 2.22, 0.12)), _pick(), 0.0)
		_kit.box(Materials.clay(), Vector3(0.16, 0.05, 0.010), _at(-width / 2 + 0.62 + i * (width - 1.24) / 9, 2.31, 0.12), Color(0.95, 0.92, 0.82), 0.0)
	keeper = Vector3(0.1, STEP, -0.68)


func _medicine() -> void:
	_shelves(6, 0.34, 0.36, func(x: float, y: float, wide: float) -> void:
		var at := x
		while at < x + wide - 0.12:
			var big := _random.randf_range(0.07, 0.15)
			if _random.randf() < 0.3:
				_grammar.copy(_part("jar"), Transform3D(Basis().scaled(Vector3(0.45, 0.75, 0.45)), Vector3(at + 0.05, y, -DEEP + 0.28)), Color(0.46, 0.26, 0.12))
				at += 0.11
			else:
				_grammar.copy(_part("box"), Transform3D(Basis().scaled(Vector3(big, _random.randf_range(0.08, 0.24), 0.16)), Vector3(at + big / 2, y, -DEEP + 0.26)), Color(0.94, 0.94, 0.92).lerp(_pick(), _random.randf() * 0.6))
				at += big + 0.01)
	_counter(width * 0.66, 0.0, 0.04, true)
	for i in 40:
		_grammar.copy(_part("box"), Transform3D(Basis().scaled(Vector3(0.09, 0.07, 0.12)), Vector3(-width * 0.29 + (i % 20) * width * 0.030, STEP + 0.37 + (i / 20) * 0.26, 0.12)), Color(0.94, 0.94, 0.92).lerp(_pick(), 0.4))
	for x: float in [0.0]:  # the green cross of a chemist
		for size: Vector3 in [Vector3(0.46, 0.15, 0.06), Vector3(0.15, 0.46, 0.06)]:
			_kit.box(Materials.lamp(), size, _at(width / 2 - 0.16, GROUND - 0.5, 0.46), Color(0.20, 0.86, 0.42), 0.0)
	keeper = Vector3(0, STEP, -0.68)


func _fancy() -> void:
	_shelves(5, 0.42, 0.44, func(x: float, y: float, wide: float) -> void:
		for i in int(wide / 0.19):
			var kind := _random.randi() % 3
			if kind == 0:
				_grammar.copy(_part("jar"), Transform3D(Basis().scaled(Vector3(0.7, 0.8, 0.7)), Vector3(x + 0.1 + i * 0.19, y, -DEEP + 0.24)), _pick())
			else:
				_grammar.copy(_part("box"), Transform3D(Basis().scaled(Vector3(0.16, _random.randf_range(0.12, 0.30), 0.16)), Vector3(x + 0.1 + i * 0.19, y, -DEEP + 0.24)), _pick()))
	_counter(width * 0.55, -width * 0.10, 0.04, true)
	for i in 150:  # bangles in the case
		_grammar.copy(Stall.bangle(), Transform3D(Basis(Vector3.BACK, PI / 2 if i % 2 else 0.0), Vector3(-width * 0.35 + (i % 25) * width * 0.0205, STEP + 0.40 + (i / 50) * 0.26, -0.06 + (i / 25 % 2) * 0.16)), _pick())
	for line in 9:  # plastic toys, combs and ribbons on strings
		var x := -width / 2 + 0.60 + line * (width - 1.2) / 8
		for k in 6:
			_grammar.copy(_part("ball" if (line + k) % 3 == 0 else "box"), Transform3D(Basis().scaled(Vector3(0.10, 0.10, 0.05) if (line + k) % 3 else Vector3.ONE * 0.12), Vector3(x, 2.30 - k * 0.15, 0.13)), _pick())
	keeper = Vector3(-0.2, STEP, -0.68)


func _studio() -> void:
	for i in 21:  # framed portraits on the back wall
		var at := _at(-width / 2 + 0.72 + (i % 7) * (width - 1.44) / 6, 0.95 + (i / 7) * 0.58, -DEEP + 0.04)
		_portrait(at, 0.36, i)
	for side: float in [-1.0, 1.0]:  # and large ones in the window
		_portrait(Transform3D(Basis(Vector3.UP, -side * 0.35), Vector3(side * (width / 2 - 0.75), STEP + 0.85, 0.0)), 0.62, 50 + int(side))
	_counter(width * 0.42, 0.0, -0.35)
	# a camera on three legs
	var head := Vector3(width * 0.16, STEP + 1.35, -1.1)
	for i in 3:
		var a := TAU * i / 3 + 0.4
		_kit.tube(Materials.wood(), PackedVector3Array([head, Vector3(head.x + cos(a) * 0.32, STEP, head.z + sin(a) * 0.32)]), PackedFloat32Array([0.016]), TownHouse.TEAK, 6)
	_kit.box(Materials.wood(), Vector3(0.20, 0.20, 0.14), Transform3D(Basis(), head + Vector3.UP * 0.12), TownHouse.DARK_TEAK, 0.012)
	_kit.lathe(Materials.brass(), PackedVector2Array([Vector2(0.055, 0.0), Vector2(0.055, 0.10), Vector2(0.045, 0.10), Vector2(0.0, 0.05)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), head + Vector3(0, 0.12, 0.07)), Color(0.80, 0.62, 0.30), 14)
	keeper = Vector3(-0.2, STEP, -0.95)


func _portrait(at: Transform3D, high: float, number: int) -> void:
	var skin := Color(0.62, 0.42, 0.30)
	_kit.box(Materials.wood(), Vector3(high * 0.80, high, 0.03), at, TownHouse.DARK_TEAK if number % 2 else Color(0.80, 0.62, 0.30), 0.006)
	_kit.box(Materials.clay(), Vector3(high * 0.68, high * 0.86, 0.034), at, [Color(0.50, 0.62, 0.72), Color(0.66, 0.60, 0.48), Color(0.52, 0.60, 0.50)][number % 3], 0.0)
	var face := func(y: float, wide: float, tall: float, color: Color, z: float) -> void:
		_kit.lathe(Materials.clay(), PackedVector2Array([Vector2(wide, 0.0), Vector2(0.0, 0.004)]), at * Transform3D(Basis(Vector3.RIGHT, PI / 2) * Basis().scaled(Vector3(1, 1, tall / wide)), Vector3(0, y * high, z)), color, 12)
	face.call(-0.28, high * 0.27, high * 0.22, BRIGHT[number % 8], 0.018)
	face.call(0.13, high * 0.15, high * 0.18, Color(0.07, 0.06, 0.06), 0.019)
	face.call(0.06, high * 0.12, high * 0.155, skin, 0.020)


func _phone() -> void:
	# a yellow booth with a glass door
	var yellow := Color(0.95, 0.76, 0.12)
	for side: float in [-1.0, 1.0]:
		_kit.box(Materials.plastic(), Vector3(0.06, 2.1, 1.0), _at(side * 0.50, STEP + 1.05, -0.8), yellow, 0.01)
	_kit.box(Materials.plastic(), Vector3(1.06, 0.30, 1.06), _at(0, STEP + 2.15, -0.8), yellow, 0.02)
	_kit.box(Materials.plastic(), Vector3(1.0, 0.70, 0.04), _at(0, STEP + 0.35, -0.30), yellow, 0.01)
	_kit.box(Materials.plastic(), Vector3(0.24, 0.26, 0.12), _at(0, STEP + 1.25, -1.24), Color(0.80, 0.12, 0.10), 0.03)
	_kit.tube(Materials.plastic(), PackedVector3Array([Vector3(-0.10, STEP + 1.40, -1.15), Vector3(0, STEP + 1.44, -1.14), Vector3(0.10, STEP + 1.40, -1.15)]), PackedFloat32Array([0.030, 0.018, 0.030]), Color(0.10, 0.10, 0.10), 8)
	add_child(MaligaiKadai.painted("STD  ISD  PCO", Vector3(0, STEP + 2.15, -0.25), 0.15, Color(0.70, 0.08, 0.08), Paper.serif()))
	_solid(Vector3(1.1, 2.3, 1.1), Vector3(0, STEP + 1.15, -0.8))
	keeper = Vector3(0.95, STEP, -0.7)


func _cakes() -> void:
	_counter(width * 0.70, 0.0, 0.0, true)
	var top := STEP + 1.14
	for level in 3:
		for i in 11:
			var at := _at(-width * 0.31 + i * width * 0.062, STEP + 0.37 + level * 0.26, 0.04)
			match level:
				0:
					for k in 3:
						_grammar.copy(_part("bun"), at * Transform3D(Basis().scaled(Vector3.ONE * 1.1), Vector3(0, 0, -0.14 + k * 0.14)), Color(0.80, 0.50, 0.22))
				1:  # slices
					_kit.box(Materials.clay(), Vector3(0.13, 0.05, 0.24), at * _at(0, 0.03, 0.04), Color(0.92, 0.80, 0.56), 0.008)
					_kit.box(Materials.clay(), Vector3(0.13, 0.05, 0.24), at * _at(0, 0.08, 0.04), [Color(0.95, 0.60, 0.68), Color(0.34, 0.19, 0.12), Color(0.96, 0.92, 0.80), Color(0.60, 0.76, 0.44)][i % 4], 0.012)
					_grammar.copy(_part("ball"), at * Transform3D(Basis().scaled(Vector3.ONE * 0.03), Vector3(0, 0.115, 0.08)), Color(0.80, 0.06, 0.08))
				2:
					_grammar.copy(_part("bun"), at * Transform3D(Basis().scaled(Vector3(0.8, 0.8, 1.7)), Vector3(0, 0, 0.02)), Color(0.86, 0.60, 0.30))
	for i in 3:  # birthday cakes on top
		var at := _at(-width * 0.24 + i * width * 0.22, top, 0.0)
		var cream: Color = [Color(0.98, 0.93, 0.86), Color(0.96, 0.66, 0.74), Color(0.36, 0.20, 0.13)][i]
		_kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.20, 0.0), Vector2(0.20, 0.012), Vector2(0.165, 0.014), Vector2(0.165, 0.12), Vector2(0.15, 0.135), Vector2(0.0, 0.135)]), at, cream, 24)
		for k in 12:
			var a := TAU * k / 12
			_grammar.copy(Stall.blossom(), at * _at(cos(a) * 0.135, 0.145, sin(a) * 0.135), Color(0.90, 0.24, 0.34) if k % 2 else Color(0.99, 0.96, 0.92))
	_shelves(4, 0.90, 0.42, func(x: float, y: float, wide: float) -> void:
		for i in int(wide / 0.26):
			if _random.randf() < 0.7:
				_kit.box(Materials.clay(), Vector3(0.13, 0.12, 0.30), _at(x + 0.13 + i * 0.26, y + 0.06, -DEEP + 0.24), Color(0.78, 0.50, 0.24), 0.045)  # loaves
			else:
				_grammar.copy(_part("jar"), _at(x + 0.13 + i * 0.26, y, -DEEP + 0.24), _pick()))
	keeper = Vector3(-0.3, STEP, -0.75)


func _sweets() -> void:
	_counter(width * 0.70, 0.0, 0.0, true)
	# colour, height, wide, name of the part
	var kinds: Array[Array] = [[Color(0.95, 0.66, 0.16), "ball"], [Color(0.92, 0.46, 0.08), "ring"], [Color(0.96, 0.92, 0.84), "box"], [Color(0.92, 0.72, 0.30), "box"], [Color(0.44, 0.17, 0.08), "ball"], [Color(0.62, 0.78, 0.44), "box"], [Color(0.95, 0.72, 0.76), "box"]]
	for level in 3:
		for tray in 6:
			var kind := kinds[(tray + level * 2) % kinds.size()]
			var at := _at(-width * 0.29 + tray * width * 0.116, STEP + 0.375 + level * 0.26, 0.05)
			_kit.box(Materials.iron(), Vector3(width * 0.108, 0.012, 0.42), at, Color(0.84, 0.84, 0.82), 0.0)
			for k in 24:
				var spot := Vector3((k % 4 - 1.5) * width * 0.024, 0.012 + 0.045 * (k / 16), (k / 4 % 4 - 1.5) * 0.085)
				var size := Vector3.ONE * 0.075 if kind[1] == "ball" else (Vector3.ONE * 0.095 if kind[1] == "ring" else Vector3(0.075, 0.05, 0.062))
				_grammar.copy(_part(kind[1]), at * Transform3D(Basis(Vector3.UP, _random.randf_range(-0.2, 0.2)).scaled(size), spot), (kind[0] as Color).darkened(_random.randf() * 0.1))
	for i in 3:  # pyramids on the counter
		var at := _at(-width * 0.25 + i * width * 0.24, STEP + 1.14, 0.0)
		for level in 5:
			for a in 5 - level:
				for b in 5 - level:
					_grammar.copy(_part("ball"), at * Transform3D(Basis().scaled(Vector3.ONE * 0.075), Vector3((a - (4 - level) / 2.0) * 0.072, level * 0.055, (b - (4 - level) / 2.0) * 0.072)), [Color(0.95, 0.68, 0.18), Color(0.90, 0.50, 0.12), Color(0.94, 0.80, 0.42)][i])
	_shelves(4, 0.90, 0.42, func(x: float, y: float, wide: float) -> void:
		for i in int(wide / 0.24):  # paper boxes for guests
			for k in 1 + _random.randi() % 2:
				_grammar.copy(_part("box"), Transform3D(Basis().scaled(Vector3(0.21, 0.11, 0.24)), Vector3(x + 0.12 + i * 0.24, y + k * 0.112, -DEEP + 0.24)), [Color(0.84, 0.16, 0.20), Color(0.95, 0.76, 0.24), Color(0.90, 0.42, 0.58)][i % 3]))
	# a pan of hot oil at the side for the jalebi
	_kit.lathe(Materials.iron(), PackedVector2Array([Vector2(0.0, 0.70), Vector2(0.20, 0.74), Vector2(0.30, 0.86), Vector2(0.32, 0.86), Vector2(0.29, 0.80), Vector2(0.0, 0.80)]), _at(width / 2 - 0.72, STEP, 0.10), Color(0.30, 0.28, 0.27), 22)
	_kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.26, 0.0), Vector2(0.24, 0.70)]), _at(width / 2 - 0.72, STEP, 0.10), Color(0.56, 0.32, 0.22), 16)
	for i in 7:
		_grammar.copy(_part("ring"), Transform3D(Basis().scaled(Vector3.ONE * 0.11), Vector3(width / 2 - 0.72 + cos(i * 2.4) * 0.05 * sqrt(i), STEP + 0.81, 0.10 + sin(i * 2.4) * 0.05 * sqrt(i))), Color(0.95, 0.50, 0.10))
	keeper = Vector3(0.0, STEP, -0.75)


## The barber: two chairs before two mirrors, and more bottles than customers.
func _salon() -> void:
	for side: float in [-1.0, 1.0]:
		var x := side * width * 0.21
		_kit.box(Materials.wood(), Vector3(0.96, 1.16, 0.05), _at(x, 1.72, -DEEP + 0.04), Color(0.80, 0.62, 0.30), 0.02)
		_kit.box(Materials.polished(), Vector3(0.84, 1.04, 0.06), _at(x, 1.72, -DEEP + 0.045), Color(0.44, 0.54, 0.58), 0.0)
		_kit.box(Materials.wood(), Vector3(1.10, 0.06, 0.34), _at(x, 1.02, -DEEP + 0.20), TownHouse.TEAK, 0.015)
		for i in 7:
			_grammar.copy(_part("jar" if i % 3 else "glass"), Transform3D(Basis().scaled(Vector3(0.55, 0.75, 0.55)), Vector3(x - 0.44 + i * 0.145, 1.05, -DEEP + 0.16 + 0.05 * (i % 2))), _pick())
		# the chair: iron foot, red seat, back and head rest
		var seat := _at(x, STEP, -DEEP + 1.02)
		_kit.lathe(Materials.iron(), PackedVector2Array([Vector2(0.26, 0.0), Vector2(0.24, 0.05), Vector2(0.06, 0.09), Vector2(0.05, 0.42), Vector2(0.0, 0.42)]), seat, Color(0.72, 0.73, 0.72), 18)
		_kit.box(Materials.plastic(), Vector3(0.52, 0.13, 0.50), seat * _at(0, 0.48, 0), Color(0.62, 0.12, 0.12), 0.045)
		_kit.box(Materials.plastic(), Vector3(0.50, 0.56, 0.11), seat * Transform3D(Basis(Vector3.RIGHT, 0.14), Vector3(0, 0.82, 0.24)), Color(0.62, 0.12, 0.12), 0.045)
		_kit.box(Materials.plastic(), Vector3(0.26, 0.15, 0.09), seat * _at(0, 1.19, 0.29), Color(0.62, 0.12, 0.12), 0.035)
		for arm: float in [-1.0, 1.0]:
			_kit.box(Materials.iron(), Vector3(0.06, 0.05, 0.44), seat * _at(arm * 0.29, 0.70, 0.02), Color(0.74, 0.75, 0.74), 0.015)
		_solid(Vector3(0.6, 1.1, 0.6), seat.origin + Vector3(0, 0.55, 0.05))
	for i in 5:  # combs on a card, for sale
		_kit.box(Materials.plastic(), Vector3(0.15, 0.028, 0.006), _at(-width / 2 + 0.62, 1.35 + i * 0.075, -0.30), BRIGHT[i], 0.004)
	_kit.box(Materials.paper(), Vector3(0.22, 0.46, 0.006), _at(-width / 2 + 0.62, 1.50, -0.306), Color(0.92, 0.88, 0.74), 0.0)
	for side: float in [-1.0, 1.0]:  # towels on a line
		_kit.box(Materials.cloth(), Vector3(0.34, 0.46, 0.02), _at(side * 0.30, 2.05, -0.45), Color(0.90, 0.88, 0.82) if side > 0 else Color(0.46, 0.66, 0.70), 0.008, 0.6, 0.012)
	_kit.tube(Materials.clay(), PackedVector3Array([Vector3(-width / 2 + 0.4, 2.32, -0.45), Vector3(0, 2.27, -0.45), Vector3(width / 2 - 0.4, 2.32, -0.45)]), PackedFloat32Array([0.006]), Color(0.8, 0.76, 0.66), 4)
	keeper = Vector3(0.0, STEP, -0.75)


## A closed bank, and in the bay the new wonder of the town: a machine that gives money.
func _bank() -> void:
	var blue := Color(0.12, 0.28, 0.52)
	_kit.box(Materials.fresh_plaster(), Vector3(width - 0.76, BAY, 0.10), _at(0, BAY / 2, -DEEP + 0.55), Color(0.86, 0.88, 0.86), 0.0)
	var at := _at(-width * 0.18, STEP, -DEEP + 0.86)
	_kit.box(Materials.plastic(), Vector3(0.86, 1.62, 0.52), at * _at(0, 0.81, 0), blue, 0.04)
	_kit.box(Materials.plastic(), Vector3(0.74, 0.30, 0.06), at * _at(0, 1.42, 0.26), Color(0.92, 0.80, 0.24), 0.015)
	_kit.box(Materials.lamp(), Vector3(0.36, 0.27, 0.02), at * Transform3D(Basis(Vector3.RIGHT, -0.18), Vector3(-0.08, 1.10, 0.27)), Color(0.40, 0.72, 0.62), 0.0)
	_kit.box(Materials.iron(), Vector3(0.70, 0.05, 0.26), at * Transform3D(Basis(Vector3.RIGHT, 0.25), Vector3(0, 0.88, 0.33)), Color(0.64, 0.66, 0.68), 0.012)
	for i in 12:
		_kit.box(Materials.plastic(), Vector3(0.042, 0.022, 0.042), at * Transform3D(Basis(Vector3.RIGHT, 0.25), Vector3(-0.10 + (i % 3) * 0.06, 0.915 - (i / 3) * 0.0125, 0.255 + (i / 3) * 0.05)), Color(0.94, 0.94, 0.90), 0.005)
	_kit.box(Materials.iron(), Vector3(0.36, 0.05, 0.05), at * _at(0, 0.62, 0.265), Color(0.10, 0.11, 0.12), 0.0)
	# the small round mirror, to see who stands behind you
	_kit.lathe(Materials.iron(), PackedVector2Array([Vector2(0.17, 0.0), Vector2(0.17, 0.03), Vector2(0.15, 0.04)]), at * Transform3D(Basis(Vector3.RIGHT, PI / 2 + 0.2), Vector3(0.0, 1.86, 0.12)), Color(0.3, 0.3, 0.3), 24)
	_kit.lathe(Materials.polished(), PackedVector2Array([Vector2(0.15, 0.03), Vector2(0.08, 0.055), Vector2(0.0, 0.065)]), at * Transform3D(Basis(Vector3.RIGHT, PI / 2 + 0.2), Vector3(0.0, 1.86, 0.12)), Color(0.66, 0.76, 0.80), 24)
	add_child(MaligaiKadai.painted("ATM\n24 HOURS", at.origin + Vector3(0, 1.42, 0.30), 0.105, Color(0.10, 0.16, 0.36), Paper.serif()))
	# the door of the bank with its steel gate, and a chair for the guard
	var door := _at(width * 0.22, STEP, -DEEP + 0.62)
	_kit.box(Materials.wood(), Vector3(1.0, 2.0, 0.06), door * _at(0, 1.0, 0), TownHouse.DARK_TEAK, 0.015)
	for i in 9:
		_kit.box(Materials.iron(), Vector3(0.022, 2.0, 0.03), door * _at(-0.48 + i * 0.12, 1.0, 0.08), Color(0.50, 0.52, 0.52), 0.0)
	_solid(Vector3(width - 0.7, BAY, 0.7), Vector3(0, BAY / 2, -DEEP + 0.25))
	_solid(Vector3(0.9, 1.8, 0.6), at.origin + Vector3(0, 0.9, 0))
	keeper = Vector3(width * 0.3, STEP, -0.4)


## A desk with files and a lamp, wanted papers on the wall, and a cell behind bars.
func _police() -> void:
	var khaki := Color(0.60, 0.50, 0.34)
	var bars := width * 0.12
	# the cell, on the right
	for i in 13:
		_kit.lathe(Materials.iron(), PackedVector2Array([Vector2(0.016, 0.0), Vector2(0.016, BAY - STEP)]), _at(bars + 0.05 + i * (width / 2 - bars - 0.4) / 12, STEP, -DEEP + 1.15), Color(0.24, 0.25, 0.26), 7)
	for i in 8:
		_kit.lathe(Materials.iron(), PackedVector2Array([Vector2(0.016, 0.0), Vector2(0.016, BAY - STEP)]), _at(bars, STEP, -DEEP + 0.08 + i * 0.152), Color(0.24, 0.25, 0.26), 7)
	for y: float in [0.9, 1.9]:
		_kit.box(Materials.iron(), Vector3(width / 2 - bars - 0.3, 0.05, 0.03), _at((bars + width / 2 - 0.36) / 2, STEP + y, -DEEP + 1.15), Color(0.24, 0.25, 0.26), 0.0)
		_kit.box(Materials.iron(), Vector3(0.03, 0.05, 1.1), _at(bars, STEP + y, -DEEP + 0.6), Color(0.24, 0.25, 0.26), 0.0)
	_solid(Vector3(width / 2 - bars, BAY, 1.2), Vector3((bars + width / 2) / 2, BAY / 2, -DEEP + 0.6))
	# the desk, on the left
	var desk := _at(-width * 0.20, STEP, -0.62)
	_kit.box(Materials.wood(), Vector3(1.5, 0.06, 0.66), desk * _at(0, 0.76, 0), TownHouse.TEAK, 0.015)
	_kit.box(Materials.wood(), Vector3(1.4, 0.66, 0.05), desk * _at(0, 0.42, 0.26), TownHouse.DARK_TEAK, 0.01)
	for side: float in [-1.0, 1.0]:
		_kit.box(Materials.wood(), Vector3(0.36, 0.72, 0.56), desk * _at(side * 0.54, 0.38, 0), TownHouse.TEAK.darkened(0.1), 0.012)
	for i in 9:
		_kit.box(Materials.paper(), Vector3(0.30, 0.028, 0.22), desk * Transform3D(Basis(Vector3.UP, 0.12 * sin(i * 2.0)), Vector3(-0.50 if i < 6 else 0.52, 0.805 + (i % 6) * 0.029, -0.05)), [khaki.lightened(0.2), Color(0.80, 0.72, 0.52), Color(0.66, 0.30, 0.24)][i % 3], 0.0)
	_kit.box(Materials.plastic(), Vector3(0.20, 0.07, 0.18), desk * _at(0.16, 0.82, -0.08), Color(0.10, 0.10, 0.11), 0.02)
	_kit.tube(Materials.plastic(), PackedVector3Array([desk * Vector3(0.06, 0.89, -0.08), desk * Vector3(0.16, 0.91, -0.08), desk * Vector3(0.26, 0.89, -0.08)]), PackedFloat32Array([0.026, 0.014, 0.026]), Color(0.10, 0.10, 0.11), 8)
	_solid(Vector3(1.5, 0.85, 0.7), desk.origin + Vector3(0, 0.42, 0))
	# red and blue, the colours of the police, and papers on a board
	for i in 2:
		_kit.box(Materials.fresh_plaster(), Vector3(width * 0.58, 0.22, 0.02), _at(-width * 0.17, 0.90 - i * 0.22, -DEEP + 0.03), [Color(0.70, 0.12, 0.12), Color(0.12, 0.20, 0.46)][i], 0.0)
	_kit.box(Materials.wood(), Vector3(1.3, 0.78, 0.03), _at(-width * 0.18, 1.72, -DEEP + 0.03), Color(0.24, 0.36, 0.28), 0.01)
	for i in 8:
		_kit.box(Materials.paper(), Vector3(0.19, 0.25, 0.01), Transform3D(Basis(Vector3.BACK, 0.08 * sin(i * 3.1)), Vector3(-width * 0.18 - 0.48 + (i % 4) * 0.32, 1.88 - (i / 4) * 0.33, -DEEP + 0.05)), Color(0.90, 0.88, 0.80).darkened(0.06 * (i % 3)), 0.0)
	keeper = Vector3(-width * 0.20, STEP, -1.25)


func _ring(at: Vector3, radius: float, thick: float, color: Color, flat := false) -> void:
	var line := PackedVector3Array()
	for i in 23:
		var a := TAU * i / 22
		line.append(at + (Vector3(cos(a), sin(a), 0) if flat else Vector3(0, cos(a), sin(a))) * radius)
	_kit.tube(Materials.clay(), line, PackedFloat32Array([thick]), color, 6)


## Small things that lie in many copies. Boxes, balls and rings are 1 metre large and stand on the ground.
static func _part(name: String) -> ArrayMesh:
	return TempleParts._once("shop_" + name, _build_part.bind(name))


static func _build_part(kit: MeshKit, name: String) -> void:
	var at := Transform3D()
	match name:
		"box":
			kit.box(Materials.clay(), Vector3.ONE, _at(0, 0.5, 0), Color.WHITE, 0.0)
			kit.box(Materials.clay(), Vector3(0.7, 0.34, 1.01), _at(0, 0.6, 0), Color(0.78, 0.78, 0.76), 0.0)
		"book":
			kit.box(Materials.clay(), Vector3.ONE, _at(0, 0.5, 0), Color.WHITE, 0.0)
			kit.box(Materials.clay(), Vector3(1.01, 0.12, 1.01), _at(0, 0.78, 0), Color(0.9, 0.8, 0.5), 0.0)
		"bolt":
			kit.lathe(Materials.cloth(), PackedVector2Array([Vector2(0.0, -0.18), Vector2(0.066, -0.18), Vector2(0.070, -0.17), Vector2(0.070, 0.17), Vector2(0.066, 0.18), Vector2(0.0, 0.18)]), at, Color.WHITE, 9)
		"jar":
			kit.lathe(Materials.plastic(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.075, 0.0), Vector2(0.082, 0.16), Vector2(0.06, 0.20)]), at, Color.WHITE, 10)
			kit.lathe(Materials.plastic(), PackedVector2Array([Vector2(0.066, 0.20), Vector2(0.066, 0.24), Vector2(0.0, 0.245)]), at, Color(0.55, 0.5, 0.5), 10)
		"glass":
			kit.lathe(Materials.plastic(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.026, 0.0), Vector2(0.033, 0.085), Vector2(0.030, 0.085), Vector2(0.0, 0.075)]), at, Color.WHITE, 9)
		"pot0":
			kit.lathe(Materials.brass(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.07, 0.0), Vector2(0.14, 0.09), Vector2(0.13, 0.18), Vector2(0.065, 0.24), Vector2(0.09, 0.28), Vector2(0.075, 0.28), Vector2(0.0, 0.22)]), at, Color.WHITE, 14)
		"pot1":
			kit.lathe(Materials.brass(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.09, 0.0), Vector2(0.13, 0.03), Vector2(0.14, 0.17), Vector2(0.15, 0.17), Vector2(0.125, 0.04), Vector2(0.0, 0.02)]), at, Color.WHITE, 14)
		"pot2":
			kit.lathe(Materials.brass(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.09, 0.0), Vector2(0.09, 0.26), Vector2(0.095, 0.27), Vector2(0.08, 0.30), Vector2(0.02, 0.31), Vector2(0.015, 0.34), Vector2(0.0, 0.345)]), at, Color.WHITE, 14)
		"bun":
			kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.045, 0.004), Vector2(0.058, 0.025), Vector2(0.046, 0.050), Vector2(0.0, 0.062)]), at, Color.WHITE, 10)
		"ball":
			kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.36, 0.13), Vector2(0.5, 0.5), Vector2(0.36, 0.87), Vector2(0.0, 1.0)]), at, Color.WHITE, 8)
		"ring":
			var line := PackedVector3Array()
			for i in 15:
				var a := i * 0.95
				line.append(Vector3(cos(a), 0, sin(a)) * lerpf(0.12, 0.44, i / 14.0) + Vector3.UP * 0.08)
			kit.tube(Materials.polished(), line, PackedFloat32Array([0.07]), Color.WHITE, 5)


static func _baluster() -> ArrayMesh:
	return TempleParts._once("shop_baluster", func(kit: MeshKit) -> void:
		kit.lathe(Materials.fresh_plaster(), PackedVector2Array([Vector2(0.06, 0.0), Vector2(0.06, 0.06), Vector2(0.03, 0.12), Vector2(0.06, 0.30), Vector2(0.03, 0.52), Vector2(0.06, 0.60), Vector2(0.06, 0.66)]), Transform3D(), Color.WHITE, 8))


func _solid(size: Vector3, at: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = at
	add_child(collision)


static func _at(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(x, y, z))
