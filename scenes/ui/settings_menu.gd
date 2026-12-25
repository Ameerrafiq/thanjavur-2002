class_name SettingsMenu
extends CanvasLayer
## [Esc] stops the game and shows the settings: language, sound, mouse and screen on one page, and all keys on the other.
## Click on a key and press another one to change it.

## The player goes to the start menu.
signal left

var _box := Paper.panel(Color(0.98, 0.93, 0.82, 0.97), 30, 20)
var _shade := ColorRect.new()
var _refresh: Array[Callable] = []
var _first: Control
var _pages: Array[Control] = []
var _tabs: Array[Button] = []
var _leave: Button
## The action that waits for a new key.
var _waits := ""
var _was_paused := false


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
	var tabs := HBoxContainer.new()
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs.add_theme_constant_override("separation", 12)
	column.add_child(tabs)
	for i in 2:
		_tabs.append(button(["Game", "Controls"][i], show_page.bind(i)))
		_tabs[i].custom_minimum_size.x = 170
		tabs.add_child(_tabs[i])
		var page := VBoxContainer.new()
		page.add_theme_constant_override("separation", 13)
		page.custom_minimum_size = Vector2(700, 330)
		column.add_child(page)
		_pages.append(page)
	var game := _pages[0] as VBoxContainer
	_first = _choice(game, "People speak", "language", {"ta": "தமிழ்  Tamil", "en": "English"})
	_choice(game, "Tamil words with the subtitles", "tamil_words", {true: "On", false: "Off"})
	_slider(game, "Sound", "sound", 0.0, 1.0)
	_slider(game, "Music", "music", 0.0, 1.0)
	_slider(game, "Mouse speed", "mouse", 0.3, 2.5)
	_choice(game, "Full screen", "full_screen", {true: "On", false: "Off"})
	_controls(_pages[1] as VBoxContainer)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	column.add_child(row)
	row.add_child(button("Back", close))
	_leave = button("Save and go to the start menu", func() -> void:
		close()
		left.emit())
	row.add_child(_leave)
	hide()


func open() -> void:
	show()
	_was_paused = get_tree().paused
	get_tree().paused = true
	_leave.visible = not _in_start_menu()
	show_page(0)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for each in _refresh:
		each.call()
	_first.grab_focus()


func close() -> void:
	hide()
	_stop_waiting()
	get_tree().paused = _was_paused
	if DisplayServer.get_name() != "headless" and not _in_start_menu():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _in_start_menu() -> bool:
	var start := get_node_or_null("../StartMenu") as CanvasLayer
	return start != null and start.visible


func show_page(number: int) -> void:
	_stop_waiting()
	for i in _pages.size():
		_pages[i].visible = i == number
		_tabs[i].modulate = Color.WHITE if i == number else Color(0.75, 0.75, 0.75, 0.55)


func _input(event: InputEvent) -> void:
	if _waits and event is InputEventKey and event.is_pressed() and not event.is_echo():
		get_viewport().set_input_as_handled()
		var key := (event as InputEventKey).physical_keycode
		if key != KEY_ESCAPE:
			Settings.bind(_waits, key)
		_stop_waiting()
	elif event.is_action_pressed("ui_cancel") and (visible or not _in_start_menu()):
		get_viewport().set_input_as_handled()
		if visible:
			close()
		else:
			open()


func _stop_waiting() -> void:
	_waits = ""
	for each in _refresh:
		each.call()


## Two columns: what it does, and its key as a button.
func _controls(page: VBoxContainer) -> void:
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 7)
	page.add_child(grid)
	for action: String in Settings.KEYS:
		var text := Paper.label(Settings.KEYS[action], 18)
		text.custom_minimum_size.x = 185
		grid.add_child(text)
		var key := button("", func() -> void: pass)
		key.name = action
		key.custom_minimum_size.x = 130
		key.pressed.connect(func() -> void:
			_stop_waiting()
			_waits = action
			key.text = "press a key")
		grid.add_child(key)
		_refresh.append(func() -> void: key.text = Settings.key_name(action))
	for fixed: Array in [["Look around", "Mouse"], ["Settings", "Esc"]]:
		grid.add_child(Paper.label(fixed[0], 18))
		var name := Paper.label(fixed[1], 18, Paper.INK.lightened(0.25))
		name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		grid.add_child(name)
	var below := HBoxContainer.new()
	below.add_theme_constant_override("separation", 16)
	page.add_child(below)
	var hint := Paper.label("Click on a key, then press the new one.", 15, Paper.INK.lightened(0.25))
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	below.add_child(hint)
	below.add_child(button("Back to the first keys", func() -> void:
		Settings.first_keys()
		_stop_waiting()))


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
		made[value] = button(options[value], func() -> void:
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


static func button(text: String, action: Callable) -> Button:
	var made := Button.new()
	made.text = text
	made.add_theme_font_size_override("font_size", 18)
	for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
		var look := StyleBoxFlat.new()
		look.bg_color = Color(0.35, 0.25, 0.22, 0.45) if state == "disabled" else Paper.RED.lightened(0.12 if state == "hover" else 0.0)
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
