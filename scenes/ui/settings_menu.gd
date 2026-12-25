class_name SettingsMenu
extends CanvasLayer
## [Esc] stops the game and shows the settings: the language people speak, sound, mouse and screen.

const KEYS := "W A S D walk   ·   Shift run   ·   Ctrl slow   ·   Space jump   ·   Mouse look\nE talk or take   ·   L list   ·   T faster time   ·   F next festival   ·   M sound on or off"

var _box := Paper.panel(Color(0.98, 0.93, 0.82, 0.97), 30, 20)
var _shade := ColorRect.new()
var _refresh: Array[Callable] = []
var _first: Control


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	_shade.color = Color(0.06, 0.03, 0.05, 0.55)
	_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_shade)
	var middle := CenterContainer.new()
	middle.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shade.add_child(middle)
	_box.mouse_filter = Control.MOUSE_FILTER_STOP
	middle.add_child(_box)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 13)
	_box.add_child(column)
	var title := Paper.label("Thanjavur, 2002", 30, Paper.RED, Paper.serif())
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	_first = _choice(column, "People speak", "language", {"ta": "தமிழ்  Tamil", "en": "English"})
	_choice(column, "Tamil words with the subtitles", "tamil_words", {true: "On", false: "Off"})
	_slider(column, "Sound", "sound", 0.0, 1.0)
	_slider(column, "Music", "music", 0.0, 1.0)
	_slider(column, "Mouse speed", "mouse", 0.3, 2.5)
	_choice(column, "Full screen", "full_screen", {true: "On", false: "Off"})
	var keys := Paper.label(KEYS, 14, Paper.INK.lightened(0.25))
	keys.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(keys)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	column.add_child(row)
	row.add_child(_button("Back to the game", close))
	row.add_child(_button("Stop playing", func() -> void: get_tree().quit()))
	hide()


func open() -> void:
	show()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for each in _refresh:
		each.call()
	_first.grab_focus()


func close() -> void:
	hide()
	get_tree().paused = false
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if visible:
			close()
		else:
			open()


func _row(column: VBoxContainer, text: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	var label := Paper.label(text, 19)
	label.custom_minimum_size.x = 330
	row.add_child(label)
	column.add_child(row)
	return row


## Buttons next to each other; the chosen one is red.
func _choice(column: VBoxContainer, text: String, key: String, options: Dictionary) -> Control:
	var row := _row(column, text)
	var made: Dictionary = {}
	for value: Variant in options:
		made[value] = _button(options[value], func() -> void:
			Settings.choose(key, value)
			for each in _refresh:
				each.call())
		(made[value] as Control).custom_minimum_size.x = 140
		row.add_child(made[value])
	_refresh.append(func() -> void:
		for value: Variant in made:
			(made[value] as Button).modulate = Color.WHITE if Settings.get(key) == value else Color(0.75, 0.75, 0.75, 0.55))
	return made.values()[0]


func _slider(column: VBoxContainer, text: String, key: String, low: float, high: float) -> void:
	var row := _row(column, text)
	var slider := HSlider.new()
	slider.min_value = low
	slider.max_value = high
	slider.step = 0.05
	slider.custom_minimum_size = Vector2(284, 28)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(slider)
	_refresh.append(func() -> void: slider.set_value_no_signal(Settings.get(key)))
	slider.value_changed.connect(func(value: float) -> void: Settings.choose(key, value))


func _button(text: String, action: Callable) -> Button:
	var made := Button.new()
	made.text = text
	made.add_theme_font_size_override("font_size", 18)
	for state: String in ["normal", "hover", "pressed", "focus"]:
		var look := StyleBoxFlat.new()
		look.bg_color = Paper.RED.lightened(0.12 if state == "hover" else 0.0)
		look.draw_center = state != "focus"
		look.set_corner_radius_all(9)
		look.set_content_margin_all(8)
		look.set_border_width_all(2 if state == "focus" else 0)
		look.border_color = Paper.GOLD
		made.add_theme_stylebox_override(state, look)
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		made.add_theme_color_override(state, Paper.CREAM)
	made.pressed.connect(action)
	return made
