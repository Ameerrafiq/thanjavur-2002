extends Node
## Plays the town without a window, by pressing the real input actions, and checks each requirement.
## Run with: python3 run.py test

const TOWN := "res://scenes/world/town.tscn"
const WORLD_LAYER := 1

var _failures := 0
var _lane: Node3D
var _player: Player
var _rig: CameraRig
var _camera: Camera3D
var _start: Transform3D
var _clock: Node
var _festivals: Node



func _ready() -> void:
	_clock = get_tree().root.get_node("TimeManager")
	_festivals = get_tree().root.get_node("Festivals")
	_run.call_deferred()


## Two halves that do not need each other. run.py starts them at the same time.
var _halves: Array[Array] = [
	[_test_speeds, _test_movement_follows_camera, _test_jump, _test_thinnai, _test_walk_whole_lane, _test_cannot_leave, _test_camera_stays_out_of_walls, _test_camera_limits, _test_lane_is_varied, _test_light, _test_objects_block],
	[_test_doors_are_free, _test_cannot_leave_festival_street, _test_walk_festival_street, _test_time, _test_look, _test_festivals, _test_physics, _test_pool, _test_feet, _test_keys]]


func _run() -> void:
	var half := OS.get_cmdline_user_args()
	for test: Callable in _halves[int(half[0])] if half else _halves[0] + _halves[1]:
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
	_check("T21 cannot walk through the %d objects in the street" % bodies.size(), bodies.size() == 15 and passed.is_empty(), [bodies.size(), passed])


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
		day[0] > 2.0 and day[1] and day[2] == 0 and night[0] < 0.6 and night[1] and night[2] == lamps.size() and lamps.size() == 9, [day, night])
	# nothing may jump: compare the light at every minute with the minute before
	var biggest := 0.0
	var before := -1.0
	for minute in 241:
		_clock.set_hour(_clock.START + minute / 60.0)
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
	for file: String in ["surface", "plaster", "road", "leaves", "cloth", "water", "pool_floor"]:
		code += (load("res://assets/materials/%s.gdshader" % file) as Shader).code
	var missing: Array[String] = []
	for part: String in ["layered_noise", "NORMAL_MAP", "ROUGHNESS", "BACKLIGHT", "RIM", "mirror", "net("]:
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
		_place(_start.origin)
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


func _test_cannot_leave_festival_street() -> void:
	await _fresh_lane()
	var street: FestivalStreet = _lane.get_node("FestivalStreet")
	var starts: Array[Vector3] = [Vector3(-18, 0, 39), Vector3(-18, 0, 52), Vector3(-6, 0, 52), Vector3(-4, 0, 38), Vector3(4, 0, 74), Vector3(16, 0, 74), Vector3(4, 0, 78.5), Vector3(16, 0, 78.5)]
	for along in range(4, 70, 8):
		starts.append(street.spot(along, 0).origin)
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
			var at := _player.global_position
			var offset := street.route.curve.get_closest_offset(at)
			var aside := absf((street.spot(offset, 0).affine_inverse() * at).x)
			var in_street := aside < 4.8 and offset > 0.1
			var in_home := at.z < 4.0 and absf(at.x) < 4.0
			var in_yard := at.x > -21.5 and at.x < 2.6 and at.z > 33.0 and at.z < 54.0
			var in_churchyard := at.x > 2.0 and at.x < 17.8 and at.z > 69.0 and at.z < 81.0
			if at.y < -0.1 or at.y > 2.0 or not (in_street or in_home or in_yard or in_churchyard):
				escaped.append(at)
	_check("T30 cannot leave the new street and its yards (%d tries)" % (starts.size() * 8), escaped.is_empty(), escaped)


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
		_place(_start.origin)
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


func _test_cannot_leave() -> void:
	# Sprint and jump at the edge from everywhere, in every direction.
	await _fresh_lane()
	var curve := (_lane.get_node("HomeLane/Route") as Path3D).curve
	var escaped: Array[Vector3] = []
	for i in range(0, curve.point_count, 2):
		for turn in 8:
			_place(curve.get_point_position(i))
			_rig.yaw = turn * TAU / 8
			Input.action_press("move_forward")
			Input.action_press("sprint")
			for tick in 150:
				if tick % 20 == 0:
					Input.action_press("jump")
				elif tick % 20 == 5:
					Input.action_release("jump")
				await get_tree().physics_frame
			_release_all()
			var at := _player.global_position
			var near := curve.sample_baked_with_rotation(curve.get_closest_offset(at))
			var off := near.affine_inverse() * at  # x is sideways, z is along the lane
			var in_next_street := at.z > 1.5 and absf(at.x) < 4.8
			if at.y < -0.1 or not in_next_street and (absf(off.x) > 3.7 or absf(off.z) > 3.2):
				escaped.append(at)
	_check("T7 cannot leave the lane", escaped.is_empty(), escaped)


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
		KEY_SHIFT: "sprint", KEY_CTRL: "walk", KEY_SPACE: "jump", KEY_T: "fast_time", KEY_F: "next_festival"}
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


## The town is built once: that takes a second. After that every test starts with the boy back in Home Lane.
func _fresh_lane() -> void:
	_release_all()
	if not _lane:
		_clock.running = false
		_clock.set_hour(_clock.START)
		_lane = (load(TOWN) as PackedScene).instantiate()
		get_tree().root.add_child(_lane)
		_start = (_lane.get_node("Player") as Player).global_transform
	_player = _lane.get_node("Player")
	_rig = _player.get_node("CameraRig")
	_camera = _rig.get_node("SpringArm3D/Camera3D")
	_place(_start.origin)
	_rig.yaw = 0.0
	_rig.pitch = deg_to_rad(-8.0)
	await _ticks(30)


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
	for action: String in ["move_forward", "move_back", "move_left", "move_right", "sprint", "walk", "jump"]:
		Input.action_release(action)


func _ticks(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _check(what: String, passed: bool, got: Variant) -> void:
	print("PASS  " + what if passed else "FAIL  %s, got %s" % [what, got])
	if not passed:
		_failures += 1
