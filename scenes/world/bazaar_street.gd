@tool
class_name BazaarStreet
extends Street
## From the temple to the main road: twenty shops, close to each other, under striped cloth and strings of flags.

const HALF := 3.9
const FRONT := 5.0
## what it sells, Tamil name, English name, width, floors, wall, wood. "" is a gap: a stall or a tree stands there.
const WEST: Array[Array] = [
	[Shop.Kind.BOOKS, "வாணி புத்தக நிலையம்", "VANI BOOK DEPOT", 5.2, 2, Color(0.88, 0.72, 0.50), Color(0.18, 0.34, 0.54)],
	[Shop.Kind.CLOSED, "அன்னை நகை மாளிகை", "ANNAI JEWELLERS", 4.4, 2, Color(0.72, 0.66, 0.80), Color(0.36, 0.36, 0.40)],
	[Shop.Kind.VESSELS, "காமாட்சி பாத்திரக் கடை", "KAMAKSHI VESSELS", 5.4, 1, Color(0.62, 0.76, 0.70), Color(0.54, 0.20, 0.14)],
	[Shop.Kind.CLOTH, "மீட்டர் கடை", "METRE SHOP", 6.4, 2, Color(0.92, 0.80, 0.58), Color(0.66, 0.16, 0.16)],
	[Shop.Kind.TAILOR, "நாதன் டெய்லர்ஸ்", "NATHAN TAILORS", 4.6, 1, Color(0.66, 0.74, 0.84), Color(0.20, 0.36, 0.30)],
	["", 4.6],
	[Shop.Kind.RADIOS, "செல்வம் ரேடியோஸ்", "SELVAM RADIOS", 5.0, 2, Color(0.88, 0.62, 0.52), Color(0.16, 0.30, 0.46)],
	[Shop.Kind.CLOSED, "பாரதி அச்சகம்", "BHARATHI PRESS", 4.6, 1, Color(0.80, 0.80, 0.66), Color(0.24, 0.42, 0.40)],
	[Shop.Kind.MEDICINE, "நலம் மெடிக்கல்ஸ்", "NALAM MEDICALS", 5.0, 2, Color(0.90, 0.90, 0.84), Color(0.16, 0.46, 0.34)],
	[Shop.Kind.FANCY, "மீனா ஃபேன்சி ஸ்டோர்", "MEENA FANCY STORE", 5.2, 1, Color(0.92, 0.66, 0.68), Color(0.50, 0.20, 0.46)],
	[Shop.Kind.CLOSED, "மலர் லாட்ஜ்", "MALAR LODGE", 5.6, 3, Color(0.70, 0.80, 0.82), Color(0.28, 0.26, 0.44)],
]
const EAST: Array[Array] = [
	[Shop.Kind.TEA, "காவேரி டீ ஸ்டால்", "KAVERI TEA STALL", 5.2, 1, Color(0.66, 0.80, 0.62), Color(0.16, 0.42, 0.28)],
	[Shop.Kind.CLOSED, "கணேஷ் எலக்ட்ரிக்கல்ஸ்", "GANESH ELECTRICALS", 4.8, 2, Color(0.90, 0.76, 0.44), Color(0.20, 0.30, 0.52)],
	[Shop.Kind.STUDIO, "கலை ஸ்டுடியோ", "KALAI STUDIO", 4.8, 2, Color(0.80, 0.60, 0.72), Color(0.30, 0.18, 0.40)],
	[Shop.Kind.CYCLES, "ராஜா சைக்கிள் மார்ட்", "RAJA CYCLE MART", 6.0, 1, Color(0.62, 0.72, 0.82), Color(0.62, 0.20, 0.14)],
	[Shop.Kind.CLOSED, "திலகம் ஸ்டோர்ஸ்", "THILAGAM STORES", 5.0, 2, Color(0.88, 0.58, 0.46), Color(0.42, 0.26, 0.16)],
	["", 5.4],
	[Shop.Kind.CLOSED, "பாண்டியன் ஹார்டுவேர்ஸ்", "PANDIAN HARDWARES", 5.2, 1, Color(0.76, 0.74, 0.70), Color(0.40, 0.44, 0.46)],
	[Shop.Kind.PHONE, "தொலைபேசி நிலையம்", "STD ISD PCO", 3.6, 1, Color(0.95, 0.86, 0.60), Color(0.80, 0.56, 0.10)],
	[Shop.Kind.CLOTH, "அருணா சில்க்ஸ்", "ARUNA SILKS", 5.4, 2, Color(0.70, 0.62, 0.78), Color(0.44, 0.12, 0.30)],
	[Shop.Kind.VESSELS, "லட்சுமி ஸ்டீல்ஸ்", "LAKSHMI STEELS", 4.8, 1, Color(0.84, 0.82, 0.70), Color(0.18, 0.36, 0.46)],
	[Shop.Kind.CLOSED, "அருண் வாட்ச் ஒர்க்ஸ்", "ARUN WATCH WORKS", 4.4, 2, Color(0.60, 0.74, 0.76), Color(0.52, 0.22, 0.16)],
]

## The shops by their English name.
var shops: Dictionary = {}
var vegetables: Stall
## The open places between the shops: middle along the street, side, half their width.
var gaps: Array[Vector3] = []


func _ready() -> void:
	random.seed = 1968
	lay(PackedVector3Array([TempleStreet.FIRST, Vector3(47, 0, -62), Vector3(45.5, 0, -48), Vector3(49, 0, -34), Vector3(47, 0, -20), Vector3(49.6, 0, -4)]), HALF, Vector2(0.0, 0.0))
	for side: float in [1.0, -1.0]:
		_side(side, WEST if side > 0 else EAST)
		_pavement(side)
	_flags()
	_wires()
	_parked()
	for along: float in [4.0, 21.0, 38.0, 55.0]:
		lamp(along, 4.35 if int(along) % 2 else -4.35)
	grow_details(2.0, length() - 1.0, HALF - 0.2)


func _side(side: float, plan: Array[Array]) -> void:
	var along := 3.4
	for row in plan:
		var wide: float = row[1] if row[0] is String else row[3]
		var middle := along + wide / 2
		if row[0] is String:
			_gap(side, along, along + wide)
		else:
			var shop := Shop.make(row[0], row[1], row[2], wide, row[4], row[5], row[6])
			shop.name = (row[2] as String).to_pascal_case()
			shop.transform = front(middle, side, FRONT)
			add_child(shop)
			shops[row[2]] = shop
		along += wide + 0.16
		if not row[0] is String:  # nobody walks between two houses
			block(Vector3(0.5, 3.0, 1.0), front(along - 0.08, side, FRONT + 0.7).translated_local(Vector3(0, 1.5, 0)))
	var last := length() + 0.4
	if along < last:
		wall(PackedVector3Array([spot(along, side * (FRONT + 0.3)).origin, spot(length() - 0.3, side * (FRONT + 0.3)).origin]), 2.0)
	wall(PackedVector3Array([Vector3(39.4, 0, -71.4) if side > 0 else Vector3(51.8, 0, -72.8), spot(3.3, side * (FRONT + 0.3)).origin]), 2.0)


## An open place between the shops: a tree with a seat, or the vegetables.
func _gap(side: float, from: float, to: float) -> void:
	var back := FRONT + 3.6
	wall(PackedVector3Array([spot(from - 0.4, side * (FRONT + 0.35)).origin, spot(from + 0.1, side * back).origin, spot(to - 0.1, side * back).origin, spot(to + 0.4, side * (FRONT + 0.35)).origin]), 2.2)
	var middle := (from + to) / 2
	gaps.append(Vector3(middle, side, (to - from) / 2))
	if side > 0:
		vegetables = Stall.make(Stall.Kind.VEGETABLES, front(middle, side, FRONT + 1.2), Color(0.18, 0.44, 0.30), Color(0.95, 0.88, 0.68))
		add_child(vegetables)
	else:
		var tree := StreetTree.new()
		tree.kind = StreetTree.Kind.NEEM
		tree.tree_seed = 117
		tree.seat = true
		tree.transform = spot(middle, side * (FRONT + 1.7))
		add_child(tree)


## Slabs over the drain, in front of the shops, with worn edges.
func _pavement(side: float) -> void:
	var kit := MeshKit.new()
	var along := 2.4
	while along < length() - 0.6:
		var long := random.randf_range(0.7, 1.1)
		var at := spot(along + long / 2, side * (HALF + 0.52), random.randf_range(-0.012, 0.012))
		kit.box(Materials.paving(), Vector3(1.0, 0.16, long - 0.02), at.translated_local(Vector3(0, 0.02 + random.randf() * 0.012, 0)), Color(0.62, 0.66, 0.68).darkened(random.randf() * 0.18), 0.02)
		along += long
	kit.commit(self).layers = 2


## Strings of small paper flags from roof to roof.
func _flags() -> void:
	var grammar := ShapeGrammar.new()
	for n in 9:
		var along := 8.0 + n * 7.2
		var from := spot(along, FRONT - 0.2).origin + Vector3.UP * random.randf_range(4.0, 4.6)
		var to := spot(along + random.randf_range(-2.0, 2.0), -FRONT + 0.2).origin + Vector3.UP * random.randf_range(4.0, 4.6)
		var line := PackedVector3Array()
		for i in 25:
			var t := i / 24.0
			line.append(from.lerp(to, t) + Vector3.DOWN * sin(PI * t) * 0.55)
		grammar.kit.tube(Materials.clay(), line, PackedFloat32Array([0.006]), Color(0.75, 0.70, 0.60), 4)
		var way := (to - from).normalized()
		for i in 24:
			grammar.copy(_flag(), Transform3D(Basis(way, Vector3.UP, way.cross(Vector3.UP)), line[i].lerp(line[i + 1], 0.5)), Shop.BRIGHT[(i + n) % 6])
	var lines := grammar.commit(self, 60.0)
	lines.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func _flag() -> ArrayMesh:
	return TempleParts._once("flag", func(kit: MeshKit) -> void:
		kit.quad(Materials.paper(), [Vector3(-0.012, -0.30, 0), Vector3(0.012, -0.30, 0), Vector3(0.13, 0, 0), Vector3(-0.13, 0, 0)]))


## Electric wires from pole to pole, as everywhere.
func _wires() -> void:
	var kit := MeshKit.new()
	var tops: Array[Transform3D] = []
	for i in 5:
		var pole := spot(3.0 + i * 15.6, 4.2 if i % 2 else -4.2)
		tops.append(pole)
		kit.tube(Materials.clay(), PackedVector3Array([pole.origin, pole.origin + Vector3.UP * 6.6]), PackedFloat32Array([0.11, 0.075]), Color(0.60, 0.58, 0.54), 8)
		kit.box(Materials.iron(), Vector3(1.1, 0.07, 0.07), pole.translated_local(Vector3(0, 6.2, 0)), Color(0.32, 0.32, 0.32), 0.01)
		for k in 4:
			kit.lathe(Materials.polished(), PackedVector2Array([Vector2(0.03, 0.0), Vector2(0.035, 0.04), Vector2(0.018, 0.09), Vector2(0.0, 0.10)]), pole.translated_local(Vector3(-0.48 + k * 0.32, 6.23, 0)), Color(0.90, 0.90, 0.86), 7)
		block(Vector3(0.24, 3.0, 0.24), pole.translated_local(Vector3(0, 1.5, 0)), 4)
	for i in tops.size() - 1:
		for k in 4:
			var from := tops[i] * Vector3(-0.48 + k * 0.32, 6.32, 0)
			var to := tops[i + 1] * Vector3(-0.48 + k * 0.32, 6.32, 0)
			var line := PackedVector3Array()
			for s in 9:
				line.append(from.lerp(to, s / 8.0) + Vector3.DOWN * sin(PI * s / 8.0) * (0.45 + k * 0.06))
			kit.tube(Materials.clay(), line, PackedFloat32Array([0.010]), Color(0.07, 0.07, 0.07), 4)
	kit.commit(self).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _parked() -> void:
	for row: Array in [[13.0, 3.5, 0.25], [13.7, 3.5, 0.2], [32.5, -3.45, 0.3], [33.2, -3.45, 0.22], [46.0, 3.5, 0.3], [62.0, -3.5, 0.2]]:
		var lean := Basis(Vector3.BACK, 0.12)
		Vehicles.park(self, Vehicles.bicycle([Vehicles.BLACK, Color(0.10, 0.20, 0.16)][int(row[0]) % 2]), Vector3(0.4, 1.0, 1.7), spot(row[0], row[1], row[2]) * Transform3D(lean, Vector3.ZERO), 45.0)
	Vehicles.park(self, Vehicles.scooter(Color(0.62, 0.74, 0.66)), Vector3(0.6, 1.1, 1.8), spot(27.0, 3.4, 0.4))
	Vehicles.park(self, Vehicles.scooter(Color(0.86, 0.80, 0.66)), Vector3(0.6, 1.1, 1.8), spot(56.0, -3.4, PI - 0.3))
	Vehicles.park(self, Vehicles.auto(), Vector3(1.4, 1.75, 2.7), spot(66.0, 3.0, 0.08))
