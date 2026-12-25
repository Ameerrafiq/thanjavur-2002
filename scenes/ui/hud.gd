extends CanvasLayer
## The time and the festival in a corner, and for a while the keys.

const HINT := "Click and move the mouse to look   ·   W A S D walk   ·   Shift run   ·   Space jump   ·   F next festival   ·   T faster time"

var _now := Label.new()
var _hint := Label.new()


func _ready() -> void:
	for label: Label in [_now, _hint]:
		label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.84))
		label.add_theme_color_override("font_shadow_color", Color(0.10, 0.05, 0.03, 0.75))
		label.add_theme_constant_override("shadow_offset_y", 2)
		label.add_theme_constant_override("shadow_outline_size", 3)
		add_child(label)
	_now.add_theme_font_size_override("font_size", 19)
	_now.position = Vector2(24, 18)
	_hint.add_theme_font_size_override("font_size", 13)
	_hint.text = HINT
	_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 24)
	Festivals.changed.connect(func(_festival: Festivals.Festival) -> void: _show_now())
	TimeManager.changed.connect(func(_hour: float) -> void: _show_now())
	_show_now()
	var fade := create_tween()
	fade.tween_interval(14.0)
	fade.tween_property(_hint, "modulate:a", 0.0, 2.0)


func _show_now() -> void:
	_now.text = "%s   ·   %s%s" % [TimeManager.clock(), Festivals.title(), "   ▸▸" if TimeManager.fast else ""]
