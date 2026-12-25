class_name Soundscape
extends Node
## All sound of the town: plays what EventBus asks for, birds by day and crickets by night, wind, music,
## and the evening's bells and call to prayer, each at its own time and from its own place. [M] switches all sound off and on.

const FOLDER := "res://assets/sounds/"
const AT_ONCE := 16
## How loud (dB) and how far each sound carries (metres at which it is still as loud as given). Others: -8 dB, 3 m.
const NATURE := {
	"step": [-19.0, 2.5], "step_stone": [-17.0, 2.5], "paper": [-10.0, 4.0], "coins": [-10.0, 4.0], "horn": [-8.0, 14.0],
	"crow": [-13.0, 14.0], "koel": [-12.0, 16.0], "sparrows": [-13.0, 9.0], "burst": [-7.0, 60.0], "fountain": [-14.0, 5.0],
	"temple_bell": [-8.0, 34.0], "church_bell": [-7.0, 36.0], "call_to_prayer": [-6.0, 34.0], "top_spin": [-6.0, 4.0], "splash": [-10.0, 5.0]}
## Hour, sound, how often, and the seconds in between. They never overlap: the bells wait until the call to prayer is over.
const EVENING: Array[Array] = [[5.1, "call_to_prayer", 1, 0.0], [6.0, "temple_bell", 5, 1.5], [7.0, "church_bell", 3, 2.4], [18.0, "temple_bell", 5, 1.5], [18.55, "call_to_prayer", 1, 0.0], [19.0, "church_bell", 3, 2.4], [20.75, "temple_bell", 3, 1.8]]

@export var home_lane: Node3D
@export var street: FestivalStreet

## What was played last, for the tests.
var played: Array[String] = []

var _files: Dictionary = {}  # sound -> its variants
var _players: Array[AudioStreamPlayer3D] = []
var _flat := AudioStreamPlayer.new()
var _loops: Dictionary = {}
var _hour := TimeManager.START
var _next_bird := 2.0
var _ringing := ""
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	for file in ResourceLoader.list_directory(FOLDER):
		var sound := file.get_basename()
		var kind := sound.rstrip("0123456789").trim_suffix("_") if sound[-1].is_valid_int() else sound
		_files.get_or_add(kind, []).append(load(FOLDER + file))
	for i in AT_ONCE:
		var player := AudioStreamPlayer3D.new()
		player.attenuation_filter_cutoff_hz = 9000.0
		player.max_polyphony = 1
		add_child(player)
		_players.append(player)
	add_child(_flat)
	for sound: String in ["wind", "crickets", "music_evening", "music_night"]:
		var player := AudioStreamPlayer.new()
		player.stream = endless(_files[sound][0])
		player.volume_db = -80.0
		player.bus = &"Music" if sound.begins_with("music") else &"Master"
		add_child(player)
		player.play()
		_loops[sound] = player
	EventBus.noise.connect(play)
	TimeManager.changed.connect(_on_time)
	_hour = TimeManager.hour


static func endless(stream: AudioStreamWAV) -> AudioStreamWAV:
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = int(stream.get_length() * stream.mix_rate)
	return stream


## Plays a sound once. "at" INF means: not in the town, but on the screen. "loud" is a factor, 1 is normal.
func play(sound: String, at: Vector3, loud := 1.0, pitch := 1.0) -> void:
	if not _files.has(sound):
		push_warning("No sound with the name " + sound)
		return
	played.append(sound)
	if played.size() > 60:
		played.remove_at(0)
	var nature: Array = NATURE.get(sound, [-8.0, 3.0])
	var stream: AudioStream = (_files[sound] as Array).pick_random()
	var volume: float = nature[0] + linear_to_db(clampf(loud, 0.02, 2.0))
	if not at.is_finite():
		_flat.stream = stream
		_flat.pitch_scale = pitch * _random.randf_range(0.95, 1.05)
		_flat.volume_db = volume
		_flat.play()
		return
	var player := _free_player()
	player.stream = stream
	player.volume_db = volume
	player.unit_size = nature[1]
	player.pitch_scale = pitch * (_random.randf_range(0.94, 1.06) if sound != "call_to_prayer" and not sound.ends_with("bell") else 1.0)
	player.global_position = at
	player.play()


## One that is silent, or else the one that has played longest.
func _free_player() -> AudioStreamPlayer3D:
	var oldest := _players[0]
	for player in _players:
		if not player.playing:
			return player
		if player.stream.resource_path.contains("call_to_prayer"):
			continue
		if player.get_playback_position() > oldest.get_playback_position():
			oldest = player
	return oldest


func _process(delta: float) -> void:
	var night := TimeManager.night()
	var late := smoothstep(18.9, 19.9, TimeManager.hour) if TimeManager.hour > 12.0 else 1.0 - smoothstep(5.0, 6.0, TimeManager.hour)
	var quiet := 0.12 if _ringing == "call_to_prayer" else 1.0  # everything else is silent for the call to prayer
	_level("wind", 0.16, delta)
	_level("crickets", 0.30 * night, delta)
	_level("music_evening", 0.20 * quiet * (1.0 - late), delta)
	_level("music_night", 0.22 * quiet * late, delta)
	_next_bird -= delta
	if _next_bird < 0.0:
		_next_bird = _random.randf_range(3.0, 9.0)
		if night < 0.4 and _ringing == "":
			_bird()


func _level(loop: String, goal: float, delta: float) -> void:
	var player: AudioStreamPlayer = _loops[loop]
	player.volume_linear = move_toward(player.volume_linear, goal, delta * 0.12)


func _bird() -> void:
	var here := get_viewport().get_camera_3d()
	if here:
		var a := _random.randf() * TAU
		var way := Vector3(cos(a), 0, sin(a)) * _random.randf_range(9.0, 24.0)
		play(["crow", "crow", "sparrows", "sparrows", "koel"].pick_random(), here.global_position + way + Vector3.UP * _random.randf_range(3.0, 8.0))


func _on_time(hour: float) -> void:
	for row in EVENING:
		if _hour < row[0] and hour >= row[0] and hour - _hour < 0.5:
			_ring(row[1], row[2], row[3])
	_hour = hour


func _ring(sound: String, times: int, pause: float) -> void:
	while _ringing != "":
		await get_tree().create_timer(1.0).timeout
	_ringing = sound
	for i in times:
		play(sound, place_of(sound))
		if pause > 0.0:
			await get_tree().create_timer(pause).timeout
	if sound == "call_to_prayer":
		await get_tree().create_timer((_files[sound][0] as AudioStream).get_length() + 0.5).timeout
	_ringing = ""


## The temple tower, the towers of the church, and the minaret of the mosque.
func place_of(sound: String) -> Vector3:
	match sound:
		"temple_bell":
			return Vector3(3, 6, -96)
		"church_bell":
			return street.church.global_position + Vector3.UP * 11.0
	return street.mosque.global_position + Vector3.UP * 9.0


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("sound"):
		AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))
		EventBus.thought.emit("Sound off" if AudioServer.is_bus_mute(0) else "Sound on")
