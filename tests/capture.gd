extends SceneTree
## Sprints down Home Lane by itself in a real window, saves pictures in build/, prints the frame rate, and closes.
## Run with: python3 run.py shot

const LANE := "res://scenes/world/home_lane.tscn"
## Take a picture when the boy reaches these points of the route.
const PICTURES_AT: Array[int] = [2, 8, 13, 17]


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	# The menu bar and Dock make the window smaller, so draw as many 3D pixels as 1920 x 1080 has.
	root.scaling_3d_scale = sqrt(1920.0 * 1080.0 / (root.size.x * root.size.y))
	var lane: Node3D = (load(LANE) as PackedScene).instantiate()
	root.add_child(lane)
	var player: Player = lane.get_node("Player")
	var rig: CameraRig = player.get_node("CameraRig")
	var curve := (lane.get_node("Route") as Path3D).curve
	await create_timer(2.0).timeout  # let the bounce light settle
	var frames: Array[float] = []
	Input.action_press("move_forward")
	Input.action_press("sprint")
	for i in range(1, curve.point_count):
		var goal := curve.get_point_position(i)
		var deadline := Time.get_ticks_msec() + 10000
		while Vector2(goal.x - player.global_position.x, goal.z - player.global_position.z).length() > 0.4:
			var way := goal - player.global_position
			rig.yaw = lerp_angle(rig.yaw, atan2(-way.x, -way.z), 0.06)
			var before := Time.get_ticks_usec()
			await process_frame
			frames.append((Time.get_ticks_usec() - before) / 1000.0)
			if Time.get_ticks_msec() > deadline:
				print("Stuck before point %d" % i)
				quit(1)
				return
		if i in PICTURES_AT:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://build/home-lane-%d.png" % (PICTURES_AT.find(i) + 1))
	Input.action_release("move_forward")
	Input.action_release("sprint")
	frames.sort()
	var total := 0.0
	for time in frames:
		total += time
	print("Window %s drawn at %.2f scale, average %.0f fps, slowest 1%% of frames %.1f ms, video memory %.0f MB" % [
		root.size, root.scaling_3d_scale, 1000.0 * frames.size() / total, frames[int(frames.size() * 0.99)],
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
	quit()
