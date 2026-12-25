class_name Terrace
extends Node3D
## The flat roof of the boy's house at night: the stairs' little room, a reed mat, pillows, steel plates, a lantern and the cousins.
## Its origin is on the roof, in the middle of the front edge; -Z goes to the back of the house.

const WIDE := 6.4
const DEEP := 7.0
## The middle of the mat.
const MAT := Vector3(0.35, 0.0, -4.0)

var arrival := Vector3(-1.25, 0.05, -3.3)
var priya := Townsperson.new()
var babu := Townsperson.new()
var mat_place: Interactable
var stairs: Interactable
var plates := Node3D.new()


func _ready() -> void:
	_stair_room()
	_mat()
	_things()
	for side: Array in [[Vector3(0, 0, 0.0), Vector3(WIDE, 6.0, 0.16)], [Vector3(0, 0, -DEEP), Vector3(WIDE, 6.0, 0.16)], [Vector3(-WIDE / 2, 0, -DEEP / 2), Vector3(0.16, 6.0, DEEP)], [Vector3(WIDE / 2, 0, -DEEP / 2), Vector3(0.16, 6.0, DEEP)]]:
		_fence(side[0], side[1])
	_person(priya, "girl", "Priya", MAT + Vector3(1.25, 0.03, 0.45), -2.2, [
		"I counted ninety-four stars. Then Babu sneezed and I lost my place.", "Lie down on the paai, you see them best from there."])
	_person(babu, "small_boy", "Babu", MAT + Vector3(1.15, 0.03, -0.75), -1.2, [
		"Is that one an aeroplane or a star?", "Me: It does not blink. A star!", "Then I want to go there."])
	mat_place = Interactable.make(self, "Lie down on the paai", MAT + Vector3(0.0, 0.3, 0), 1.3)
	stairs = Interactable.make(self, "Go down to the street", Vector3(-1.95, 0.8, -5.0), 0.8)


func _person(who: Townsperson, body: String, called: String, at: Vector3, turn: float, words: Array) -> void:
	who.name = called
	who.person = body
	who.who = called
	who.pose = PersonModel.Pose.SIT_FLOOR
	who.lines = {-1: words}
	who.transform = Transform3D(Basis(Vector3.UP, turn), at)
	add_child(who)


func _fence(at: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 5  # for the camera too, or it hangs in the neem tree
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = at + Vector3.UP * size.y / 2
	body.add_child(collision)
	add_child(body)


## The small room over the stairs, with a door that stands open.
func _stair_room() -> void:
	var kit := MeshKit.new()
	var lime := Materials.plaster()
	var at := Vector3(-2.55, 0, -5.0)
	kit.box(lime, Vector3(1.1, 2.15, 1.9), Transform3D(Basis(), at + Vector3(0, 1.075, 0)), Color(0.86, 0.66, 0.52), 0.04, 0.5, 0.01)
	kit.box(lime, Vector3(1.4, 0.12, 2.2), Transform3D(Basis(), at + Vector3(0.05, 2.2, 0)), Color(0.90, 0.86, 0.76), 0.04, 0.5, 0.008)
	kit.box(Materials.iron(), Vector3(0.02, 1.80, 0.80), Transform3D(Basis(), at + Vector3(0.553, 0.92, 0)), Color(0.05, 0.04, 0.04), 0.0)
	kit.box(Materials.wood(), Vector3(0.05, 1.80, 0.78), Transform3D(Basis(Vector3.UP, 0.9), at + Vector3(0.86, 0.92, -0.62)), Color(0.30, 0.42, 0.40), 0.01)
	for side: float in [-1.0, 1.0]:
		kit.box(Materials.wood(), Vector3(0.08, 1.9, 0.07), Transform3D(Basis(), at + Vector3(0.56, 0.95, side * 0.43)), Color(0.34, 0.24, 0.16), 0.01)
	kit.box(Materials.lamp(), Vector3(0.10, 0.12, 0.08), Transform3D(Basis(), at + Vector3(0.60, 2.02, 0)), Color(1.0, 0.78, 0.45), 0.03)
	kit.commit(self)
	_block(at + Vector3(0, 1.0, 0), Vector3(1.1, 2.0, 1.9))


## A paai: woven reed in two colours, with red ends, and pillows.
func _mat() -> void:
	var kit := MeshKit.new()
	var strips := 46
	for i in strips:
		var z := lerpf(-1.15, 1.15, (i + 0.5) / strips)
		var edge := i < 3 or i >= strips - 3
		for k in 9:
			var x := lerpf(-1.0, 1.0, (k + 0.5) / 9.0)
			var paint := Color(0.70, 0.16, 0.14) if edge else (Color(0.86, 0.76, 0.50) if (i + k) % 2 else Color(0.76, 0.64, 0.38))
			if not edge and (k == 1 or k == 7):
				paint = Color(0.24, 0.42, 0.26)
			kit.box(Materials.clay(), Vector3(2.0 / 9.0, 0.010, 2.3 / strips * 0.94), Transform3D(Basis(), MAT + Vector3(x, 0.012 + ((i + k) % 2) * 0.004, z)), paint, 0.0)
	for n in 2:
		var pillow := Transform3D(Basis(Vector3.UP, 0.12 - n * 0.3), MAT + Vector3(-0.45 + n * 0.75, 0.085, -0.92))
		kit.box(Materials.clay(), Vector3(0.52, 0.13, 0.32), pillow, [Color(0.86, 0.82, 0.74), Color(0.46, 0.58, 0.70)][n], 0.064, 0.05, 0.010)
	kit.commit(self)


func _things() -> void:
	var kit := MeshKit.new()
	# a clay water pot with a tumbler on top, and flower pots along the wall
	kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.10, 0.0), Vector2(0.17, 0.07), Vector2(0.19, 0.16), Vector2(0.14, 0.26), Vector2(0.075, 0.30), Vector2(0.095, 0.34), Vector2(0.08, 0.34)]), _at(2.5, 0.0, -5.9), Color(0.64, 0.34, 0.22), 22)
	kit.lathe(Materials.iron(), PackedVector2Array([Vector2(0.10, 0.345), Vector2(0.10, 0.355), Vector2(0.0, 0.36)]), _at(2.5, 0.0, -5.9), Color(0.80, 0.80, 0.78), 18)
	var random := RandomNumberGenerator.new()
	random.seed = 8
	for i in 6:
		Greenery.pot_plant(kit, self, _at(2.85, 0.0, -1.0 - i * 0.72), i % 3, random)
	# hurricane lantern
	var foot := MAT + Vector3(0.15, 0.02, 1.45)
	kit.lathe(Materials.iron(), PackedVector2Array([Vector2(0.075, 0.0), Vector2(0.085, 0.02), Vector2(0.06, 0.06), Vector2(0.035, 0.075)]), Transform3D(Basis(), foot), Color(0.62, 0.20, 0.14), 16)
	kit.lathe(Materials.iron(), PackedVector2Array([Vector2(0.045, 0.21), Vector2(0.05, 0.23), Vector2(0.025, 0.27), Vector2(0.0, 0.28)]), Transform3D(Basis(), foot), Color(0.62, 0.20, 0.14), 16)
	kit.lathe(Materials.glow(), PackedVector2Array([Vector2(0.006, 0.085), Vector2(0.016, 0.115), Vector2(0.0, 0.165)]), Transform3D(Basis(), foot), Color(1.0, 0.66, 0.26), 10)
	for side: float in [-1.0, 1.0]:
		kit.tube(Materials.iron(), PackedVector3Array([foot + Vector3(side * 0.07, 0.03, 0), foot + Vector3(side * 0.085, 0.14, 0), foot + Vector3(side * 0.05, 0.24, 0)]), PackedFloat32Array([0.005]), Color(0.62, 0.20, 0.14), 6)
	kit.tube(Materials.iron(), PackedVector3Array([foot + Vector3(-0.06, 0.24, 0), foot + Vector3(-0.05, 0.33, 0), foot + Vector3(0.05, 0.33, 0), foot + Vector3(0.06, 0.24, 0)]), PackedFloat32Array([0.003]), Color(0.7, 0.7, 0.68), 5)
	# a line with washing at the front
	kit.tube(Materials.iron(), PackedVector3Array([Vector3(-2.9, 1.9, -1.0), Vector3(0, 1.78, -1.0), Vector3(2.9, 1.9, -1.0)]), PackedFloat32Array([0.004]), Color(0.4, 0.4, 0.4), 4)
	for post: float in [-2.9, 2.9]:
		kit.tube(Materials.wood(), PackedVector3Array([Vector3(post, 0, -1.0), Vector3(post, 1.95, -1.0)]), PackedFloat32Array([0.025]), Color(0.46, 0.34, 0.22), 7)
	kit.commit(self)
	var light := OmniLight3D.new()
	light.position = foot + Vector3.UP * 0.30
	light.light_color = Color(1.0, 0.62, 0.28)
	light.omni_range = 4.6
	light.set_script(preload("res://scenes/world/evening_light.gd"))
	add_child(light)
	for i in 5:
		var plate := Goods.plate()
		var cup := Goods.tumbler()
		var a := TAU * i / 5.0 + 0.3
		plate.position = MAT + Vector3(0.45 + cos(a) * 0.42, 0.02, 0.25 + sin(a) * 0.42)
		plate.rotation.y = a * 2.0
		cup.position = plate.position + Vector3(cos(a + 0.5), 0, sin(a + 0.5)) * 0.20
		plates.add_child(plate)
		plates.add_child(cup)
	plates.hide()
	add_child(plates)


func _block(at: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = at
	body.add_child(collision)
	add_child(body)


static func _at(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(x, y, z))
