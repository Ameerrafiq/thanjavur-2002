class_name Neighbours
extends Node3D
## The people of the town who are not part of the story, and where they are during the day. What they say is in assets/voices/lines.json.

@export var home_lane: Node3D
@export var street: FestivalStreet
@export var temple: TempleStreet
@export var bazaar: BazaarStreet
@export var main_road: MainRoad


func _ready() -> void:
	const P := PersonModel.Pose
	const A := PersonModel.Act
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
	_hours("PooAmma", 6.0, 21.6)
	_named("SelviAkka").day = [[5.2, 8.0, _on(lane, 62.4, 2.3, -PI / 2 + 0.5), P.STAND, A.SWEEP], [16.5, 21.6, null, P.STAND, A.NONE]]
	var man := _add("appa", "Ravi Mama", Transform3D(), P.STAND, "ravi",
		{"Top": [Color(0.80, 0.74, 0.58), Color.WHITE, Color(0.56, 0.42, 0.28), 1, 0.04], "Bottom": [Color(0.30, 0.34, 0.40)], "skin": 0.68})
	man.stroll(lane, 18.0, 58.0, 1.2, 1.15)
	man.day = [[6.0, 9.0, null, P.STAND, A.NONE], [17.0, 21.6, null, P.STAND, A.NONE]]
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
	_add("amma", "Mary Aunty", Transform3D(Basis(Vector3.UP, PI / 2 + 0.2), Vector3(7.8, 0.05, 76.2)), P.STAND, "mary",
		_saree(Color(0.36, 0.52, 0.72), Color(0.90, 0.88, 0.80), Color(0.60, 0.72, 0.86), Color(0.92, 0.90, 0.84)))
	_add("girl", "Jenifer", Transform3D(Basis(Vector3.UP, -PI / 2 + 0.3), Vector3(9.3, 0.05, 76.0)), P.STAND, "jenifer",
		{"Top": [Color(0.90, 0.88, 0.84), Color.WHITE, Color(0.70, 0.20, 0.24), 3, 0.05], "Bottom": [Color(0.22, 0.42, 0.32), Color(0.84, 0.72, 0.36), Color(0.60, 0.74, 0.50), 2, 0.06, 0.3], "skin": 0.90})
	var one := _add("thatha", "Master", Transform3D(), P.STAND, "master", {"Top": [Color(0.84, 0.80, 0.68)], "skin": 0.76})
	one.stroll(road, 8.0, 30.0, 1.3, 0.8)
	var two := _add("girl", "Meena", Transform3D(), P.STAND, "meena",
		{"Top": [Color(0.42, 0.60, 0.72)], "Bottom": [Color(0.86, 0.48, 0.22), Color(0.36, 0.20, 0.40), Color(0.96, 0.76, 0.36), 3, 0.07, 0.4], "skin": 0.74})
	two.stroll(road, 36.0, 64.0, -1.0, 1.1)
	two.day = [[7.0, 9.0, null, P.STAND, A.NONE], [16.0, 21.6, null, P.STAND, A.NONE]]
	_hours("ManiAnna", 10.0, 21.6, A.SELL)
	_temple_street()
	_bazaar()
	_main_road()
	for pair: Array in [["MaryAunty", "Jenifer"], ["FathimaAunty", "MetreShopAnna"], ["ConductorBala", "Nithya"]]:
		_named(pair[0]).friend = _named(pair[1])
		_named(pair[1]).friend = _named(pair[0])


func _temple_street() -> void:
	const P := PersonModel.Pose
	const A := PersonModel.Act
	var road := (temple.get_node("Route") as Path3D).curve
	_add("amma", "Valli Akka", Street.at(-5.4, 0.05, -92.75), P.STAND, "valli",
		_saree(Color(0.90, 0.56, 0.20), Color(0.44, 0.14, 0.34), Color(0.96, 0.78, 0.36), Color(0.44, 0.14, 0.34)))
	_hours("ValliAkka", 5.5, 21.6, A.WORK)
	_add("thatha", "Gurukkal", Street.at(2.9, 0.05, -92.2), P.STAND, "gurukkal",
		{"Top": [Color(0.94, 0.90, 0.80)], "Bottom": [Color(0.94, 0.92, 0.86), Color(0.70, 0.16, 0.12)], "skin": 0.86})
	_hours("Gurukkal", 5.5, 21.6)
	_add("thatha", "Kuppan Thatha", Transform3D(Basis(Vector3.UP, PI), Vector3(-17.2, 0.05, -89.3)), P.STAND, "kuppan",
		{"Top": [Color(0.56, 0.52, 0.42)], "Bottom": [Color(0.66, 0.62, 0.50), Color(0.24, 0.34, 0.30)], "skin": 0.62})
	_hours("KuppanThatha", 5.5, 21.0, A.SELL)
	var woman := _add("amma", "Gowri Mami", Transform3D(), P.STAND, "gowri",
		_saree(Color(0.56, 0.12, 0.20), Color(0.86, 0.66, 0.24), Color(0.80, 0.46, 0.22), Color(0.20, 0.36, 0.28)))
	woman.stroll(road, 34.0, 66.0, -1.6, 0.9)
	woman.day = [[5.5, 9.5, null, P.STAND, A.NONE], [16.5, 21.6, null, P.STAND, A.NONE]]
	_add("appa", "Somu", Street.at(8.4, 0.05, -87.6).rotated_local(Vector3.UP, PI + 0.2), P.STAND, "somu",
		{"Top": [Color(0.84, 0.56, 0.36), Color.WHITE, Color(0.60, 0.30, 0.20), 2, 0.05], "Bottom": [Color(0.36, 0.34, 0.30)], "skin": 0.74})
	_hours("Somu", 8.0, 20.0)


func _bazaar() -> void:
	const P := PersonModel.Pose
	const A := PersonModel.Act
	var road := (bazaar.get_node("Route") as Path3D).curve
	var shirt := func(main: Color, second: Color, pattern: int, trousers: Color, skin: float) -> Dictionary:
		return {"Top": [main, Color.WHITE, second, pattern, 0.05], "Bottom": [trousers], "skin": skin}
	_keeps("KAVERI TEA STALL", "annachi", "Tea Master", "tea", A.POUR, 5.0,
		{"Top": [Color(0.80, 0.80, 0.74)], "Bottom": [Color(0.34, 0.46, 0.60), Color(0.20, 0.28, 0.40), Color(0.24, 0.34, 0.48), 1, 0.06], "skin": 0.66})
	_keeps("METRE SHOP", "appa", "Metre Shop Anna", "metre", A.SELL, 9.0, shirt.call(Color(0.90, 0.86, 0.72), Color(0.6, 0.5, 0.3), 1, Color(0.26, 0.28, 0.36), 0.84))
	_keeps("NATHAN TAILORS", "thatha", "Nathan", "tailor", A.WORK, 9.0, {"Top": [Color(0.70, 0.76, 0.84), Color.WHITE, Color(0.5, 0.58, 0.7), 1, 0.04], "skin": 0.80})
	_keeps("SELVAM RADIOS", "appa", "Selvam", "radio", A.WORK, 9.0, shirt.call(Color(0.42, 0.56, 0.48), Color(0.8, 0.8, 0.6), 2, Color(0.32, 0.28, 0.24), 0.70))
	_keeps("KALAI STUDIO", "appa", "Sundar", "sundar", A.COMB, 9.0, shirt.call(Color(0.70, 0.24, 0.30), Color(0.96, 0.80, 0.50), 3, Color(0.86, 0.84, 0.78), 0.96))
	_keeps("RAJA CYCLE MART", "friend", "Raja", "raja", A.WORK, 8.0, shirt.call(Color(0.34, 0.42, 0.56), Color(0.24, 0.30, 0.42), 1, Color(0.24, 0.22, 0.22), 0.62))
	_add("amma", "Rani Akka", bazaar.vegetables.global_transform * Street.at(0, 0, -1.15), P.STAND, "rani",
		_saree(Color(0.20, 0.46, 0.50), Color(0.88, 0.66, 0.26), Color(0.46, 0.68, 0.60), Color(0.70, 0.34, 0.18)))
	_hours("RaniAkka", 6.0, 21.6, A.SELL)
	_add("amma", "Fathima Aunty", bazaar.shops["METRE SHOP"].global_transform * Street.at(0.9, 0.0, 1.5).rotated_local(Vector3.UP, PI - 0.3), P.STAND, "fathima",
		_saree(Color(0.30, 0.28, 0.52), Color(0.80, 0.78, 0.84), Color(0.52, 0.50, 0.74), Color(0.24, 0.22, 0.40)))
	_hours("FathimaAunty", 10.0, 20.5)
	var fan := _add("friend", "Anbu", Transform3D(), P.STAND, "anbu", shirt.call(Color(0.86, 0.82, 0.30), Color(0.20, 0.30, 0.56), 1, Color(0.24, 0.32, 0.48), 0.78))
	fan.stroll(road, 16.0, 56.0, 1.5, 1.2)
	fan.day = [[8.0, 21.6, null, P.STAND, A.NONE]]


func _main_road() -> void:
	const P := PersonModel.Pose
	const A := PersonModel.Act
	for row: Array in [[main_road.bakery, "girl", "Dhivya", "dhivya", {"Top": [Color(0.94, 0.90, 0.84)], "Bottom": [Color(0.72, 0.30, 0.40), Color(0.9, 0.8, 0.6), Color(0.9, 0.7, 0.6), 2, 0.06], "skin": 0.88}],
			[main_road.sweets, "annachi", "Sethu Mama", "sethu", {"Top": [Color(0.94, 0.86, 0.66)], "Bottom": [Color(0.92, 0.90, 0.84), Color(0.72, 0.30, 0.14)], "skin": 0.92}]]:
		var shop: Shop = row[0]
		_keeper(_add(row[1], row[2], shop.global_transform * Transform3D(Basis(), shop.keeper), P.STAND, row[3], row[4]), 8.0, A.SELL)
	_add("appa", "Conductor Bala", Transform3D(Basis(Vector3.UP, 0.1), Vector3(61.7, 0.03, 5.9)), P.STAND, "bala",
		{"Top": [Color(0.62, 0.52, 0.36)], "Bottom": [Color(0.46, 0.38, 0.26)], "skin": 0.72})
	_hours("ConductorBala", 6.0, 21.0)
	_add("girl", "Nithya", Transform3D(Basis(Vector3.UP, PI), main_road.shelter + Vector3(1.0, 0.03, 0.42)), P.SIT, "nithya",
		{"Top": [Color(0.42, 0.46, 0.66)], "Bottom": [Color(0.86, 0.82, 0.74), Color(0.42, 0.46, 0.66), Color(0.42, 0.46, 0.66), 1, 0.08], "skin": 0.82})
	_named("Nithya").day = [[7.0, 9.0, null, P.SIT, A.READ], [16.0, 21.6, null, P.SIT, A.READ]]
	_add("thatha", "Velu", main_road.spot(16.0, 4.6).rotated_local(Vector3.UP, 0.9), P.STAND, "velu",
		{"Top": [Color(0.66, 0.60, 0.46)], "Bottom": [Color(0.74, 0.70, 0.58), Color(0.36, 0.30, 0.20)], "skin": 0.60})
	_hours("Velu", 6.0, 19.8)


## Somebody behind the counter of a shop of the bazaar.
func _keeps(shop_name: String, person: String, who: String, voice: String, act: PersonModel.Act, opens: float, colors: Dictionary) -> void:
	var shop: Shop = bazaar.shops[shop_name]
	_keeper(_add(person, who, shop.global_transform * Transform3D(Basis(), shop.keeper), PersonModel.Pose.STAND, voice, colors), opens, act)


## A counter is in between, so you can talk to him or her from further away.
func _keeper(who: Townsperson, opens: float, act: PersonModel.Act) -> void:
	who.talk_place.position = Vector3(0, 0.8, 1.1)
	who.day = [[opens, 21.6, null, who.pose, act]]


func _named(who: String) -> Townsperson:
	return get_node(who)


func _hours(who: String, from: float, to: float, act := PersonModel.Act.NONE) -> void:
	_named(who).day = [[from, to, null, _named(who).pose, act]]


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
