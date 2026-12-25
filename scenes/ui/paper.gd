class_name Paper
extends RefCounted
## The look of all text on the screen: warm paper, dark ink, soft corners.

const INK := Color(0.20, 0.12, 0.08)
const CREAM := Color(0.98, 0.93, 0.82)
const RED := Color(0.66, 0.20, 0.13)
const GOLD := Color(0.93, 0.68, 0.25)


static func panel(color := Color(0.98, 0.93, 0.82, 0.94), margin := 18, corner := 14) -> PanelContainer:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(corner)
	box.set_content_margin_all(margin)
	box.border_color = Color(0.62, 0.38, 0.18, 0.55)
	box.set_border_width_all(2)
	box.shadow_color = Color(0.05, 0.02, 0.0, 0.35)
	box.shadow_size = 8
	box.shadow_offset = Vector2(0, 4)
	var made := PanelContainer.new()
	made.add_theme_stylebox_override("panel", box)
	made.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return made


static func label(text: String, size: int, color := INK, font: Font = null) -> Label:
	var made := Label.new()
	made.text = text
	made.add_theme_font_size_override("font_size", size)
	made.add_theme_color_override("font_color", color)
	if font:
		made.add_theme_font_override("font", font)
	return made


## White text straight on the picture.
static func caption(text: String, size: int) -> Label:
	var made := label(text, size, Color(1.0, 0.95, 0.84))
	made.add_theme_color_override("font_shadow_color", Color(0.10, 0.05, 0.03, 0.8))
	made.add_theme_constant_override("shadow_offset_y", 2)
	made.add_theme_constant_override("shadow_outline_size", 4)
	return made


## Fonts of the computer itself, so nothing has to be shipped. The last names are for Windows.
static func serif() -> Font:
	return _system(["Baskerville", "Georgia", "Constantia"], 600)


static func handwriting() -> Font:
	return _system(["Bradley Hand", "Segoe Print", "Ink Free"], 700)


static func tamil() -> Font:
	return _system(["Tamil Sangam MN", "Tamil MN", "Nirmala UI", "Latha", "Noto Sans Tamil"], 700)


static func _system(names: Array[String], weight: int) -> SystemFont:
	var font := SystemFont.new()
	font.font_names = names
	font.font_weight = weight
	return font
