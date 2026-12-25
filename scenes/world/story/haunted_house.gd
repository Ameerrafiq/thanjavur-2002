class_name HauntedHouse
extends Node3D
## The house at the end of the temple street where nobody has lived for forty years. Its front is +Z. The hall inside lies deep
## under the town, where no daylight comes; the door takes him there and back.
## Inside: light the lamp, wipe the mirror, read what only the mirror can read, and lift the board under the clock.

signal lit
signal found  ## he has the copper plate

const WIDE := 9.8
const HIGH := 7.6
const DOOR := Vector2(1.7, 2.9)
const DOWN := -60.0
const ROOM := Vector3(9.0, 4.2, 8.0)
const INDOORS := 8  ## drawing layer of the hall: the lights of the town do not reach it
const LIME := Color(0.44, 0.42, 0.37)

var door: Interactable
var way_out: Interactable
var lamp_place: Interactable
var mirror_place: Interactable
var clock_place: Interactable
var board_place: Interactable
var hall := Node3D.new()
var mirror := Mirror.new()
var inside := false
var is_lit := false

var _bright := 1.0
var _lamp := OmniLight3D.new()
var _match := OmniLight3D.new()
var _flame: MeshInstance3D
var _board: MeshInstance3D
var _man := PersonModel.new()
var _time := 0.0
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_random.seed = 1661
	_front()
	_creepers()
	hall.position.y = DOWN
	add_child(hall)
	_room()
	_furniture()
	_clock()
	_lights()
	door = Interactable.make(self, "Try the door", Vector3(0, 1.3, 0.3), 1.3)
	way_out = Interactable.make(hall, "Go out", Vector3(0, 1.2, -0.2), 1.1)
	lamp_place = Interactable.make(hall, "Light the oil lamp", Vector3(-2.3, 0.9, -2.7), 1.0)
	mirror_place = Interactable.make(hall, "Wipe the dust off the mirror", Vector3(0, 1.2, -7.4), 1.1)
	clock_place = Interactable.make(hall, "Look at the clock", Vector3(-3.9, 1.2, -5.4), 1.1)
	board_place = Interactable.make(hall, "Lift the loose board under the clock", Vector3(-3.5, 0.3, -5.4), 1.1)
	start()


## Everything untouched: dark, dusty, and the plate still under the board.
func start() -> void:
	is_lit = false
	mirror.dust = 1.0
	_lamp.visible = false
	_flame.visible = false
	_man.hide()
	_board.rotation.z = 0.0
	lamp_place.enabled = true
	for place: Interactable in [mirror_place, clock_place, board_place]:
		place.enabled = false


func light() -> void:
	is_lit = true
	_bright = 1.0
	_lamp.visible = true
	_flame.visible = true
	lamp_place.enabled = false
	mirror_place.enabled = mirror.dust > 0.5
	clock_place.enabled = true
	lit.emit()


## The oil is nearly gone.
func dim(share: float) -> void:
	create_tween().tween_property(self, "_bright", share, 0.4)


func wipe() -> void:
	mirror_place.enabled = false
	EventBus.play("paper", mirror_place.global_position)
	await create_tween().tween_property(mirror, "dust", 0.0, 1.6).finished
	clock_place.enabled = false
	board_place.enabled = true


func lift() -> void:
	board_place.enabled = false
	EventBus.play("wood", board_place.global_position)
	await create_tween().tween_property(_board, "rotation:z", 1.1, 0.7).set_trans(Tween.TRANS_BACK).finished
	found.emit()


## The man whom only the mirror shows.
func man_in_the_mirror(yes: bool) -> void:
	_man.visible = yes


func arrival() -> Vector3:
	return hall.global_transform * Vector3(0, 0.05, -1.2)


func outside() -> Vector3:
	return global_transform * Vector3(0, 0.05, 2.9)


func _process(delta: float) -> void:
	if not inside:
		return
	_time += delta
	var wind := 0.84 + 0.10 * sin(_time * 9.1) * sin(_time * 5.3) + 0.06 * sin(_time * 23.0)
	_lamp.light_energy = 7.0 * wind * _bright
	_match.light_energy = (0.5 if is_lit else 2.2) * wind
	_flame.scale = Vector3(1.0, 0.9 + 0.35 * (wind - 0.8), 1.0)


func hold_match(at: Vector3) -> void:
	_match.global_position = at


# --- outside

func _front() -> void:
	var kit := MeshKit.new()
	var lime := Materials.plaster()
	var holes: Array[Rect2] = [Rect2(-DOOR.x / 2, 0.6, DOOR.x, DOOR.y)]
	for x: float in [-3.2, 3.2]:
		holes.append(Rect2(x - 0.55, 1.5, 1.1, 1.7))
	for x: float in [-3.2, 0.0, 3.2]:
		holes.append(Rect2(x - 0.5, 4.9, 1.0, 1.8))
	var colors := func(y: float) -> Color: return LIME.darkened(0.45) if y < 0.6 else LIME.darkened(0.10 if y > 4.0 else 0.22)
	kit.wall(lime, Rect2(-WIDE / 2, 0, WIDE, HIGH), 0.0, holes, 0.42, colors)
	kit.box(lime, Vector3(WIDE - 0.02, HIGH, 6.4), Street.at(0, HIGH / 2, -3.66), LIME.darkened(0.25), 0.04, 0.8, 0.02)
	kit.box(Materials.wood(), Vector3(WIDE - 0.3, HIGH - 0.4, 0.1), Street.at(0, HIGH / 2, -0.44), Color(0.05, 0.045, 0.04), 0.0)
	for step in 3:
		kit.box(Materials.stone(), Vector3(4.4 - step * 0.5, 0.2, 2.0 - step * 0.45), Street.at(0, 0.1 + step * 0.2, 0.75 - step * 0.12), Color(0.60, 0.56, 0.50), 0.03)
	# a porch on heavy pillars, one of them cracked and leaning
	for x: float in [-2.1, 2.1]:
		var lean := Transform3D(Basis(Vector3.BACK, 0.035 if x > 0 else 0.0), Vector3(x, 0, 1.45))
		kit.lathe(lime, PackedVector2Array([Vector2(0.42, 0.0), Vector2(0.42, 0.55), Vector2(0.30, 0.68), Vector2(0.27, 3.0), Vector2(0.36, 3.15), Vector2(0.42, 3.42)]), lean, LIME.darkened(0.12), 20)
		_solid(Vector3(0.7, 3.4, 0.7), Vector3(x, 1.7, 1.45))
	kit.box(lime, Vector3(5.6, 0.34, 2.2), Street.at(0, 3.62, 0.95), LIME.darkened(0.06), 0.06, 0.6, 0.03)
	for i in 9:
		if i in [2, 5, 6]:  # broken away
			continue
		kit.lathe(lime, PackedVector2Array([Vector2(0.06, 3.8), Vector2(0.11, 3.95), Vector2(0.05, 4.15), Vector2(0.09, 4.3)]), Street.at(-2.5 + i * 0.62, 0, 1.9), LIME.lightened(0.05), 10)
	kit.box(lime, Vector3(2.2, 0.12, 0.2), Transform3D(Basis(Vector3.BACK, 0.05), Vector3(-1.7, 4.36, 1.9)), LIME, 0.03)
	# a cornice that crumbles, and a round gable with a clock that stopped at half past four
	for i in 14:
		if i in [3, 9, 10]:
			continue
		kit.box(lime, Vector3(0.68, 0.5 + 0.12 * _random.randf(), 0.36), Transform3D(Basis(Vector3.BACK, _random.randfn() * 0.03), Vector3((i - 6.5) * 0.70, HIGH + 0.2, -0.10)), LIME.darkened(_random.randf() * 0.2), 0.05)
	kit.box(lime, Vector3(WIDE + 0.3, 0.2, 0.5), Street.at(0, HIGH - 0.15, 0.0), LIME.lightened(0.04), 0.05, 0.6, 0.02)
	kit.lathe(lime, PackedVector2Array([Vector2(1.40, -0.2), Vector2(1.40, 0.1), Vector2(1.25, 0.22), Vector2(0.0, 0.22)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, HIGH + 0.85, 0.0)), LIME, 26)
	kit.lathe(Materials.fresh_plaster(), PackedVector2Array([Vector2(0.92, 0.2), Vector2(0.86, 0.26), Vector2(0.0, 0.27)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, HIGH + 0.85, 0.0)), Color(0.74, 0.70, 0.58), 26)
	_hands(kit, Transform3D(Basis(), Vector3(0, HIGH + 0.85, 0.29)), 0.72)
	# the door: two tall wings with iron, a chain, and one window of glass above
	for side: float in [-1.0, 1.0]:
		kit.box(Materials.wood(), Vector3(DOOR.x / 2 - 0.02, DOOR.y, 0.09), Street.at(side * DOOR.x / 4, 0.6 + DOOR.y / 2, -0.26), Color(0.24, 0.17, 0.12), 0.01)
		for i in 3:
			for k in 2:
				kit.box(Materials.wood(), Vector3(0.30, 0.72, 0.05), Street.at(side * DOOR.x / 4 + (k - 0.5) * 0.36, 1.15 + i * 0.90, -0.20), Color(0.30, 0.21, 0.15), 0.015)
		kit.lathe(Materials.brass(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.07, 0.01), Vector2(0.04, 0.06), Vector2(0, 0.07)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(side * 0.14, 1.95, -0.18)), Color(0.50, 0.42, 0.24), 12)
	var chain := PackedVector3Array()
	for i in 9:
		chain.append(Vector3(-0.16 + i * 0.04, 1.90 - 0.14 * sin(i * PI / 8.0), -0.10))
	kit.tube(Materials.iron(), chain, PackedFloat32Array([0.013]), Color(0.36, 0.25, 0.18), 6)
	# windows: shutters that hang, planks across
	for hole: Rect2 in holes.slice(1):
		var middle: Vector2 = hole.get_center()
		for side: float in [-1.0, 1.0]:
			if _random.randf() < 0.25:
				continue
			var hang := Basis(Vector3.BACK, _random.randfn() * 0.07) * Basis(Vector3.UP, side * _random.randf_range(0.0, 0.9))
			for slat in 11:
				kit.box(Materials.wood(), Vector3(hole.size.x / 2 - 0.05, 0.10, 0.03), Transform3D(hang, Vector3(middle.x + side * hole.size.x / 4, hole.position.y + 0.12 + slat * hole.size.y / 11.4, -0.06)) * Transform3D(Basis(Vector3.RIGHT, 0.5), Vector3.ZERO), Color(0.22, 0.26, 0.24).darkened(_random.randf() * 0.4), 0.0)
		for plank in 1 + _random.randi() % 2:
			kit.box(Materials.wood(), Vector3(hole.size.x + 0.5, 0.17, 0.04), Transform3D(Basis(Vector3.BACK, _random.randf_range(-0.5, 0.5)), Vector3(middle.x, middle.y + (plank - 0.5) * 0.6, 0.05)), Color(0.40, 0.34, 0.27), 0.01)
	# the roots of a banyan that grows on the roof, down over the wall
	for root in 11:
		var x := -4.6 + absf(_random.randfn()) * 1.5
		var line := PackedVector3Array()
		for i in 15:
			line.append(Vector3(x, HIGH + 0.5 - i * (HIGH + 0.4) / 14.0 * _random.randf_range(0.97, 1.0), 0.07))
			x += _random.randfn() * 0.13
		var thick := _random.randf_range(0.035, 0.10)
		kit.tube(Materials.bark(), line, PackedFloat32Array([thick * 1.3, thick, thick * 0.8, thick * 0.6]), Color(0.46, 0.40, 0.34), 7)
	kit.commit(self).set_instance_shader_parameter("wall_top", HIGH)
	_solid(Vector3(WIDE, HIGH, 6.8), Vector3(0, HIGH / 2, -3.5))
	for step in 3:
		_solid(Vector3(4.4 - step * 0.5, 0.2, 2.0 - step * 0.45), Vector3(0, 0.1 + step * 0.2, 0.75 - step * 0.12))
	var tree := StreetTree.new()
	tree.kind = StreetTree.Kind.NEEM
	tree.tree_seed = 1661
	tree.position = Vector3(-3.4, HIGH - 1.4, -2.2)
	tree.scale = Vector3.ONE * 0.62
	add_child(tree)


func _hands(kit: MeshKit, at: Transform3D, size: float) -> void:
	var dark := Color(0.10, 0.09, 0.08)
	for i in 12:
		var a := TAU * i / 12
		kit.box(Materials.iron(), Vector3(0.05, 0.16, 0.02) * size, at * Transform3D(Basis(Vector3.BACK, -a), Vector3(sin(a), cos(a), 0) * size * 0.95), dark, 0.0)
	for hand: Array in [[TAU * 4.5 / 12.0, 0.52, 0.09], [PI, 0.84, 0.06]]:  # half past four
		var turn := Basis(Vector3.BACK, -(hand[0] as float))
		kit.box(Materials.iron(), Vector3(hand[2] * size, hand[1] * size, 0.02), at * Transform3D(turn, turn * Vector3(0, (hand[1] as float) * size * 0.42, 0.015)), dark, 0.0)


func _creepers() -> void:
	var hedge := Greenery.Hedge.new()
	for i in 26:
		var x := _random.randf_range(-4.7, 4.7)
		if absf(x) < 2.4:
			continue
		Greenery.bush(hedge, Transform3D(Basis(Vector3.UP, i), Vector3(x, 0.0 if i < 12 else _random.randf_range(3.6, HIGH + 0.4), 0.35 if i < 12 else 0.05)), _random.randf_range(0.35, 0.95) if i < 12 else _random.randf_range(0.25, 0.5), 0 if i % 3 else 3, _random)
	hedge.commit(self, 50.0)


# --- inside

func _room() -> void:
	var kit := MeshKit.new()
	var back := MeshKit.new()
	var lime := Materials.plaster()
	var wall := Color(0.36, 0.40, 0.36)
	var w := ROOM.x
	var h := ROOM.y
	var d := ROOM.z
	var floor_color := Color(0.42, 0.17, 0.13)
	for i in 6:
		for k in 5:
			kit.box(Materials.polished(), Vector3(w / 6 - 0.01, 0.2, d / 5 - 0.01), Street.at((i - 2.5) * w / 6, -0.1, -(k + 0.5) * d / 5), floor_color.darkened(0.25 + 0.25 * _random.randf()), 0.004)
	kit.box(lime, Vector3(w + 0.8, 0.3, d + 0.8), Street.at(0, h + 0.15, -d / 2), Color(0.30, 0.28, 0.25), 0.0, 1.0, 0.01)
	for i in 5:
		kit.box(Materials.wood(), Vector3(w, 0.26, 0.20), Street.at(0, h - 0.14, -(i + 0.5) * d / 5), Color(0.20, 0.14, 0.10), 0.02)
	kit.box(lime, Vector3(0.3, h, d + 0.6), Street.at(-w / 2 - 0.15, h / 2, -d / 2), wall, 0.03, 0.9, 0.01)
	# the wall with the window, in four pieces
	for piece: Array in [[Vector3(0.3, h, 2.9), Vector3(0, h / 2, -1.25)], [Vector3(0.3, h, 4.2), Vector3(0, h / 2, -d + 1.9)], [Vector3(0.3, 1.3, 1.4), Vector3(0, 0.65, -3.3)], [Vector3(0.3, 1.0, 1.4), Vector3(0, h - 0.5, -3.3)]]:
		kit.box(lime, piece[0], Transform3D(Basis(), Vector3(w / 2 + 0.15, 0, 0) + (piece[1] as Vector3)), wall, 0.03, 0.9, 0.01)
	for i in 5:
		kit.tube(Materials.iron(), PackedVector3Array([Vector3(w / 2 + 0.1, 1.3, -2.72 - i * 0.29), Vector3(w / 2 + 0.1, 3.2, -2.72 - i * 0.29)]), PackedFloat32Array([0.014]), Color(0.20, 0.15, 0.12), 6)
	kit.box(lime, Vector3(w + 0.6, h, 0.3), Street.at(0, h / 2, 0.15), wall, 0.03, 0.9, 0.01)
	back.box(lime, Vector3(w + 0.6, h, 0.3), Street.at(0, h / 2, -d - 0.15), wall, 0.03, 0.9, 0.01)
	for side: float in [-1.0, 1.0]:
		kit.box(Materials.wood(), Vector3(0.82, 2.7, 0.08), Street.at(side * 0.42, 1.35, -0.04), Color(0.22, 0.15, 0.10), 0.01)
		kit.box(Materials.wood(), Vector3(0.12, 2.9, 0.12), Street.at(side * 0.92, 1.45, -0.06), Color(0.18, 0.12, 0.08), 0.02)
	kit.box(Materials.wood(), Vector3(2.0, 0.16, 0.14), Street.at(0, 2.86, -0.06), Color(0.18, 0.12, 0.08), 0.02)
	# what somebody wrote with charcoal, the wrong way round: only the mirror can read it
	var words := MaligaiKadai.painted("கடிகாரத்தின் அடியில்\nUNDER THE CLOCK", Vector3(-2.75, 2.15, -0.02), 0.36, Color(0.05, 0.045, 0.04), Paper.tamil())
	words.basis = Basis(Vector3.UP, PI).scaled(Vector3(-1, 1, 1))
	words.double_sided = true
	words.layers = INDOORS
	hall.add_child(words)
	# the great mirror, in a carved frame
	mirror.position = Vector3(0, 1.75, -d + 0.09)
	hall.add_child(mirror)
	var gold := Color(0.50, 0.36, 0.16)
	for side: float in [-1.0, 1.0]:
		back.box(Materials.wood(), Vector3(0.17, 3.0, 0.14), Street.at(side * 1.03, 1.75, -d + 0.07), gold, 0.05)
		back.box(Materials.wood(), Vector3(2.2, 0.17, 0.14), Street.at(0, 1.75 + side * 1.43, -d + 0.07), gold, 0.05)
	for i in 7:
		var a := PI * i / 6.0
		back.lathe(Materials.wood(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.15, 0.02), Vector2(0.10, 0.08), Vector2(0.0, 0.10)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(cos(a) * 0.72, 3.24 + sin(a) * 0.30, -d + 0.08)), gold.lightened(0.1), 14)
	kit.commit(hall).layers = INDOORS
	back.commit(hall).layers = Mirror.BEHIND
	for solid: Array in [[Vector3(w + 1, 0.4, d + 1), Vector3(0, -0.2, -d / 2)], [Vector3(w + 1, 0.4, d + 1), Vector3(0, h + 0.2, -d / 2)], [Vector3(0.4, h, d), Vector3(-w / 2 - 0.2, h / 2, -d / 2)], [Vector3(0.4, h, d), Vector3(w / 2 + 0.2, h / 2, -d / 2)],
			[Vector3(w, h, 0.4), Vector3(0, h / 2, 0.2)], [Vector3(w, h, 0.4), Vector3(0, h / 2, -d - 0.2)]]:
		_solid(solid[0], solid[1], hall)
	_man.person = "appa"
	_man.other_colors = {"Top": [Color(0.20, 0.19, 0.22)], "Bottom": [Color(0.12, 0.12, 0.14)], "skin": 0.5}
	_man.act = PersonModel.Act.COMB
	_man.position = Vector3(1.0, 0, -0.9)
	_man.rotation.y = PI
	hall.add_child(_man)


## Armchairs and a sofa under white sheets, a table with the lamp, a fallen lamp of glass, books, webs in the corners.
func _furniture() -> void:
	var kit := MeshKit.new()
	var sheet := Color(0.56, 0.55, 0.50)
	for row: Array in [[Vector3(2.9, 0, -5.9), -0.6, 1.0], [Vector3(2.5, 0, -1.7), -2.2, 1.0], [Vector3(-3.1, 0, -7.0), 0.5, 0.9]]:
		var here := Transform3D(Basis(Vector3.UP, row[1]).scaled(Vector3.ONE * (row[2] as float)), row[0])
		kit.box(Materials.cloth(), Vector3(1.05, 0.55, 0.95), here * Street.at(0, 0.28, 0), sheet, 0.10, 0.3, 0.05)
		kit.box(Materials.cloth(), Vector3(1.05, 1.15, 0.34), here * Street.at(0, 0.60, -0.36), sheet, 0.13, 0.3, 0.05)
		for side: float in [-1.0, 1.0]:
			kit.box(Materials.cloth(), Vector3(0.26, 0.78, 0.92), here * Street.at(side * 0.46, 0.40, 0), sheet.darkened(0.05), 0.11, 0.3, 0.05)
		_solid(Vector3(1.1, 1.0, 1.0), row[0] + Vector3(0, 0.5, 0), hall)
	var table := Transform3D(Basis(Vector3.UP, 0.2), Vector3(-2.3, 0, -2.7))
	kit.box(Materials.wood(), Vector3(1.0, 0.06, 0.66), table * Street.at(0, 0.76, 0), Color(0.30, 0.20, 0.13), 0.02)
	for x: float in [-0.42, 0.42]:
		for z: float in [-0.26, 0.26]:
			kit.lathe(Materials.wood(), PackedVector2Array([Vector2(0.025, 0.0), Vector2(0.045, 0.2), Vector2(0.03, 0.45), Vector2(0.05, 0.74)]), table * Street.at(x, 0, z), Color(0.26, 0.17, 0.11), 10)
	kit.lathe(Materials.brass(), PackedVector2Array([Vector2(0.10, 0.79), Vector2(0.08, 0.82), Vector2(0.02, 0.86), Vector2(0.018, 1.06), Vector2(0.09, 1.10), Vector2(0.10, 1.13), Vector2(0.0, 1.10)]), table, Color(0.62, 0.46, 0.22), 16)
	for i in 5:
		kit.box(Materials.paper(), Vector3(0.20, 0.035, 0.28), table * Transform3D(Basis(Vector3.UP, i * 0.35), Vector3(0.28, 0.81 + i * 0.036, -0.05)), [Color(0.40, 0.14, 0.12), Color(0.18, 0.28, 0.26), Color(0.42, 0.34, 0.20)][i % 3], 0.004)
	_solid(Vector3(1.0, 0.8, 0.7), Vector3(-2.3, 0.4, -2.7), hall)
	# the lamp of glass that once hung from the ceiling
	kit.tube(Materials.iron(), PackedVector3Array([Vector3(1.0, 4.2, -4.2), Vector3(1.04, 3.5, -4.16), Vector3(1.0, 3.1, -4.2)]), PackedFloat32Array([0.012]), Color(0.22, 0.18, 0.14), 5)
	for i in 16:
		var a := i * 2.4
		kit.box(Materials.polished(), Vector3(0.07, 0.012, 0.05), Transform3D(Basis(Vector3.UP, a), Vector3(1.0 + cos(a) * 0.05 * i * 0.7, 0.01, -4.2 + sin(a) * 0.05 * i * 0.7)), Color(0.46, 0.52, 0.52), 0.0)
	for corner: Vector3 in [Vector3(-4.45, 4.1, -7.9), Vector3(4.45, 4.1, -7.9), Vector3(-4.45, 4.1, -0.1), Vector3(4.45, 4.1, -0.1)]:
		var inward := Vector3(-signf(corner.x), 0, 1.0 if corner.z < -4 else -1.0)
		for i in 9:
			var share := 0.16 + i * 0.11
			var a := corner + Vector3(inward.x * share, 0, 0)
			var b := corner + Vector3(0, 0, inward.z * share)
			kit.tube(Materials.clay(), PackedVector3Array([a, (a + b) / 2 + Vector3(0, -0.10 * share, 0) - inward * 0.06, b]), PackedFloat32Array([0.0022]), Color(0.52, 0.52, 0.50), 3)
		for i in 5:
			kit.tube(Materials.clay(), PackedVector3Array([corner, corner + Vector3(inward.x * i / 4.0, -0.04 * i, inward.z * (4 - i) / 4.0) * 1.15]), PackedFloat32Array([0.0022]), Color(0.52, 0.52, 0.50), 3)
	kit.commit(hall).layers = INDOORS


## A tall clock at the wall. It stands still at half past four.
func _clock() -> void:
	var kit := MeshKit.new()
	var here := Transform3D(Basis(Vector3.UP, PI / 2), Vector3(-4.22, 0, -5.4))
	var teak := Color(0.30, 0.19, 0.11)
	kit.box(Materials.wood(), Vector3(0.74, 0.5, 0.46), here * Street.at(0, 0.25, 0), teak, 0.03)
	kit.box(Materials.wood(), Vector3(0.54, 1.2, 0.36), here * Street.at(0, 1.10, 0), teak.darkened(0.1), 0.02)
	kit.box(Materials.wood(), Vector3(0.72, 0.72, 0.44), here * Street.at(0, 2.05, 0), teak, 0.03)
	kit.box(Materials.wood(), Vector3(0.84, 0.10, 0.52), here * Street.at(0, 2.46, 0), teak.lightened(0.05), 0.03)
	kit.lathe(Materials.fresh_plaster(), PackedVector2Array([Vector2(0.28, 0.0), Vector2(0.26, 0.015), Vector2(0.0, 0.02)]), here * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 2.05, 0.225)), Color(0.72, 0.68, 0.56), 24)
	_hands(kit, here * Street.at(0, 2.05, 0.25), 0.24)
	kit.box(Materials.polished(), Vector3(0.34, 0.86, 0.02), here * Street.at(0, 1.10, 0.185), Color(0.07, 0.08, 0.08), 0.0)
	kit.lathe(Materials.brass(), PackedVector2Array([Vector2(0.0, -0.012), Vector2(0.09, -0.008), Vector2(0.09, 0.008), Vector2(0.0, 0.012)]), here * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0.05, 0.86, 0.20)), Color(0.66, 0.50, 0.24), 16)
	kit.commit(hall).layers = INDOORS
	_solid(Vector3(0.5, 2.4, 0.8), Vector3(-4.22, 1.2, -5.4), hall)
	var board := MeshKit.new()
	board.box(Materials.wood(), Vector3(0.62, 0.05, 0.80), Street.at(0.31, 0, 0), Color(0.34, 0.24, 0.16), 0.01)
	_board = board.commit(hall)
	_board.position = Vector3(-3.92, 0.03, -5.4)
	_board.layers = INDOORS


func _lights() -> void:
	_lamp.position = Vector3(-2.3, 1.32, -2.7)
	_lamp.light_color = Color(1.0, 0.62, 0.28)
	_lamp.omni_range = 9.0
	_lamp.omni_attenuation = 0.8
	_lamp.shadow_enabled = true
	_lamp.light_volumetric_fog_energy = 0.6
	hall.add_child(_lamp)
	_match.light_color = Color(1.0, 0.58, 0.26)
	_match.omni_range = 5.0
	_match.light_volumetric_fog_energy = 0.3
	_match.position = Vector3(0, 1.3, -1.4)
	hall.add_child(_match)
	var fire := MeshKit.new()
	fire.lathe(Materials.glow(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.018, 0.025), Vector2(0.012, 0.055), Vector2(0.0, 0.10)]), Transform3D(), Color(1.0, 0.70, 0.30), 8)
	_flame = fire.commit(hall)
	_flame.position = Vector3(-2.3, 1.12, -2.7)
	_flame.layers = INDOORS
	var moon := SpotLight3D.new()
	moon.look_at_from_position(Vector3(8.8, 6.3, -2.4), Vector3(1.6, 0, -4.3))
	moon.light_color = Color(0.56, 0.68, 1.0)
	moon.light_energy = 9.0
	moon.spot_range = 16.0
	moon.spot_angle = 16.0
	moon.shadow_enabled = true
	moon.light_volumetric_fog_energy = 5.0
	hall.add_child(moon)


func _solid(size: Vector3, at: Vector3, parent: Node3D = self) -> void:
	var body := StaticBody3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	body.add_child(collision)
	body.position = at
	parent.add_child(body)
