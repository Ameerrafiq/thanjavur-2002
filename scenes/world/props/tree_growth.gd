class_name TreeGrowth
extends RefCounted
## Grows the skeleton of a tree by space colonization (Runions, Lane and Prusinkiewicz, 2007), the way real branches compete for light.
## The crown is filled with points of light. In every round each point pulls at the nearest bit of branch, that bit grows one
## step towards all points that pull it, and points that are reached disappear. So branches fork where there is room,
## never cross, and leave the middle of the crown open.

const STEP := 0.21
const REACHED := 0.34
const MOST_ROUNDS := 90

var at := PackedVector3Array()      # every bit of branch, the foot of the tree first
var parent := PackedInt32Array()
var thick := PackedFloat32Array()   # radius in metres
var twigs := PackedInt32Array()     # how many twig ends each bit carries
var tips: Array[int] = []           # bits where a twig ends
var outward := PackedVector3Array() # which way each bit grows


## trunk: the way of the stem from the ground up. light: the points that fill the crown. foot: radius at the ground.
func _init(trunk: PackedVector3Array, light: PackedVector3Array, foot: float, upward: float, random: RandomNumberGenerator) -> void:
	for i in trunk.size():
		at.append(trunk[i])
		parent.append(i - 1)
	_grow(light, upward)
	_smooth(trunk.size())
	_count()
	_side_twigs(trunk.size(), random)
	_thicken(foot)


func _grow(light: PackedVector3Array, upward: float) -> void:
	var nearest := PackedInt32Array()
	var distance := PackedFloat32Array()
	for spot in light:
		var best := at.size() - 1  # the crown starts at the top of the stem, or just below it
		for i in range(maxi(0, at.size() - 3), at.size()):
			if spot.distance_squared_to(at[i]) < spot.distance_squared_to(at[best]):
				best = i
		nearest.append(best)
		distance.append(spot.distance_squared_to(at[best]))
	var grown := {}  # bit -> the ways it has already grown, so that it does not grow twice at the same place
	for round_number in MOST_ROUNDS:
		var pull := {}
		for k in light.size():
			if distance[k] >= 0.0:
				pull[nearest[k]] = (pull.get(nearest[k], Vector3.ZERO) as Vector3) + (light[k] - at[nearest[k]]).normalized()
		var first := at.size()
		for i: int in pull:
			var way := ((pull[i] as Vector3).normalized() + Vector3.UP * upward).normalized()
			var before: Array = grown.get_or_add(i, [])
			if before.any(func(old: Vector3) -> bool: return old.dot(way) > 0.93):
				continue
			before.append(way)
			at.append(at[i] + way * STEP)
			parent.append(i)
		if at.size() == first:
			return
		for k in light.size():
			if distance[k] < 0.0:
				continue
			for i in range(first, at.size()):
				var far := light[k].distance_squared_to(at[i])
				if far < distance[k]:
					distance[k] = far
					nearest[k] = i
			if distance[k] < REACHED * REACHED:
				distance[k] = -1.0


## Takes the small zigzags out of the branches.
func _smooth(stem: int) -> void:
	for turn in 2:
		var middle := at.duplicate()
		var children := PackedInt32Array()
		children.resize(at.size())
		for i in range(1, at.size()):
			middle[i] += at[parent[i]]
			middle[parent[i]] += at[i]
			children[i] += 1
			children[parent[i]] += 1
		for i in range(stem, at.size()):
			if children[i] > 1:
				at[i] = at[i].lerp(middle[i] / (children[i] + 1), 0.7)


## Short twigs beside every thin branch, too fine to compete for light one by one.
func _side_twigs(stem: int, random: RandomNumberGenerator) -> void:
	for i in range(stem, at.size()):
		if twigs[i] > 5:
			continue
		var way := (outward[i] * 0.75 + Vector3(random.randfn(), random.randfn() + 0.25, random.randfn()).normalized()).normalized()
		at.append(at[i] + way * 0.17)
		parent.append(i)
		at.append(at[at.size() - 1] + (way + Vector3.UP * 0.25).normalized() * 0.15)
		parent.append(at.size() - 2)
	_count()


func _count() -> void:
	tips.clear()
	twigs.clear()
	twigs.resize(at.size())
	outward.resize(at.size())
	for i in range(at.size() - 1, 0, -1):  # a child always comes after its parent
		if twigs[i] == 0:
			twigs[i] = 1
			tips.append(i)
		twigs[parent[i]] += twigs[i]
	for i in at.size():
		outward[i] = (at[i] - at[parent[i]]).normalized() if i > 0 else Vector3.UP


## Leonardo's rule: a branch is as thick as all its twigs together.
func _thicken(foot: float) -> void:
	thick.resize(at.size())
	for i in at.size():
		thick[i] = maxf(foot * sqrt(float(twigs[i]) / twigs[0]), 0.007)


## The tree as separate lines from thick to thin: at every fork the thickest child goes on, and the others start a new line.
func branches() -> Array[PackedInt32Array]:
	var next := {}
	for i in range(1, at.size()):
		if not next.has(parent[i]) or thick[i] > thick[next[parent[i]]]:
			next[parent[i]] = i
	var made: Array[PackedInt32Array] = []
	for i in at.size():
		if i > 0 and next[parent[i]] == i:
			continue
		var line := PackedInt32Array([i] if i == 0 else [parent[i], i])
		while next.has(line[line.size() - 1]):
			line.append(next[line[line.size() - 1]])
		if line.size() > 1:
			made.append(line)
	return made
