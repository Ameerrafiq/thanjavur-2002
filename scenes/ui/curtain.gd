class_name Curtain
extends CanvasLayer
## Fades the picture to dark and back, and shows the title and the last words of the evening.

var _dark := ColorRect.new()
var _title := Paper.caption("", 54)
var _line := Paper.caption("", 23)
var _show: Tween


func _ready() -> void:
	layer = 8
	_dark.color = Color(0.03, 0.02, 0.05, 0.0)
	_dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dark)
	var column := VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(column)
	for text: Label in [_title, _line]:
		text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		text.add_theme_font_override("font", Paper.serif())
		text.modulate.a = 0.0
		column.add_child(text)


func dark(seconds := 0.6) -> void:
	await create_tween().tween_property(_dark, "color:a", 1.0, seconds).finished


func light(seconds := 0.8) -> void:
	await create_tween().tween_property(_dark, "color:a", 0.0, seconds).finished


## Takes the words away at once, because somebody starts to talk.
func clear() -> void:
	if _show and _show.is_running():
		_show.custom_step(99.0)


## Words over the picture. Stays for some seconds.
func words(title: String, line: String, seconds := 3.5) -> void:
	_title.text = title
	_line.text = line
	_title.visible = title != ""
	_show = create_tween()
	_show.tween_property(_title, "modulate:a", 1.0, 1.0)
	_show.parallel().tween_property(_line, "modulate:a", 1.0, 1.0).set_delay(0.5)
	_show.tween_interval(seconds)
	_show.tween_property(_title, "modulate:a", 0.0, 0.9)
	_show.parallel().tween_property(_line, "modulate:a", 0.0, 0.9)
	await _show.finished
