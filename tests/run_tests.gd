extends Node
## Plays the town without a window, by pressing the real input actions, and checks each requirement.
## Run with: python3 run.py test

const TOWN := "res://scenes/world/town.tscn"
const WORLD_LAYER := 1
## The start of Home Lane. The story itself starts in front of the boy's house.
const START := Vector3(0.0031, 0.05, -1.5)
const Step := QuestManager.Step

var _failures := 0
var _lane: Node3D
var _player: Player
var _rig: CameraRig
var _camera: Camera3D
var _clock: Node
var _festivals: Node



func _ready() -> void:
	_clock = get_tree().root.get_node("TimeManager")
	_festivals = get_tree().root.get_node("Festivals")
	_run.call_deferred()


## Parts that do not need each other. run.py starts them at the same time.
var _parts: Array[Array] = [
	[_test_speeds, _test_movement_follows_camera, _test_jump, _test_thinnai, _test_walk_whole_lane, _test_cannot_leave, _test_camera_stays_out_of_walls, _test_camera_limits, _test_lane_is_varied, _test_light, _test_objects_block],
	[_test_doors_are_free, _test_cannot_leave_festival_street, _test_walk_festival_street, _test_time, _test_look, _test_festivals, _test_physics, _test_pool, _test_feet, _test_keys],
	[_test_story, _test_tank],
	[_test_ways_of_the_story, _test_people, _test_sound, _test_trees, _test_voices, _test_settings],
	[_test_cannot_leave_temple_street, _test_walk_around, _test_keys_can_change, _test_continue],
	[_test_cannot_leave_bazaar, _test_days, _test_map, _test_real_thanjavur],
	[_test_dare, _test_star],
	[_test_trail, _test_trap]]


func _run() -> void:
	var part := OS.get_cmdline_user_args()
	if part and int(part[0]) >= _parts.size():  # only to see whether everything compiles
		get_tree().quit()
		return
	for test: Callable in _parts[int(part[0])] if part else _parts[0] + _parts[1] + _parts[2] + _parts[3] + _parts[4] + _parts[5] + _parts[6] + _parts[7]:
		await test.call()
	print("%d failures" % _failures)
	get_tree().quit(1 if _failures else 0)


func _test_speeds() -> void:
	await _fresh_lane()
	var speeds: Array[float] = []
	for extra: String in ["walk", "", "sprint"]:
		Input.action_press("move_forward")
		if extra:
			Input.action_press(extra)
		await _ticks(60)
		speeds.append(_ground_speed())
		_release_all()
		await _ticks(30)
	_check("T1 walk < jog < sprint, at the set speeds", is_equal_approx(speeds[0], Player.WALK_SPEED)
		and is_equal_approx(speeds[1], Player.JOG_SPEED) and is_equal_approx(speeds[2], Player.SPRINT_SPEED), speeds)
	_check("T2 stands still when no key is pressed", _ground_speed() < 0.01, _ground_speed())


func _test_movement_follows_camera() -> void:
	await _fresh_lane()
	_rig.yaw = PI / 2  # look to -X
	var start := _player.global_position
	Input.action_press("move_forward")
	await _ticks(30)
	_release_all()
	var moved := _player.global_position - start
	_check("T3 forward goes where the camera looks", moved.x < -0.5 and absf(moved.z) < 0.1, moved)


func _test_jump() -> void:
	await _fresh_lane()
	var floor_y := _player.global_position.y
	var top := floor_y
	Input.action_press("jump")
	for i in 60:
		await get_tree().physics_frame
		top = maxf(top, _player.global_position.y)
		if i == 10:  # a second press in the air must do nothing
			Input.action_release("jump")
		if i == 12:
			Input.action_press("jump")
	_release_all()
	_check("T4 jumps once, about %.2f m high" % Player.JUMP_HEIGHT,
		absf(top - floor_y - Player.JUMP_HEIGHT) < 0.12 and _player.is_on_floor(), top - floor_y)


func _test_thinnai() -> void:
	for house_name: String in ["House1", "House5"]:  # under a tiled porch and under a cement one
		await _fresh_lane()
		var house: House = _lane.get_node("HomeLane/Houses/" + house_name)
		var beside_door := -house.width * 0.3
		_player.global_position = house.to_global(Vector3(beside_door, 0.05, House.THINNAI_DEPTH + 1.2))
		_look_at(house.to_global(Vector3(beside_door, 0, 0)))
		await _ticks(10)
		Input.action_press("move_forward")
		await _ticks(8)
		Input.action_press("jump")
		await _ticks(60)
		_release_all()
		await _ticks(20)
		_check("T5 can jump onto the thinnai of " + house_name, _player.is_on_floor()
			and absf(_player.global_position.y - House.THINNAI_HEIGHT) < 0.06, _player.global_position.y)


func _test_feet() -> void:
	await _fresh_lane()
	var skeleton: Skeleton3D = _player.find_children("*", "Skeleton3D", true, false)[0]
	var feet: Array[int] = [skeleton.find_bone("LeftToes"), skeleton.find_bone("RightToes")]
	for gait: String in ["walk", "sprint"]:
		Input.action_press("move_forward")
		Input.action_press(gait)
		await _ticks(40)
		var lowest := INF
		var highest_low := -INF
		var reach := 0.0
		for i in 60:
			await get_tree().process_frame
			var points: Array[Vector3] = []
			for foot in feet:
				points.append(_player.global_transform.affine_inverse() * (skeleton.global_transform * skeleton.get_bone_global_pose(foot).origin))
			lowest = minf(lowest, minf(points[0].y, points[1].y))
			highest_low = maxf(highest_low, minf(points[0].y, points[1].y))
			reach = maxf(reach, absf(points[0].z - points[1].z))
		_release_all()
		await _ticks(30)
		# toes are 2 cm above the sole; a sprint has moments with both feet off the ground
		_check("T20 feet step on the ground (%s)" % gait, lowest > -0.01 and highest_low < 0.18 and reach > 0.35, [lowest, highest_low, reach])


func _test_objects_block() -> void:
	await _fresh_lane()
	var details: Node3D = _lane.get_node("HomeLane/StreetDetails")
	var passed: Array[String] = []
	var bodies := details.find_children("*", "StaticBody3D", true, false)
	for body: StaticBody3D in bodies:
		var start := body.global_position + body.global_basis.z * 1.8
		start.y = 0.05
		_place(start)
		_look_at(body.global_position)
		Input.action_press("move_forward")
		await _ticks(70)
		_release_all()
		if _flat_distance(body.global_position) < 0.3:
			passed.append(str(body.get_index()))
	_check("T21 cannot walk through the %d objects in the street" % bodies.size(), bodies.size() == 19 and passed.is_empty(), [bodies.size(), passed])


func _test_doors_are_free() -> void:
	await _fresh_lane()
	var blocked: Array[String] = []
	for number in range(1, 21):
		var house: House = _lane.get_node("HomeLane/Houses/House%d" % number)
		_place(house.to_global(Vector3(0, 0.05, 3.2)))
		_look_at(house.global_position)
		Input.action_press("move_forward")
		await _ticks(90)
		_release_all()
		if house.to_local(_player.global_position).z > 0.6:
			blocked.append(house.name)
	_check("T23 can walk up to the door of all 20 houses", blocked.is_empty(), blocked)


func _test_time() -> void:
	await _fresh_lane()
	var sun: DirectionalLight3D = _lane.get_node("Sun")
	var lamps := _lane.find_children("*", "StreetLamp", true, false)
	var lit := func() -> int: return lamps.filter(func(lamp: StreetLamp) -> bool: return lamp.is_lit()).size()
	var day := [sun.light_energy, sun.light_color.r > sun.light_color.b, lit.call()]
	_clock.set_hour(20.5)
	await _ticks(2)
	var night := [sun.light_energy, sun.light_color.b > sun.light_color.r, lit.call()]
	_check("T25 the sun is warm by day, the moon blue at night, and all %d lamps go on" % lamps.size(),
		day[0] > 2.0 and day[1] and day[2] == 0 and night[0] < 0.6 and night[1] and night[2] == lamps.size() and lamps.size() >= 13, [day, night])
	# nothing may jump: compare the light at every minute with the minute before
	var biggest := 0.0
	var before := -1.0
	for minute in 1051:
		_clock.set_hour(_clock.DAWN + minute / 60.0)
		if before >= 0.0:
			biggest = maxf(biggest, absf(sun.light_energy - before))
		before = sun.light_energy
	_check("T26 the light changes smoothly from minute to minute", biggest < 0.12, biggest)
	_clock.set_hour(_clock.START)
	_clock.running = true
	_clock.fast = true
	var start: float = _clock.hour
	await _ticks(60)
	var moved: float = (_clock.hour - start) * 60.0
	_clock.set_hour(_clock.END)
	await _ticks(5)
	_check("T27 a fast second is about 12 minutes, and the evening ends at 9:30", moved > 8.0 and moved < 16.0 and _clock.clock() == "9:30 PM", [moved, _clock.clock()])
	_clock.fast = false
	_clock.running = false
	_clock.set_hour(_clock.START)


func _test_look() -> void:
	await _fresh_lane()
	var air := (_lane.get_node("WorldEnvironment") as WorldEnvironment).environment
	var code := ""
	for file: String in ["surface", "plaster", "road", "leaves", "cloth", "water", "pool_floor", "koi", "paper"]:
		code += (load("res://assets/materials/%s.gdshader" % file) as Shader).code
	code += (load("res://assets/materials/leaves.gdshaderinc") as ShaderInclude).code
	var missing: Array[String] = []
	for part: String in ["layered_noise", "NORMAL_MAP", "ROUGHNESS", "BACKLIGHT", "RIM", "mirror", "refract", "caustics("]:
		if not code.contains(part):
			missing.append(part)
	_check("T28 ACES colours, ambient occlusion, soft shadows, fog, noise, bumps, roughness, light through leaves, rim, mirror, caustics",
		air.tonemap_mode == Environment.TONE_MAPPER_ACES and air.ssao_enabled and air.volumetric_fog_enabled
		and (_lane.get_node("Sun") as DirectionalLight3D).shadow_enabled and (_lane.get_node("Sun") as DirectionalLight3D).light_angular_distance > 0.0
		and missing.is_empty(), missing)


func _test_walk_festival_street() -> void:
	await _fresh_lane()
	var street: FestivalStreet = _lane.get_node("FestivalStreet")
	var ways := {"to the church door": [], "into the mosque": []}
	for along in range(2, 70, 4):
		ways["to the church door"].append(street.spot(along, 0.6).origin)
	ways["to the church door"].append(street.church.to_global(Vector3(0, 0.64, 0.45)))
	for along in range(2, int(FestivalStreet.GATE), 4):
		ways["into the mosque"].append(street.spot(along, 0.6).origin)
	ways["into the mosque"].append_array([street.spot(FestivalStreet.GATE, 1.0).origin, street.spot(FestivalStreet.GATE, 7.0).origin,
		Vector3(-6.0, 0, 39.0), Vector3(-11.6, 0, 38.0), street.mosque.to_global(Vector3(1.5, 0.18, -1.3))])
	for name: String in ways:
		_place(START)
		_check("T29 walks from Home Lane " + name, await _follow(ways[name]), _player.global_position)


func _follow(points: Array) -> bool:
	Input.action_press("move_forward")
	Input.action_press("sprint")
	for goal: Vector3 in points:
		var left := 500
		while _flat_distance(goal) > 0.6 and left > 0:
			_look_at(goal)
			await get_tree().physics_frame
			left -= 1
		if left == 0:
			_release_all()
			return false
	_release_all()
	return absf(_player.global_position.y - (points.back() as Vector3).y) < 0.3


## Every place where the boy may be. Each new street and yard adds its own line.
func _in_town(at: Vector3) -> bool:
	if at.y < -1.0 or at.y > 2.6:
		return false
	for street: Array in [["HomeLane", 3.7], ["FestivalStreet", 4.8], ["BazaarStreet", 5.9], ["MainRoad", 5.9]]:
		var curve := (_lane.get_node(street[0] + "/Route") as Path3D).curve
		var off := curve.sample_baked_with_rotation(curve.get_closest_offset(at)).affine_inverse() * at
		if absf(off.x) < street[1] and absf(off.z) < 3.2 and at.y > -0.1:
			return true
	# yard of the mosque, yard of the church, temple street with its square, and the steps of the tank
	for yard: Array in [[Rect2(-21.5, 33, 24.1, 21), -0.1], [Rect2(2, 69, 15.8, 12), -0.1], [Rect2(-36.45, -95, 88.25, 22.4), -0.1], [Rect2(1, -96.6, 6, 3), -0.1], [Rect2(53.4, 5, 12.2, 3.7), -0.1], [Rect2(38, -7.4, 30, 9), -0.1], [Rect2(36.3, -2.4, 2, 4), -0.1], [Rect2(-33.8, -107.8, 24, 18), -0.95]]:
		if (yard[0] as Rect2).has_point(Vector2(at.x, at.z)) and at.y > yard[1]:
			return true
	# the shops of the bazaar, the gaps between them, and the alley
	var bazaar: BazaarStreet = _lane.get_node("BazaarStreet")
	for shop: Shop in _lane.find_children("*", "Shop", true, false):
		var inside := shop.to_local(at)
		if shop.sells != Shop.Kind.CLOSED and absf(inside.x) < shop.width / 2 and inside.z > -Shop.DEEP and inside.z < 1.0:
			return true
	for gap: Vector3 in bazaar.gaps:
		var here := bazaar.spot(gap.x, 0).affine_inverse() * at
		if here.x * gap.y > 4.0 and here.x * gap.y < 8.7 and absf(here.z) < gap.z + 0.3:
			return true
	var alley := (_lane.get_node("MainRoad/Alley") as Path3D).curve
	return alley.get_closest_point(at).distance_to(Vector3(at.x, alley.get_closest_point(at).y, at.z)) < 2.3


## Sprints and jumps from these places in eight directions. Returns where the boy came out of the town.
func _try_to_leave(starts: Array[Vector3]) -> Array[Vector3]:
	var escaped: Array[Vector3] = []
	for from in starts:
		for turn in 8:
			_place(from)
			_rig.yaw = turn * TAU / 8
			Input.action_press("move_forward")
			Input.action_press("sprint")
			for tick in 130:
				if tick % 20 == 0:
					Input.action_press("jump")
				elif tick % 20 == 5:
					Input.action_release("jump")
				await get_tree().physics_frame
			_release_all()
			if not _in_town(_player.global_position):
				escaped.append(_player.global_position)
				print("   from ", from, " turn ", turn, " to ", _player.global_position)
	return escaped


func _test_cannot_leave() -> void:
	await _fresh_lane()
	var starts: Array[Vector3] = []
	var curve := (_lane.get_node("HomeLane/Route") as Path3D).curve
	for i in range(0, curve.point_count, 2):
		starts.append(curve.get_point_position(i))
	var escaped := await _try_to_leave(starts)
	_check("T7 cannot leave the town from Home Lane (%d tries)" % (starts.size() * 8), escaped.is_empty(), escaped)


func _test_cannot_leave_festival_street() -> void:
	await _fresh_lane()
	var street: FestivalStreet = _lane.get_node("FestivalStreet")
	var starts: Array[Vector3] = [Vector3(-18, 0, 39), Vector3(-18, 0, 52), Vector3(-6, 0, 52), Vector3(-4, 0, 38), Vector3(4, 0, 74), Vector3(16, 0, 74), Vector3(4, 0, 78.5), Vector3(16, 0, 78.5)]
	for along in range(4, 70, 8):
		starts.append(street.spot(along, 0).origin)
	var escaped := await _try_to_leave(starts)
	_check("T30 cannot leave the town from the festival street and its yards (%d tries)" % (starts.size() * 8), escaped.is_empty(), escaped)


func _test_cannot_leave_temple_street() -> void:
	await _fresh_lane()
	var starts: Array[Vector3] = [Vector3(-32, 0, -89), Vector3(-21, 0, -89), Vector3(-10.5, 0, -89), Vector3(-6, 0, -92.5), Vector3(4, 0, -92.5), Vector3(18, 0, -94), Vector3(38, 0, -92), Vector3(4.7, 0, -76)]
	for along in range(3, 78, 9):
		starts.append((_lane.get_node("TempleStreet") as Street).spot(along, 0).origin)
	var escaped := await _try_to_leave(starts)
	_check("T76 cannot leave the town from the temple street (%d tries)" % (starts.size() * 8), escaped.is_empty(), escaped)


func _test_cannot_leave_bazaar() -> void:
	await _fresh_lane()
	var starts: Array[Vector3] = [Vector3(61, 0, 6.3), Vector3(55, 0, 7.5), Vector3(28, 0, 3.6), Vector3(16, 0, 3.2), Vector3(6, 0, 3.4)]
	for name: String in ["BazaarStreet", "MainRoad"]:
		var street: Street = _lane.get_node(name)
		var along := 4.0
		while along < street.length() - 3.0:
			starts.append(street.spot(along, 0).origin)
			along += 9.0
	starts.append((_lane.get_node("BazaarStreet") as Street).spot(32.5, 5.4).origin)
	starts.append((_lane.get_node("BazaarStreet") as Street).spot(31.0, -5.6).origin)
	var escaped := await _try_to_leave(starts)
	_check("T80 cannot leave the town from the bazaar, the main road and the alley (%d tries)" % (starts.size() * 8), escaped.is_empty(), escaped)


## What the photographs of the real town show: the great tower over the roofs, and rice that stands in water.
func _test_real_thanjavur() -> void:
	await _fresh_lane()
	await _ticks(3)
	var top := TempleStreet.VIMANA + Vector3.UP * 55.0
	var seen := {}
	for name: String in ["HomeLane", "TempleStreet", "BazaarStreet"]:
		var curve := (_lane.get_node(name + "/Route") as Path3D).curve
		var free := 0
		for i in 20:
			var eye := curve.sample_baked(curve.get_baked_length() * (i + 0.5) / 20.0) + Vector3.UP * 1.6
			free += int(_lane.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(eye, top, WORLD_LAYER)).is_empty())
		seen[name] = free
	_check("T118 no house hides the great tower: seen from half of the places in the temple street and the bazaar, and from Home Lane too", seen.HomeLane >= 4 and seen.TempleStreet >= 10 and seen.BazaarStreet >= 10, seen)
	var plants := 0
	var places := 0
	for square: MultiMeshInstance3D in (_lane.get_node("MainRoad") as MainRoad)._rice:
		plants += square.multimesh.instance_count
		places += 784 if square.multimesh.instance_count > 169 else 169  # in a large and in a small square
	_check("T119 the rice field is full, with open water between the plants", places > 8000 and plants > places * 0.7 and plants < places * 0.95, [plants, places])
	# houses and garden walls
	var strong := 0
	var banded := 0
	for house: Node in get_tree().get_nodes_in_group("houses"):
		if house is TownHouse:
			strong += int((house as TownHouse).tint.s > 0.24)
			banded += int((house as TownHouse).parapet == TownHouse.Parapet.BANDED)
	_check("T121 many houses have a strong colour, and some a terrace wall with diamonds", strong >= 15 and banded >= 8, [strong, banded])
	var gates := 0
	var open: Array[Vector3] = []
	for walls: CompoundWalls in _lane.find_children("*", "CompoundWalls", true, false):
		for gate in walls.gates:
			gates += 1
			var here := walls.to_global(gate) + Vector3.UP
			for way: Vector3 in [Vector3(1, 0, 0), Vector3(0, 0, 1)]:  # a gate stops a person like the wall beside it
				var hit := _lane.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(here - way * 0.8, here + way * 0.8, WORLD_LAYER))
				if hit:
					break
				if way.z > 0.5:
					open.append(here)
	_check("T122 iron gates in the garden walls, and nobody walks through them", gates >= 5 and open.is_empty(), [gates, open])


## Once around: down Home Lane, along the temple, through the bazaar, the main road and the alley, and home.
func _test_walk_around() -> void:
	await _fresh_lane()
	var way: Array[Vector3] = []
	var home := (_lane.get_node("HomeLane/Route") as Path3D).curve
	for i in home.point_count:
		way.append(home.get_point_position(i))
	way.append(Vector3(4.6, 0, -76.5))
	for part: Array in [["TempleStreet", 39.0, 77.0], ["BazaarStreet", 2.0, 71.0], ["MainRoad", 58.0, 41.0]]:
		var street: Street = _lane.get_node(part[0])
		var steps := int(absf(part[2] - part[1]) / 6.0)
		for i in steps + 1:
			way.append(street.spot(lerpf(part[1], part[2], float(i) / steps), 0).origin)
	for i in range(MainRoad.ALLEY.size() - 1, -1, -1):
		way.append(MainRoad.ALLEY[i])
	way.append(Vector3(0.0, 0, 0.5))
	Input.action_press("move_forward")
	Input.action_press("sprint")
	var stuck: Array[Vector3] = []
	var ticks := 0
	for goal in way:
		var left := 700
		while _flat_distance(goal) > 0.7 and left > 0:
			_look_at(goal)
			await get_tree().physics_frame
			left -= 1
			ticks += 1
		if left == 0:
			stuck.append(goal)
			break
	_release_all()
	_check("T81 walks once around the whole town and home again (%.0f seconds)" % (ticks / 60.0), stuck.is_empty(), stuck)


func _test_festivals() -> void:
	await _fresh_lane()
	var decor: Node3D = _lane.get_node("FestivalDecor")
	var shown: Array[String] = []
	var wrong: Array[String] = []
	for festival in 4:
		_festivals.choose(festival)
		await _ticks(3)
		var visible_now := decor.get_children().filter(func(part: Node3D) -> bool: return part.visible)
		shown.append(_festivals.title())
		if visible_now.size() != (0 if festival == 0 else 1):
			wrong.append(_festivals.title())
	Input.action_press("next_festival")
	var event := InputEventAction.new()
	event.action = "next_festival"
	event.pressed = true
	Input.parse_input_event(event)
	await _ticks(3)
	Input.action_release("next_festival")
	_check("T31 each festival shows only its own decorations, and F goes to the next", wrong.is_empty() and shown.size() == 4 and _festivals.current == 0, [wrong, _festivals.current])
	_festivals.choose(1)


func _test_physics() -> void:
	await _fresh_lane()
	var far := {}
	for kind: LooseThing.Kind in [LooseThing.Kind.FOOTBALL, LooseThing.Kind.CRATE]:
		var thing := LooseThing.make(kind, Transform3D(Basis(), Vector3(0.03, 0.25, -4.0)))
		_lane.add_child(thing)
		_place(START)
		await _ticks(40)
		var from := thing.global_position
		_look_at(from)
		Input.action_press("move_forward")
		await _ticks(75)
		_release_all()
		await _ticks(60)
		far[kind] = thing.global_position.distance_to(from)
		thing.queue_free()
		await _ticks(2)
	_check("T32 a kicked football flies much farther than a pushed crate", far[LooseThing.Kind.FOOTBALL] > 3.0 and far[LooseThing.Kind.CRATE] > 0.2
		and far[LooseThing.Kind.FOOTBALL] > far[LooseThing.Kind.CRATE] * 1.5, far)
	var heights := {}
	for kind: LooseThing.Kind in [LooseThing.Kind.RUBBER_BALL, LooseThing.Kind.COCONUT]:
		var thing := LooseThing.make(kind, Transform3D(Basis(), Vector3(0.0, 1.5, -8.0)))
		_lane.add_child(thing)
		var landed := false
		var top := 0.0
		for i in 120:
			await get_tree().physics_frame
			landed = landed or thing.global_position.y < 0.25
			if landed:
				top = maxf(top, thing.global_position.y)
		heights[kind] = top
		thing.queue_free()
	_check("T33 a rubber ball bounces, a coconut does not", heights[LooseThing.Kind.RUBBER_BALL] > 0.6 and heights[LooseThing.Kind.COCONUT] < 0.35, heights)
	# the boy once rode a rolling ball like a moving platform, and flew 800 metres high
	var highest := 0.0
	for kind: LooseThing.Kind in LooseThing.NATURE:
		var thing := LooseThing.make(kind, Transform3D(Basis(), Vector3(0.0, 0.3, -6.0)))
		_lane.add_child(thing)
		await _ticks(20)
		_place(Vector3(0.05, 0.7, -6.0))
		Input.action_press("move_forward")
		Input.action_press("sprint")
		for i in 60:
			await get_tree().physics_frame
			highest = maxf(highest, _player.global_position.y)
		_release_all()
		thing.queue_free()
		await _ticks(2)
	_check("T36 landing on a loose thing does not throw the boy up", highest < 1.2, highest)
	var lost: Array[String] = []
	for thing: LooseThing in _lane.find_children("*", "LooseThing", true, false):
		if thing.global_position.y < -0.2 or thing.global_position.y > 1.0:
			lost.append("%s %s" % [LooseThing.Kind.find_key(thing.kind), thing.global_position])
	_check("T34 nothing loose has fallen through the ground", lost.is_empty(), lost)


func _test_pool() -> void:
	await _fresh_lane()
	var pool := (_lane.get_node("FestivalStreet") as FestivalStreet).pool
	var ball := LooseThing.make(LooseThing.Kind.FOOTBALL, Transform3D(Basis(), pool.global_position + Vector3(0.5, 1.2, 0.3)))
	_lane.add_child(ball)
	await _ticks(300)
	var height := ball.global_position.y - pool.global_position.y
	_check("T35 a ball floats in the pool", absf(height - Pool.WATER) < 0.12, height)
	ball.queue_free()


func _test_tank() -> void:
	await _fresh_lane()
	var tank: TempleTank = _lane.get_node("TempleStreet/Tank")
	# down the steps to the water, and no further
	_place(tank.global_position + Vector3(0, 0, tank.size.y / 2 + 1.5))
	var deepest := 0.0
	_look_at(tank.global_position)
	Input.action_press("move_forward")
	for i in 150:
		await get_tree().physics_frame
		deepest = minf(deepest, _player.global_position.y)
	_release_all()
	_check("T77 goes down the steps of the tank, and stops at the water", deepest < -0.5 and deepest > TempleTank.WATER - 0.02, deepest)
	# a stone falls in: the koi near it flee
	await _ticks(60)
	var fish := tank.koi
	var from := fish.global_transform * fish._at[0]
	var before := fish._at.duplicate()
	fish.flee(from)
	await _ticks(60)
	var nearer := 0
	var fled := 0
	for i in Koi.COUNT:
		var far := (before[i] - before[0]).length()
		if i > 0 and far < 2.5:
			fled += int((fish._at[i] - before[0]).length() > far + 0.3)
			nearer += 1
	var dry := range(Koi.COUNT).filter(func(i: int) -> bool: return fish._at[i].y > -0.05 or absf(fish._at[i].x) > fish.area.x / 2 + 0.01)
	_check("T78 koi flee from a splash, and stay in the water", (nearer == 0 or fled >= nearer * 0.6) and dry.is_empty() and (fish._at[0] - before[0]).length() > 0.3, [fled, nearer, dry])
	# something that falls into the tank tells the koi
	var told := [false]
	tank.water.splashed.connect(func(_at: Vector3) -> void: told[0] = true)
	var ball := LooseThing.make(LooseThing.Kind.FOOTBALL, Transform3D(Basis(), tank.global_position + Vector3(5, 1.5, 2)))
	_lane.add_child(ball)
	await _ticks(240)
	_check("T79 a ball in the tank splashes, and floats", told[0] and absf(ball.global_position.y - tank.global_position.y - TempleTank.WATER) < 0.15, [told[0], ball.global_position.y])
	ball.queue_free()
	var double: Array[String] = []
	for camera: Camera3D in _lane.find_children("*", "Camera3D", true, false):
		var mirror := camera.get_parent().get_parent() is Water
		if (camera.cull_mask & Water.ONLY_MIRROR != 0) != mirror or (mirror and camera.cull_mask & 2 != 0):
			double.append(str(camera.get_path()))
	_check("T108 only the mirrors in the water see the sun without shadows, every other camera the real one", double.is_empty(), double)
	var mist := _lane.get_node("Mist") as Mist
	var seen: Array[bool] = []
	for hour: float in [6.2, 12.5, 18.9]:
		_clock.set_hour(hour)
		seen.append((mist.get_child(0) as FogVolume).visible)
	_check("T109 mist lies on the water in the morning and evening, not at noon", seen == [true, false, true] and Mist.share(6.2) > Mist.share(18.9), seen)
	var wrong: Array[String] = []
	var chatting := 0
	for person: Townsperson in _lane.find_children("*", "Townsperson", true, false):
		if not person.friend:
			continue
		chatting += 1
		var mine := 0
		var both := 0
		for beat in 200:
			mine += int(person._my_turn(beat))
			both += int(person._my_turn(beat) and person.friend._my_turn(beat))
		if person.friend.friend != person or person.global_position.distance_to(person.friend.global_position) > 3.0 or mine < 40 or both > 0:
			wrong.append("%s %.1f m, %d turns, %d together" % [person.name, person.global_position.distance_to(person.friend.global_position), mine, both])
	var kit := MeshKit.new()
	kit.box(Materials.plaster(), Vector3(2, 2, 2), Transform3D(), Color.WHITE, 0.0, 0.9)
	var blind := 0
	var made := kit.commit(_lane)
	for normal: Vector3 in made.mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL]:
		blind += int(not normal.is_normalized())
	made.queue_free()
	_check("T111 a sharp box knows which way its sides face", blind == 0, blind)
	var bare: Array[String] = []
	for house: Node in get_tree().get_nodes_in_group("houses"):
		if house is TownHouse and house.get_script() == TownHouse and _behind(house as TownHouse) < 20:
			bare.append(str(house.get_path()))
	_check("T112 every town house has a door, a window or a pilaster on its back", bare.is_empty(), bare)
	_check("T110 three pairs of neighbours chat, close together and in turn", chatting == 6 and wrong.is_empty(), [chatting, wrong])


## How many corners of the mesh stick out behind the back wall.
func _behind(house: TownHouse) -> int:
	var count := 0
	for part: Node in house.get_children():
		if part is MeshInstance3D:
			for i in (part as MeshInstance3D).mesh.get_surface_count():
				for point: Vector3 in (part as MeshInstance3D).mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]:
					count += int(point.z < -house.depth - 0.03)
	return count


func _test_walk_whole_lane() -> void:
	await _fresh_lane()
	var curve := (_lane.get_node("HomeLane/Route") as Path3D).curve
	Input.action_press("move_forward")
	var stuck_at := -1
	for i in curve.point_count:
		var goal := curve.get_point_position(i)
		var left := 600
		while _flat_distance(goal) > 0.4 and left > 0:
			_look_at(goal)
			await get_tree().physics_frame
			left -= 1
		if left == 0:
			stuck_at = i
			break
	_release_all()
	_check("T6 walks Home Lane from end to end (%.0f m)" % curve.get_baked_length(), stuck_at == -1, stuck_at)


func _test_camera_stays_out_of_walls() -> void:
	await _fresh_lane()
	var curve := (_lane.get_node("HomeLane/Route") as Path3D).curve
	var inside := 0
	var hidden := 0
	var looked := 0
	for i in range(0, curve.point_count, 2):
		for side: float in [-2.4, 0.0, 2.4]:
			var here := curve.get_point_position(i)
			var ahead := curve.get_point_position(mini(i + 1, curve.point_count - 1))
			var behind := curve.get_point_position(maxi(i - 1, 0))
			var across := (ahead - behind).normalized().cross(Vector3.UP)
			_place(here + across * side)
			await _ticks(20)
			for turn in 48:  # turn all the way round while jogging
				_rig.turn(Vector2(TAU / 48 / CameraRig.MOUSE_SENSITIVITY, 4.0 if turn % 2 else -4.0))
				if turn % 12 == 0:
					Input.action_press("move_forward")
				elif turn % 12 == 6:
					Input.action_release("move_forward")
				await _ticks(3)
				looked += 1
				if _solid_at(_camera.global_position):
					inside += 1
				var head := _player.global_position + Vector3.UP * CameraRig.HEIGHT
				if _wall_between(head, _camera.global_position):
					hidden += 1
			_release_all()
	_check("T8 camera is never inside a wall (%d looks)" % looked, inside == 0, inside)
	_check("T9 no wall between camera and boy", hidden == 0, hidden)


func _test_camera_limits() -> void:
	await _fresh_lane()
	_rig.turn(Vector2(0, 100000))
	var down := _rig.pitch
	_rig.turn(Vector2(0, -100000))
	_check("T10 camera cannot flip over", is_equal_approx(down, CameraRig.MIN_PITCH)
		and is_equal_approx(_rig.pitch, CameraRig.MAX_PITCH), [down, _rig.pitch])


func _test_lane_is_varied() -> void:
	await _fresh_lane()
	var tints := {}
	var widths := {}
	var heights := {}
	var same_neighbours := 0
	var previous: TownHouse = null
	for house: TownHouse in _lane.get_node("HomeLane/Houses").get_children():
		tints[house.tint] = true
		widths[house.width] = true
		heights[house.height()] = true
		if previous and (previous.tint == house.tint
				or [previous.parapet, previous.pillars] == [house.parapet, house.pillars]):
			same_neighbours += 1
		previous = house
	var curve := (_lane.get_node("HomeLane/Route") as Path3D).curve
	var last := curve.point_count - 1
	var first_way := curve.get_point_position(1) - curve.get_point_position(0)
	var bend := 0.0
	for i in last:
		var way := curve.get_point_position(i + 1) - curve.get_point_position(i)
		bend = maxf(bend, rad_to_deg(first_way.angle_to(way)))
	_check("T11 houses differ and the lane bends", tints.size() >= 4 and widths.size() >= 4
		and heights.size() == 2 and same_neighbours == 0 and bend > 10.0,
		[tints.size(), widths.size(), heights.size(), same_neighbours, bend])


func _test_light() -> void:
	await _fresh_lane()
	var environment := (_lane.get_node("WorldEnvironment") as WorldEnvironment).environment
	_check("T12 bounce light, glow, haze and a warm sun are on", environment.sdfgi_enabled
		and environment.glow_enabled and environment.fog_enabled
		and (_lane.get_node("Sun") as DirectionalLight3D).light_color.r
		> (_lane.get_node("Sun") as DirectionalLight3D).light_color.b, "")


func _test_keys() -> void:
	var wrong: Array[String] = []
	var keys := {KEY_W: "move_forward", KEY_S: "move_back", KEY_A: "move_left", KEY_D: "move_right",
		KEY_SHIFT: "sprint", KEY_CTRL: "walk", KEY_SPACE: "jump", KEY_T: "fast_time", KEY_F: "next_festival", KEY_E: "interact", KEY_L: "show_list", KEY_TAB: "show_map", KEY_Q: "leave_game", KEY_M: "sound"}
	var festivals := get_tree().root.get_node("Festivals")
	var festival_before: int = festivals.current
	_clock.set_hour(_clock.START)
	_clock.fast = false
	for key: Key in keys:
		for pressed: bool in [true, false]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			event.pressed = pressed
			Input.parse_input_event(event)
			Input.flush_buffered_events()
			if Input.is_action_pressed(keys[key]) != pressed:
				wrong.append(keys[key])
	await _ticks(2)
	if not _clock.fast:
		wrong.append("T did not speed up the clock")
	if festivals.current == festival_before:
		wrong.append("F did not change the festival")
	_clock.fast = false
	_check("T13 the real keys do what the README says", wrong.is_empty(), wrong)


# --- the story

## Plays the whole evening with the real keys, walking every metre himself, with everybody in the street.
func _test_story() -> void:
	await _fresh_lane()
	_people(true)
	var evening: Evening = _lane.get_node("Evening")
	var talk: Dialogue = _lane.get_node("Dialogue")
	var list: GroceryList = _lane.get_node("GroceryList")
	var interactor: Interactor = _player.get_node("Interactor")
	evening.begin()
	await _ticks(20)
	var lane := (_lane.get_node("HomeLane/Route") as Path3D).curve
	await _walk_to(evening.amma.global_position, 1.3)
	_check("T37 near Amma, [E] offers to talk to her", interactor.target == evening.amma.talk_place, interactor.target)
	await _press(KEY_E)
	var moved := _player.global_position
	Input.action_press("move_forward")
	await _ticks(30)
	_release_all()
	_check("T38 [E] starts the talk, and he stands still meanwhile", talk.open and _player.global_position.distance_to(moved) < 0.1, [talk.open, moved])
	await _talk_through()
	_check("T39 Amma's list opens, and L shows and hides it", QuestManager.step == Step.SHOP and list.is_open() and not await _toggled(list) and await _toggled(list), QuestManager.step)
	var to_shop: Array = []
	for along in range(44, 1, -4):
		to_shop.append(lane.sample_baked(along))
	var arrived := await _walk_along(to_shop, 1.0)
	var front: Transform3D = evening.shop.global_transform
	await _walk_to(front * Vector3(0, 0, 2.4), 0.5)
	for item: String in evening.shelves:
		await _walk_to((evening.shelves[item] as Interactable).global_position, 1.15)
		await _press(KEY_E)
		await _ticks(80)
	_check("T40 walks to the maligai kadai and takes all three things from the shelves", arrived and QuestManager.bag.size() == 3 and QuestManager.step == Step.PAY, [arrived, QuestManager.bag])
	await _walk_to(front * Vector3(-0.45, 0, 1.5), 0.35)
	_look_at(evening.annachi.global_position)
	_player.face(evening.annachi.global_position)
	await _ticks(30)
	await _press(KEY_E)
	await _talk_through()
	_check("T41 pays Annachi", QuestManager.step == Step.HOME, [QuestManager.step, _player.global_position])
	to_shop.reverse()
	arrived = await _walk_along(to_shop, 1.0)
	await _walk_to(evening.amma.global_position, 1.3)
	await _press(KEY_E)
	await _talk_through()
	await _ticks(60 * 8)
	_check("T42 brings the bag home, and dusk falls", arrived and QuestManager.step == Step.KARTHI and TimeManager.hour > 18.6, [arrived, QuestManager.step, TimeManager.hour])
	QuestManager.go_to(Step.WAIT)  # what Karthi has in mind is another test
	evening.wait_for_appa()
	evening.seat.use(_player)  # which of two near places [E] takes is checked by hand
	await _ticks(60)
	var sits := _player.model.pose == PersonModel.Pose.SIT and _player.locked
	var nearest := INF
	for i in 60 * 60:
		await get_tree().physics_frame
		if evening.bike.riding:
			for who: Townsperson in _lane.find_children("*", "Townsperson", true, false):
				if who.visible:
					nearest = minf(nearest, who.global_position.distance_to(evening.bike.global_position))
		if QuestManager.step == Step.APPA:
			break
	await _ticks(60)
	_check("T43 sits on the thinnai until Appa comes at eight, headlight on, without hitting anybody", sits and QuestManager.step == Step.APPA and evening.appa.visible
		and not _player.locked and TimeManager.hour >= 20.0 and nearest > 0.55, [sits, QuestManager.step, nearest, TimeManager.hour])
	await _walk_to(evening.appa.global_position, 1.3)
	_player.face(evening.appa.global_position)
	await _ticks(30)
	await _press(KEY_E)
	await _talk_through()
	_check("T44 gets the warm parotta parcel from Appa", QuestManager.step == Step.TERRACE and _player.model.carries and evening.door.enabled, [QuestManager.step, interactor.target])
	evening.door.use(_player)
	await _ticks(120)
	var roof := evening.terrace.global_position.y
	_check("T45 the family eats on the terrace", QuestManager.step == Step.SKY and absf(_player.global_position.y - roof) < 0.2 and evening.terrace.plates.visible
		and evening.amma.global_position.y > roof - 0.1 and evening.appa.global_position.y > roof - 0.1, [QuestManager.step, _player.global_position])
	var fell := 0
	for turn in 8:
		_place(evening.terrace.global_transform * evening.terrace.arrival)
		_rig.yaw = turn * TAU / 8
		Input.action_press("sprint")
		Input.action_press("move_forward")
		for tick in 120:
			if tick % 20 == 0:
				Input.action_press("jump")
			elif tick % 20 == 5:
				Input.action_release("jump")
			await get_tree().physics_frame
		_release_all()
		await _ticks(30)
		if _player.global_position.y < roof - 0.1:
			fell += 1
	_check("T46 cannot fall off the terrace", fell == 0, fell)
	evening.terrace.mat_place.use(_player)
	await _ticks(60 * 14)
	var camera := get_viewport().get_camera_3d()
	_check("T47 lies on the paai and looks up at the sky at 9:30", _player.model.pose == PersonModel.Pose.LIE and -camera.global_basis.z.y > 0.85 and TimeManager.hour >= Evening.STARS, [camera.name, -camera.global_basis.z])
	for i in 60 * 60:
		await get_tree().physics_frame
		if QuestManager.step == Step.BATH and not _player.locked:
			break
	await _ticks(10)
	_check("T48 after the stars it is four in the morning of Deepavali, in front of the house", QuestManager.step == Step.BATH and _player.model.pose == PersonModel.Pose.STAND and get_viewport().get_camera_3d() == _camera
		and TimeManager.date() == "Monday, 4 November" and TimeManager.clock() == "4:06 AM" and _player.global_position.y < 0.5, [QuestManager.step, TimeManager.date(), TimeManager.clock()])
	evening.begin()
	await _ticks(10)
	_check("T49 a new beginning puts everything back", QuestManager.step == Step.AMMA and QuestManager.bag.is_empty() and not evening.appa.visible
		and evening.amma.global_position.y < 0.5 and _player.global_position.y < 0.5, [QuestManager.step, _player.global_position])


func _test_ways_of_the_story() -> void:
	await _fresh_lane()
	_people(true)
	var evening: Evening = _lane.get_node("Evening")
	var game: TopGame = _lane.get_node("TopGame")
	_check("T50 before Amma gives the list there is nothing to take", evening.shelves.values().all(func(item: Interactable) -> bool: return not item.enabled), "")
	# the top game
	game.zone = Vector2(0.7, 0.1)
	_check("T51 the top spins best in the green part", game.judge(0.7) == 1.0 and game.judge(0.62) > game.judge(0.5) and game.judge(0.1) == 0.0, [game.judge(0.62), game.judge(0.5)])
	evening.karthi.talk_place.use(_player)
	await _talk_through()
	await _ticks(5)
	var throws: Array[float] = []
	game.thrown.connect(func(quality: float) -> void: throws.append(quality))
	for throw in 3:
		_key(KEY_E, true)
		while game._mark < game.zone.x and game.playing:
			await get_tree().process_frame
		_key(KEY_E, false)
		await _ticks(320)
	await _talk_through()
	_check("T52 three throws with [E], let go in the green, then the game ends by itself", throws.size() == 3 and throws.min() > 0.9 and not game.playing and not _player.locked, throws)
	evening.karthi.talk_place.use(_player)
	await _talk_through()
	await _ticks(5)
	var played := game.playing
	await _press(KEY_Q)
	await _talk_through()
	_check("T53 Q leaves the game, and the story goes on without it", played and not game.playing and not _player.locked and QuestManager.step == Step.AMMA, [played, game.playing])
	# late with the shopping: the clock already stands still at 9:30
	QuestManager.go_to(Step.HOME)
	TimeManager.set_hour(TimeManager.END)
	evening.amma.talk_place.use(_player)
	await _talk_through()
	QuestManager.go_to(Step.WAIT)
	evening.wait_for_appa()
	await _ticks(10)
	var comes := evening.bike.riding
	# he stands in the middle of the road: the motorbike has to wait
	var middle: Vector3 = (_lane.get_node("HomeLane/Route") as Path3D).curve.sample_baked(20.0) + Vector3(0.35, 0, 0)
	_place(middle)
	var nearest := INF
	for i in 60 * 14:
		await get_tree().physics_frame
		nearest = minf(nearest, Vector2(evening.bike.global_position.x - middle.x, evening.bike.global_position.z - middle.z).length())
	_check("T54 Appa also comes when the shopping took too long, and stops for the boy", comes and nearest > 1.2 and nearest < 6.0 and evening.bike.riding, [comes, nearest])
	_place(START + Vector3(-2.0, 0, 0))
	for i in 60 * 30:
		await get_tree().physics_frame
		if QuestManager.step == Step.APPA:
			break
	_check("T55 and rides on when the road is free", QuestManager.step == Step.APPA, QuestManager.step)
	evening.begin()


func _test_people() -> void:
	await _fresh_lane()
	_people(true)
	var people := _lane.find_children("*", "Townsperson", true, false).filter(func(who: Townsperson) -> bool: return who.visible)
	var talk: Dialogue = _lane.get_node("Dialogue")
	var silent: Array[String] = []
	var inside: Array[String] = []
	var words := {}
	for festival in 4:
		_festivals.choose(festival)
		for who: Townsperson in people:
			if _solid_at(who.global_position + Vector3.UP * 1.1):
				inside.append(who.who)
			if who.on_talk.is_valid() and who.on_talk.get_method() != "_talk_neighbour":  # the family has the story to tell
				continue
			who.talk_place.use(_player)
			await _ticks(2)
			if not talk.open:
				silent.append(who.who)
			words[talk._text.text] = true
			await _talk_through()
	_check("T56 all %d people have something to say, at some festivals something special" % people.size(), people.size() >= 32 and silent.is_empty() and words.size() > people.size(), [people.size(), silent, words.size()])
	_check("T57 nobody stands inside a wall", inside.is_empty(), inside)
	var walkers := people.filter(func(who: Townsperson) -> bool: return who._curve != null)
	var before := walkers.map(func(who: Townsperson) -> Vector3: return who.global_position)
	await _ticks(60 * 10)
	var walked := 0
	for i in walkers.size():
		if walkers[i].global_position.distance_to(before[i]) > 1.0:
			walked += 1
	_check("T58 neighbours stroll up and down the streets", walkers.size() == 6 and walked >= 5, [walkers.size(), walked])


func _test_sound() -> void:
	await _fresh_lane()
	var sounds: Soundscape = _lane.get_node("Soundscape")
	_festivals.choose(1)
	var missing: Array[String] = []
	for sound: String in ["step", "step_stone", "crow", "koel", "sparrows", "crickets", "wind", "coins", "paper", "wood", "thud", "clank", "splash", "top_spin",
			"engine", "horn", "temple_bell", "church_bell", "call_to_prayer", "burst", "fountain", "music_evening", "music_night"]:
		if not sounds._files.has(sound):
			missing.append(sound)
	_check("T59 every sound of the town is there", missing.is_empty(), missing)
	sounds.played.clear()
	Input.action_press("move_forward")
	await _ticks(60)
	_release_all()
	var steps := sounds.played.count("step")
	var house: House = _lane.get_node("HomeLane/Houses/House2")
	_place(house.to_global(Vector3(-1.6, House.THINNAI_HEIGHT, 0.45)))
	_look_at(house.to_global(Vector3(-0.8, 0, 0.45)))
	await _ticks(10)
	Input.action_press("move_forward")
	await _ticks(16)
	_release_all()
	_check("T60 a jog of one second is 3 to 5 steps on earth, and a porch sounds like stone", steps >= 3 and steps <= 5 and sounds.played.has("step_stone"), [steps, sounds.played])
	# a whole evening in 80 seconds: every bell once, at its time, and nothing sounds through the call to prayer
	sounds.played.clear()
	var heard := {}
	var mixed: Array[String] = []
	TimeManager.set_hour(17.5)
	for i in 60 * 80:
		TimeManager.set_hour(17.5 + i / 1200.0)
		await get_tree().physics_frame
		for bell: String in ["temple_bell", "church_bell", "call_to_prayer", "burst", "fountain"]:
			if sounds.played.has(bell) and not heard.has(bell):
				heard[bell] = TimeManager.hour
		if sounds._ringing == "call_to_prayer" and (sounds.played[-1].ends_with("_bell")):
			mixed.append(sounds.played[-1])
	_check("T61 temple bell, call to prayer, church bell and fireworks at their time, never through each other", heard.size() == 5 and mixed.is_empty()
		and absf(heard["temple_bell"] - 18.0) < 0.1 and absf(heard["call_to_prayer"] - 18.55) < 0.2 and heard["church_bell"] > heard["call_to_prayer"], [heard, mixed])
	_check("T62 birds by day, crickets and slow music at night", sounds._loops["crickets"].volume_linear > 0.2 and sounds._loops["music_night"].volume_linear > 0.15 and sounds._loops["music_evening"].volume_linear < 0.01, "")
	await _press(KEY_M)
	var off := AudioServer.is_bus_mute(0)
	await _press(KEY_M)
	_check("T63 M switches the sound off and on", off and not AudioServer.is_bus_mute(0), off)


func _test_trees() -> void:
	await _fresh_lane()
	var trees := _lane.find_children("*", "StreetTree", true, false)
	var kinds := {}
	var wrong: Array[String] = []
	var inside := 0
	var bits := 0
	for tree: StreetTree in trees:
		kinds[tree.kind] = true
		var grown := tree.growth
		for i in range(1, grown.at.size()):
			var from := grown.parent[i]
			if from >= i or grown.at[i].distance_to(grown.at[from]) > 0.6 or grown.thick[i] > grown.thick[from] + 0.0001:
				wrong.append("%s bit %d" % [tree.get_path(), i])
		if grown.tips.size() < 150 or tree._leaves.is_empty():
			wrong.append("%s is bare" % tree.get_path())
		bits += grown.at.size()
		inside += Array(grown.at).filter(func(at: Vector3) -> bool: return tree._in_house(at)).size()
	_check("T69 all four kinds of trees grow, every branch joined to a thicker one", kinds.size() == 4 and wrong.is_empty(), [trees.size(), kinds.keys(), wrong.slice(0, 5)])
	_check("T70 the trees grow around the houses, not through them", inside < bits * 0.03, "%d of %d bits" % [inside, bits])


func _key(key: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _press(key: Key) -> void:
	_key(key, true)
	await _ticks(2)
	_key(key, false)
	await _ticks(2)


func _toggled(list: GroceryList) -> bool:
	await _press(KEY_L)
	return list.is_open()


## Presses [E] until the conversation is over.
func _talk_through() -> void:
	var talk: Dialogue = _lane.get_node("Dialogue")
	for i in 60:
		if not talk.open:
			break
		await _press(KEY_E)
	await _ticks(4)


func _walk_to(goal: Vector3, near: float) -> bool:
	return await _walk_along([goal], near)


## Walks like a player: a little to the side when somebody stands in the way.
func _walk_along(points: Array, near: float) -> bool:
	for goal: Vector3 in points:
		var left := 700
		var slow := 0
		while _flat_distance(goal) > near and left > 0:
			Input.action_press("move_forward")
			_look_at(goal)
			slow = slow + 1 if _ground_speed() < 1.0 else 0
			if slow > 20:
				_rig.yaw += 1.1 if left % 240 < 120 else -1.1
			if slow > 60:
				slow = 0
			await get_tree().physics_frame
			left -= 1
		if left == 0:
			_release_all()
			return false
	_release_all()
	await _ticks(20)
	return true


## The town is built once: that takes a second. After that every test starts with the boy back in Home Lane.
func _fresh_lane() -> void:
	_release_all()
	if not _lane:
		_clock.running = false
		_clock.set_hour(_clock.START)
		_lane = (load(TOWN) as PackedScene).instantiate()
		get_tree().root.add_child(_lane)
		await _ticks(2)  # the story puts everybody in place
	_player = _lane.get_node("Player")
	_rig = _player.get_node("CameraRig")
	_camera = _rig.get_node("SpringArm3D/Camera3D")
	_people(false)
	_place(START)
	_rig.yaw = 0.0
	_rig.pitch = deg_to_rad(-8.0)
	await _ticks(30)


## People step aside for the boy only when they see him. The tests of the streets themselves run without them.
func _people(yes: bool) -> void:
	for who: Townsperson in _lane.find_children("*", "Townsperson", true, false):
		who.collision_layer = 4 if yes else 0


func _place(at: Vector3) -> void:
	_player.velocity = Vector3.ZERO
	_player.global_position = at + Vector3.UP * 0.05
	_rig.global_position = _player.global_position + Vector3.UP * CameraRig.HEIGHT


func _look_at(point: Vector3) -> void:
	var way := point - _player.global_position
	_rig.yaw = atan2(-way.x, -way.z)


func _flat_distance(point: Vector3) -> float:
	var way := point - _player.global_position
	return Vector2(way.x, way.z).length()


func _ground_speed() -> float:
	return Vector2(_player.velocity.x, _player.velocity.z).length()


func _solid_at(point: Vector3) -> bool:
	var query := PhysicsPointQueryParameters3D.new()
	query.position = point
	query.collision_mask = WORLD_LAYER
	return not _lane.get_world_3d().direct_space_state.intersect_point(query, 1).is_empty()


func _wall_between(from: Vector3, to: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(from, to, WORLD_LAYER)
	return not _lane.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _release_all() -> void:
	for action: String in ["move_forward", "move_back", "move_left", "move_right", "sprint", "walk", "jump", "interact"]:
		Input.action_release(action)


func _ticks(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _check(what: String, passed: bool, got: Variant) -> void:
	print("PASS  " + what if passed else "FAIL  %s, got %s" % [what, got])
	if not passed:
		_failures += 1


# --- voices, faces and settings

func _test_voices() -> void:
	var mute: Array[String] = []
	var stiff: Array[String] = []
	var seconds := 0.0
	for key: String in Lines.all():
		for line: Array in Lines.of(key):
			for language: String in ["ta", "en"]:
				var file := Lines.path(key.get_slice("/", 0), line, language)
				var spoken: SpokenLine = load(file) if ResourceLoader.exists(file) else null
				if not spoken or spoken.sound.get_length() < 0.4:
					mute.append(language + " " + line[1])
					continue
				seconds += spoken.sound.get_length()
				var widest := 0.0
				for i in int(spoken.sound.get_length() * SpokenLine.FPS):
					var face := spoken.at(i / SpokenLine.FPS)
					widest = maxf(widest, face[1] + face[2] + face[3])  # open, pointed or round
				if widest < 0.15:
					stiff.append(language + " " + line[1])
	_check("T72 every line is spoken in Tamil and in English (%d seconds), and the mouth opens" % seconds, mute.is_empty() and stiff.is_empty() and seconds > 600.0, [mute, stiff])
	await _fresh_lane()
	_people(true)
	var evening: Evening = _lane.get_node("Evening")
	var talk: Dialogue = _lane.get_node("Dialogue")
	var amma := evening.amma
	var found := {}
	for language: String in ["ta", "en"]:
		Settings.choose("language", language)
		amma.talk_place.use(_player)
		await _ticks(4)
		var lips := 0.0
		for i in 60:
			await _ticks(1)
			lips = maxf(lips, amma.model.speech[1] if amma.model.speech.size() else 0.0)
		found[language] = [talk._voice.stream, lips, talk._text.text, talk._tamil.visible]
		await _talk_through()
		QuestManager.start()
	Settings.choose("language", "ta")
	_check("T73 Tamil and English are different recordings, with the same English subtitle; Tamil words only with Tamil",
		found.ta[0] != found.en[0] and found.ta[0] and found.ta[2] == found.en[2] and found.ta[3] and not found.en[3], found)
	_check("T74 her lips move while she speaks and rest afterwards", found.ta[1] > 0.1 and found.en[1] > 0.1 and amma.model.speech.is_empty(), [found.ta[1], found.en[1]])


func _test_settings() -> void:
	await _fresh_lane()
	var menu: SettingsMenu = _lane.get_node("SettingsMenu")
	await _press(KEY_ESCAPE)
	var stopped := menu.visible and get_tree().paused
	Settings.choose("music", 0.5)
	Settings.choose("mouse", 2.0)
	var before := _rig.yaw
	_rig.turn(Vector2(100, 0))
	var turned := angle_difference(_rig.yaw, before)
	var quieter := absf(AudioServer.get_bus_volume_linear(1) - 0.5) < 0.01
	Settings.choose("music", 1.0)
	Settings.choose("mouse", 1.0)
	menu.close()
	_check("T75 Esc stops the game and opens the settings; music and mouse speed change at once", stopped and quieter and is_equal_approx(turned, 0.5) and not get_tree().paused, [stopped, quieter, turned])


func _test_keys_can_change() -> void:
	await _fresh_lane()
	var menu: SettingsMenu = _lane.get_node("SettingsMenu")
	menu.open()
	menu.show_page(1)
	await _ticks(2)
	var buttons := {}
	for each: Button in menu.find_children("*", "Button", true, false):
		if String(each.name) in Settings.KEYS:
			buttons[String(each.name)] = each
	_check("T82 the page Controls shows every key", buttons.size() == Settings.KEYS.size() and (buttons["jump"] as Button).text == "Space" and (buttons["interact"] as Button).text == "E",
		buttons.values().map(func(b: Button) -> String: return b.text))
	(buttons["interact"] as Button).pressed.emit()
	var asks: String = (buttons["interact"] as Button).text
	await _press(KEY_G)
	(buttons["jump"] as Button).pressed.emit()
	await _press(KEY_L)  # L belongs to the list: the two change places
	var now := ["interact", "jump", "show_list"].map(func(action: String) -> int: return Settings.key_of(action))
	(buttons["walk"] as Button).pressed.emit()
	await _press(KEY_ESCAPE)  # Esc only stops waiting
	var stays := menu.visible and Settings.key_of("walk") == KEY_CTRL
	menu.close()
	_key(KEY_G, true)
	var works := Input.is_action_pressed("interact")
	_key(KEY_G, false)
	Settings.first_keys()
	_check("T83 a key can be changed, a key that is taken changes places, and the first keys come back", asks == "press a key" and now == [KEY_G, KEY_L, KEY_SPACE] and stays and works
		and Settings.key_of("interact") == KEY_E and Settings.key_of("jump") == KEY_SPACE, [asks, now, stays, works])


## Every step of the evening is written down, and "Continue" sets everything up again.
func _test_continue() -> void:
	await _fresh_lane()
	SavedGame.forget()
	var menu: StartMenu = _lane.get_node("StartMenu")
	var evening: Evening = _lane.get_node("Evening")
	menu.open()
	await _ticks(3)
	_check("T84 the start menu stops the clock and holds the boy; without a saved game there is nothing to continue", menu.visible and _player.locked and not _clock.running and menu.go_on.disabled, "")
	menu.new_game.pressed.emit()
	await _ticks(130)
	var started: bool = not menu.visible and not _player.locked and _clock.running and QuestManager.step == Step.ARRIVE
	_clock.running = false
	QuestManager.go_to(Step.AMMA)
	evening.keep()
	menu.open()
	await _ticks(3)
	menu.go_on.pressed.emit()
	await _ticks(130)
	_clock.running = false
	var map: TownMap = _lane.get_node("TownMap")
	_check("T117 Continue shows the map", map.is_open() and QuestManager.step == Step.AMMA and not menu.visible, [map.is_open(), QuestManager.step])
	map.close()
	var wrong: Array[String] = []
	var there := (_lane.get_node("HomeLane/Route") as Path3D).curve.sample_baked(12.0)
	for step: Step in [Step.SHOP, Step.PAY, Step.HOME, Step.WAIT, Step.APPA, Step.TERRACE, Step.SKY, Step.SWEET, Step.MEMORY, Step.CRATER, Step.SAFE, Step.TEA, Step.CELL, Step.RADIO, Step.KEY, Step.HIDE, Step.RUN, Step.DONE]:
		QuestManager.bag.assign(["Coriander"] if step == Step.SHOP else QuestManager.ITEMS)
		_player.global_position = there
		_clock.set_hour(19.25 if step < Step.APPA else 20.5)
		Pocket.food = {"gum": 2}
		Pocket.notes.assign(["a clue"])
		QuestManager.go_to(step)
		evening.keep()
		var saved := SavedGame.read()
		QuestManager.start()  # something else in between
		evening.resume(saved)
		await _ticks(8)
		var fine: bool = QuestManager.step == step and QuestManager.bag.size() == (1 if step == Step.SHOP else 3) and (step == Step.SWEET or absf(_clock.hour - (19.25 if step < Step.APPA else 20.5)) < 0.01)
		match step:
			Step.SHOP:
				fine = fine and evening.shelves["Milk packet"].enabled and not evening.shelves["Coriander"].enabled and _flat_distance(there) < 0.5
			Step.WAIT:
				fine = fine and evening.seat.enabled and not evening.appa.visible
			Step.APPA:
				fine = fine and evening.appa.visible and evening.appa.model.carries and evening.bike.visible
			Step.TERRACE:
				fine = fine and evening.door.enabled and _player.model.carries
			Step.SKY:
				fine = fine and evening.terrace.mat_place.enabled and evening.terrace.plates.visible and _player.global_position.y > 2.5
			Step.SWEET:
				fine = fine and evening.star.sweets.enabled and evening.appa.visible and not evening.star.crater.visible and _clock.hour < 4.5
			Step.SAFE, Step.TEA, Step.CELL, Step.RADIO, Step.KEY, Step.HIDE, Step.RUN:
				var trail := evening.trail
				fine = fine and _clock.power == not step in [Step.TEA, Step.RUN] and evening.dare.professor.visible == (step == Step.SAFE) and (not trail.memories.has(step) or trail.memories[step].enabled) and trail.key_place.enabled == (step == Step.KEY)
				if step in [Step.HIDE, Step.RUN]:
					fine = fine and evening.karthi.global_position.distance_to(evening.dare.house.door.global_position) < 5.0
			Step.MEMORY, Step.CRATER, Step.DONE:
				fine = fine and Pocket.awake and evening.star.crater.visible and evening.star.cow.visible and not evening.bike.visible and Pocket.food.get("gum", 0) == 2 and "a clue" in Pocket.notes and _clock.endless == (step == Step.DONE)
		if not fine:
			wrong.append(Step.keys()[step])
	_check("T85 New game starts, and Continue sets up every step of the evening again", started and wrong.is_empty(), [started, wrong])
	SavedGame.forget()
	evening.begin()


## The map shows the right place at every step, and the whole town fits on the page.
func _test_map() -> void:
	await _fresh_lane()
	var evening: Evening = _lane.get_node("Evening")
	var map: TownMap = _lane.get_node("TownMap")
	var trail := evening.trail
	var streets := {"FestivalStreet": [Step.SHOP, Step.PAY], "HomeLane": [Step.AMMA, Step.HOME, Step.KARTHI, Step.WAIT, Step.APPA, Step.TERRACE, Step.SKY, Step.BATH, Step.SWEET, Step.PAATI, Step.MEMORY, Step.TELL, Step.MILKMAN, Step.NEWS, Step.COW],
		"TempleStreet": [Step.PLATE, Step.PROFESSOR, Step.WARN, Step.NINE, Step.TEA, Step.KUPPAN, Step.KEY, Step.CLOTH, Step.HIDE, Step.TRAP],
		"BazaarStreet": [Step.JEWELLER, Step.SAFE, Step.BANK, Step.BARBER, Step.PHOTO, Step.TORCH, Step.COMB, Step.RELEASED, Step.TAPE, Step.RADIO, Step.SONG, Step.WINDOW, Step.BAIT],
		"MainRoad": [Step.ARRIVE, Step.CRATER, Step.POLICE, Step.CELL, Step.RUN]}
	var wrong: Array[String] = []
	var steps := 0
	for step: Step in Step.values().slice(1) + [Step.ARRIVE]:  # last, because Karthi then stays at the bus stop
		var called: String = Step.keys()[step]
		if not QuestManager.GOALS[step]:
			QuestManager.step = step
			if map.goal_place().is_finite() or TownMap.SEARCH.has(step):
				wrong.append(called + " has a circle but no goal")
			continue
		steps += 1
		if step == Step.ARRIVE:
			evening.dare.arrive()
		else:
			evening.resume({"step": step, "bag": QuestManager.ITEMS, "hour": 12.0, "day": 5, "festival": 0, "money": 0, "food": {}, "notes": [], "seen": [], "place": START})
		await _ticks(3)
		if step == Step.TRAP:  # Continue begins this step again at the door
			QuestManager.step = step
		if QuestManager.step != step:
			wrong.append("%s became %s" % [called, Step.keys()[QuestManager.step]])
			continue
		var place := map.goal_place()
		if TownMap.SEARCH.has(step):
			if place.is_finite():
				wrong.append(called + " gives the place away")
			place = trail.memories[step].global_position
			if not step in streets[TownMap.SEARCH[step]]:
				wrong.append(called + " circles the wrong street")
		if not place.is_finite():
			wrong.append(called + " has no circle")
			continue
		var near := ""
		var least := INF
		for street: String in ["HomeLane", "FestivalStreet", "TempleStreet", "BazaarStreet", "MainRoad"]:
			var away := (_lane.get_node(street + "/Route") as Path3D).curve.get_closest_point(place).distance_to(place)
			if away < least:
				least = away
				near = street
		if not step in streets.get(near, []):
			wrong.append("%s lies in %s" % [called, near])
		# where he really has to be: next to who talks, or in the memory
		if Trail.TALKS.has(step):
			var voice: String = {"professor": evening.dare.professor.voice, "karthi": evening.karthi.voice}.get(Trail.TALKS[step][0], Trail.TALKS[step][0])
			var talks := _lane.find_children("*", "Townsperson", true, false).filter(func(who: Townsperson) -> bool: return who.voice == voice and who.visible)
			if not talks.any(func(who: Townsperson) -> bool: return who.global_position.distance_to(place) < 5.0):
				wrong.append(called + " is not where the talk is")
		elif trail.memories.has(step) and trail.memories[step].global_position.distance_to(place) > 5.0:
			wrong.append(called + " is not where the memory is")
	_check("T114 the map circles the right place at all %d steps, and only the street when he has to search" % steps, steps >= 40 and wrong.is_empty(), wrong)
	evening.begin()
	await _ticks(5)
	_player.locked = false
	var outside: Array[String] = []
	var page := Rect2(Vector2(12, 40), TownMap.SIZE - Vector2(24, 48))
	for street: String in ["HomeLane", "FestivalStreet", "TempleStreet", "BazaarStreet", "MainRoad"]:
		var curve := (_lane.get_node(street + "/Route") as Path3D).curve
		for i in 11:
			if not page.has_point(map.on_page(curve.sample_baked(curve.get_baked_length() * i / 10.0))):
				outside.append("%s %d" % [street, i])
	await _press(KEY_TAB)
	var shown := map.is_open()
	var from := map.here()
	Input.action_press("move_forward")
	await _ticks(40)
	_release_all()
	var walks := map.is_open() and map.here().distance_to(from) > 1.0
	await _press(KEY_TAB)
	var gone := not map.is_open()
	QuestManager.go_to(Step.SHOP)
	await _press(KEY_TAB)
	await _press(KEY_L)
	await _ticks(2)
	var other := evening.list.is_open() and not map.is_open()
	await _press(KEY_TAB)
	var back := map.is_open() and not evening.list.is_open()
	_player.locked = true
	await _ticks(3)
	var closes := not map.is_open()
	await _press(KEY_TAB)
	closes = closes and not map.is_open()
	_player.locked = false
	evening.dare.house.inside = true
	var door := map.here().distance_to(evening.dare.house.outside()) < 0.1
	evening.dare.house.inside = false
	_check("T115 Tab shows and hides the map, he can walk with it, it changes places with the notebook, and it closes in a talk", outside.is_empty() and shown and walks and gone and other and back and closes and door,
		[outside, shown, walks, gone, other, back, closes, door])
	evening.begin()


# --- the first two parts of the story

## The people have their own day: shops open and close, nobody comes or goes while you look.
func _test_days() -> void:
	await _fresh_lane()
	var valli: Townsperson = _lane.get_node("Neighbours/ValliAkka")
	var tailor: Townsperson = _lane.get_node("Neighbours/Nathan")
	_place(START)
	_clock.set_day(5, 5.0)
	await _ticks(80)
	var early := [valli.visible, tailor.visible]
	_clock.set_hour(8.0)
	await _ticks(80)
	var morning := [valli.visible, tailor.visible]
	_place(tailor.global_position + tailor.global_basis.z * 5.0)
	_look_at(tailor.global_position)
	await _ticks(30)
	_clock.set_hour(10.0)
	await _ticks(80)
	var watched := tailor.visible
	_rig.yaw += PI
	await _ticks(80)
	_check("T87 people have their own day, and nobody appears while you look", early == [false, false] and morning == [true, false] and not watched and tailor.visible and tailor.model.act == PersonModel.Act.WORK, [early, morning, watched, tailor.visible])
	var names: Array[String] = []
	for day: int in [3, 5, 6, 35, 36, 55]:
		_clock.set_day(day, 12.0)
		names.append("%s %s" % [_clock.date(), _festivals.title()])
	_check("T88 the festivals are on their dates of 2002", names == ["Sunday, 3 November Deepavali", "Tuesday, 5 November An ordinary day", "Wednesday, 6 November Ramadan", "Thursday, 5 December Ramadan", "Friday, 6 December An ordinary day", "Wednesday, 25 December Christmas"], names)
	_clock.set_day(3, _clock.START)


func _test_dare() -> void:
	await _fresh_lane()
	var evening: Evening = _lane.get_node("Evening")
	var dare: Dare = _lane.get_node("Dare")
	var house := dare.house
	dare.arrive()
	await _ticks(20)
	var starts := QuestManager.step == Step.ARRIVE and _flat_distance(evening.karthi.global_position) < 3.5
	evening.karthi.talk_place.use(_player)
	await _talk_through()
	var map: TownMap = _lane.get_node("TownMap")
	var hud: Hud = _lane.get_node("Hud")
	_check("T116 the map opens by itself when Karthi sends him home, and the key stays on the screen", map.is_open() and map.goal_place().distance_to(evening.amma.global_position) < 3.0 and hud._where.visible and "Tab" in hud._where.text, [map.is_open(), hud._where.text])
	map.close()
	var home := _lane.get_node("HomeLane/Route") as Path3D
	_place(home.curve.sample_baked(12.0))
	await _ticks(10)
	_check("T89 the game begins at the bus stop with Karthi, who later stands in the lane again", starts and QuestManager.step == Step.AMMA and evening.karthi.global_position.distance_to(home.curve.sample_baked(15.2)) < 2.5, [starts, QuestManager.step, evening.karthi.global_position])
	_place(house.outside())
	house.door.use(_player)
	await _ticks(90)
	var locked := _player.global_position.y > -1.0
	QuestManager.go_to(Step.KARTHI)
	evening.karthi.talk_place.use(_player)
	await _talk_through()
	var dared := QuestManager.step == Step.PLATE
	house.door.use(_player)
	await _ticks(130)
	_check("T90 the haunted house opens only after Karthi's dare", locked and dared and house.inside and _player.global_position.y < -50.0 and not house.is_lit, [locked, dared, _player.global_position])
	var out := 0
	for turn in 8:
		_place(house.arrival() - house.global_basis.z * 2.5)
		_rig.yaw = turn * TAU / 8
		Input.action_press("sprint")
		Input.action_press("move_forward")
		await _ticks(110)
		_release_all()
		var here := house.hall.to_local(_player.global_position)
		if absf(here.x) > 4.6 or here.z > 0.1 or here.z < -8.1 or here.y < -0.2:
			out += 1
	var order: Array[bool] = []
	for place: Interactable in [house.lamp_place, house.mirror_place, house.board_place]:
		order.append(place.enabled)
		_place(place.global_position * Vector3(1, 0, 1) + Vector3.UP * house.hall.global_position.y - house.global_basis.x * 0.0)
		place.use(_player)
		await _ticks(190)
	var page: Page = _lane.get_node("Page")
	var reads := page.visible
	await _press(KEY_E)
	await _ticks(60 * 8)
	_check("T91 inside he lights the lamp, wipes the mirror and finds the plate, in this order, and cannot get lost", out == 0 and order == [true, true, true] and reads and not page.visible and QuestManager.step == Step.PROFESSOR and not _player.locked and Pocket.notes.size() == 2,
		[out, order, reads, QuestManager.step, _player.locked, Pocket.notes.size()])
	house.way_out.use(_player)
	await _ticks(130)
	var back := _player.global_position.y > -0.5 and not house.inside
	dare.professor.talk_place.use(_player)
	await _talk_through()
	_check("T92 the professor reads the plate, and then Appa may come home", back and QuestManager.step == Step.WAIT and evening.seat.enabled, [back, QuestManager.step, evening.seat.enabled])


func _test_star() -> void:
	await _fresh_lane()
	var evening: Evening = _lane.get_node("Evening")
	var star := evening.star
	Pocket.give("gum")
	await _press(KEY_C)
	var nothing := Pocket.now == ""
	Pocket.reset()
	star.wake()
	await _ticks(100)
	star.paati.talk_place.use(_player)
	await _talk_through()
	for i in 60 * 8:
		await get_tree().physics_frame
		if (_lane.get_node("Dialogue") as Dialogue).open:
			break
	await _talk_through()
	var bathed: bool = QuestManager.step == Step.SWEET and star.sweets.enabled and _clock.hour < 4.5
	evening.door.use(_player)
	await _ticks(130)
	star.sweets.use(_player)
	var flew := false
	for i in 60 * 60:
		await get_tree().physics_frame
		flew = flew or star._comet.visible
		if QuestManager.step == Step.PAATI and not _player.locked:
			break
	_check("T93 oil bath, a stolen sweet, and at 4:30 the star falls; then it is morning", nothing and bathed and flew and star.crater.visible and Pocket.awake and _clock.hour > 6.7 and _player.global_position.y < 0.5
		and get_viewport().get_camera_3d() == _camera, [nothing, bathed, flew, QuestManager.step, _clock.clock()])
	star.paati.talk_place.use(_player)
	await _talk_through()
	var given: int = Pocket.food.get("adhirasam", 0)
	_place(evening.at_home(0.6, 0, 2.8))
	await _ticks(30)
	var hint := Pocket.near == star.paati_past
	await _press(KEY_C)
	await _ticks(60 * 17)
	var half := star.paati_past.at
	await _ticks(60 * 3)
	var waits := is_equal_approx(star.paati_past.at, half) and star.paati_past.amount == 0.0
	await _press(KEY_C)
	await _ticks(60 * 8)
	_check("T94 while he chews he sees Paati as a girl; the past stops with the last bite and goes on with the next", given == 3 and hint and half > 14.0 and half < 17.5 and waits and QuestManager.step == Step.TELL, [given, hint, half, waits, QuestManager.step])
	star.paati.talk_place.use(_player)
	await _talk_through()
	star.milkman.talk_place.use(_player)
	await _talk_through()
	var told := QuestManager.step == Step.CRATER
	_place(star.look_place.global_position * Vector3(1, 0, 1))
	Pocket.stop()
	Pocket.give("kamarkat", 2)
	Pocket.chosen = "kamarkat"
	await _press(KEY_C)
	for i in 60 * 50:
		await get_tree().physics_frame
		if QuestManager.step == Step.NEWS and not _player.locked:
			break
	await _ticks(20)
	_check("T95 the milkman tells of the crater, and there he sees the stranger with the comb", told and QuestManager.step == Step.NEWS and _clock.day == 5 and not _player.locked and "crater/memory" in Pocket.seen, [told, QuestManager.step, Pocket.seen])
	_clock.set_day(4, _clock.END)
	_clock.endless = true
	await _press(KEY_T)
	_clock.endless = false
	_check("T96 after the story the days go on", _clock.date() == "Tuesday, 5 November" and _clock.clock() == "6:30 AM", [_clock.date(), _clock.clock()])
	# food and money
	Pocket.reset()
	Pocket.awake = true
	Pocket.money = 6
	var bought := [Pocket.buy("mysore_pak"), Pocket.buy("mysore_pak"), Pocket.money]
	Pocket.give("kamarkat", 7)
	for i in 6:
		Pocket.left = 0.0
		Pocket.now = ""
		Pocket.chosen = "kamarkat"
		Pocket.chew()
	Pocket.stop()
	Pocket.chew()
	_check("T97 no money, no sweets; and too many sweets make his stomach ache", bought == [true, false, 1] and Pocket.ache > 0.0 and Pocket.now == "", [bought, Pocket.ache, Pocket.now])
	var side: SideStories = _lane.get_node("SideStories")
	var broken: Array[String] = []
	for past: Memory in side.memories + ([star.paati_past, star.crater_past] as Array[Memory]):
		if past.times.size() != Lines.of(past.key).size() or past.times[-1] > past.seconds - 3.0 or _solid_at(past.global_position + Vector3.UP):
			broken.append(past.key)
	_check("T98 every memory has its words at the right time", broken.is_empty() and side.memories.size() == 4, broken)
	Pocket.reset()
	evening.begin()


## Chews until the memory of this step has been seen and the next step begins.
func _remember(from: Step) -> void:
	Pocket.stop()
	Pocket.full = 0.0
	Pocket.food = {"kamarkat": 3}
	Pocket.chosen = "kamarkat"
	var trail: Trail = _lane.get_node("Trail")
	_place((trail.memories[from] as Memory).global_position + (trail.memories[from] as Memory).global_basis.z * 1.5)
	await _ticks(20)
	await _press(KEY_C)
	for i in 60 * 60:
		await get_tree().physics_frame
		if QuestManager.step != from:
			break


## Until the dark screen between two days is over.
func _until_free() -> void:
	for i in 60 * 20:
		await get_tree().physics_frame
		if not _player.locked:
			return


func _say_to(who: Townsperson) -> void:
	_place(who.global_position + who.global_basis.z * 1.6)
	await _ticks(4)
	who.talk_place.use(_player)
	await _talk_through()
	await _ticks(50)
	await _until_free()


func _test_trail() -> void:
	await _fresh_lane()
	var evening: Evening = _lane.get_node("Evening")
	var trail: Trail = _lane.get_node("Trail")
	var people := _lane.get_node("Neighbours")
	Pocket.awake = true
	QuestManager.go_to(Step.CRATER)
	evening.star.resume(Step.CRATER)
	trail.start()
	await _ticks(100)
	await _until_free()
	var way: Array[Step] = [QuestManager.step]
	await _say_to(evening.karthi)
	way.append(QuestManager.step)
	await _say_to(trail.durai)
	way.append(QuestManager.step)
	await _remember(Step.SAFE)
	way.append(QuestManager.step)
	await _remember(Step.BANK)
	way.append(QuestManager.step)
	for who: Townsperson in [evening.star.milkman, trail.murugesan, people.get_node("Sundar"), evening.dare.professor]:
		_clock.set_hour(11.0)
		await _say_to(who)
		way.append(QuestManager.step)
	_check("T99 part three: the news, the watchman, two memories, the cow, the barber, the photograph and the professor", way == ([Step.NEWS, Step.JEWELLER, Step.SAFE, Step.BANK, Step.COW, Step.BARBER, Step.PHOTO, Step.WARN, Step.NINE] as Array[Step]) and _clock.day == 6 and trail.window.shows == "Professor Raghavan", [way, _clock.day, trail.window.shows])
	var nights: Array[String] = []
	for night: Array in [[Step.NINE, Step.TEA, Step.POLICE, trail._tea, evening.dare.professor], [Step.TORCH, Step.COMB, Step.RELEASED, trail._torch, trail.durai], [Step.RADIO, Step.SONG, Step.THINK, trail._radio, people.get_node("Selvam")]]:
		var before: bool = QuestManager.step == night[0] and _clock.power
		_place((night[3] as Node3D).global_position + (night[3] as Node3D).global_basis.z * 2.5)
		await _ticks(8)
		var dark: bool = QuestManager.step == night[1] and not _clock.power and _clock.clock() == "9:00 PM" and (night[3] as Node3D).visible and not (night[4] as Townsperson).visible and trail._light.visible and _clock.lamps() == 0.0
		trail.looks[night[1]].use(_player)
		await _remember(night[1])
		if not (before and dark and QuestManager.step == night[2]):
			nights.append("%s: before %s, dark %s, step %d" % [Step.keys()[night[0]], before, dark, QuestManager.step])
		await _ticks(60)
		if night[2] != Step.THINK:
			await _until_free()
		if night[2] == Step.POLICE:
			await _say_to(trail.inspector)
			var in_cell: bool = trail.murugesan.global_position.distance_to(trail.main_road.police.global_position) < 4.0
			await _say_to(trail.murugesan)
			if not in_cell or QuestManager.step != Step.TORCH or trail.window.shows != "Durai":
				nights.append("cell %s, step %d, window %s" % [in_cell, QuestManager.step, trail.window.shows])
		elif night[2] == Step.RELEASED:
			await _say_to(trail.murugesan)
			await _say_to(people.get_node("Selvam"))
			if QuestManager.step != Step.RADIO or trail.window.shows != "Selvam":
				nights.append("radio: step %d, window %s" % [QuestManager.step, trail.window.shows])
	_check("T100 three evenings at nine: the power is cut, somebody is gone, and the past shows the habit", nights.is_empty(), nights)
	await _ticks(60)
	var asks := trail.deduction.visible
	await _press(KEY_E)  # the first answer is wrong
	var wrong := trail.deduction.at == 0 and trail.deduction.visible
	for question in Deduction.QUESTIONS:
		for i in question[2] as int:
			await _press(KEY_S)
		await _press(KEY_E)
	for i in 60 * 30:
		await get_tree().physics_frame
		if QuestManager.step == Step.WINDOW and not _player.locked:
			break
	_check("T101 the notebook asks four questions, a wrong answer does not count, and then he knows who it is", asks and wrong and not trail.deduction.visible and QuestManager.step == Step.WINDOW and trail.window.shows == "Arjun" and _clock.day == 11, [asks, wrong, QuestManager.step, trail.window.shows, _clock.day])
	trail.window_place.use(_player)
	await _ticks(60 * 8)
	var to_kuppan := QuestManager.step == Step.KUPPAN
	await _say_to(people.get_node("KuppanThatha"))
	Pocket.food.clear()
	trail.key_place.use(_player)
	await _ticks(10)
	var needs_a_sweet := QuestManager.step == Step.KEY
	Pocket.give("gum")
	var flat := trail.key_place.global_position * Vector3(1, 0, 1)
	_place(flat + Vector3(0, 0, 2.6))
	_rig.yaw = 0.0
	Input.action_press("move_forward")
	await _ticks(60)
	_release_all()
	await _ticks(20)
	var reaches := (_player.get_node("Interactor") as Interactor).target == trail.key_place
	trail.key_place.use(_player)
	await _ticks(60 * 5)
	var has_key := QuestManager.step == Step.CLOTH and Pocket.food.is_empty()
	trail.cloth_place.use(_player)
	await _ticks(80)
	var has_cloth := QuestManager.step == Step.BAIT and not trail.cloth.visible
	await _say_to(people.get_node("Sundar"))
	_check("T102 his own portrait, the key from the red fish, the cloth, and the bait", to_kuppan and needs_a_sweet and reaches and has_key and has_cloth and QuestManager.step == Step.HIDE and _clock.hour > 20.0, [to_kuppan, needs_a_sweet, reaches, has_key, has_cloth, QuestManager.step, _clock.clock()])
	var late: Array[String] = []
	for past: Memory in trail.memories.values():
		var lines := Lines.of(past.key)
		if past.times.size() != lines.size():
			late.append(past.key + ": lines and times")
		for i in lines.size():
			for language: String in ["en", "ta"]:
				var sound := (load(Lines.path(past.key.get_slice("/", 0), lines[i], language)) as SpokenLine).sound
				var until: float = past.times[i + 1] if i + 1 < past.times.size() else past.seconds
				if past.times[i] + sound.get_length() > until + 0.05:
					late.append("%s %d %s: %.1f s too long" % [past.key, i, language, past.times[i] + sound.get_length() - until])
	_check("T103 in every memory of the story each line ends before the next one", late.is_empty(), late)


func _test_trap() -> void:
	await _fresh_lane()
	var evening: Evening = _lane.get_node("Evening")
	var trap: Trap = _lane.get_node("Trap")
	var house := evening.dare.house
	Pocket.awake = true
	QuestManager.go_to(Step.HIDE)
	evening.star.resume(Step.HIDE)
	trap.resume(Step.HIDE)
	_clock.set_day(11, 20.4)
	await _ticks(5)
	_place(house.outside())
	house.door.use(_player)
	await _ticks(160)
	var inside: bool = QuestManager.step == Step.TRAP and house.is_lit and not _clock.power and trap.hide_place.enabled and not house.way_out.enabled
	# running to the mirror: he hears it
	trap.hide_place.use(_player)
	await _sneaking(trap)
	var watching := trap.phase == Trap.Phase.SNEAK and trap.sundar.visible
	_rig.yaw = house.global_rotation.y
	Input.action_press("move_forward")
	Input.action_press("sprint")
	await _ticks(75)
	_release_all()
	var caught := trap.phase == Trap.Phase.WATCH
	await _ticks(60)
	await _sneaking(trap)
	_check("T104 the trap: in the hall he hides, Sundar comes to the mirror, and whoever runs is caught and begins again", inside and watching and caught and trap.phase == Trap.Phase.SNEAK and trap.alarm == 0.0, [inside, watching, caught, trap.phase, trap.alarm])
	# softly along the wall
	Input.action_press("walk")
	for goal: Vector3 in [Vector3(4.05, 0, -4.0), Vector3(4.05, 0, -6.9), Vector3(1.95, 0, -7.35)]:
		await _go_inside(house, goal, 60 * 9)
	Input.action_release("walk")
	var unheard := trap.phase == Trap.Phase.SNEAK and (_player.get_node("Interactor") as Interactor).target == trap.cover_place
	trap.cover_place.use(_player)
	for i in 60 * 3:
		await get_tree().physics_frame
		if trap.phase == Trap.Phase.BLIND:
			break
	var blind := trap.phase == Trap.Phase.BLIND and trap._cloth.visible
	Input.action_press("sprint")
	for goal: Vector3 in [Vector3(1.9, 0, -5.0), Vector3(0.2, 0, -0.8)]:
		await _go_inside(house, goal, 60 * 3)
	_release_all()
	var at_door := (_player.get_node("Interactor") as Interactor).target == house.way_out
	house.way_out.use(_player)
	await _ticks(150)
	_check("T105 softly along the wall to the mirror, the cloth over it, past the blind man, and the door is locked", unheard and blind and at_door and QuestManager.step == Step.RUN and _player.global_position.y > -1.0 and not house.inside, [unheard, blind, at_door, QuestManager.step, _player.global_position, trap.phase])
	house.door.use(_player)
	await _ticks(20)
	var stays := _player.global_position.y > -1.0
	var trail: Trail = _lane.get_node("Trail")
	_place(trail.inspector.global_position + trail.inspector.global_basis.z * 2.2)
	await _ticks(5)
	var light: bool = _clock.power
	trail.inspector.talk_place.use(_player)
	await _talk_through()
	var hidden := false
	for i in 60 * 70:
		await get_tree().physics_frame
		hidden = hidden or trap._cast.size() == 8
		if QuestManager.step == Step.DONE and not _player.locked:
			break
	_check("T106 the police, the morning at the door, the end, and Christmas", stays and light and hidden and trap._cast.is_empty() and QuestManager.step == Step.DONE and not _player.locked and _clock.date() == "Tuesday, 24 December" and _clock.endless and get_viewport().get_camera_3d() == _camera and trail._light.visible == false, [stays, light, hidden, QuestManager.step, _clock.date()])
	var gone := [evening.dare.professor.visible, trail.durai.visible, (_lane.get_node("Neighbours/Sundar") as Node3D).visible]
	_check("T107 the dead do not come back, and people speak of the end", gone == [false, false, false] and Lines.today("murugesan") == "murugesan/proud", gone)
	Pocket.reset()
	evening.begin()


func _sneaking(trap: Trap) -> void:
	for i in 60 * 30:
		await get_tree().physics_frame
		if trap.phase == Trap.Phase.SNEAK:
			return


## Walks to a place in the hall with the keys, as somebody who steers with the mouse.
func _go_inside(house: HauntedHouse, goal: Vector3, ticks: int) -> void:
	Input.action_press("move_forward")
	for i in ticks:
		var way := house.hall.to_global(goal) - _player.global_position
		if (way * Vector3(1, 0, 1)).length() < 0.25:
			break
		_rig.yaw = atan2(-way.x, -way.z)
		await get_tree().physics_frame
	Input.action_release("move_forward")
