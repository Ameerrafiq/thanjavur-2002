extends SceneTree
## Plays Home Lane without a window, by pressing the real input actions, and checks each requirement.
## Run with: python3 run.py test

const LANE := "res://scenes/world/home_lane.tscn"
const WORLD_LAYER := 1

var _failures := 0
var _lane: Node3D
var _player: Player
var _rig: CameraRig
var _camera: Camera3D


func _initialize() -> void:
	_run()


func _run() -> void:
	await _test_speeds()
	await _test_movement_follows_camera()
	await _test_jump()
	await _test_thinnai()
	await _test_walk_whole_lane()
	await _test_cannot_leave()
	await _test_camera_stays_out_of_walls()
	await _test_camera_limits()
	await _test_lane_is_varied()
	await _test_light()
	await _test_keys()
	await _test_feet()
	await _test_objects_block()
	await _test_doors_are_free()
	print("%d failures" % _failures)
	quit(1 if _failures else 0)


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
		await physics_frame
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
		var house: House = _lane.get_node("Houses/" + house_name)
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
			await process_frame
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
	var details: Node3D = _lane.get_node("StreetDetails")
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
		var house: House = _lane.get_node("Houses/House%d" % number)
		_place(house.to_global(Vector3(0, 0.05, 3.2)))
		_look_at(house.global_position)
		Input.action_press("move_forward")
		await _ticks(90)
		_release_all()
		if house.to_local(_player.global_position).z > 0.6:
			blocked.append(house.name)
	_check("T23 can walk up to the door of all 20 houses", blocked.is_empty(), blocked)


func _test_walk_whole_lane() -> void:
	await _fresh_lane()
	var curve := (_lane.get_node("Route") as Path3D).curve
	Input.action_press("move_forward")
	var stuck_at := -1
	for i in curve.point_count:
		var goal := curve.get_point_position(i)
		var left := 600
		while _flat_distance(goal) > 0.4 and left > 0:
			_look_at(goal)
			await physics_frame
			left -= 1
		if left == 0:
			stuck_at = i
			break
	_release_all()
	_check("T6 walks Home Lane from end to end (%.0f m)" % curve.get_baked_length(), stuck_at == -1, stuck_at)


func _test_cannot_leave() -> void:
	# Sprint and jump at the edge from everywhere, in every direction.
	await _fresh_lane()
	var curve := (_lane.get_node("Route") as Path3D).curve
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
				await physics_frame
			_release_all()
			var at := _player.global_position
			var near := curve.sample_baked_with_rotation(curve.get_closest_offset(at))
			var off := near.affine_inverse() * at  # x is sideways, z is along the lane
			if at.y < -0.1 or absf(off.x) > 3.7 or absf(off.z) > 3.2:
				escaped.append(at)
	_check("T7 cannot leave the lane", escaped.is_empty(), escaped)


func _test_camera_stays_out_of_walls() -> void:
	await _fresh_lane()
	var curve := (_lane.get_node("Route") as Path3D).curve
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
	for house: TownHouse in _lane.get_node("Houses").get_children():
		tints[house.tint] = true
		widths[house.width] = true
		heights[house.height()] = true
		if previous and (previous.tint == house.tint
				or [previous.parapet, previous.pillars] == [house.parapet, house.pillars]):
			same_neighbours += 1
		previous = house
	var curve := (_lane.get_node("Route") as Path3D).curve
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
		KEY_SHIFT: "sprint", KEY_CTRL: "walk", KEY_SPACE: "jump"}
	for key: Key in keys:
		for pressed: bool in [true, false]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			event.pressed = pressed
			Input.parse_input_event(event)
			Input.flush_buffered_events()
			if Input.is_action_pressed(keys[key]) != pressed:
				wrong.append(keys[key])
	_check("T13 the real keys do what the README says", wrong.is_empty(), wrong)


func _fresh_lane() -> void:
	_release_all()
	if _lane:
		_lane.queue_free()
		await process_frame
	_lane = (load(LANE) as PackedScene).instantiate()
	root.add_child(_lane)
	_player = _lane.get_node("Player")
	_rig = _player.get_node("CameraRig")
	_camera = _rig.get_node("SpringArm3D/Camera3D")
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
		await physics_frame


func _check(what: String, passed: bool, got: Variant) -> void:
	print("PASS  " + what if passed else "FAIL  %s, got %s" % [what, got])
	if not passed:
		_failures += 1
