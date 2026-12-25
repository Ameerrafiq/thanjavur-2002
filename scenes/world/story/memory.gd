class_name Memory
extends Node3D
## Something that once happened here. While Arjun chews close by, figures of gold dust play it again. It stops when his mouth is
## empty and goes on with the next bite. The words are in lines.json under "key", one time per line.

signal seen

## The memory's name in lines.json, such as "paatti/memory".
var key := ""
## Per figure: person, voice, colors, size and path. A path is a list of [second, place, turn, pose, act]; in between they walk.
var figures: Array[Dictionary] = []
var times: Array[float] = []
var seconds := 10.0
var near := 9.0
var enabled := true
## What he writes in his notebook.
var note := ""
var reward := 0

var amount := 0.0
var at := 0.0

var _made: Array[PersonModel] = []
var _dust := ShaderMaterial.new()
var _voice := AudioStreamPlayer3D.new()
var _line: SpokenLine
var _speaker: PersonModel
var _player: Player
var _rests := 0.0


func _ready() -> void:
	_dust.shader = load("res://assets/materials/ghost.gdshader")
	_voice.bus = &"Past"
	_voice.unit_size = 7.0
	_voice.position.y = 1.4
	add_child(_voice)
	Pocket.chewing.connect(func(food: String) -> void:
		if not food:
			_voice.stream_paused = true)


## Only now, because most memories are never near.
func _make() -> void:
	for row in figures:
		var model := PersonModel.new()
		model.person = row.person
		model.scale = Vector3.ONE * (row.get("size", 1.0) as float)
		add_child(model)
		for body: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
			body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			for i in body.mesh.get_surface_count():
				body.set_surface_override_material(i, _dust)
		_made.append(model)


func _process(delta: float) -> void:
	if not _player:
		_player = get_tree().get_first_node_in_group("player") as Player
		return
	var close := enabled and Pocket.awake and _player.global_position.distance_to(global_position) < near
	if close and not key in Pocket.seen and Pocket.near != self:
		Pocket.near = self
	elif not close and Pocket.near == self:
		Pocket.near = null
	var active := close and Pocket.now != ""
	if active and _made.is_empty():
		_make()
	if active and amount == 0.0:
		EventBus.play("shimmer")
	amount = move_toward(amount, 1.0 if active else 0.0, delta * 1.4)
	for model in _made:
		model.visible = amount > 0.0
		model.set_process(amount > 0.0)
	if amount == 0.0:
		return
	_dust.set_shader_parameter("amount", amount)
	_dust.set_shader_parameter("clear", Pocket.clearness() if active else 0.3)
	_voice.stream_paused = not active
	if active:
		_play(delta)


func _play(delta: float) -> void:
	if _rests > 0.0:
		_rests -= delta
		if _rests <= 0.0:
			at = 0.0
		return
	var before := at
	at += delta
	for i in _made.size():
		_move(_made[i], figures[i].path, delta)
	for i in times.size():
		if before <= times[i] and at > times[i]:
			_say(Lines.of(key)[i])
	if _speaker and _line:
		_speaker.speech = _line.at(_voice.get_playback_position())
		_speaker.talking = _voice.playing
	if at >= seconds:
		_rests = 3.0
		if not key in Pocket.seen:
			Pocket.seen.append(key)
			if Pocket.near == self:
				Pocket.near = null
			if note:
				Pocket.note(note)
			if reward:
				Pocket.money += reward
				Pocket.changed.emit()
			seen.emit()


func _move(model: PersonModel, path: Array, delta: float) -> void:
	var i := 0
	while i < path.size() - 1 and path[i + 1][0] <= at:
		i += 1
	var from: Array = path[i]
	var to: Array = path[mini(i + 1, path.size() - 1)]
	var share := clampf((at - (from[0] as float)) / maxf((to[0] as float) - (from[0] as float), 0.01), 0.0, 1.0)
	var here := (from[1] as Vector3).lerp(to[1], share)
	var way := (to[1] as Vector3) - (from[1] as Vector3)
	var walks := way.length() > 0.05
	model.position = here
	model.rotation.y = lerp_angle(model.rotation.y, atan2(way.x, way.z) if walks else from[2] as float, 1.0 - exp(-7.0 * delta))
	model.pose = from[3]
	model.act = from[4]
	model.animate(way.length() / maxf((to[0] as float) - (from[0] as float), 0.01) if walks else 0.0, true)


func _say(line: Array) -> void:
	if _speaker:
		_speaker.talking = false
		_speaker.speech = PackedFloat32Array()
	_speaker = null
	for i in figures.size():
		if figures[i].voice == line[0]:
			_speaker = _made[i]
	_line = Lines.spoken(key.get_slice("/", 0), line)
	_voice.stream = _line.sound if _line else null
	if _speaker:
		_voice.position = _speaker.position + Vector3.UP * 1.4
	_voice.play()
	EventBus.remembered.emit(line[1], line[2])
