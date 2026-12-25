class_name Page
extends CanvasLayer
## Something to read, in the middle of the screen: old Tamil on copper, and below it what it means. [E] puts it away.

signal closed

var _box := Paper.panel(Color(0.50, 0.25, 0.13, 0.98), 46, 8)
var _tamil := Paper.label("", 30, Color(0.20, 0.08, 0.04), Paper.tamil())
var _english := Paper.label("", 21, Color(0.97, 0.80, 0.60), Paper.serif())
var _more := Paper.label("", 16, Color(0.97, 0.80, 0.60))


func _ready() -> void:
	layer = 6
	add_child(_box)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 26)
	_box.add_child(column)
	for part: Label in [_tamil, _english, _more]:
		part.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(part)
	_tamil.add_theme_color_override("font_shadow_color", Color(0.86, 0.52, 0.32, 0.7))
	_tamil.add_theme_constant_override("shadow_offset_y", 2)
	_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_box.grow_vertical = Control.GROW_DIRECTION_BOTH
	hide()


## Wait for it with await.
func read(tamil: String, english: String) -> void:
	_tamil.text = tamil
	_english.text = english
	_more.text = Settings.key_name("interact") + "  ▸"
	show()
	_box.reset_size()
	_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	_box.modulate.a = 0.0
	EventBus.play("clank", Vector3.INF, 0.5, 0.7)
	await create_tween().tween_property(_box, "modulate:a", 1.0, 0.5).finished
	await closed
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if visible and _box.modulate.a > 0.9 and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		closed.emit()
