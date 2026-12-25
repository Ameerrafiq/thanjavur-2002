class_name Dialogue
extends CanvasLayer
## A conversation: the camera comes closer, the person speaks, subtitles appear, and [E] goes on.

signal next

const SPEED := 60.0  # letters per second
const LIPS := 1.7     # how much stronger than recorded the lips move: faces are small on the screen

var open := false

var _camera := Camera3D.new()
var _box := Paper.panel(Color(0.98, 0.93, 0.82, 0.95), 22, 18)
var _name := Paper.label("", 19, Paper.RED, Paper.serif())
var _tamil := Paper.label("", 18, Paper.INK.lightened(0.28), Paper.tamil())
var _text := Paper.label("", 23)
var _more := Paper.label("", 16, Paper.RED)
var _shown := 0.0
var _on_me := false
var _voice := AudioStreamPlayer.new()
var _line: SpokenLine
var _speaker: PersonModel
var _spoken := 0.0  # seconds of this line


func _ready() -> void:
	layer = 5
	_box.custom_minimum_size = Vector2(760, 132)
	add_child(_box)
	add_child(_voice)
	_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 44)
	_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var column := VBoxContainer.new()
	_box.add_child(column)
	column.add_child(_name)
	_tamil.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_tamil)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_text)
	_more.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	column.add_child(_more)
	_box.hide()
	_camera.fov = 38.0
	var lens := CameraAttributesPractical.new()
	lens.dof_blur_far_enabled = true
	lens.dof_blur_far_distance = 3.4
	lens.dof_blur_far_transition = 4.0
	lens.dof_blur_amount = 0.07
	_camera.attributes = lens
	add_child(_camera)
	var fill := OmniLight3D.new()  # a soft light on the face, as in a film
	fill.light_color = Color(1.0, 0.90, 0.78)
	fill.light_energy = 1.25
	fill.light_specular = 0.1
	fill.omni_range = 3.6
	fill.position = Vector3(-0.5, 0.35, 0.0)
	_camera.add_child(fill)


## Says the lines of one key in lines.json, one after the other. "voice" is the person's name there. Wait for it with await.
func talk(player: Player, person: PersonModel, who: String, key: String) -> void:
	var voice := key.get_slice("/", 0)
	open = true
	(get_node("../Curtain") as Curtain).clear()
	player.locked = true
	player.velocity = Vector3.ZERO
	player.face(person.global_position)
	var before := get_viewport().get_camera_3d()
	person.looks_at = player
	if person.pose == PersonModel.Pose.STAND:
		var way := player.global_position - person.global_position
		var turned: Node3D = person.get_parent()
		create_tween().tween_property(turned, "rotation:y", turned.rotation.y + angle_difference(turned.global_rotation.y, atan2(way.x, way.z)), 0.4)
	_frame(player.model, person)
	_camera.make_current()
	_box.show()
	_box.modulate.a = 0.0
	create_tween().tween_property(_box, "modulate:a", 1.0, 0.25)
	for line: Array in Lines.of(key):
		var mine: bool = line[0] == "me"
		_name.text = "Me" if mine else who
		_text.text = line[1]
		_tamil.text = line[2]
		_tamil.visible = Settings.tamil_words and Settings.language == "ta"
		_shown = 0.0
		_text.visible_ratio = 0.0
		person.talking = not mine
		player.model.talking = mine
		if mine != _on_me:
			_on_me = mine
			if mine:
				_frame(person, player.model)
			else:
				_frame(player.model, person)
		_speaker = player.model if mine else person
		say(voice, line)
		await next
		hush()
	person.talking = false
	player.model.talking = false
	_on_me = false
	_box.hide()
	if is_instance_valid(before):
		before.make_current()
	open = false
	await get_tree().process_frame
	player.locked = false


## Only the voice, without the camera: for words over a picture.
func say(voice: String, line: Array) -> void:
	_line = Lines.spoken(voice, line)
	_spoken = -AudioServer.get_output_latency()
	_voice.stream = _line.sound if _line else null
	if _line:
		_voice.play()


func hush() -> void:
	_voice.stop()
	if _speaker:
		_speaker.speech = PackedFloat32Array()
	_speaker = null
	_line = null


## Over the shoulder of one, towards the face of the other. Takes the side where no wall is in between.
func _frame(from: PersonModel, to: PersonModel) -> void:
	var a := from.head() + Vector3.UP * 0.08
	var b := to.head() + Vector3.UP * 0.05
	var way := (b - a) * Vector3(1, 0, 1)
	way = way.normalized() if way.length() > 0.1 else Vector3.FORWARD
	var side := way.cross(Vector3.UP)
	var space := from.get_world_3d().direct_space_state
	for turn: float in [1.0, -1.0]:
		var at := b - way * minf(a.distance_to(b) + 0.70, 1.28) + side * 0.42 * turn
		at.y = lerpf(a.y, b.y, 0.5) + 0.12
		var blocked := space.intersect_ray(PhysicsRayQueryParameters3D.create(b, at, 1))
		if blocked.is_empty() or turn < 0.0:
			if not blocked.is_empty():
				at = (blocked.position as Vector3).lerp(b, 0.12)
			_camera.look_at_from_position(at, b + Vector3.DOWN * 0.15 - side * 0.08 * turn)
			(_camera.attributes as CameraAttributesPractical).dof_blur_far_distance = at.distance_to(b) + 0.9
			break


func _process(delta: float) -> void:
	if not open:
		return
	_shown += delta * SPEED
	_text.visible_characters = int(_shown)
	if _speaker and _line:
		_spoken += delta
		var face := _line.at(_spoken)
		for i in face.size():
			face[i] = maxf(0.0, face[i] - (0.09 if PersonModel.FACE[i].begins_with("brow") else 0.0)) * LIPS
		_speaker.speech = face
		_speaker.talking = _spoken < _line.sound.get_length()
	_more.text = Settings.key_name("interact") + "  ▸"
	_more.modulate.a = 1.0 if _shown >= _text.text.length() else 0.25


func _unhandled_input(event: InputEvent) -> void:
	if not open or not (event.is_action_pressed("interact") or event.is_action_pressed("jump") or event.is_action_pressed("ui_accept")):
		return
	get_viewport().set_input_as_handled()
	if _shown < _text.text.length():
		_shown = 9999.0
	else:
		next.emit()
