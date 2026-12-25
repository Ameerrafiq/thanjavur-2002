class_name StartMenu
extends CanvasLayer
## What you see first: the town in the evening, seen by a slow camera, and New game, Continue, Settings and Quit game.

## Hour of the evening behind the menu.
const HOUR := 18.5
const STAYS := 11.0
## From where and to where the camera moves, and what it looks at at the start and at the end.
const VIEWS: Array[Array] = [
	[Vector3(4.4, 2.0, -77.5), Vector3(-4.0, 2.4, -79.5), Vector3(3.0, 7.0, -98), Vector3(3.5, 8.0, -98)],
	[Vector3(-10.4, 1.5, -88.6), Vector3(-13.6, 1.0, -89.4), Vector3(-22, -0.6, -98), Vector3(-21, 0.6, -99)],
	[Vector3(45.0, 2.5, -72), Vector3(46.6, 2.3, -60), Vector3(47, 2.4, -50), Vector3(46.6, 2.2, -40)],
	[Vector3(-1.5, 3.4, 16), Vector3(-2.0, 3.0, 27), Vector3(-9, 4.6, 40), Vector3(-11, 5.6, 40)],
	[Vector3(37, 2.6, 13), Vector3(42, 2.4, 7.5), Vector3(55, 2.0, 0), Vector3(59, 2.0, -4)]]

@export var player: Player
@export var evening: Evening
@export var hud: CanvasLayer
@export var curtain: Curtain
@export var settings: SettingsMenu

var new_game: Button
var go_on: Button

var _camera := Camera3D.new()
var _dark := ColorRect.new()
var _column := VBoxContainer.new()
var _time := 0.0
var _view := 0


func _ready() -> void:
	layer = 10
	add_child(_camera)
	_camera.fov = 58.0
	_camera.far = 400.0
	_dark.color = Color(0.03, 0.02, 0.05, 1.0)
	_dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dark)
	var shade := GradientTexture2D.new()  # so that the words can be read on every picture
	shade.gradient = Gradient.new()
	shade.gradient.colors = PackedColorArray([Color(0.06, 0.03, 0.07, 0.72), Color(0.06, 0.03, 0.07, 0.0)])
	var veil := TextureRect.new()
	veil.texture = shade
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.anchor_right = 0.55
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veil)
	_column.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	_column.offset_left = 84
	_column.alignment = BoxContainer.ALIGNMENT_CENTER
	_column.add_theme_constant_override("separation", 12)
	add_child(_column)
	_column.add_child(_big("தஞ்சாவூர்", 34, Paper.tamil()))
	_column.add_child(_big("Thanjavur, 2002", 60, Paper.serif()))
	var space := Control.new()
	space.custom_minimum_size.y = 18
	_column.add_child(space)
	new_game = _entry("New game", _on_new_game)
	go_on = _entry("Continue", _on_continue)
	_entry("Settings", func() -> void: settings.open())
	_entry("Quit game", func() -> void: get_tree().quit())
	settings.left.connect(_come_back)
	hide()
	set_process(false)
	if get_tree().current_scene == get_parent():  # tests and pictures start in the town itself
		open.call_deferred()


## From the middle of the evening: write it down, and load the town again, so that nothing half finished stays behind.
func _come_back() -> void:
	evening.keep()
	get_tree().reload_current_scene()


func open() -> void:
	evening.asleep = true
	curtain.clear()
	show()
	hud.hide()
	player.locked = true
	TimeManager.running = false
	TimeManager.fast = false
	TimeManager.set_hour(HOUR)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	go_on.disabled = SavedGame.read().is_empty()
	(new_game if go_on.disabled else go_on).grab_focus()
	_time = 0.0
	_view = 0
	set_process(true)
	_process(0.0)
	_camera.make_current()


func _process(delta: float) -> void:
	_time += delta
	if _time > STAYS:
		_time = 0.0
		_view = (_view + 1) % VIEWS.size()
	var view := VIEWS[_view]
	var t := _time / STAYS
	_camera.look_at_from_position((view[0] as Vector3).lerp(view[1], t), (view[2] as Vector3).lerp(view[3], t))
	_dark.color.a = maxf(1.0 - _time / 1.4, (_time - STAYS + 0.8) / 0.8)


## The keys of the game do nothing while the menu is open.
func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey:
		get_viewport().set_input_as_handled()


func _on_new_game() -> void:
	SavedGame.forget()
	await _leave()
	evening.asleep = false
	TimeManager.set_day(3, TimeManager.START)
	evening.dare.arrive()
	_play()


func _on_continue() -> void:
	var saved := SavedGame.read()
	if saved.is_empty():
		return
	await _leave()
	evening.asleep = false
	evening.resume(saved)
	await _play()
	if not player.locked:  # where was I?
		(get_node("../TownMap") as TownMap).open()


func _leave() -> void:
	set_process(false)
	for each: Node in _column.get_children():
		if each is Button:
			(each as Button).disabled = true
	await create_tween().tween_property(_dark, "color:a", 1.0, 0.7).finished


func _play() -> void:
	(player.get_node("CameraRig/SpringArm3D/Camera3D") as Camera3D).make_current()
	player.locked = false
	hud.show()
	TimeManager.running = true
	_column.hide()
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	await create_tween().tween_property(_dark, "color:a", 0.0, 1.0).finished
	hide()
	_column.show()
	for each: Node in _column.get_children():
		if each is Button:
			(each as Button).disabled = false


func _big(text: String, size: int, font: Font) -> Label:
	var made := Paper.caption(text, size)
	made.add_theme_font_override("font", font)
	return made


func _entry(text: String, action: Callable) -> Button:
	var made := SettingsMenu.button(text, action)
	made.add_theme_font_size_override("font_size", 23)
	made.custom_minimum_size = Vector2(270, 50)
	made.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_column.add_child(made)
	return made
