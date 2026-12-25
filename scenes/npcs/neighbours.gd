class_name Neighbours
extends Node3D
## The people of the two streets who are not part of the story, and where they are. What they say is in assets/voices/lines.json.

@export var home_lane: Node3D
@export var street: FestivalStreet


func _ready() -> void:
	const P := PersonModel.Pose
	var lane := (home_lane.get_node("Route") as Path3D).curve
	var road := (street.get_node("Route") as Path3D).curve
	_on_porch("House5", -1.9, "thatha", "Thatha", "thatha")
	_on_porch("House9", 1.9, "paati", "Kamala Paati", "kamala",
		{"Bottom": [Color(0.64, 0.62, 0.74), Color(0.30, 0.22, 0.42), Color(0.44, 0.38, 0.58), 2, 0.05], "Pallu": [Color(0.64, 0.62, 0.74), Color(0.30, 0.22, 0.42), Color(0.44, 0.38, 0.58), 2, 0.05]})
	_add("amma", "Selvi Akka", _on(lane, 61.0, 2.0, -PI / 2), P.STAND, "selvi",
		_saree(Color(0.62, 0.22, 0.44), Color(0.84, 0.70, 0.30), Color(0.86, 0.60, 0.36), Color(0.24, 0.34, 0.52)))
	_add("paati", "Poo Amma", _on(lane, 68.3, -0.4, PI), P.SIT_FLOOR, "poo",
		_saree(Color(0.84, 0.50, 0.22), Color(0.50, 0.16, 0.12), Color(0.94, 0.72, 0.34), Color(0.36, 0.42, 0.24)))
	_flowers(_on(lane, 67.6, -0.4, PI))
	var man := _add("appa", "Ravi Mama", Transform3D(), P.STAND, "ravi",
		{"Top": [Color(0.80, 0.74, 0.58), Color.WHITE, Color(0.56, 0.42, 0.28), 1, 0.04], "Bottom": [Color(0.30, 0.34, 0.40)], "skin": 0.68})
	man.stroll(lane, 18.0, 58.0, 1.2, 1.15)
	var woman := _add("amma", "Latha Aunty", Transform3D(), P.STAND, "latha",
		_saree(Color(0.88, 0.70, 0.28), Color(0.62, 0.14, 0.16), Color(0.72, 0.30, 0.18), Color(0.60, 0.14, 0.18)))
	woman.stroll(lane, 24.0, 64.0, -1.1, 0.95)
	# the festival street
	_add("annachi", "Mani Anna", street.spot(33.2, -4.3).rotated_local(Vector3.UP, PI / 2), P.STAND, "mani",
		{"Top": [Color(0.48, 0.60, 0.70), Color.WHITE, Color(0.30, 0.42, 0.55), 1, 0.05], "Bottom": [Color(0.52, 0.30, 0.26), Color(0.30, 0.16, 0.14), Color(0.36, 0.20, 0.18), 1, 0.06], "skin": 0.70})
	_add("bhai", "Ibrahim Bhai", Transform3D(Basis(Vector3.UP, 0.7), Vector3(-9.2, 0.05, 50.6)), P.STAND, "ibrahim")
	_add("bhai", "Yusuf", Transform3D(Basis(Vector3.UP, 2.2), Vector3(-16.6, 0.04, 48.6)), P.SIT_FLOOR, "yusuf",
		{"Top": [Color(0.62, 0.72, 0.66)], "Bottom": [Color(0.86, 0.85, 0.80), Color(0.5, 0.5, 0.5)], "skin": 0.90})
	_add("small_boy", "Ismail", Transform3D(Basis(Vector3.UP, -0.8), Vector3(-7.4, 0.05, 45.0)), P.STAND, "ismail",
		{"Top": [Color(0.88, 0.88, 0.84)], "Bottom": [Color(0.34, 0.46, 0.38)], "skin": 0.92})
	_add("amma", "Mary Aunty", Transform3D(Basis(Vector3.UP, PI + 0.5), Vector3(7.6, 0.05, 76.2)), P.STAND, "mary",
		_saree(Color(0.36, 0.52, 0.72), Color(0.90, 0.88, 0.80), Color(0.60, 0.72, 0.86), Color(0.92, 0.90, 0.84)))
	_add("girl", "Jenifer", Transform3D(Basis(Vector3.UP, PI - 0.4), Vector3(12.0, 0.05, 75.6)), P.STAND, "jenifer",
		{"Top": [Color(0.90, 0.88, 0.84), Color.WHITE, Color(0.70, 0.20, 0.24), 3, 0.05], "Bottom": [Color(0.22, 0.42, 0.32), Color(0.84, 0.72, 0.36), Color(0.60, 0.74, 0.50), 2, 0.06, 0.3], "skin": 0.90})
	var one := _add("thatha", "Master", Transform3D(), P.STAND, "master", {"Top": [Color(0.84, 0.80, 0.68)], "skin": 0.76})
	one.stroll(road, 8.0, 30.0, 1.3, 0.8)
	var two := _add("girl", "Meena", Transform3D(), P.STAND, "meena",
		{"Top": [Color(0.42, 0.60, 0.72)], "Bottom": [Color(0.86, 0.48, 0.22), Color(0.36, 0.20, 0.40), Color(0.96, 0.76, 0.36), 3, 0.07, 0.4], "skin": 0.74})
	two.stroll(road, 36.0, 64.0, -1.0, 1.1)


func _on_porch(house: String, x: float, person: String, who: String, voice: String, colors := {}) -> void:
	var at := (home_lane.get_node("Houses/" + house) as Node3D).global_transform * Transform3D(Basis(), Vector3(x, 0, 0.62))
	_add(person, who, at, PersonModel.Pose.SIT, voice, colors)


func _add(person: String, who: String, at: Transform3D, pose: PersonModel.Pose, voice: String, colors := {}) -> Townsperson:
	var made := Townsperson.new()
	made.name = who.replace(" ", "").replace("'", "")
	made.person = person
	made.who = who
	made.pose = pose
	made.voice = voice
	made.colors = colors
	made.transform = at
	add_child(made)
	return made


## A place in Home Lane, in metres along the route and to its right. At turn 0 he or she looks up the lane, to the temple.
func _on(curve: Curve3D, along: float, aside: float, turn := 0.0) -> Transform3D:
	var here := curve.sample_baked(along)
	var way := (curve.sample_baked(along + 0.2) - curve.sample_baked(along - 0.2)).normalized()
	var side := way.cross(Vector3.UP)
	return Transform3D(Basis(-side, Vector3.UP, way) * Basis(Vector3.UP, turn), here + side * aside)


static func _saree(main: Color, border: Color, pattern: Color, blouse: Color) -> Dictionary:
	var cloth := [main, border, pattern, 3 if main.r > 0.5 else 2, 0.06, 0.5]
	return {"Top": [blouse, Color.WHITE, Color.WHITE, 0, 0.03, 0.3], "Bottom": cloth, "Pallu": cloth, "skin": randf_range(0.72, 0.9)}


## A flat basket with strings of jasmine and heaps of marigold.
func _flowers(at: Transform3D) -> void:
	var kit := MeshKit.new()
	var random := RandomNumberGenerator.new()
	random.seed = 12
	for n in 3:
		var foot := at * Transform3D(Basis(), Vector3(-0.5 + n * 0.5, 0, -0.25 - 0.1 * (n % 2)))
		kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.18, 0.0), Vector2(0.23, 0.07), Vector2(0.24, 0.07), Vector2(0.22, 0.09), Vector2(0.17, 0.03), Vector2(0.0, 0.03)]), foot, Color(0.62, 0.45, 0.24), 18)
		var paint: Color = [Color(0.95, 0.94, 0.86), Color(0.95, 0.58, 0.08), Color(0.86, 0.22, 0.30)][n]
		for i in 90:
			var a := i * 2.4
			var far := 0.0185 * sqrt(float(i))
			kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0, -0.014), Vector2(0.017, 0.0), Vector2(0.009, 0.013), Vector2(0, 0.012)]),
				foot * Transform3D(Basis(Vector3.RIGHT, random.randfn() * 0.5), Vector3(cos(a) * far, 0.075 + 0.075 * (1.0 - far / 0.18) + random.randf() * 0.01, sin(a) * far)), paint.darkened(random.randf() * 0.15), 6)
	kit.commit(self)
