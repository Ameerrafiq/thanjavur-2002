extends Node
## Sprints through both streets by itself in a real window, saves pictures in build/, prints the frame rate, and closes.
## Run with: python3 run.py shot

const TOWN := "res://scenes/world/town.tscn"
## Name of the picture, hour, festival, then from which place on which street.
const PICTURES: Array[Array] = [
	["home-lane-1", 17.5, 1, "HomeLane", 2], ["home-lane-2", 18.25, 1, "HomeLane", 8], ["home-lane-3", 19.6, 1, "HomeLane", 13],
	["street-ramadan", 18.6, 2, "FestivalStreet", 2], ["street-church", 19.4, 3, "FestivalStreet", 6], ["temple-street", 17.6, 1, "TempleStreet", 1], ["bazaar", 18.9, 1, "BazaarStreet", 1], ["main-road", 17.8, 1, "MainRoad", 2]]


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	# Somebody may be typing in another program: those keys are not for the game.
	get_tree().root.unfocusable = true
	get_tree().root.set_disable_input(true)
	await get_tree().process_frame
	# The menu bar and Dock make the window smaller, so draw as many 3D pixels as a 1920 x 1080 window has.
	get_tree().root.scaling_3d_scale *= sqrt(1920.0 * 1080.0 / (get_tree().root.size.x * get_tree().root.size.y))
	var clock := get_tree().root.get_node("TimeManager")
	clock.running = false
	var town: Node3D = (load(TOWN) as PackedScene).instantiate()
	get_tree().root.add_child(town)
	for festival in [1, 2, 3]:  # build all decorations now, so that no walk waits for them
		get_tree().root.get_node("Festivals").choose(festival)
		await get_tree().process_frame
	var player: Player = town.get_node("Player")
	for walk: Array in [["HomeLane", 17.5, 1], ["HomeLane", 20.5, 1], ["FestivalStreet", 17.5, 2], ["FestivalStreet", 20.5, 3], ["TempleStreet", 17.5, 1], ["TempleStreet", 20.5, 1], ["BazaarStreet", 17.5, 1], ["BazaarStreet", 20.5, 1], ["MainRoad", 17.5, 1], ["MainRoad", 20.5, 1]]:
		clock.set_hour(walk[1])
		get_tree().root.get_node("Festivals").choose(walk[2])
		await _measure(player, (town.get_node(walk[0] + "/Route") as Path3D).curve, "%s at %s, %s" % [walk[0], clock.clock(), get_tree().root.get_node("Festivals").title()])
	print("Video memory %.0f MB" % (Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0))
	for picture in PICTURES:
		clock.set_hour(picture[1])
		get_tree().root.get_node("Festivals").choose(picture[2])
		var curve := (town.get_node(picture[3] + "/Route") as Path3D).curve
		await _walk(player, curve, picture[4], picture[4] + 1, 2.5)
		await RenderingServer.frame_post_draw
		get_tree().root.get_texture().get_image().save_png("res://build/%s.png" % picture[0])
	get_tree().quit()


func _measure(player: Player, curve: Curve3D, name: String) -> void:
	Engine.time_scale = 2.0  # half as long, and harder: twice as much of the street comes into view in each frame
	var frames := await _walk(player, curve, 0, curve.point_count - 1, 99.0)
	Engine.time_scale = 1.0
	frames.sort()
	var total := 0.0
	for time in frames:
		total += time
	print("%s: average %.0f fps, slowest 1%% of frames %.1f ms" % [name, 1000.0 * frames.size() / total, frames[int(frames.size() * 0.99)]])


## Runs from one point of the street to another, or for some seconds. Returns how long each frame took.
func _walk(player: Player, curve: Curve3D, from: int, to: int, seconds: float) -> Array[float]:
	var rig: CameraRig = player.get_node("CameraRig")
	var way := curve.get_point_position(from + 1) - curve.get_point_position(from)
	player.velocity = Vector3.ZERO
	player.global_position = curve.get_point_position(from) + Vector3.UP * 0.1
	rig.yaw = atan2(-way.x, -way.z)
	rig.rotation.y = rig.yaw
	rig.global_position = player.global_position + Vector3.UP * CameraRig.HEIGHT
	await get_tree().create_timer(1.0).timeout  # let the bounce light settle
	var frames: Array[float] = []
	var length := curve.get_closest_offset(curve.get_point_position(to))
	var end := Time.get_ticks_msec() + int(minf(seconds, 25.0) * 1000)
	Input.action_press("move_forward")
	Input.action_press("sprint")
	while Time.get_ticks_msec() < end:
		var along := curve.get_closest_offset(player.global_position)
		if along > length - 0.8:
			break
		way = curve.sample_baked(minf(along + 3.0, length)) - player.global_position
		rig.yaw = lerp_angle(rig.yaw, atan2(-way.x, -way.z), 0.08)
		var before := Time.get_ticks_usec()
		await get_tree().process_frame
		frames.append((Time.get_ticks_usec() - before) / 1000.0)
	Input.action_release("move_forward")
	Input.action_release("sprint")
	return frames
