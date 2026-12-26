@tool
class_name TempleParts
extends RefCounted
## The small parts of South Indian temples, each made once and then copied: painted figures, pilasters, little shrines,
## horseshoe arches and brass pots. All are 1 metre high, except where it is said.

const FIGURES := 6

static var _made: Dictionary = {}


## A painted plaster figure. The parts that are white here get the colour of the copy.
static func figure(kind: int) -> ArrayMesh:
	return _once("figure%d" % kind, func(kit: MeshKit) -> void:
		var paint := Materials.clay()
		var cloth: Color = [Color(0.92, 0.34, 0.20), Color(0.98, 0.78, 0.26), Color(0.90, 0.28, 0.40), Color(0.34, 0.56, 0.86), Color(0.96, 0.56, 0.18), Color(0.60, 0.80, 0.36)][kind]
		var gold := Color(1.0, 0.82, 0.36)
		var sits := kind == 2
		var low := -0.20 if sits else 0.0
		if sits:  # on a lotus, legs crossed
			kit.lathe(paint, _line([0.20, 0.0, 0.25, 0.05, 0.19, 0.10, 0.24, 0.13, 0.0, 0.15]), Transform3D(), Color(0.96, 0.62, 0.68), 12)
			for side: float in [-1.0, 1.0]:
				kit.tube(paint, PackedVector3Array([Vector3(side * 0.05, 0.24, 0), Vector3(side * 0.21, 0.20, 0.08), Vector3(-side * 0.04, 0.17, 0.15)]), PackedFloat32Array([0.07, 0.06, 0.04]), cloth, 7)
		else:
			var bend := 0.10 if kind == 1 else 0.0  # the dancer lifts one leg
			for side: float in [-1.0, 1.0]:
				var knee := Vector3(side * (0.075 + bend * 1.6), 0.26 + (bend if side > 0 else 0.0), 0.03 + bend * 0.5)
				var foot := Vector3(side * 0.07, 0.02, 0.03) if side < 0 or bend == 0.0 else Vector3(0.04, 0.20, 0.10)
				kit.tube(paint, PackedVector3Array([Vector3(side * 0.045, 0.47, 0), knee, foot]), PackedFloat32Array([0.072, 0.055, 0.032]), cloth, 7)
			kit.lathe(paint, _line([0.13, 0.0, 0.14, 0.02, 0.0, 0.025]), Transform3D(), Color(0.7, 0.6, 0.5), 8)
		kit.lathe(paint, _line([0.09, 0.42, 0.105, 0.47, 0.075, 0.54, 0.10, 0.63, 0.115, 0.68, 0.045, 0.72, 0.035, 0.74]), _up(low), Color.WHITE, 9)
		kit.lathe(paint, _line([0.108, 0.455, 0.112, 0.475, 0.10, 0.49]), _up(low), gold, 9)
		kit.lathe(paint, _line([0.0, 0.725, 0.045, 0.74, 0.062, 0.79, 0.055, 0.84, 0.0, 0.86]), _up(low), Color.WHITE, 9)
		kit.lathe(paint, _line([0.066, 0.825, 0.072, 0.85, 0.05, 0.88, 0.054, 0.91, 0.028, 0.96, 0.018, 1.0, 0.0, 1.02]), _up(low), gold, 9)
		kit.lathe(paint, _line([0.085, 0.665, 0.10, 0.675, 0.07, 0.70]), _up(low), gold, 9)
		for side: float in [-1.0, 1.0]:
			var shoulder := Vector3(side * 0.105, 0.665 + low, 0)
			var hands: Array[PackedVector3Array] = [
				PackedVector3Array([shoulder, Vector3(side * 0.20, 0.55 + low, 0.02), Vector3(side * 0.15, 0.62 + low, 0.13)]),
				PackedVector3Array([shoulder, Vector3(side * 0.22, 0.62 + low, 0.02), Vector3(side * 0.25, 0.82 + low, 0.04)])]
			if kind == 1:
				hands = [PackedVector3Array([shoulder, Vector3(side * 0.24, 0.70 + low, 0.02), Vector3(side * 0.20, 0.90 + low, 0.04)])]
			elif kind in [3, 4]:
				hands = [hands[0] if side > 0 else PackedVector3Array([shoulder, Vector3(-0.19, 0.53, 0.02), Vector3(-0.21, 0.40, 0.09)])]
			for arm in hands:
				kit.tube(paint, arm, PackedFloat32Array([0.034, 0.026, 0.020]), Color.WHITE, 6)
				kit.lathe(paint, _line([0.0, -0.03, 0.028, 0.0, 0.0, 0.03]), Transform3D(Basis(), arm[2]), gold if kind != 4 else Color(0.96, 0.62, 0.68), 6)
		if kind == 3:  # the club of a door guard
			kit.tube(paint, PackedVector3Array([Vector3(-0.21, 0.02, 0.11), Vector3(-0.21, 0.42, 0.09)]), PackedFloat32Array([0.050, 0.018]), gold, 7)
		if kind == 5:  # a halo of flames
			for i in 9:
				var a := lerpf(-0.6, PI + 0.6, i / 8.0)
				kit.lathe(paint, _line([0.0, 0.0, 0.035, 0.03, 0.0, 0.10]), Transform3D(Basis(Vector3.BACK, a - PI / 2), Vector3(cos(a) * 0.20, 0.76 + sin(a) * 0.20, -0.04)), Color(0.98, 0.56, 0.20), 5))


## A slim pillar on a wall, with a pot-shaped capital.
static func pilaster() -> ArrayMesh:
	return _once("pilaster", func(kit: MeshKit) -> void:
		kit.lathe(Materials.clay(), _line([0.085, 0.0, 0.085, 0.06, 0.055, 0.09, 0.05, 0.70, 0.075, 0.74, 0.05, 0.78, 0.085, 0.86, 0.11, 0.92, 0.12, 1.0]), Transform3D(), Color.WHITE, 8))


## A little shrine with a round or, when "long", a barrel-shaped roof. They stand in a row on every storey.
static func shrine(long: bool) -> ArrayMesh:
	return _once("shrine%s" % long, func(kit: MeshKit) -> void:
		var paint := Materials.clay()
		var wide := 0.95 if long else 0.55
		kit.box(paint, Vector3(wide, 0.40, 0.42), _up(0.20), Color(0.92, 0.88, 0.80), 0.0)
		kit.box(paint, Vector3(wide * 0.36, 0.30, 0.02), Transform3D(Basis(), Vector3(0, 0.19, 0.212)), Color(0.30, 0.20, 0.18), 0.0)
		kit.box(paint, Vector3(wide + 0.16, 0.07, 0.58), _up(0.435), Color(1.0, 0.92, 0.70), 0.02)
		if long:
			kit.lathe(paint, _line([0.0, 0.0, 0.27, 0.0, 0.27, 0.06, 0.235, 0.08, 0.235, wide - 0.02, 0.27, wide, 0.27, wide + 0.06, 0.0, wide + 0.06]),
				Transform3D(Basis(Vector3.BACK, PI / 2), Vector3((wide + 0.06) / 2, 0.60, 0)), Color.WHITE, 12)
			for i in 3:
				kit.lathe(Materials.brass(), _line([0.03, 0.0, 0.05, 0.05, 0.02, 0.10, 0.0, 0.20]), Transform3D(Basis(), Vector3((i - 1) * wide * 0.32, 0.82, 0)), Color(0.95, 0.72, 0.30), 6)
		else:
			kit.lathe(paint, _line([0.20, 0.47, 0.30, 0.52, 0.31, 0.62, 0.22, 0.76, 0.06, 0.84, 0.0, 0.85]), Transform3D(), Color.WHITE, 10)
			kit.lathe(Materials.brass(), _line([0.03, 0.0, 0.05, 0.05, 0.02, 0.10, 0.0, 0.20]), _up(0.83), Color(0.95, 0.72, 0.30), 6))


## Kudu: a horseshoe arch with a small face in it.
static func horseshoe() -> ArrayMesh:
	return _once("horseshoe", func(kit: MeshKit) -> void:
		var line := PackedVector3Array()
		for i in 13:
			var a := lerpf(-0.9, PI + 0.9, i / 12.0)
			line.append(Vector3(cos(a) * 0.36, 0.42 + sin(a) * 0.36, 0.0))
		kit.tube(Materials.clay(), line, PackedFloat32Array([0.10, 0.09, 0.09, 0.09, 0.09, 0.12, 0.15, 0.12, 0.09, 0.09, 0.09, 0.09, 0.10]), Color.WHITE, 6)
		kit.lathe(Materials.clay(), _line([0.0, -0.05, 0.27, -0.02, 0.0, 0.10]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0.42, 0)), Color(0.55, 0.30, 0.26), 10)
		kit.lathe(Materials.clay(), _line([0.07, 0.0, 0.10, 0.06, 0.0, 0.26]), _up(0.84), Color.WHITE, 6))


## The same two of granite, for the great tower. It is far away, so they have few faces.
static func stone_shrine(long: bool) -> ArrayMesh:
	return _once("stone_shrine%s" % long, func(kit: MeshKit) -> void:
		var stone := Materials.great_tower()
		var wide := 0.95 if long else 0.55
		kit.box(stone, Vector3(wide, 0.40, 0.42), _up(0.20), Color(0.92, 0.90, 0.86), 0.0)
		kit.box(stone, Vector3(wide * 0.36, 0.30, 0.02), Transform3D(Basis(), Vector3(0, 0.19, 0.212)), Color(0.60, 0.54, 0.48), 0.0)
		kit.box(stone, Vector3(wide + 0.16, 0.07, 0.58), _up(0.435), Color.WHITE, 0.0)
		if long:
			kit.lathe(stone, _line([0.0, 0.0, 0.27, 0.0, 0.27, wide + 0.06, 0.0, wide + 0.06]), Transform3D(Basis(Vector3.BACK, PI / 2), Vector3((wide + 0.06) / 2, 0.60, 0)), Color.WHITE, 8)
		else:
			kit.lathe(stone, _line([0.20, 0.47, 0.31, 0.58, 0.20, 0.78, 0.0, 0.92]), Transform3D(), Color.WHITE, 8))


static func stone_horseshoe() -> ArrayMesh:
	return _once("stone_horseshoe", func(kit: MeshKit) -> void:
		var line := PackedVector3Array()
		for i in 13:
			var a := lerpf(-0.9, PI + 0.9, i / 12.0)
			line.append(Vector3(cos(a) * 0.36, 0.42 + sin(a) * 0.36, 0.0))
		kit.tube(Materials.great_tower(), line, PackedFloat32Array([0.10, 0.09, 0.09, 0.09, 0.09, 0.12, 0.15, 0.12, 0.09, 0.09, 0.09, 0.09, 0.10]), Color.WHITE, 6)
		kit.lathe(Materials.great_tower(), _line([0.0, -0.05, 0.30, -0.02, 0.0, 0.10]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0.42, 0)), Color(0.72, 0.66, 0.60), 10))


## Kalasam: the brass pot on the top of a temple.
static func kalasam() -> ArrayMesh:
	return _once("kalasam", func(kit: MeshKit) -> void:
		kit.lathe(Materials.brass(), _line([0.10, 0.0, 0.13, 0.04, 0.07, 0.10, 0.20, 0.20, 0.24, 0.32, 0.16, 0.44, 0.08, 0.50, 0.14, 0.55, 0.06, 0.62, 0.05, 0.74, 0.0, 1.0]), Transform3D(), Color(0.95, 0.72, 0.30), 14))


## The pillar of a hall: square blocks and eight-sided shafts of granite, 1 metre high, 0.17 wide.
static func hall_pillar() -> ArrayMesh:
	return _once("hall_pillar", func(kit: MeshKit) -> void:
		var stone := Materials.stone()
		for block: Array in [[0.0, 0.20, 0.17], [0.42, 0.16, 0.15], [0.80, 0.08, 0.16]]:
			kit.box(stone, Vector3(block[2], block[1], block[2]), _up(block[0] + block[1] / 2), Color.WHITE, 0.012)
		for shaft: Array in [[0.20, 0.22], [0.58, 0.22]]:
			kit.lathe(stone, PackedVector2Array([Vector2(0.075, shaft[0]), Vector2(0.068, shaft[0] + 0.02), Vector2(0.068, shaft[0] + shaft[1] - 0.02), Vector2(0.075, shaft[0] + shaft[1])]), Transform3D(), Color.WHITE, 8)
		for side in 4:  # the bracket that carries the beam
			var turn := Basis(Vector3.UP, side * PI / 2)
			kit.box(stone, Vector3(0.12, 0.05, 0.20), Transform3D(turn, turn * Vector3(0, 0.955, 0.13)), Color(0.94, 0.94, 0.94), 0.02)
		kit.box(stone, Vector3(0.26, 0.04, 0.26), _up(0.905), Color.WHITE, 0.01))


static func _once(name: String, make: Callable) -> ArrayMesh:
	if not _made.has(name):
		var kit := MeshKit.new()
		make.call(kit)
		_made[name] = kit.mesh()
	return _made[name]


## Radius and height, one after the other.
static func _line(values: Array) -> PackedVector2Array:
	var line := PackedVector2Array()
	for i in range(0, values.size(), 2):
		line.append(Vector2(values[i], values[i + 1]))
	return line


static func _up(y: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(0, y, 0))
