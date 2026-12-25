class_name PocketView
extends CanvasLayer
## What is in the pocket and how long he can still chew; the words of the past; and the look of the world while he sees it.

@export var player: Player

var _past := ColorRect.new()
var _look := ShaderMaterial.new()
var _list := Paper.caption("", 17)
var _bar := ProgressBar.new()
var _tip := Paper.caption("", 18)
var _words := Paper.caption("", 22)
var _tamil := Paper.caption("", 17)
var _note := Paper.caption("", 18)
var _fade: Tween
var _amount := 0.0


func _ready() -> void:
	layer = 1
	_look.shader = load("res://assets/materials/past.gdshader")
	_past.material = _look
	_past.set_anchors_preset(Control.PRESET_FULL_RECT)
	_past.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_past.hide()
	add_child(_past)
	_list.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_list)
	_list.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 26)
	_list.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_list.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var fill := StyleBoxFlat.new()
	fill.bg_color = Paper.GOLD
	fill.set_corner_radius_all(4)
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.10, 0.05, 0.03, 0.55)
	back.set_corner_radius_all(4)
	_bar.add_theme_stylebox_override("fill", fill)
	_bar.add_theme_stylebox_override("background", back)
	_bar.show_percentage = false
	_bar.custom_minimum_size = Vector2(260, 8)
	add_child(_bar)
	_bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 92)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_END
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(column)
	column.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 190)
	column.grow_horizontal = Control.GROW_DIRECTION_BOTH
	column.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_tamil.add_theme_font_override("font", Paper.tamil())
	_words.add_theme_font_override("font", Paper.serif())
	for part: Label in [_tamil, _words]:
		part.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		part.add_theme_color_override("font_color", Color(1.0, 0.86, 0.52))
		part.modulate.a = 0.0
		column.add_child(part)
	add_child(_tip)
	_tip.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 84)
	_tip.grow_horizontal = Control.GROW_DIRECTION_BOTH
	add_child(_note)
	_note.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 116)
	_note.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_note.modulate.a = 0.0
	Pocket.changed.connect(_show_pocket)
	Settings.changed.connect(_show_pocket)
	Pocket.noted.connect(func(_text: String) -> void:
		_note.text = "New in the notebook  [%s]" % Settings.key_name("show_list")
		var show := create_tween()
		show.tween_property(_note, "modulate:a", 1.0, 0.4)
		show.tween_interval(4.0)
		show.tween_property(_note, "modulate:a", 0.0, 0.8))
	EventBus.remembered.connect(_say)
	_show_pocket()


func _show_pocket() -> void:
	_list.visible = Pocket.awake
	var rows: Array[String] = ["₹ %d" % Pocket.money]
	for name: String in Pocket.food:
		rows.append("%s%s × %d" % ["%s   " % Settings.key_name("chew") if name == Pocket.chosen else "", Pocket.FOODS[name][0], Pocket.food[name]])
	if Pocket.food.size() > 1:
		rows.append("%s  other food" % Settings.key_name("next_food"))
	_list.text = "\n".join(rows)


func _say(english: String, tamil: String) -> void:
	_words.text = english
	_tamil.text = tamil
	_tamil.visible = Settings.tamil_words and Settings.language == "ta"
	if _fade:
		_fade.kill()
	_fade = create_tween()
	for part: Label in [_words, _tamil]:
		part.modulate.a = 1.0
	_fade.tween_interval(2.2 + english.length() * 0.055)
	_fade.tween_property(_words, "modulate:a", 0.0, 0.8)
	_fade.parallel().tween_property(_tamil, "modulate:a", 0.0, 0.8)


func _process(delta: float) -> void:
	var chews := Pocket.now != "" and Pocket.awake
	_amount = move_toward(_amount, 1.0 if chews and not player.locked else 0.0, delta * 1.6)
	_past.visible = _amount > 0.0
	_look.set_shader_parameter("amount", _amount * 0.85)
	_bar.visible = chews
	if chews:
		_bar.value = 100.0 * Pocket.left / (Pocket.FOODS[Pocket.now][1] as float)
	player.model.chewing = Pocket.now != ""
	var waits: bool = is_instance_valid(Pocket.near) and not chews and not player.locked
	_tip.visible = waits
	if waits:
		_tip.text = "✦  Something happened here.  %s" % ("Chew  [%s]" % Settings.key_name("chew") if not Pocket.food.is_empty() else "You need something to chew.")
		_tip.modulate.a = 0.7 + 0.3 * sin(Time.get_ticks_msec() * 0.004)
